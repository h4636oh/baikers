from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.auth import create_access_token
from app.database import get_db
from app.models import User
from app.schemas import AuthResponse, GoogleAuthRequest, UserResponse, get_current_user, verify_google_token

router = APIRouter(prefix="/auth", tags=["auth"])


@router.post("/google", response_model=AuthResponse)
async def auth_google(body: GoogleAuthRequest, db: AsyncSession = Depends(get_db)) -> AuthResponse:
    claims = verify_google_token(body.id_token)
    google_sub = claims.get("sub")
    if not google_sub:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Missing Google subject")

    result = await db.execute(select(User).where(User.google_sub == google_sub))
    user = result.scalar_one_or_none()
    if not user:
        user = User(
            google_sub=google_sub,
            email=claims.get("email", ""),
            display_name=claims.get("name", claims.get("email", "Rider")),
            avatar_url=claims.get("picture"),
        )
        db.add(user)
        await db.commit()
        await db.refresh(user)
    else:
        user.email = claims.get("email", user.email)
        user.display_name = claims.get("name", user.display_name)
        user.avatar_url = claims.get("picture", user.avatar_url)
        await db.commit()
        await db.refresh(user)

    token = create_access_token(user.id)
    return AuthResponse(access_token=token, user=UserResponse.model_validate(user))


@router.get("/me", response_model=UserResponse)
async def auth_me(current_user: User = Depends(get_current_user)) -> UserResponse:
    return UserResponse.model_validate(current_user)
