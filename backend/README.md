# Matcha backend

Kotlin and Spring Boot modular monolith. Postgres on Supabase is the source of
truth; domain events go through a transactional outbox to Kafka. The design is
in MatchaOS in Notion (System Architecture, Specs, Decisions); the API and
event contracts are in [`contracts/`](../contracts).

## Stack

| | |
| --- | --- |
| Runtime | Java 25, Kotlin 2.4 |
| Framework | Spring Boot 4.2, Spring Modulith 2.2 (module boundaries, event registry) |
| Database | Postgres with PostGIS on Supabase, Flyway migrations in `src/main/resources/db/migration` |
| Events | Kafka, through Spring Modulith's event publication registry (the outbox) |
| Auth | Supabase access tokens, verified locally against the project's JWKS |
| Tests | JUnit 5, Testcontainers (real Postgres and Kafka), OpenAPI and AsyncAPI contract checks |
| Lint | ktlint (`ktlint_official` style with the experimental rules) for formatting, detekt with every rule on for code quality |

## Setup

You need Java 25 (`brew install --cask temurin@25`) and Docker (Docker
Desktop or OrbStack). Gradle comes with the wrapper.

Local Supabase must sign tokens with an asymmetric key, because the API only
trusts keys published in JWKS. Once, from the repo root:

```bash
supabase gen signing-key --algorithm ES256 --append   # writes supabase/signing_keys.json (gitignored)
```

Then:

```bash
supabase start                     # Postgres on :54332 and Auth on :54331, from the repo root
docker compose -f backend/compose.yaml up -d   # Kafka on :9092
cd backend && ./gradlew bootRun    # API on :3000, management on :8081
```

The defaults in `application.yaml` point at those local services. For any
other environment, set:

| Variable | Example |
| --- | --- |
| `DATABASE_URL` | `jdbc:postgresql://db.<ref>.supabase.co:5432/postgres` (direct; the dedicated pooler on `:6543` also works, not the shared pooler) |
| `DATABASE_USER`, `DATABASE_PASSWORD` | |
| `DATABASE_POOL_SIZE` | `10` for the API, `5` for a consumer process |
| `SUPABASE_URL` | `https://<ref>.supabase.co` |
| `KAFKA_BOOTSTRAP_SERVERS` | `kafka:9092` |
| `MANAGEMENT_ADDRESS` | `0.0.0.0` inside the internal Docker network; defaults to `127.0.0.1` |
| `APPLE_TEAM_ID`, `APPLE_KEY_ID` | The Apple Developer team id and the id of a key with Sign in with Apple enabled |
| `APPLE_CLIENT_ID` | The iOS app's bundle id |
| `APPLE_PRIVATE_KEY` | That key's `.p8` contents; a secret, like `SUPABASE_SERVICE_ROLE_KEY` |

When an account that signed in with Apple is deleted, the app sends a fresh
Sign in with Apple code with `DELETE /v1/me`, and the API revokes the app's
Apple tokens, as App Review requires. Without the four `APPLE_` variables it
logs a warning and deletes the account anyway.

Production runs on Hetzner with Docker Compose; see [`deploy/README.md`](../deploy/README.md).

Run Flyway over the direct connection (`db.<ref>.supabase.co:5432`). The
dedicated pooler (`:6543`) is transaction mode only. Both need IPv6 unless the
project has the IPv4 add-on.

## Commands

```bash
./gradlew check        # ktlint, detekt, then every test; what CI runs
./gradlew test         # tests only
./gradlew ktlintFormat # fix formatting
./gradlew detekt       # code quality only; the exceptions are in config/detekt/detekt.yml
./gradlew bootJar      # build/libs/matcha.jar
docker build .         # production image
```

Integration tests start Postgres and Kafka in Docker through Testcontainers,
so Docker must be running. The first run pulls the images.

All integration tests share one application and one pair of containers. A test
that declares its own beans gets a second application with new containers, so a
test double goes in `support/` and is imported by `@IntegrationTest`.

## Importing places

The Ingestion module loads a Google Maps scrape (the CSV in `app-matcha/dataset`)
into places and Catalog drafts. From Google it keeps only the place id, name,
location, closure flags and the tags we derive from its categories. It does not
keep the raw rows, ratings, phone numbers, websites, addresses, prices or
opening hours; curators set those. It is safe to run again: unchanged rows do
nothing, changed rows update the draft and record what changed, and an older
scrape never overwrites a newer one.

```bash
./gradlew bootJar
java -jar build/libs/matcha.jar --server.port=0 --management.server.port=0 \
  --matcha.ingestion.import-file=../../dataset/maps.csv
```

On production, run it as a one-off container next to the live api (no ports
are published, and the outbox relay is slowed so only the api sends events):

```bash
cd /opt/matcha && docker compose run --rm --no-deps \
  -v /tmp/maps.csv:/data/maps.csv:ro -e JAVA_TOOL_OPTIONS=-Xmx768m api \
  --matcha.ingestion.import-file=/data/maps.csv --matcha.outbox.retry-every=PT24H
```

It logs a report (rows, rejected rows, merged duplicates, new, changed, paused
and closed places) and stores it in `ingestion_run`. Only places in Portugal
become drafts; the rest stay as ingestion records. A place Google marks as
temporarily closed is paused, and goes back to live (or draft, if it was never
published) when it reopens, unless a curator paused it. Drafts are hidden from the app until a
curator publishes them, which needs a hero photo, name, address, location,
area, cuisine tag, price level and opening hours.

The dataset CSV is curated, so its address, phone, price, photo and opening
hours can fill those in. This publishes every draft that is then complete and
logs what the rest are missing. Google photo links expire, so each photo is
copied into the public `restaurant-photos` Storage bucket, which needs
`SUPABASE_SERVICE_ROLE_KEY`; run it on a fresh scrape. It remembers which source
photo each stored photo came from, so a re-run copies only new or changed photos:

```bash
cd /opt/matcha && docker compose run --rm --no-deps \
  -v /tmp/maps.csv:/data/maps.csv:ro -e JAVA_TOOL_OPTIONS=-Xmx768m api \
  --matcha.catalog.place-details-file=/data/maps.csv --matcha.outbox.retry-every=PT24H
```

## Importing lists

Curated lists (the Explore cards and list pages) are YAML files in the
`lists/` folder of `app-matcha/dataset`. The import reads a folder of them, or
one file, and saves each list with its places in order:

```bash
cd /opt/matcha && docker compose run --rm --no-deps \
  -v /tmp/lists:/data/lists:ro api \
  --matcha.lists.import=/data/lists --matcha.outbox.retry-every=PT24H
```

A place is matched by its `place_id` (the Google place id the catalog keeps as
its external id), then by `restaurant` as the catalog slug. A list goes live
only when its file says `status: live` and nothing blocks it: every place is in
the catalog and live, every place has its text (and a tag on a tagged list),
every place has the photos its layout needs (one for `lead` and `inset`, two
for `pair`), and a list with a `badge` has an `ends_at`. Otherwise it is saved
as a draft and the import logs what to fix. Running it again updates each list
in place.

Photos are numbered per place: `1` is the hero photo and `2` and up are the
gallery in order. A place takes `photos: [1]` or `photos: [2, 3]`, and the list
takes `cover: <restaurant>/<number>`. Optional list fields: `starts_at` and
`ends_at` (a date, meaning that whole day in Lisbon, or an ISO instant),
`badge`, `featured` and `position` (the order on Explore).

## Booking links

The place details import also takes each place's booking link from the scrape:
its first table reservation link, or else the Google reservation page of its first
reservation provider. The provider name shown in the app comes from the link's
host (TheFork, UMAI, Zenchef and so on) or the provider's name, and falls back to
the site's own name. A link a curator set is never replaced.

Curators can also set links from a CSV with a `restaurant` column (id or slug) and
a `thefork_url` column. A blank URL is skipped, and `remove` removes a link:

```bash
java -jar build/libs/matcha.jar --server.port=0 --management.server.port=0 \
  --matcha.catalog.booking-links-file=thefork-links.csv
```

Only https links are accepted, and tracking parameters are dropped. The report lists unknown restaurants and refused links.

## Hot and new places

Until a user's taste is known, the deck leads with places a curator marked as hot
or new; the card never shows the mark. The marks come from `highlights.csv` in
`app-matcha/dataset`, with a `restaurant` column (Google place id, restaurant id
or slug) and a `kind` column (`hot` or `new`). The file is the whole set: a place
left out of it loses its mark. A file with an unknown place or kind changes
nothing, and the report says which rows failed:

```bash
java -jar build/libs/matcha.jar --server.port=0 --management.server.port=0 \
  --matcha.catalog.highlights-file=../../dataset/highlights.csv
```

On production, run it like the place import, with
`-v /tmp/highlights.csv:/data/highlights.csv:ro` and
`--matcha.catalog.highlights-file=/data/highlights.csv`.

## Photos, menus and dishes

The scrape's photo links expire, so fresh ones come from a second CSV with the
columns `place_id`, `kind` (`photo`, `menu` or `dish`), `name` (the dish name)
and `url`. Pass it next to the place details file; every photo is copied into
Supabase Storage:

```bash
java -jar build/libs/matcha.jar --server.port=0 --management.server.port=0 \
  --matcha.catalog.place-details-file=../../dataset/maps.csv \
  --matcha.catalog.place-photos-file=../../dataset/photos.csv
```

Areas come from `src/main/resources/catalog/areas-lisbon.geojson`: Lisbon's 24
parishes from CAOP 2025 (Direção-Geral do Território), loaded at startup.
Restaurants are assigned to the area that contains them.

## Admin page

Curators edit the catalog and the lists at `/admin` on the API's own domain
(for example `https://api.matcha.app/admin`). It is a small static page in
`src/main/resources/admin` that calls the `/v1/admin` endpoints in
`contracts/openapi.yaml`; there is nothing to build or deploy separately.

What it does:

- Places: search every place in any status, add a place no scrape found (as a
  draft), edit its name, location, address, phone, links, price, tags, opening
  hours and hot or new mark, upload and reorder its photos (photo 1 is the hero),
  dishes with photos and menu photos, then publish, pause or close it. It shows
  what a draft still needs before it can be published.
- Lists: write or edit a list with the same fields as its YAML file, add places
  by searching, and pick each place's photos (and the cover) by clicking them.
  Saving works like an import: a list asked to be live stays a draft while
  anything stops it, and the page lists what.

Uploaded photos go to the public `restaurant-photos` bucket under `curated/`,
which needs `SUPABASE_SERVICE_ROLE_KEY`.

Signing in uses a Supabase email code, so set:

| Variable | What |
| --- | --- |
| `SUPABASE_ANON_KEY` | The project's publishable (anon) key; the page signs in with it |
| `MATCHA_ADMIN_EMAILS` | Comma-separated emails that may use the page; anyone else gets 403 |

Only existing accounts can sign in (the page never creates one). An admin needs
a Supabase account with that email: sign in once with it in the app, or add the
user in the Supabase dashboard (Authentication, Users, Add user). Edits made on
the page are recorded in `catalog_restaurant_change` with source `curator` and
announced with `restaurant.updated` like any other curator change. Once a list
is edited on the page, the database is its source of truth: importing its old
YAML file again would overwrite the edits.

## Layout

```
src/main/kotlin/app/matcha/
  MatchaApplication.kt
  platform/            shared kernel: events and outbox, security, errors
  <module>/            one package per domain module (identity, catalog, ...)
    api/               controllers and request/response types
    application/       use cases: transactions, events, calls to other modules
    domain/            entities, value objects, domain rules
    infrastructure/    repositories and external clients
src/main/resources/db/migration/   Flyway migrations, V<n>__<what>.sql
src/test/kotlin/app/matcha/
  ModularityTest.kt    fails when a module reaches into another
  contracts/           OpenAPI and AsyncAPI checks
  support/             Testcontainers, test tokens, @IntegrationTest
```

## How things fit

**Modules.** Each top-level package under `app.matcha` is a Spring Modulith
module. Other modules may only use its top-level package (its API) and any
sub-package marked `@NamedInterface`; the rest is internal. `platform` exposes
`events`, `security` and `web` that way. A module never touches another module's tables. `ModularityTest`
enforces this.

**Layers.** Inside a module, `api` calls `application`, which uses `domain`
and `infrastructure`; `infrastructure` may use `domain`. Nothing calls back up.
The module's public types (its services and events) sit in its top-level
package. `LayeringTest` enforces this.

**Events.** A domain event is a Kotlin data class that implements
`DomainEvent` and carries `@EventType(name, topic)`, named exactly as in
`contracts/asyncapi.yaml`. Publish it with `ApplicationEventPublisher` inside
the transaction that changes state. Spring Modulith stores it in
`event_publication` in that transaction and sends it to the module's topic
after commit, wrapped in the shared envelope and keyed by `messageKey()`.
If Kafka is down the event stays in the table and is retried every 15 seconds
in batches of 100, by one app instance at a time. An event stuck mid-send after
a crash is marked failed after 2 minutes and retried. Delivery is at least once
and not ordered, so consumers skip duplicates by envelope `id` and order by
`occurred_at` where it matters. Sent events move to `event_publication_archive`, which is
partitioned by month; partitions older than 30 days are dropped.

**Auth.** Every endpoint needs a Supabase access token, guest sessions
included, unless `SecurityConfig` opens it. Take a `CurrentUser` parameter in a
controller; call `user.requireAccount()` for actions the designs close to
guests, which answers 403 with code `account_required`.

**Errors.** Errors are problem documents (`application/problem+json`) with a
`code` the app can act on. Throw `NotFoundException` for 404; add new codes in
`platform/web/Problems.kt`.

**Contracts.** Change `contracts/openapi.yaml` or `asyncapi.yaml` first, in the
same pull request as the code. `OpenApiContractIT` fails when the app serves an
endpoint that is not in the contract, and validates responses against it; use
its `validator` in feature tests the same way. `AsyncApiContractTest` fails when
an event or topic is not in the AsyncAPI file.
