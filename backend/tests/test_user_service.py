import uuid
from datetime import UTC
from datetime import datetime

import pytest

from matcha.auth.dependencies import CurrentUser
from matcha.exceptions import ProfileNotFoundError
from matcha.models.user_profile import UserProfile
from matcha.schemas.user import UserProfileUpdate
from matcha.services.user_service import UserService

USER = CurrentUser(id="sb-1", email="a@b.com", metadata={"full_name": "Ada"})


def make_profile(**overrides) -> UserProfile:
    now = datetime.now(UTC)
    defaults = {
        "id": uuid.uuid4(),
        "supabase_id": "sb-1",
        "user_name": "Ada",
        "phone": None,
        "preferences": None,
        "created_at": now,
        "updated_at": now,
    }
    return UserProfile(**{**defaults, **overrides})


class FakeRepository:
    """Stands in for UserProfileRepository.

    The service depends on the repository interface rather than a session, so
    this needs no database, no engine and no event loop plumbing.
    """

    def __init__(self, existing: UserProfile | None = None, create_result: UserProfile | None = None) -> None:
        self.existing = existing
        self.create_result = create_result
        self.saved: UserProfile | None = None
        self.deleted: UserProfile | None = None
        self.get_calls = 0

    async def get_by_supabase_id(self, supabase_id: str) -> UserProfile | None:
        self.get_calls += 1
        return self.existing

    async def create(self, supabase_id: str, user_name: str | None) -> UserProfile | None:
        if self.create_result is not None:
            self.existing = self.create_result
        return self.create_result

    async def save(self, profile: UserProfile) -> UserProfile:
        self.saved = profile
        return profile

    async def delete(self, profile: UserProfile) -> None:
        self.deleted = profile


def service_with(repo: FakeRepository) -> UserService:
    return UserService(repo)  # type: ignore[arg-type]


async def test_returns_existing_profile_without_creating() -> None:
    repo = FakeRepository(existing=make_profile())
    result = await service_with(repo).get_or_create_profile(USER)
    assert result.supabase_id == "sb-1"
    assert repo.create_result is None


async def test_creates_profile_on_first_sign_in() -> None:
    repo = FakeRepository(existing=None, create_result=make_profile(user_name="Ada"))
    result = await service_with(repo).get_or_create_profile(USER)
    assert result.user_name == "Ada"


async def test_email_comes_from_supabase_not_the_database() -> None:
    """email is not a column; it is merged in from the auth payload."""
    repo = FakeRepository(existing=make_profile())
    result = await service_with(repo).get_or_create_profile(USER)
    assert result.email == "a@b.com"


async def test_insert_race_falls_back_to_rereading() -> None:
    """create() returning None means a concurrent request won the insert."""
    winner = make_profile(user_name="Winner")
    repo = FakeRepository(existing=None, create_result=None)

    async def get_by_supabase_id(supabase_id: str) -> UserProfile | None:
        repo.get_calls += 1
        return None if repo.get_calls == 1 else winner

    repo.get_by_supabase_id = get_by_supabase_id  # type: ignore[method-assign]

    result = await service_with(repo).get_or_create_profile(USER)
    assert result.user_name == "Winner"
    assert repo.get_calls == 2


async def test_update_only_touches_fields_that_were_sent() -> None:
    """PATCH semantics: an omitted field keeps its value rather than nulling."""
    repo = FakeRepository(existing=make_profile(user_name="Ada", phone="+351900000000"))
    await service_with(repo).update_profile(USER, UserProfileUpdate(user_name="Grace"))

    assert repo.saved is not None
    assert repo.saved.user_name == "Grace"
    assert repo.saved.phone == "+351900000000"


async def test_delete_missing_profile_raises_domain_error() -> None:
    repo = FakeRepository(existing=None)
    with pytest.raises(ProfileNotFoundError):
        await service_with(repo).delete_profile(USER)


async def test_delete_removes_the_profile() -> None:
    profile = make_profile()
    repo = FakeRepository(existing=profile)
    await service_with(repo).delete_profile(USER)
    assert repo.deleted is profile
