from typing import Annotated
from typing import Any

from fastapi import APIRouter
from fastapi import Depends
from fastapi import status

from matcha.auth.dependencies import CurrentUserDep
from matcha.db.database import SessionDep
from matcha.db.repositories.user_profile import UserProfileRepository
from matcha.schemas.user import UserProfileResponse
from matcha.schemas.user import UserProfileUpdate
from matcha.services.user_service import UserService
from matcha.settings import Settings
from matcha.settings import get_settings

router = APIRouter(prefix="/users", tags=["users"])

UNAUTHORIZED: dict[int | str, dict[str, Any]] = {401: {"description": "Missing, invalid or expired token"}}


def get_user_service(session: SessionDep) -> UserService:
    """Wire the session into a repository and the repository into the service.

    Endpoints depend on this, never on the repository — that is what keeps the
    router → service → repository direction one-way.
    """
    return UserService(UserProfileRepository(session))


UserServiceDep = Annotated[UserService, Depends(get_user_service)]


@router.get("/profile", summary="Get the current user's profile", responses=UNAUTHORIZED)
async def get_profile(user: CurrentUserDep, service: UserServiceDep) -> UserProfileResponse:
    return await service.get_or_create_profile(user)


@router.patch("/profile", summary="Update the current user's profile", responses=UNAUTHORIZED)
async def update_profile(payload: UserProfileUpdate, user: CurrentUserDep, service: UserServiceDep) -> UserProfileResponse:
    return await service.update_profile(user, payload)


@router.delete(
    "/profile",
    status_code=status.HTTP_204_NO_CONTENT,
    summary="Delete the current user's profile",
    responses={**UNAUTHORIZED, 404: {"description": "No profile exists for this user"}},
)
async def delete_profile(user: CurrentUserDep, service: UserServiceDep) -> None:
    await service.delete_profile(user)


@router.delete(
    "/me",
    status_code=status.HTTP_204_NO_CONTENT,
    summary="Delete the current user's account",
    responses={**UNAUTHORIZED, 503: {"description": "Authentication service unavailable"}},
)
async def delete_account(
    user: CurrentUserDep,
    service: UserServiceDep,
    settings: Annotated[Settings, Depends(get_settings)],
) -> None:
    await service.delete_account(user, settings)
