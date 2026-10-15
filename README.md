# Matcha

A gamified restaurant-discovery app — swipe to decide where to eat. Launching in
Lisbon first.

## Repository layout

| Path        | What it is                                                       |
| ----------- | ---------------------------------------------------------------- |
| `frontend/` | Expo / React Native app (SDK 57, Expo Router, TypeScript)         |
| `frontend/Matcha/` | Native SwiftUI app (iOS 26.2+) — see [frontend/Matcha/README.md](frontend/Matcha/README.md) |
| `backend/`  | FastAPI service (Python 3.13, uv) — see [backend/README.md](backend/README.md) |
| `supabase/` | Database schema and RLS policies (Supabase CLI migrations)        |
| `design/`   | Design source files (not tracked in git)                          |

## Prerequisites

- **Node 24** — pinned in [`.nvmrc`](.nvmrc)
- **pnpm** — `npm install -g pnpm`
- **uv** — `brew install uv`
- **Supabase CLI** — `brew install supabase/tap/supabase`, then `supabase login`
  and `supabase link --project-ref <ref>`
- **Xcode** (iOS) or **Android Studio** (Android)

## Setup

```bash
git clone git@github.com:app-matcha/matcha.git
cd matcha
pnpm install
(cd backend && uv sync)

cp frontend/.env.example frontend/.env
cp backend/.env.example backend/.env
```

Fill in both `.env` files. Android builds also need a Google Maps key — see
below.

## Running

```bash
pnpm dev                      # Expo dev server
(cd backend && make run)      # API on :3000
```

From inside `frontend/`:

```bash
pnpm start                    # dev server, then pick a platform
pnpm ios | pnpm android | pnpm web
pnpm start --clear            # reset the Metro cache
```

## Running against a local database

```bash
supabase start                # needs Docker
supabase db reset             # applies supabase/migrations
```

Local ports: `54331` API, `54332` database, `54333` Studio.

Create the override files, which take precedence over `.env` and are gitignored.
Delete them to switch back:

```bash
ANON=$(supabase status -o env | grep '^ANON_KEY=' | cut -d'"' -f2)
LAN=$(ipconfig getifaddr en0)

cat > backend/.env.local <<EOF
SUPABASE_URL=http://127.0.0.1:54331
SUPABASE_ANON_KEY=$ANON
DATABASE_URL=postgresql://postgres:postgres@127.0.0.1:54332/postgres
EOF

cat > frontend/.env.local <<EOF
EXPO_PUBLIC_SUPABASE_URL=http://$LAN:54331
EXPO_PUBLIC_SUPABASE_ANON_KEY=$ANON
EOF
```

The frontend needs the LAN IP, not `127.0.0.1`, for Android emulators and
physical devices. Re-run the snippet when your network changes, and restart
Metro. Stop the stack with `supabase stop`.

## Checks

```bash
pnpm typecheck
pnpm lint
(cd backend && make check)
(cd backend && make test)
```

These run on every pull request via
[`.github/workflows/ci.yaml`](.github/workflows/ci.yaml).

## Google Maps (Android only)

Create a **Maps SDK for Android** key in the Google Cloud console, restricted to
package `com.matcha.app` plus your signing SHA-1, and set it in `frontend/.env`:

```
GOOGLE_MAPS_ANDROID_API_KEY=...
```

It requires a development build; Expo Go cannot load it. iOS uses Apple Maps and
needs no key.
