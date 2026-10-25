# Matcha

A gamified restaurant-discovery app — swipe to decide where to eat. Launching in
Lisbon first.

## Repository layout

| Path        | What it is                                                       |
| ----------- | ---------------------------------------------------------------- |
| `frontend/` | SwiftUI iOS app (iOS 26.2+) — see [frontend/README.md](frontend/README.md) |
| `backend/`  | FastAPI service (Python 3.13, uv) — see [backend/README.md](backend/README.md) |
| `supabase/` | Database schema and RLS policies (Supabase CLI migrations)        |
| `design/`   | Design source files (not tracked in git)                          |

## Prerequisites

- **Xcode 26** with an iOS 26 simulator, and **SwiftLint** (`brew install swiftlint`)
- **uv** — `brew install uv`
- **Supabase CLI** — `brew install supabase/tap/supabase`, then `supabase login`
  and `supabase link --project-ref <ref>`

## Setup

```bash
git clone git@github.com:app-matcha/matcha.git
cd matcha
(cd backend && uv sync)
cp backend/.env.example backend/.env
```

Fill in `backend/.env`.

## Running

```bash
(cd backend && make run)      # API on :3000
open frontend/Matcha.xcodeproj
```

## Running against a local database

```bash
supabase start                # needs Docker
supabase db reset             # applies supabase/migrations
```

Local ports: `54331` API, `54332` database, `54333` Studio.

Create the backend override file, which takes precedence over `.env` and is
gitignored. Delete it to switch back:

```bash
ANON=$(supabase status -o env | grep '^ANON_KEY=' | cut -d'"' -f2)

cat > backend/.env.local <<EOF
SUPABASE_URL=http://127.0.0.1:54331
SUPABASE_ANON_KEY=$ANON
DATABASE_URL=postgresql://postgres:postgres@127.0.0.1:54332/postgres
EOF
```

The iOS app reads its Supabase and backend URLs from
`frontend/Matcha/App/Constants.swift`. Stop the stack with `supabase stop`.

## Checks

```bash
(cd backend && make check)
(cd backend && make test)
```

These run on every pull request via
[`.github/workflows/ci.yaml`](.github/workflows/ci.yaml). For the iOS app's
checks, see [frontend/README.md](frontend/README.md#checks).
