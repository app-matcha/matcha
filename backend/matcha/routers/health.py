import time
from typing import Annotated
from typing import Literal

from fastapi import APIRouter
from fastapi import Depends
from loguru import logger
from pydantic import BaseModel
from sqlalchemy import text
from sqlmodel.ext.asyncio.session import AsyncSession

from matcha.db.database import get_session

router = APIRouter(prefix="/health", tags=["health"])

START_TIME = time.monotonic()


class HealthResponse(BaseModel):
    status: Literal["ok", "degraded"]
    uptime_seconds: float
    database: Literal["up", "down"]


@router.get("", summary="Liveness and database check")
async def health(session: Annotated[AsyncSession, Depends(get_session)]) -> HealthResponse:
    """Report process uptime and whether Postgres is reachable.

    Always returns 200 so a failing database shows up as ``degraded`` in the
    body rather than as an unreachable endpoint — a 5xx here is indistinguishable
    from the process being down, which is the thing this exists to disambiguate.
    """
    database: Literal["up", "down"] = "up"
    try:
        await session.execute(text("SELECT 1"))
    except Exception as exc:
        logger.warning("Health check database probe failed: {}", exc)
        database = "down"

    return HealthResponse(
        status="ok" if database == "up" else "degraded",
        uptime_seconds=round(time.monotonic() - START_TIME, 3),
        database=database,
    )
