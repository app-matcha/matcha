from collections.abc import AsyncIterator
from functools import lru_cache
from typing import Annotated

from fastapi import Depends
from loguru import logger
from sqlalchemy.ext.asyncio import async_sessionmaker
from sqlalchemy.ext.asyncio import create_async_engine
from sqlmodel.ext.asyncio.session import AsyncSession

from matcha.settings import Settings
from matcha.settings import get_settings


class DatabaseManager:
    """Owns the async engine and hands out sessions."""

    def __init__(self, settings: Settings) -> None:
        self._settings = settings
        self.engine = create_async_engine(
            settings.database_url,
            echo=settings.debug,
            pool_size=settings.db_pool_size,
            max_overflow=settings.db_max_overflow,
            pool_pre_ping=True,
            pool_recycle=settings.db_pool_recycle,
        )
        self._session_factory = async_sessionmaker(
            bind=self.engine,
            class_=AsyncSession,
            expire_on_commit=False,
        )

    def session(self) -> AsyncSession:
        return self._session_factory()

    async def dispose(self) -> None:
        await self.engine.dispose()
        logger.info("Database engine disposed")


@lru_cache
def get_database_manager() -> DatabaseManager:
    """Return the process-wide manager, building the engine on first use.

    Lazy rather than module-level so importing this module never opens a pool —
    which matters for tests and for Alembic, both of which import the package
    without wanting the app's engine.
    """
    return DatabaseManager(get_settings())


async def reset_database_manager() -> None:
    """Dispose the engine and clear the cache. Used on shutdown and in tests."""
    if get_database_manager.cache_info().currsize:
        await get_database_manager().dispose()
    get_database_manager.cache_clear()


async def get_session() -> AsyncIterator[AsyncSession]:
    """FastAPI dependency yielding a session that always closes."""
    async with get_database_manager().session() as session:
        yield session


SessionDep = Annotated[AsyncSession, Depends(get_session)]
