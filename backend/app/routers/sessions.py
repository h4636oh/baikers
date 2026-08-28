from datetime import datetime, timezone
from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel, Field
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.database import get_db
from app.models import ConnectionStatus, MemberRole, RideSession, SavedRoute, SessionMember, SessionStatus, User
from app.redis_client import get_cached_route, publish_session_event
from app.schemas import get_current_user
from app.services.join_code import generate_join_code

router = APIRouter(prefix="/sessions", tags=["sessions"])


class SessionResponse(BaseModel):
    id: UUID
    join_code: str
    status: SessionStatus
    leader_id: UUID
    created_at: datetime

    model_config = {"from_attributes": True}


class MemberResponse(BaseModel):
    user_id: UUID
    display_name: str
    avatar_url: str | None
    role: MemberRole
    connection_status: ConnectionStatus

    model_config = {"from_attributes": True}


class CreateSessionResponse(BaseModel):
    session: SessionResponse
    role: MemberRole


@router.post("", response_model=CreateSessionResponse)
async def create_session(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> CreateSessionResponse:
    join_code = await generate_join_code(db)
    session = RideSession(join_code=join_code, leader_id=current_user.id)
    db.add(session)
    await db.flush()

    member = SessionMember(
        session_id=session.id,
        user_id=current_user.id,
        role=MemberRole.leader,
        connection_status=ConnectionStatus.online,
    )
    db.add(member)
    await db.commit()
    await db.refresh(session)

    await publish_session_event(
        session.id,
        {
            "type": "member_joined",
            "user": {
                "user_id": str(current_user.id),
                "display_name": current_user.display_name,
                "avatar_url": current_user.avatar_url,
                "role": MemberRole.leader.value,
            },
        },
    )

    return CreateSessionResponse(session=SessionResponse.model_validate(session), role=MemberRole.leader)


@router.post("/{join_code}/join", response_model=CreateSessionResponse)
async def join_session(
    join_code: str,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> CreateSessionResponse:
    result = await db.execute(
        select(RideSession)
        .where(RideSession.join_code == join_code.upper(), RideSession.status == SessionStatus.active)
        .options(selectinload(RideSession.members))
    )
    session = result.scalar_one_or_none()
    if not session:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Session not found")

    existing = next((m for m in session.members if m.user_id == current_user.id), None)
    if existing:
        existing.connection_status = ConnectionStatus.online
        role = existing.role
    else:
        member = SessionMember(
            session_id=session.id,
            user_id=current_user.id,
            role=MemberRole.follower,
            connection_status=ConnectionStatus.online,
        )
        db.add(member)
        role = MemberRole.follower

    await db.commit()
    await db.refresh(session)

    await publish_session_event(
        session.id,
        {
            "type": "member_joined",
            "user": {
                "user_id": str(current_user.id),
                "display_name": current_user.display_name,
                "avatar_url": current_user.avatar_url,
                "role": role.value,
            },
        },
    )

    return CreateSessionResponse(session=SessionResponse.model_validate(session), role=role)


@router.get("/{session_id}/members", response_model=list[MemberResponse])
async def list_members(
    session_id: UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> list[MemberResponse]:
    await _ensure_member(session_id, current_user.id, db)
    result = await db.execute(
        select(SessionMember, User)
        .join(User, User.id == SessionMember.user_id)
        .where(SessionMember.session_id == session_id)
    )
    members = []
    for member, user in result.all():
        members.append(
            MemberResponse(
                user_id=user.id,
                display_name=user.display_name,
                avatar_url=user.avatar_url,
                role=member.role,
                connection_status=member.connection_status,
            )
        )
    return members


@router.post("/{session_id}/end")
async def end_session(
    session_id: UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> dict:
    session = await _get_session(session_id, db)
    if session.leader_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Only leader can end session")
    session.status = SessionStatus.ended
    await db.commit()
    await publish_session_event(session_id, {"type": "session_ended"})
    return {"status": "ended"}


class SaveRouteRequest(BaseModel):
    save_history: bool = True


@router.post("/{session_id}/save-route")
async def save_route_history(
    session_id: UUID,
    body: SaveRouteRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> dict:
    session = await _get_session(session_id, db)
    if session.leader_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Only leader can save route")

    if not body.save_history:
        return {"saved": False}

    route = await get_cached_route(session_id)
    if not route:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="No active route")

    saved = SavedRoute(
        session_id=session_id,
        polyline=route.get("polyline", ""),
        maneuvers={"items": route.get("maneuvers", [])},
        bounding_box=route.get("bounding_box", {}),
    )
    db.add(saved)
    await db.commit()
    return {"saved": True, "route_id": str(saved.id)}


async def _get_session(session_id: UUID, db: AsyncSession) -> RideSession:
    result = await db.execute(select(RideSession).where(RideSession.id == session_id))
    session = result.scalar_one_or_none()
    if not session:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Session not found")
    return session


async def _ensure_member(session_id: UUID, user_id: UUID, db: AsyncSession) -> SessionMember:
    result = await db.execute(
        select(SessionMember).where(
            SessionMember.session_id == session_id,
            SessionMember.user_id == user_id,
        )
    )
    member = result.scalar_one_or_none()
    if not member:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Not a session member")
    return member
