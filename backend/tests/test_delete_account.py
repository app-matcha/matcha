from collections.abc import AsyncIterator

import httpx
import pytest
import respx
from httpx import ASGITransport
from httpx import AsyncClient

from matcha.auth.dependencies import get_current_user
from matcha.main import create_app
from matcha.routers.users import get_user_service
from tests.test_user_service import USER
from tests.test_user_service import FakeRepository
from tests.test_user_service import make_profile
from tests.test_user_service import service_with

ADMIN_ENDPOINT = "https://test-project.supabase.co/auth/v1/admin/users/sb-1"


@pytest.fixture
def repo() -> FakeRepository:
    return FakeRepository(existing=make_profile())


@pytest.fixture
async def authed_client(repo: FakeRepository) -> AsyncIterator[AsyncClient]:
    app = create_app()
    app.dependency_overrides[get_current_user] = lambda: USER
    app.dependency_overrides[get_user_service] = lambda: service_with(repo)
    async with AsyncClient(transport=ASGITransport(app=app), base_url="http://test") as ac:
        yield ac


@respx.mock
async def test_deletes_profile_and_auth_user(authed_client: AsyncClient, repo: FakeRepository) -> None:
    route = respx.delete(ADMIN_ENDPOINT).mock(return_value=httpx.Response(200, json={}))

    response = await authed_client.delete("/users/me")

    assert response.status_code == 204
    assert repo.deleted is not None
    assert route.called
    headers = route.calls.last.request.headers
    assert headers["Authorization"] == "Bearer test-service-role-key"
    assert headers["apikey"] == "test-service-role-key"


@respx.mock
async def test_missing_profile_still_deletes_auth_user(authed_client: AsyncClient, repo: FakeRepository) -> None:
    repo.existing = None
    route = respx.delete(ADMIN_ENDPOINT).mock(return_value=httpx.Response(200, json={}))

    response = await authed_client.delete("/users/me")

    assert response.status_code == 204
    assert route.called


@respx.mock
async def test_auth_user_already_gone_is_success(authed_client: AsyncClient) -> None:
    respx.delete(ADMIN_ENDPOINT).mock(return_value=httpx.Response(404, json={"msg": "User not found"}))
    response = await authed_client.delete("/users/me")
    assert response.status_code == 204


@respx.mock
async def test_supabase_error_is_503(authed_client: AsyncClient) -> None:
    respx.delete(ADMIN_ENDPOINT).mock(return_value=httpx.Response(500, text="boom"))
    response = await authed_client.delete("/users/me")
    assert response.status_code == 503
    assert response.json()["detail"] == "Authentication service unavailable"


@respx.mock
async def test_network_failure_is_503(authed_client: AsyncClient) -> None:
    respx.delete(ADMIN_ENDPOINT).mock(side_effect=httpx.ConnectError("no route"))
    response = await authed_client.delete("/users/me")
    assert response.status_code == 503
