from collections.abc import AsyncIterator
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi import Request
from fastapi import status
from fastapi.responses import JSONResponse
from loguru import logger

from matcha.db.database import reset_database_manager
from matcha.exceptions import AuthServiceUnavailableError
from matcha.exceptions import ProfileNotFoundError
from matcha.routers import health
from matcha.routers import users
from matcha.settings import get_settings


@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncIterator[None]:
    settings = get_settings()
    logger.info("Starting Matcha API in {} mode", settings.environment)
    yield
    await reset_database_manager()
    logger.info("Matcha API stopped")


def create_app() -> FastAPI:
    settings = get_settings()

    app = FastAPI(
        title="Matcha API",
        description="API for Matcha, a gamified restaurant-discovery app",
        version="0.1.0",
        lifespan=lifespan,
        docs_url="/docs",
        redoc_url="/redoc",
        openapi_url="/openapi.json",
    )

    @app.exception_handler(ProfileNotFoundError)
    async def _profile_not_found(_request: Request, exc: ProfileNotFoundError) -> JSONResponse:
        return JSONResponse(status_code=status.HTTP_404_NOT_FOUND, content={"detail": str(exc)})

    @app.exception_handler(AuthServiceUnavailableError)
    async def _auth_unavailable(_request: Request, exc: AuthServiceUnavailableError) -> JSONResponse:
        return JSONResponse(status_code=status.HTTP_503_SERVICE_UNAVAILABLE, content={"detail": str(exc)})

    app.include_router(health.router)
    app.include_router(users.router)

    if not settings.is_production:
        logger.debug("Debug mode: {}", settings.debug)

    return app


app = create_app()
