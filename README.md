# Matcha

A gamified restaurant-discovery app — swipe to decide where to eat. Launching in
Lisbon first.

## Repository layout

| Path        | What it is                                                       |
| ----------- | ---------------------------------------------------------------- |
| `frontend/` | SwiftUI iOS app (iOS 26.2+) — see [frontend/README.md](frontend/README.md) |
| `backend/`  | Kotlin and Spring Boot API (Java 25, Gradle) — see [backend/README.md](backend/README.md) |
| `supabase/` | Local Supabase config, and auth email templates (Flyway owns the schema) |
| `contracts/` | OpenAPI and AsyncAPI contracts for the API and domain events     |
| `design/`   | Design source files (not tracked in git)                          |

## Prerequisites

- **Xcode 26** with an iOS 26 simulator, and **SwiftLint** (`brew install swiftlint`)
- **Java 25** — `brew install --cask temurin@25`, and **Docker** (Docker Desktop or OrbStack)
- **Supabase CLI** — `brew install supabase/tap/supabase`, then `supabase login`
  and `supabase link --project-ref <ref>`

## Setup

```bash
git clone git@github.com:app-matcha/matcha.git
cd matcha
```

## Running

```bash
supabase start                                # local Postgres and Auth
docker compose -f backend/compose.yaml up -d  # local Kafka
(cd backend && ./gradlew bootRun)             # API on :3000
open frontend/Matcha.xcodeproj
```

## Local services

`supabase start` runs Postgres and Auth in Docker. Local ports: `54331` API,
`54332` database, `54333` Studio. The backend's defaults point at them; see
[backend/README.md](backend/README.md#setup) for other environments.

The iOS app reads its Supabase and backend URLs from
`frontend/Matcha/App/Constants.swift`. Stop the stack with `supabase stop`.

## Checks

```bash
(cd backend && ./gradlew check)   # needs Docker for the integration tests
```

These run on every pull request that changes `backend/` or `contracts/`, via
[`.github/workflows/ci.yaml`](.github/workflows/ci.yaml). The production deploy
starts when they pass on `develop`. For the iOS app's checks, see
[frontend/README.md](frontend/README.md#checks).
