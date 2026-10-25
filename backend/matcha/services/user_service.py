from matcha.auth.admin import delete_supabase_user
from matcha.auth.dependencies import CurrentUser
from matcha.db.repositories.user_profile import UserProfileRepository
from matcha.exceptions import ProfileNotFoundError
from matcha.models.user_profile import UserProfile
from matcha.schemas.user import UserProfileResponse
from matcha.schemas.user import UserProfileUpdate
from matcha.settings import Settings


class UserService:
    """Business logic for user profiles.

    Takes a repository rather than a session, so it never issues queries
    itself. Returns Pydantic DTOs, so routers do no shaping. Raises domain
    errors rather than HTTPException — the HTTP mapping lives in matcha.main.
    """

    def __init__(self, repository: UserProfileRepository) -> None:
        self._repository = repository

    @staticmethod
    def _to_response(profile: UserProfile, user: CurrentUser) -> UserProfileResponse:
        """Merge the stored row with the email, which lives in Supabase auth."""
        return UserProfileResponse.model_validate(profile).model_copy(update={"email": user.email})

    async def get_or_create_profile(self, user: CurrentUser) -> UserProfileResponse:
        profile = await self._get_or_create(user)
        return self._to_response(profile, user)

    async def update_profile(self, user: CurrentUser, payload: UserProfileUpdate) -> UserProfileResponse:
        """Apply a partial update.

        ``exclude_unset`` means an omitted field is left alone rather than
        overwritten with None — the difference between PATCH and PUT semantics.
        """
        profile = await self._get_or_create(user)

        for field, value in payload.model_dump(exclude_unset=True).items():
            setattr(profile, field, value)

        saved = await self._repository.save(profile)
        return self._to_response(saved, user)

    async def delete_profile(self, user: CurrentUser) -> None:
        profile = await self._repository.get_by_supabase_id(user.id)
        if profile is None:
            raise ProfileNotFoundError(user.id)

        await self._repository.delete(profile)

    async def delete_account(self, user: CurrentUser, settings: Settings) -> None:
        """Delete the profile, if any, then the Supabase auth user.

        The profile goes first so a failed auth delete leaves a user who can
        retry, rather than profile data with no owner.
        """
        profile = await self._repository.get_by_supabase_id(user.id)
        if profile is not None:
            await self._repository.delete(profile)

        await delete_supabase_user(user.id, settings)

    async def _get_or_create(self, user: CurrentUser) -> UserProfile:
        """Return the caller's profile, creating it on first sign-in."""
        profile = await self._repository.get_by_supabase_id(user.id)
        if profile is not None:
            return profile

        created = await self._repository.create(user.id, user.display_name)
        if created is not None:
            return created

        existing = await self._repository.get_by_supabase_id(user.id)
        if existing is None:
            raise ProfileNotFoundError(user.id)
        return existing
