Matcha backend: FastAPI on Python 3.13 with SQLModel over async SQLAlchemy and Supabase for auth, Postgres and migrations. Setup and every command are in `README.md`; `make check` and `make test` must pass before a commit.

## Architecture

- **Services** (`matcha/services/`) hold all business logic. They orchestrate repository calls, external API calls and domain rules.
- **Routers** (`matcha/routers/`) are thin HTTP adapters: decode the request, call one service method, encode the response. No business logic.
- **Repositories** (`matcha/db/repositories/`) do database operations only. No business logic.
- **Dependencies** (`matcha/auth/`, FastAPI `Depends`) handle cross-cutting concerns such as authentication.

## Git

- Commit or push only when asked.
- Split commits per feature: changes for one feature go in the same commit.
