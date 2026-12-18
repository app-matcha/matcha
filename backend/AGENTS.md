Matcha backend: Kotlin and Spring Boot modular monolith with Spring Modulith, Postgres (Supabase) and Kafka through a transactional outbox. Setup, commands and how the pieces fit are in `README.md`. `./gradlew check` must pass before a commit: it runs ktlint, detekt (every rule on, exceptions with reasons in `config/detekt/detekt.yml`) and the tests, which need Docker. `./gradlew ktlintFormat` fixes formatting. A real exception to a detekt rule is `@Suppress("RuleName")` with a `// NOTE:` that gives the reason.

## Rules

- Contract first: change `contracts/openapi.yaml` or `contracts/asyncapi.yaml` before the code, in the same pull request.
- Follow the feature spec in Notion (MatchaOS, Specs). Each acceptance scenario gets at least one test. Integration tests use `@IntegrationTest` (real Postgres and Kafka). They share one Spring context: put a test double in `support/` and import it in `@IntegrationTest`, never in a `@TestConfiguration` inside one test.
- Inside a module, use the layers `api`, `application`, `domain`, `infrastructure` (see README); `LayeringTest` enforces them.
- One package per domain module under `app.matcha`. Only a module's top-level package is visible to others. Never read or write another module's tables; call its public service or react to its events.
- State change and event commit together: publish `DomainEvent`s with `ApplicationEventPublisher` inside the transaction. Side effects (taste, rewards, notifications, analytics) run in event listeners, never in the request.
- Event payloads carry ids only, no personal data. Every module handles `user.deleted`.
- Schema changes are Flyway migrations in `src/main/resources/db/migration`; never edit one that has been merged. New tables in `public` enable row level security.
- Do not decide open product questions (marked as open in the specs or Proposed in Decisions); ask.

## Git

- Commit or push only when asked.
- Split commits per feature: changes for one feature go in the same commit.
