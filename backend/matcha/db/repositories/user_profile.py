from sqlalchemy.exc import IntegrityError
from sqlmodel import select
from sqlmodel.ext.asyncio.session import AsyncSession

from matcha.models.user_profile import UserProfile


class UserProfileRepository:
    """Data access for user_profiles.

    Returns SQLModel rows, never Pydantic DTOs and never raw dicts — converting
    to a response shape is the service's job. Holds no business rules.
    """

    def __init__(self, session: AsyncSession) -> None:
        self._session = session

    async def get_by_supabase_id(self, supabase_id: str) -> UserProfile | None:
        result = await self._session.exec(select(UserProfile).where(UserProfile.supabase_id == supabase_id))
        return result.first()

    async def create(self, supabase_id: str, user_name: str | None) -> UserProfile | None:
        """Insert a profile, or return None if one already exists.

        Two concurrent first requests can both miss the preceding SELECT and
        race to INSERT. The unique constraint on supabase_id makes the loser
        fail; None signals "someone else won, go re-read" rather than raising.
        """
        profile = UserProfile(supabase_id=supabase_id, user_name=user_name)
        self._session.add(profile)
        try:
            await self._session.commit()
        except IntegrityError:
            await self._session.rollback()
            return None

        await self._session.refresh(profile)
        return profile

    async def save(self, profile: UserProfile) -> UserProfile:
        self._session.add(profile)
        await self._session.commit()
        await self._session.refresh(profile)
        return profile

    async def delete(self, profile: UserProfile) -> None:
        await self._session.delete(profile)
        await self._session.commit()
