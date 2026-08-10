from dataclasses import dataclass
from typing import Annotated
from typing import Any

import httpx
from fastapi import Depends
from fastapi import HTTPException
from fastapi import status
from fastapi.security import HTTPAuthorizationCredentials
from fastapi.security import HTTPBearer
from loguru import logger

from matcha.settings import Settings
from matcha.settings import get_settings

_bearer = HTTPBearer(auto_error=False, description="Supabase access token")


@dataclass(frozen=True, slots=True)
class CurrentUser:
    """The authenticated Supabase user."""

    id: str
    email: str | None
    metadata: dict[str, Any]

    @property
    def display_name(self) -> str | None:
        name = self.metadata.get("full_name") or self.metadata.get("name")
        return name if isinstance(name, str) and name.strip() else None


async def _fetch_supabase_user(token: str, settings: Settings) -> dict[str, Any]:
    """Validate a token against Supabase's Auth API.

    This calls GET /auth/v1/user rather than verifying a JWT signature locally.
    The project has migrated to asymmetric JWT signing keys, so there is no
    shared secret to verify against, and asking Supabase is authoritative about
    revocation in a way local verification is not.
    """
    url = f"{settings.supabase_url.rstrip('/')}/auth/v1/user"
    headers = {"apikey": settings.supabase_anon_key, "Authorization": f"Bearer {token}"}

    try:
        async with httpx.AsyncClient(timeout=settings.supabase_auth_timeout_seconds) as client:
            response = await client.get(url, headers=headers)
    except httpx.HTTPError as exc:
        logger.warning("Supabase auth request failed: {}", exc)
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Authentication service unavailable",
        ) from exc

    if response.status_code == status.HTTP_200_OK:
        return response.json()

    if response.status_code in (status.HTTP_401_UNAUTHORIZED, status.HTTP_403_FORBIDDEN):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired token",
            headers={"WWW-Authenticate": "Bearer"},
        )

    logger.error("Unexpected Supabase auth status {}: {}", response.status_code, response.text[:200])
    raise HTTPException(
        status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
        detail="Authentication service error",
    )


async def get_current_user(
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(_bearer)],
    settings: Annotated[Settings, Depends(get_settings)],
) -> CurrentUser:
    """Resolve the caller's Supabase user, or raise 401."""
    if credentials is None or not credentials.credentials:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Missing bearer token",
            headers={"WWW-Authenticate": "Bearer"},
        )

    payload = await _fetch_supabase_user(credentials.credentials, settings)

    user_id = payload.get("id")
    if not user_id:
        logger.error("Supabase returned a user without an id")
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid token payload",
        )

    return CurrentUser(
        id=user_id,
        email=payload.get("email"),
        metadata=payload.get("user_metadata") or {},
    )


CurrentUserDep = Annotated[CurrentUser, Depends(get_current_user)]
