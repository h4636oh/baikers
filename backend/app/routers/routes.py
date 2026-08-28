from uuid import UUID

from fastapi import APIRouter, Depends, HTTPException, status
from pydantic import BaseModel, Field
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.database import get_db
from app.models import MemberRole, RideSession, SessionMember, User
from app.redis_client import cache_route, publish_session_event
from app.schemas import get_current_user
from app.services.routing import calculate_route

router = APIRouter(prefix="/sessions", tags=["routes"])


class LatLng(BaseModel):
    lat: float = Field(..., ge=-90, le=90)
    lng: float = Field(..., ge=-180, le=180)


class RouteRequest(BaseModel):
    destination: LatLng
    waypoints: list[LatLng] = Field(default_factory=list)


class RouteResponse(BaseModel):
    polyline: str
    maneuvers: list[dict]
    bounding_box: dict
    distance: float
    duration: float


@router.post("/{session_id}/route", response_model=RouteResponse)
async def set_route(
    session_id: UUID,
    body: RouteRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> RouteResponse:
    session = await _get_session(session_id, db)
    if session.leader_id != current_user.id:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Only leader can set route")

    points: list[tuple[float, float]] = [(wp.lng, wp.lat) for wp in body.waypoints]
    points.append((body.destination.lng, body.destination.lat))
    if len(points) < 2 and body.waypoints:
        points.insert(0, (body.waypoints[0].lng, body.waypoints[0].lat))
    elif len(points) < 2:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Need at least origin and destination")

    route = await calculate_route(points)
    await cache_route(session_id, route)
    await publish_session_event(
        session_id,
        {
            "type": "route_updated",
            "route": route,
            "sender_id": str(current_user.id),
        },
    )
    return RouteResponse(**route)


@router.get("/{session_id}/route", response_model=RouteResponse)
async def get_route(
    session_id: UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> RouteResponse:
    await _ensure_member(session_id, current_user.id, db)
    from app.redis_client import get_cached_route

    route = await get_cached_route(session_id)
    if not route:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="No route set")
    return RouteResponse(**route)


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
