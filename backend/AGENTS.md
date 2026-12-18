Matcha backend: Kotlin and Spring Boot modular monolith with Spring Modulith, Postgres (Supabase) and Kafka through a transactional outbox. Setup, commands and how the pieces fit are in `README.md`. `./gradlew check` must pass before a commit: it runs ktlint, detekt with type resolution (`detektMain`, `detektTest`; every rule on, the few exceptions with reasons in `config/detekt/detekt.yml`), the tests, which need Docker, and the coverage floor. `./gradlew ktlintFormat` fixes formatting. Fix a detekt finding rather than suppress it: only `MissingUseCall` and `SpreadOperator` may be suppressed, with a `// NOTE:` that gives the reason. Give every type, property and function in a module's top-level package, and in the `platform` named interfaces, a one-line KDoc that says something the name does not. Never lower the coverage floors in `build.gradle.kts`.

## Rules

- Contract first: change `contracts/openapi.yaml` or `contracts/asyncapi.yaml` before the code, in the same pull request.
- Follow the feature spec in Notion (MatchaOS, Specs). Each acceptance scenario gets at least one test. Integration tests use `@IntegrationTest` (real Postgres and Kafka). They share one Spring context: put a test double in `support/` and import it in `@IntegrationTest`, never in a `@TestConfiguration` inside one test.
- Inside a module, use the layers `api`, `application`, `domain`, `infrastructure` (see README); `LayeringTest` enforces them and fails on a class outside them. Application code throws the HTTP-free exceptions in `platform/errors`.
- One package per domain module under `app.matcha`. Only a module's top-level package is visible to others. Never read or write another module's tables; call its public service or react to its events.
- State change and event commit together: publish `DomainEvent`s with `ApplicationEventPublisher` inside the transaction. Side effects (taste, rewards, notifications, analytics) run in event listeners, never in the request.
- Event payloads carry ids only, no personal data. Every module handles `user.deleted`.
- Schema changes are Flyway migrations in `src/main/resources/db/migration`; never edit one that has been merged. New tables in `public` enable row level security.
- Do not decide open product questions (marked as open in the specs or Proposed in Decisions); ask.

## Git

- Commit or push only when asked.
- Split commits per feature: changes for one feature go in the same commit.
