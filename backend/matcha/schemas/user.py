import uuid
from datetime import datetime
from typing import Any

from pydantic import BaseModel
from pydantic import ConfigDict
from pydantic import Field


class UserProfileUpdate(BaseModel):
    """Fields a user may change on their own profile.

    ``extra="forbid"`` mirrors the old Nest ValidationPipe's
    ``forbidNonWhitelisted``: unknown keys are a 422, not silently dropped.
    """

    model_config = ConfigDict(extra="forbid")

    user_name: str | None = Field(default=None, max_length=255, examples=["John Doe"])
    phone: str | None = Field(default=None, max_length=255, examples=["+351912345678"])
    preferences: dict[str, Any] | None = Field(default=None, examples=[{"theme": "dark"}])


class UserProfileResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: uuid.UUID
    supabase_id: str
    email: str | None = None
    user_name: str | None = None
    phone: str | None = None
    preferences: dict[str, Any] | None = None
    created_at: datetime
    updated_at: datetime
