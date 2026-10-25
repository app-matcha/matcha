class MatchaError(Exception):
    """Base class for domain errors.

    Services raise these instead of HTTPException so they stay free of HTTP
    concerns and can be unit-tested without a request. The mapping to status
    codes lives in one place, in matcha.main.
    """


class ProfileNotFoundError(MatchaError):
    def __init__(self, supabase_id: str) -> None:
        super().__init__(f"No profile for user {supabase_id}")
        self.supabase_id = supabase_id


class AuthServiceUnavailableError(MatchaError):
    def __init__(self) -> None:
        super().__init__("Authentication service unavailable")
