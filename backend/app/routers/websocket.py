import asyncio
import json
from uuid import UUID

from fastapi import APIRouter, Depends, WebSocket, WebSocketDisconnect, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth import decode_access_token
from app.config import settings
from app.database import async_session_factory
from app.models import ConnectionStatus, SessionMember
from app.redis_client import (
    get_all_locations,
    get_all_presence,
    get_cached_route,
    get_redis,
    publish_session_event,
    session_channel,
    set_location,
    set_presence,
)

router = APIRouter()


class ConnectionManager:
    def __init__(self) -> None:
        self.active: dict[str, list[WebSocket]] = {}

    async def connect(self, session_id: str, websocket: WebSocket) -> None:
        await websocket.accept()
        self.active.setdefault(session_id, []).append(websocket)

    def disconnect(self, session_id: str, websocket: WebSocket) -> None:
        if session_id in self.active:
            self.active[session_id] = [ws for ws in self.active[session_id] if ws != websocket]
            if not self.active[session_id]:
                del self.active[session_id]

    async def broadcast_local(self, session_id: str, message: dict) -> None:
        dead: list[WebSocket] = []
        for ws in self.active.get(session_id, []):
            try:
                await ws.send_json(message)
            except Exception:
                dead.append(ws)
        for ws in dead:
            self.disconnect(session_id, ws)


manager = ConnectionManager()


@router.websocket("/ws/sessions/{session_id}")
async def session_websocket(websocket: WebSocket, session_id: UUID) -> None:
    token = websocket.query_params.get("token")
    if not token:
        await websocket.close(code=status.WS_1008_POLICY_VIOLATION)
        return

    user_id = decode_access_token(token)
    if not user_id:
        await websocket.close(code=status.WS_1008_POLICY_VIOLATION)
        return

    async with async_session_factory() as db:
        member = await _get_member(session_id, user_id, db)
        if not member:
            await websocket.close(code=status.WS_1008_POLICY_VIOLATION)
            return
        member.connection_status = ConnectionStatus.online
        await db.commit()

    session_key = str(session_id)
    await manager.connect(session_key, websocket)
    await set_presence(session_id, user_id, ConnectionStatus.online.value)

    # Send initial state
    route = await get_cached_route(session_id)
    if route:
        await websocket.send_json({"type": "route_updated", "route": route})
    locations = await get_all_locations(session_id)
    presence = await get_all_presence(session_id)
    await websocket.send_json({"type": "snapshot", "locations": locations, "presence": presence})

    redis = await get_redis()
    pubsub = redis.pubsub()
    await pubsub.subscribe(session_channel(session_id))

    async def redis_listener() -> None:
        try:
            while True:
                message = await pubsub.get_message(ignore_subscribe_messages=True, timeout=1.0)
                if message and message.get("type") == "message":
                    data = json.loads(message["data"])
                    await manager.broadcast_local(session_key, data)
        except asyncio.CancelledError:
            pass
        finally:
            await pubsub.unsubscribe(session_channel(session_id))
            await pubsub.close()

    listener_task = asyncio.create_task(redis_listener())

    try:
        while True:
            data = await websocket.receive_json()
            await _handle_message(session_id, user_id, data)
    except WebSocketDisconnect:
        pass
    finally:
        listener_task.cancel()
        manager.disconnect(session_key, websocket)
        async with async_session_factory() as db:
            member = await _get_member(session_id, user_id, db)
            if member:
                member.connection_status = ConnectionStatus.offline
                await db.commit()
        await set_presence(session_id, user_id, ConnectionStatus.offline.value)
        await publish_session_event(
            session_id,
            {"type": "presence", "user_id": str(user_id), "status": ConnectionStatus.offline.value},
        )


async def _handle_message(session_id: UUID, user_id: UUID, data: dict) -> None:
    msg_type = data.get("type")

    if msg_type == "location":
        location = {
            "lat": data.get("lat"),
            "lng": data.get("lng"),
            "heading": data.get("heading", 0),
            "ts": data.get("ts"),
            "user_id": str(user_id),
        }
        await set_location(session_id, user_id, location)
        await set_presence(session_id, user_id, ConnectionStatus.online.value)
        await publish_session_event(session_id, {"type": "location", **location})

    elif msg_type == "location_burst":
        for ping in data.get("pings", [])[:50]:
            location = {
                "lat": ping.get("lat"),
                "lng": ping.get("lng"),
                "heading": ping.get("heading", 0),
                "ts": ping.get("ts"),
                "user_id": str(user_id),
            }
            await set_location(session_id, user_id, location)
        latest = data.get("pings", [])[-1] if data.get("pings") else None
        if latest:
            await publish_session_event(
                session_id,
                {
                    "type": "location",
                    "lat": latest.get("lat"),
                    "lng": latest.get("lng"),
                    "heading": latest.get("heading", 0),
                    "ts": latest.get("ts"),
                    "user_id": str(user_id),
                },
            )

    elif msg_type == "presence":
        status_value = data.get("status", ConnectionStatus.online.value)
        await set_presence(session_id, user_id, status_value)
        async with async_session_factory() as db:
            member = await _get_member(session_id, user_id, db)
            if member:
                member.connection_status = ConnectionStatus(status_value)
                await db.commit()
        await publish_session_event(
            session_id,
            {"type": "presence", "user_id": str(user_id), "status": status_value},
        )

    elif msg_type == "alert":
        await publish_session_event(
            session_id,
            {
                "type": "alert",
                "alert_type": data.get("alert_type", "general"),
                "sender_id": str(user_id),
                "sender_name": data.get("sender_name", "Rider"),
                "priority": data.get("priority", 1),
            },
        )


async def _get_member(session_id: UUID, user_id: UUID, db: AsyncSession) -> SessionMember | None:
    result = await db.execute(
        select(SessionMember).where(
            SessionMember.session_id == session_id,
            SessionMember.user_id == user_id,
        )
    )
    return result.scalar_one_or_none()
