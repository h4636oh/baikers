import pytest
from jose import jwt

from tests.conftest import client  # noqa: F401


@pytest.mark.asyncio
async def test_health(client):
    response = await client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "ok"


def _make_dev_google_token(sub: str = "test-google-sub", email: str = "rider@test.com") -> str:
    return jwt.encode(
        {"sub": sub, "email": email, "name": "Test Rider", "picture": None},
        "unused",
        algorithm="HS256",
    )


@pytest.mark.asyncio
async def test_google_auth_and_session_flow(client):
    auth = await client.post("/auth/google", json={"id_token": _make_dev_google_token()})
    assert auth.status_code == 200
    token = auth.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    create = await client.post("/sessions", headers=headers)
    assert create.status_code == 200
    session = create.json()["session"]
    assert len(session["join_code"]) == 6

    members = await client.get(f"/sessions/{session['id']}/members", headers=headers)
    assert members.status_code == 200
    assert len(members.json()) == 1
