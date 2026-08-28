import pytest
from httpx import ASGITransport, AsyncClient

from app.database import init_db
from app.main import app


@pytest.fixture(autouse=True)
async def setup_database():
    await init_db()
    yield


@pytest.fixture(autouse=True)
def mock_redis_publish(monkeypatch):
    async def noop(*args, **kwargs):
        return None

    monkeypatch.setattr("app.routers.sessions.publish_session_event", noop)
    monkeypatch.setattr("app.routers.routes.publish_session_event", noop)


@pytest.fixture
async def client():
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as ac:
        yield ac
