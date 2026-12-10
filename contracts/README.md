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
request as the code. CI checks against these files are not set up yet.
