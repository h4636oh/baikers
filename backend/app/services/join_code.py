import secrets
import string

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models import RideSession


CODE_ALPHABET = string.ascii_uppercase + string.digits


async def generate_join_code(db: AsyncSession, length: int = 6) -> str:
    for _ in range(20):
        code = "".join(secrets.choice(CODE_ALPHABET) for _ in range(length))
        existing = await db.execute(select(RideSession).where(RideSession.join_code == code))
        if existing.scalar_one_or_none() is None:
            return code
    raise RuntimeError("Unable to generate unique join code")
