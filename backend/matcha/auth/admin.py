import httpx
from fastapi import status
from loguru import logger

from matcha.exceptions import AuthServiceUnavailableError
from matcha.settings import Settings


async def delete_supabase_user(user_id: str, settings: Settings) -> None:
    """Delete a Supabase auth user with the service-role key.

    A 404 means the user is already gone, which is the outcome we want.
    """
    url = f"{settings.supabase_url.rstrip('/')}/auth/v1/admin/users/{user_id}"
    key = settings.supabase_service_role_key
    headers = {"apikey": key, "Authorization": f"Bearer {key}"}

    try:
        async with httpx.AsyncClient(timeout=settings.supabase_auth_timeout_seconds) as client:
            response = await client.delete(url, headers=headers)
    except httpx.HTTPError as exc:
        logger.warning("Supabase admin delete failed: {}", type(exc).__name__)
        raise AuthServiceUnavailableError from exc

    if response.is_success or response.status_code == status.HTTP_404_NOT_FOUND:
        return

    logger.error("Unexpected Supabase admin delete status {}", response.status_code)
    raise AuthServiceUnavailableError
