# Matcha Backend

FastAPI service for Matcha. Replaces the previous NestJS + Drizzle implementation
(still in git history before this commit).

## Stack

| | |
| --- | --- |
| Runtime | Python 3.13, managed by [uv](https://docs.astral.sh/uv/) |
| Framework | FastAPI + Uvicorn |
| ORM | SQLModel over async SQLAlchemy (psycopg 3) |
| Migrations | Supabase CLI (`supabase/migrations/` at the repo root) |
| Auth | Supabase access tokens, validated against the Auth API |
| Tooling | ruff, pytest |

## Setup

```bash
cd backend
uv sync
cp .env.example .env   # then fill in the values
```

`SUPABASE_SERVICE_ROLE_KEY` (Dashboard → Project Settings → API) is a
server-only secret used to delete auth users. Never ship it to the app.

`uv` installs Python 3.13 itself if it isn't present — see `.python-version`.

## Commands

```bash
make run        # dev server with reload, on $PORT (default 3000)
make lint       # ruff format + check --fix
make check      # format --check + lint, no writes (what CI runs)
make test       # pytest with coverage
make migrate    # supabase db push — apply pending migrations
make migration m="add restaurants"   # new empty migration file
make db-reset   # rebuild the LOCAL database from scratch (needs Docker)
```

API docs are at `/docs` (Swagger) and `/redoc`, with the schema at `/openapi.json`.

## Layout

```
main.py                    dev entrypoint (uvicorn runner)
matcha/
  main.py                  create_app(), routers, lifespan, error handlers
  settings.py              pydantic-settings config, get_settings()
  exceptions.py            domain errors (mapped to status codes in main.py)
  db/database.py           async engine, session dependency
  db/repositories/         data access — returns SQLModel rows
  services/                business logic — returns Pydantic DTOs
  auth/dependencies.py     get_current_user — Supabase token validation
  auth/admin.py            delete_supabase_user — service-role auth user deletion
  models/                  SQLModel tables
  schemas/                 request/response models
  routers/                 APIRouter modules
tests/

../supabase/migrations/    schema — shared with the mobile app
```

## Layering

`router → service → repository`, one direction only.

- **Routers** validate input, call a service, return its DTO. They never touch
  a repository or a session.
- **Services** hold business rules, take a repository (not a session), return
  Pydantic DTOs, and raise domain errors from `exceptions.py` rather than
  `HTTPException` — so they are testable without a request.
- **Repositories** run queries and return SQLModel rows. No business rules, and
  never raw dicts.

Status-code mapping for domain errors lives in one place, in `create_app()`.

Because services depend on the repository interface rather than a session,
`tests/test_user_service.py` covers the business logic with a fake repository —
no database, no engine, no event-loop plumbing.

## Authentication

Tokens are validated by calling Supabase's `GET /auth/v1/user` rather than
verifying a JWT signature locally. The project has migrated to asymmetric JWT
signing keys, so there is no shared secret to verify against, and asking
Supabase is authoritative about revocation in a way local verification is not.

The cost is a network call per authenticated request. If that becomes a
bottleneck, the replacement is JWKS-based local verification against
`/auth/v1/.well-known/jwks.json` — not a shared secret.

Failure modes are deliberately distinguished: a rejected token is `401`, but an
unreachable or erroring Supabase is `503`. Returning `401` for an outage would
send clients into a pointless re-login loop.

### Account deletion

`DELETE /users/me` (204) deletes the caller's `user_profiles` row, if any, then
the Supabase auth user via `DELETE /auth/v1/admin/users/{id}` with the
service-role key. Guests and email users alike can call it. A `404` from the
admin API counts as already deleted; an unreachable or erroring Supabase is
`503`. `DELETE /users/profile` still deletes only the profile.

## Migrations

Schema lives in `supabase/migrations/` at the **repo root**, not in this
directory, because the mobile app reads the same database directly through
PostgREST. One source of truth covers tables, RLS policies, triggers and
functions — things Alembic cannot express or autogenerate.

The SQLModel classes in `matcha/models/` mirror those migrations; they do not
generate them. **Changing a model does not change the database.** Write the
migration, then update the model to match.

```bash
make migration m="add restaurants"   # creates supabase/migrations/<ts>_add_restaurants.sql
# write the SQL, then:
make migrate                         # supabase db push
```

Run `supabase db push --dry-run` first to see what would be applied.

### Row Level Security

Every table the mobile app can reach needs RLS. The app holds the anon key and
queries PostgREST directly, so a table without policies is readable and
writable by any authenticated user. `user_profiles` restricts every operation
to `supabase_id = auth.uid()::text`.

This service is unaffected by those policies: it connects as the table owner
over a direct Postgres connection, and RLS does not apply to the owner unless
`FORCE ROW LEVEL SECURITY` is set.

## Notes

- `DATABASE_URL` is rewritten to the `postgresql+psycopg://` async driver in
  settings, so the URL copied straight from the Supabase dashboard works as-is.
  Without that, SQLAlchemy picks sync psycopg2 and `create_async_engine` fails.
- Use the Supabase **pooler** host (`aws-0-<region>.pooler.supabase.com`). The
  direct host `db.<ref>.supabase.co` is IPv6-only.
- `pool_pre_ping` is on because the pooler drops idle connections; without it the
  first query after an idle period fails on a dead connection.
