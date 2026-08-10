import uuid
from datetime import datetime
from typing import Any

from sqlalchemy import Column
from sqlalchemy import DateTime
from sqlalchemy import String
from sqlalchemy import func
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.dialects.postgresql import UUID as PGUUID
from sqlmodel import Field
from sqlmodel import SQLModel


class UserProfile(SQLModel, table=True):
    """Application-side profile for a Supabase auth user.

    Column names are snake_case. The previous Drizzle schema declared camelCase
    identifiers while its generated SQL used snake_case — the two disagreed.
    Snake_case wins here: it matches the SQL that would actually have been
    applied, and avoids quoted mixed-case identifiers in Postgres.
    """

    __tablename__ = "user_profiles"  # type: ignore[assignment]

    id: uuid.UUID = Field(
        default_factory=uuid.uuid4,
        sa_column=Column(PGUUID(as_uuid=True), primary_key=True, server_default=func.gen_random_uuid()),
    )
    supabase_id: str = Field(sa_column=Column(String(255), nullable=False, unique=True, index=True))
    user_name: str | None = Field(default=None, sa_column=Column(String(255), nullable=True))
    phone: str | None = Field(default=None, sa_column=Column(String(255), nullable=True))
    preferences: dict[str, Any] | None = Field(default=None, sa_column=Column(JSONB, nullable=True))

    created_at: datetime = Field(
        default=None,
        sa_column=Column(DateTime(timezone=True), nullable=False, server_default=func.now()),
    )
    updated_at: datetime = Field(
        default=None,
        sa_column=Column(
            DateTime(timezone=True),
            nullable=False,
            server_default=func.now(),
            onupdate=func.now(),
        ),
    )
