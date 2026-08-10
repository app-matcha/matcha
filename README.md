# Matcha

A gamified restaurant-discovery app — swipe to decide where to eat, instead of
wading through lists and reviews. Launching in Lisbon first.

## Repository layout

| Path        | What it is                                                       |
| ----------- | ---------------------------------------------------------------- |
| `frontend/` | Expo / React Native app (SDK 57, Expo Router, TypeScript)         |
| `backend/`  | NestJS + Drizzle API — **being rewritten on a different stack**   |
| `design/`   | Design source files (not tracked in git)                          |

This is a [pnpm workspace](https://pnpm.io/workspaces). All commands are run
from the repository root unless stated otherwise.

## Prerequisites

- **Node 24** — the pinned version lives in [`.nvmrc`](.nvmrc). With `fnm` or
  `nvm`, run `fnm use` / `nvm use` in the repo root.
- **pnpm** — `npm install -g pnpm`. The exact version is pinned via the
  `packageManager` field in the root `package.json`.
- For running on a device or simulator: **Xcode** (iOS) or
  **Android Studio** (Android).

## Setup

```bash
git clone git@github.com:app-matcha/matcha.git
cd matcha
pnpm install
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
pnpm dev              # start the Expo dev server
pnpm dev:backend      # start the backend in watch mode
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

## Checks

```bash
pnpm typecheck        # tsc --noEmit on the frontend
pnpm lint             # eslint on the frontend
```

Both run on every pull request via [`.github/workflows/ci.yaml`](.github/workflows/ci.yaml).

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
