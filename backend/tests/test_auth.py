import httpx
import pytest
import respx
from fastapi import HTTPException

from matcha.auth.dependencies import _fetch_supabase_user
from matcha.settings import Settings

USER_ENDPOINT = "https://test-project.supabase.co/auth/v1/user"


def _settings() -> Settings:
    return Settings(
        supabase_url="https://test-project.supabase.co",
        supabase_anon_key="test-anon-key",
        supabase_service_role_key="test-service-role-key",
        database_url="postgresql://test:test@localhost:5432/test",
    )


@respx.mock
async def test_valid_token_returns_user() -> None:
    respx.get(USER_ENDPOINT).mock(return_value=httpx.Response(200, json={"id": "abc-123", "email": "a@b.com", "user_metadata": {}}))
    user = await _fetch_supabase_user("good-token", _settings())
    assert user["id"] == "abc-123"


@respx.mock
@pytest.mark.parametrize("status_code", [401, 403])
async def test_rejected_token_is_401(status_code: int) -> None:
    respx.get(USER_ENDPOINT).mock(return_value=httpx.Response(status_code, json={"msg": "bad jwt"}))
    with pytest.raises(HTTPException) as exc:
        await _fetch_supabase_user("bad-token", _settings())
    assert exc.value.status_code == 401


@respx.mock
async def test_supabase_outage_is_503_not_401() -> None:
    """A 500 from Supabase must not look like a rejected token.

    Reporting it as 401 would send clients into a re-login loop over what is
    actually an upstream outage.
    """
    respx.get(USER_ENDPOINT).mock(return_value=httpx.Response(500, text="boom"))
    with pytest.raises(HTTPException) as exc:
        await _fetch_supabase_user("any-token", _settings())
    assert exc.value.status_code == 503


@respx.mock
async def test_network_failure_is_503() -> None:
    respx.get(USER_ENDPOINT).mock(side_effect=httpx.ConnectError("no route"))
    with pytest.raises(HTTPException) as exc:
        await _fetch_supabase_user("any-token", _settings())
    assert exc.value.status_code == 503
