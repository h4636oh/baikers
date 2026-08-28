from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    database_url: str = "postgresql+asyncpg://baikers:baikers@localhost:5432/baikers"
    redis_url: str = "redis://localhost:6379/0"
    osrm_url: str = "http://localhost:5000"
    jwt_secret: str = "dev-secret-change-in-production"
    jwt_algorithm: str = "HS256"
    jwt_expire_minutes: int = 60 * 24 * 7
    google_client_id: str = ""
    cors_origins: str = "*"
    location_ttl_seconds: int = 86400
    presence_timeout_seconds: int = 15


settings = Settings()
