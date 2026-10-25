from functools import lru_cache
from typing import Literal

from pydantic import Field
from pydantic import field_validator
from pydantic_settings import BaseSettings
from pydantic_settings import SettingsConfigDict


class Settings(BaseSettings):
    """Application configuration, loaded from the environment and .env."""

    model_config = SettingsConfigDict(
        env_file=(".env", ".env.local"),
        env_file_encoding="utf-8",
        extra="ignore",
        case_sensitive=False,
    )

    environment: Literal["development", "staging", "production", "test"] = "development"
    debug: bool = False
    port: int = 3000

    supabase_url: str
    supabase_anon_key: str
    supabase_service_role_key: str

    database_url: str

    db_pool_size: int = 5
    db_max_overflow: int = 10
    db_pool_recycle: int = 1800

    @field_validator("database_url")
    @classmethod
    def _require_async_driver(cls, v: str) -> str:
        """Force the psycopg3 async driver.

        SQLAlchemy defaults a bare ``postgresql://`` URL to psycopg2, which is
        sync and raises ``InvalidRequestError`` under ``create_async_engine``.
        Supabase hands out bare URLs, so rewriting here means the value copied
        from the dashboard works as-is.
        """
        if v.startswith("postgresql+"):
            return v
        if v.startswith("postgresql://"):
            return v.replace("postgresql://", "postgresql+psycopg://", 1)
        if v.startswith("postgres://"):
            return v.replace("postgres://", "postgresql+psycopg://", 1)
        return v

    @property
    def is_production(self) -> bool:
        return self.environment == "production"

    supabase_auth_timeout_seconds: float = Field(default=10.0, gt=0)


@lru_cache
def get_settings() -> Settings:
    """Return the process-wide settings singleton.

    Cached so that FastAPI dependencies resolve the same instance on every
    request, and so tests can clear it with ``get_settings.cache_clear()``.
    """
    return Settings()  # type: ignore[call-arg]
