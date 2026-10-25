from httpx import AsyncClient


async def test_profile_requires_a_token(client: AsyncClient) -> None:
    response = await client.get("/users/profile")
    assert response.status_code == 401
    assert response.json()["detail"] == "Missing bearer token"


async def test_update_profile_requires_a_token(client: AsyncClient) -> None:
    response = await client.patch("/users/profile", json={"user_name": "x"})
    assert response.status_code == 401


async def test_delete_profile_requires_a_token(client: AsyncClient) -> None:
    response = await client.delete("/users/profile")
    assert response.status_code == 401


async def test_openapi_documents_the_routes(client: AsyncClient) -> None:
    spec = (await client.get("/openapi.json")).json()
    assert "/users/profile" in spec["paths"]
    assert set(spec["paths"]["/users/profile"]) == {"get", "patch", "delete"}
    assert "/health" in spec["paths"]


async def test_delete_account_requires_a_token(client: AsyncClient) -> None:
    response = await client.delete("/users/me")
    assert response.status_code == 401
