# Contracts

Written before implementation (project rule 2, "Contract first", in the
System Architecture page in Notion).

| File | Covers | Standard |
| --- | --- | --- |
| `openapi.yaml` | REST API under `/v1`, used by the iOS app | OpenAPI 3.1 |
| `asyncapi.yaml` | Domain events on Kafka, one topic per module | AsyncAPI 3.0 |

Both are version 0.1.0 drafts derived from the feature specs in the Specs
database in Notion (MatchaOS). A feature's Plan stage refines the parts it
touches. A contract change is made in these files first, in the same pull
request as the code. The backend's contract tests (`backend/src/test/kotlin/app/matcha/contracts/`)
check the code against these files on every pull request.

## Package

`contracts/` is also the private npm package `@app-matcha/contracts` on GitHub
Packages. `.github/workflows/contracts.yaml` publishes it, as version
`0.1.<run number>`, on every push to `develop` that changes a contract. The admin
app (`app-matcha/admin`) generates its API client from the published
`openapi.yaml`, so a contract change reaches it as a version bump there.

The admin repo reads the package with its own `GITHUB_TOKEN`. That needs one
setting on the package: Package settings › Manage Actions access › add
`app-matcha/admin` with the Read role.
