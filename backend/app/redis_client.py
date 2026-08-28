import json
from typing import Any
from uuid import UUID

import redis.asyncio as redis

from app.config import settings

_redis: redis.Redis | None = None


async def get_redis() -> redis.Redis:
    global _redis
    if _redis is None:
        _redis = redis.from_url(settings.redis_url, decode_responses=True)
    return _redis


def session_channel(session_id: UUID) -> str:
    return f"session:{session_id}"


def locations_key(session_id: UUID) -> str:
    return f"session:{session_id}:locations"


def presence_key(session_id: UUID) -> str:
    return f"session:{session_id}:presence"


def route_key(session_id: UUID) -> str:
    return f"session:{session_id}:route"


async def publish_session_event(session_id: UUID, event: dict[str, Any]) -> None:
    client = await get_redis()
    await client.publish(session_channel(session_id), json.dumps(event))


async def set_location(session_id: UUID, user_id: UUID, location: dict[str, Any]) -> None:
    client = await get_redis()
    key = locations_key(session_id)
    await client.hset(key, str(user_id), json.dumps(location))
    await client.expire(key, settings.location_ttl_seconds)


async def set_presence(session_id: UUID, user_id: UUID, status: str) -> None:
    client = await get_redis()
    key = presence_key(session_id)
    await client.hset(key, str(user_id), status)
    await client.expire(key, settings.location_ttl_seconds)


async def get_all_locations(session_id: UUID) -> dict[str, dict[str, Any]]:
    client = await get_redis()
    raw = await client.hgetall(locations_key(session_id))
    return {uid: json.loads(data) for uid, data in raw.items()}


async def get_all_presence(session_id: UUID) -> dict[str, str]:
    client = await get_redis()
    return await client.hgetall(presence_key(session_id))


async def cache_route(session_id: UUID, route: dict[str, Any]) -> None:
    client = await get_redis()
    key = route_key(session_id)
    await client.set(key, json.dumps(route))
    await client.expire(key, settings.location_ttl_seconds)


async def get_cached_route(session_id: UUID) -> dict[str, Any] | None:
    client = await get_redis()
    raw = await client.get(route_key(session_id))
    return json.loads(raw) if raw else None
