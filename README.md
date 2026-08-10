# Matcha

A gamified restaurant-discovery app — swipe to decide where to eat, instead of
wading through lists and reviews. Launching in Lisbon first.

## Repository layout

| Path        | What it is                                                       |
| ----------- | ---------------------------------------------------------------- |
| `frontend/` | Expo / React Native app (SDK 57, Expo Router, TypeScript)         |
| `backend/`  | FastAPI service (Python 3.13, uv) — see [backend/README.md](backend/README.md) |
| `supabase/` | Database schema and RLS policies (Supabase CLI migrations)        |
| `design/`   | Design source files (not tracked in git)                          |

The two stacks are managed independently: `frontend/` is a
[pnpm workspace](https://pnpm.io/workspaces) package, `backend/` is a uv project.

## Prerequisites

- **Node 24** — the pinned version lives in [`.nvmrc`](.nvmrc). With `fnm` or
  `nvm`, run `fnm use` / `nvm use` in the repo root.
- **pnpm** — `npm install -g pnpm`. The exact version is pinned via the
  `packageManager` field in the root `package.json`.
- **uv** — `brew install uv`. It installs Python 3.13 itself, per
  `backend/.python-version`.
- **Supabase CLI** — `brew install supabase/tap/supabase`, for database
  migrations. Run `supabase login` and `supabase link --project-ref <ref>` once.
- For running on a device or simulator: **Xcode** (iOS) or
  **Android Studio** (Android).

## Setup

```bash
git clone git@github.com:app-matcha/matcha.git
cd matcha
pnpm install                  # frontend
(cd backend && uv sync)       # backend
```

Then create the environment files from their templates:

```bash
cp frontend/.env.example frontend/.env
cp backend/.env.example backend/.env
```

Both templates document every variable they expect. The frontend needs Supabase
credentials, plus a Google Maps key **if you are building for Android** — see
[Google Maps](#google-maps-android-only) below.

## Running

```bash
pnpm dev                      # start the Expo dev server
(cd backend && make run)      # start the API on :3000, with reload
```

Or from inside `frontend/`:

```bash
pnpm start            # dev server, then pick a platform
pnpm ios              # open in the iOS simulator
pnpm android          # open in an Android emulator
pnpm web              # open in a browser
```

If Metro serves stale output after a dependency change, restart with
`pnpm start --clear`.

## Running fully locally

Both apps can point at a local Supabase stack instead of the shared project —
useful for working offline, and for schema changes you do not want to push yet.

```bash
supabase start          # needs Docker; first run pulls a few GB
supabase db reset       # applies supabase/migrations to the local database
```

Ports are offset from the Supabase defaults (`54331` API, `54332` database,
`54333` Studio) so this stack can run alongside another Supabase project on the
same machine. See `[api]`/`[db]`/`[studio]` in `supabase/config.toml`.

Then create the two override files. Both are gitignored, and both take
precedence over `.env`, so your shared config stays untouched — delete them to
switch back:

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

The frontend uses the **LAN IP**, not `127.0.0.1`: an iOS simulator can reach
localhost, but an Android emulator and a physical device cannot. Re-run the
snippet when your network changes. The backend runs on the host, so it uses
`127.0.0.1`.

Restart Metro after creating the file — Expo reads `.env` files at startup, and
logs `env: load .env.local .env` to confirm. Stop everything with
`supabase stop`.

## Checks

```bash
pnpm typecheck                # tsc --noEmit on the frontend
pnpm lint                     # eslint on the frontend
(cd backend && make check)    # ruff format --check + lint
(cd backend && make test)     # pytest with coverage
```

All of these run on every pull request via
[`.github/workflows/ci.yaml`](.github/workflows/ci.yaml), which also runs
`expo-doctor` to catch dependencies drifting off the Expo SDK matrix.

To validate the Expo setup itself:

```bash
cd frontend && pnpm dlx expo-doctor
```

### Known lint baseline

Four pre-existing files carry hook-rule violations that are downgraded to
warnings in [`frontend/eslint.config.js`](frontend/eslint.config.js). The rules
are fully enforced everywhere else, so **new code must be clean**. The burn-down
list is documented in that file.

## Google Maps (Android only)

`MapBackground.native.tsx` selects `PROVIDER_GOOGLE` on Android, which renders a
blank grid without an API key. iOS uses Apple Maps and needs no key.

Create a **Maps SDK for Android** key in the Google Cloud console, restrict it to
package `com.matcha.app` plus your signing SHA-1, and set it in `frontend/.env`:

```
GOOGLE_MAPS_ANDROID_API_KEY=...
```

It is read by `frontend/app.config.ts` at build time and is deliberately *not*
prefixed with `EXPO_PUBLIC_`, so it stays out of the JavaScript bundle. Because
it is native configuration, it requires a development build — Expo Go cannot
exercise it.

## Notes on conventions

- The Expo app is configured through [`frontend/app.config.ts`](frontend/app.config.ts),
  not `app.json`, so it can read environment variables. Typed routes are enabled;
  route types are generated into `frontend/.expo/types` when the dev server runs.
- Native directories (`ios/`, `android/`) are intentionally absent. The project
  uses [Continuous Native Generation](https://docs.expo.dev/workflow/continuous-native-generation/) —
  run `pnpm exec expo prebuild` to generate them on demand.
- Dependencies must match the versions the Expo SDK expects. Use
  `pnpm exec expo install <pkg>` rather than `pnpm add` for Expo and native
  packages, and `pnpm exec expo install --check` to audit.
- Dependency overrides live in [`pnpm-workspace.yaml`](pnpm-workspace.yaml).
  pnpm only honours overrides at the workspace root — per-package `overrides`
  fields are silently ignored.
