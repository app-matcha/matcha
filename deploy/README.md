# Deploying the backend

How the backend runs on Hetzner for the private beta, and how to set it up,
deploy, roll back and look after it. The design is decision 6 (hosting) and
decision 5 (Supabase) in MatchaOS, Decisions.

## What runs where

| Server | Runs | Private IP |
| --- | --- | --- |
| App server (existing VPS, Falkenstein, 4 vCPU, 8 GB, 80 GB) | Caddy, API, consumers, Prometheus, node exporter | `10.0.0.2` |
| Kafka server (CX33 or CAX21, Falkenstein) | Kafka 4.3 (one KRaft node), node exporter | `10.0.0.3` |
| Supabase, Frankfurt | Postgres, Auth, Storage | |

```
iOS app ──HTTPS──> Caddy :443 ──> api:3000
                                   ├─ direct connection :5432 (IPv6) ──> Supabase Postgres
                                   └─ 10.0.0.3:9092 (private network) ──> Kafka
```

Memory limits on the app server: API 2 GB (heap 1.25 GB), consumers 1.5 GB
(heap 1 GB), Prometheus 512 MB, Caddy 128 MB, node exporter 64 MB. Kafka gets
a 2 GB heap in a 3 GB container. Each partition keeps 512 MB of closed
segments plus the open one (128 MB), so 10 topics of 6 partitions use at most
about 38 GB of the Kafka server's 80 GB disk.

Files:

| Path | What it is |
| --- | --- |
| `app/compose.yaml` | App server stack |
| `app/Caddyfile` | TLS and reverse proxy |
| `app/prometheus.yml` | Metrics scraping |
| `app/.env.example` | Settings for the app server, no secrets |
| `kafka/compose.yaml`, `kafka/.env.example` | Kafka server stack |
| `bin/matcha-deploy` | The only command the CI deploy key may run |
| `../.github/workflows/ci.yaml` | Checks these files on every pull request (job `Deploy config`) |
| `../.github/workflows/deploy.yaml` | Pushes the image to GHCR and deploys |

## What is needed before the first deploy

- A Supabase project in Frankfurt. The Free plan works (see "Supabase plan"
  below).
- The Supabase project ref, its database password and its SSL certificate
  (Dashboard, Database settings, SSL configuration, Download certificate).
- A hostname for the API. A domain of your own (for example
  `api.matcha.app`) is best; for the beta, `<ipv4-with-dashes>.sslip.io`
  works with no DNS setup (see step 5).
- An email address for Let's Encrypt.
- Docker Engine 27 or later with the Compose plugin on both servers (IPv6
  NAT for containers and `start_interval` in health checks depend on it).
- The app server must be a Hetzner Cloud server (private networks only join
  Cloud servers) and must have a public IPv6 address, because the Supabase
  database is reached over IPv6 unless the project buys the IPv4 add-on.

## 1. Hetzner: network and firewalls

With the `hcloud` CLI, or the same steps in the Cloud Console:

```bash
hcloud network create --name matcha --ip-range 10.0.0.0/16
hcloud network add-subnet matcha --network-zone eu-central --type cloud --ip-range 10.0.0.0/24
hcloud server attach-to-network <app-server> --network matcha --ip 10.0.0.2
hcloud server create --name matcha-kafka --type cx33 --image ubuntu-24.04 --location fsn1 --ssh-key <key>
hcloud server attach-to-network matcha-kafka --network matcha --ip 10.0.0.3
```

The IPs are fixed in the compose files and `prometheus.yml`. On each server,
`ip -4 addr` must show its private address before the stacks start; Kafka and
the node exporters bind to it.

Cloud Firewalls filter public traffic only. Hetzner does not filter the private
network, so Kafka listens on the private IP only and the Kafka server also runs
ufw.

```bash
hcloud firewall create --name matcha-app
for port in 22 80 443; do
  hcloud firewall add-rule matcha-app --direction in --protocol tcp --port $port --source-ips 0.0.0.0/0 --source-ips ::/0
done
hcloud firewall add-rule matcha-app --direction in --protocol udp --port 443 --source-ips 0.0.0.0/0 --source-ips ::/0
hcloud firewall add-rule matcha-app --direction in --protocol icmp --source-ips 0.0.0.0/0 --source-ips ::/0
hcloud firewall apply-to-resource matcha-app --type server --server <app-server>

hcloud firewall create --name matcha-kafka
hcloud firewall add-rule matcha-kafka --direction in --protocol tcp --port 22 --source-ips <your-ip>/32
hcloud firewall add-rule matcha-kafka --direction in --protocol icmp --source-ips 0.0.0.0/0 --source-ips ::/0
hcloud firewall apply-to-resource matcha-kafka --type server --server matcha-kafka
```

Port 22 on the app server stays open to everyone because GitHub's runners have
no fixed addresses. Password login is off (step 2) and the CI key can only run
the deploy command (step 3).

Kafka has no authentication or TLS on the private network. Only the two
servers are on it and ufw on the Kafka server admits only the app server.
Add SASL before putting any other server on the network.

Docker's published ports skip ufw, so on the app server the Cloud Firewall is
what protects them. Prometheus is published on `127.0.0.1` only.

## 2. Both servers: base setup

As root, on each server:

```bash
apt-get update && apt-get -y upgrade
apt-get -y install unattended-upgrades
dpkg-reconfigure -f noninteractive unattended-upgrades
```

Install Docker Engine and the Compose plugin from Docker's apt repository,
following <https://docs.docker.com/engine/install/ubuntu/>. Then turn off SSH
passwords:

```bash
printf 'PasswordAuthentication no\nKbdInteractiveAuthentication no\nPermitRootLogin prohibit-password\n' > /etc/ssh/sshd_config.d/10-matcha.conf
systemctl reload ssh
sshd -T | grep -Ei 'passwordauthentication|kbdinteractiveauthentication|permitrootlogin'
```

The last command must print `no`, `no` and `without-password`.

## 3. App server

Create the deploy user and the folder:

```bash
useradd --create-home --shell /bin/bash deploy
usermod -aG docker deploy
install -d -o deploy -g deploy -m 750 /opt/matcha
install -d -o root -g root -m 755 /opt/matcha/bin /opt/matcha/secrets
install -d -o deploy -g deploy -m 700 /home/deploy/.ssh
```

Copy `deploy/bin/matcha-deploy` and `deploy/app/.env.example` from a checkout
of this repo to the server (for example with `scp`), then:

```bash
install -o root -g root -m 755 matcha-deploy /opt/matcha/bin/matcha-deploy
install -o deploy -g deploy -m 600 .env.example /opt/matcha/.env
```

Make an SSH key for CI on your laptop
(`ssh-keygen -t ed25519 -f matcha-deploy -C github-actions`) and put the public
key in `/home/deploy/.ssh/authorized_keys` (mode 600, owned by `deploy`):

```
restrict,command="/opt/matcha/bin/matcha-deploy" ssh-ed25519 AAAA... github-actions
```

With that key, CI can only ask for `deploy <commit> <image digest>` or
`rollback`. The script checks with GitHub that the commit is on `develop`,
downloads that commit's `deploy/app` files itself and runs them, and refuses
an image whose `org.opencontainers.image.revision` label is not that commit.
The image is pulled by digest, never by tag, and the Deploy workflow only
passes a digest whose signed build provenance says the Deploy workflow built
it on `develop` (`gh attestation verify`). It needs `curl` and `python3`,
which Ubuntu has. One limit remains: the `deploy` user is in the `docker`
group, which is equivalent to root, so whoever can log in as `deploy` some
other way owns the server. Keep write access to the repository small.

The script is installed by hand and does not update itself. When
`deploy/bin/matcha-deploy` changes, copy it to the server again with the same
`install` command before the next deploy.

Fill in `API_DOMAIN`, `ACME_EMAIL` and `SUPABASE_PROJECT_REF`. Leave
`IMAGE_DIGEST` empty; the deploy script sets it. `COMPOSE_PROFILES=consumers`
starts the consumers container (see "Consumers" below). For the admin app,
also fill in `SUPABASE_ANON_KEY` (the project's publishable key),
`MATCHA_ADMIN_EMAILS` (who may use it) and `MATCHA_ADMIN_ORIGINS` (where it
runs); see "Admin app" in the backend README.

Secrets are files that Spring reads from `/run/secrets` (a config tree), so
they never appear in `docker inspect` or in the repo. The API runs as uid
10001:

```bash
printf '%s' '<database password>' > /opt/matcha/secrets/DATABASE_PASSWORD
printf '%s' '<service role key>' > /opt/matcha/secrets/SUPABASE_SERVICE_ROLE_KEY
chown 10001:10001 /opt/matcha/secrets/* && chmod 400 /opt/matcha/secrets/*
```

`SUPABASE_SERVICE_ROLE_KEY` may be an empty file until the Identity module
needs it. Type the commands with a leading space, or clear the shell history
after, so the values do not stay in `~/.bash_history`.

Copy the Supabase certificate to `/opt/matcha/supabase-ca.crt` (mode 644).
JDBC checks the server certificate and hostname against it
(`sslmode=verify-full`).

Check IPv6 and TLS to the database from the host and from a container before
the first deploy:

```bash
curl -6 -sS -o /dev/null -w '%{http_code}\n' https://ipv6.google.com
docker network create --ipv6 ipv6-check
docker run --rm --network ipv6-check alpine nc -z -w 5 db.<project-ref>.supabase.co 5432 && echo ok
docker network rm ipv6-check
docker run --rm -it -v /opt/matcha/supabase-ca.crt:/ca.crt:ro postgres:17-alpine \
  psql "host=db.<project-ref>.supabase.co port=5432 dbname=postgres user=postgres sslmode=verify-full sslrootcert=/ca.crt" \
  -c 'select version()'
```

The compose network has IPv6 on with a private ULA range; Docker translates it
to the server's public IPv6 address on the way out.

## 4. Kafka server

```bash
install -d -m 750 /opt/matcha-kafka && cd /opt/matcha-kafka
```

First allow only the app server to reach Kafka and the node exporter. Kafka
uses host networking here, so ufw does apply:

```bash
ufw default deny incoming
ufw allow OpenSSH
ufw allow from 10.0.0.2 to 10.0.0.3 port 9092 proto tcp
ufw allow from 10.0.0.2 to 10.0.0.3 port 9100 proto tcp
ufw enable
```

Copy `deploy/kafka/compose.yaml` here. Make the cluster id once and keep it:

```bash
printf 'KAFKA_CLUSTER_ID=%s\n' "$(docker run --rm apache/kafka:4.3.2 /opt/kafka/bin/kafka-storage.sh random-uuid)" > .env
chmod 600 .env
docker compose up -d --wait
```

The API creates its topics on start (6 partitions, 30 days retention);
automatic topic creation is off.

From the app server, check the broker answers:

```bash
docker run --rm apache/kafka:4.3.2 /opt/kafka/bin/kafka-broker-api-versions.sh --bootstrap-server 10.0.0.3:9092 | head -1
```

## 5. DNS

With your own domain, point an `A` record at the app server's IPv4 address and an `AAAA` record at
its IPv6 address (Hetzner gives a `/64`; the server uses `<prefix>::1`, shown
by `ip -6 addr`). Caddy gets the certificate on first start, and Let's Encrypt
may connect over IPv6, so check from another machine that both
`curl -4 http://<domain>` and `curl -6 http://<domain>` reach the server
before then.

Without a domain, set `API_DOMAIN` to the server's IPv4 address with dashes
and `.sslip.io`, for example `203-0-113-7.sslip.io`. sslip.io answers DNS for
that name with the address inside it, so Caddy can get a Let's Encrypt
certificate with no DNS setup. It depends on a free third-party DNS service,
and the iOS app has to switch to the new URL when you move to a real domain,
so use it for the beta only.

## 6. GitHub

In the repository settings:

| Where | Name | Value |
| --- | --- | --- |
| Environments, `production`, secrets | `DEPLOY_SSH_KEY` | the private key from step 3 |
| Environments, `production`, secrets | `DEPLOY_KNOWN_HOSTS` | output of `ssh-keyscan -t ed25519 <app-server-ip>`, checked against the server's own key |
| Environments, `production`, variables | `DEPLOY_HOST` | the same IP or name you passed to `ssh-keyscan` |
| Environments, `production`, variables | `API_BASE_URL` | `https://<API_DOMAIN>`, no trailing slash; the deploy checks `<API_BASE_URL>/health` from outside |
| Environments, `production`, deployment branches | | `develop` only |
| Actions, variables (repository) | `DEPLOY_ENABLED` | `true` once steps 1 to 5 are done |

Until `DEPLOY_ENABLED` is `true`, the workflow only pushes images to GHCR.
Limiting the environment to `develop` stops a manual run from another branch
from reaching the server. Add a required reviewer too if every deploy should
wait for a person. Protect `develop` as in "Protecting develop" below.

The image is `ghcr.io/app-matcha/matcha-backend`, private, linked to this
repository. The server never stores a registry password: each deploy passes
the job's short-lived `GITHUB_TOKEN`, used once and logged out.

## Protecting develop

Branch protection can't be set from the repository's files; set it once in
the settings. Use a ruleset (Settings, Rules, Rulesets, New branch ruleset):

| Setting | Value |
| --- | --- |
| Enforcement status | Active |
| Bypass list | empty |
| Target branches | `develop` |
| Restrict deletions | on |
| Block force pushes | on |
| Require a pull request before merging | on |
| Required approvals | 1, see below |
| Dismiss stale pull request approvals when new commits are pushed | on |
| Require review from Code Owners | on, see below |
| Require conversation resolution before merging | on |
| Require status checks to pass | on |
| Require branches to be up to date before merging | on |
| Status checks that are required | `CI gate` (source: GitHub Actions) |
| Require code scanning results | tool `CodeQL`, security alerts "High or higher", alerts "Errors" |

`CI gate` is the only check to require. CI runs on every pull request, and
the gate passes when every other job passed or was skipped because nothing it
checks changed; requiring the other jobs by name would block every pull
request that skips them. CodeQL runs on every pull request so its results
always exist. When the iOS workflow gets its own always-running gate, add
that check too.

`CODEOWNERS` names @joaodibba for `.github/`, `contracts/` and `deploy/`.
GitHub never lets the author of a pull request approve it, so while he is
the only maintainer and opens the pull requests himself, "Required
approvals: 1" and "Require review from Code Owners" block every merge. Until
a second maintainer is a code owner, set approvals to 0 and leave code owner
review off; everything else stays as above.

Also in the settings:

| Where | Setting |
| --- | --- |
| Actions, General, Actions permissions | "Require actions to be pinned to a full-length commit SHA" on (once `ios.yaml` is pinned too; CI's `Workflows` job already fails on an unpinned action) |
| Actions, General, Workflow permissions | "Read repository contents and packages permissions"; "Allow GitHub Actions to create and approve pull requests" off |
| Issues, Labels | create `breaking-api-change` |
| Code security, Code scanning | leave default setup off; CI uploads the CodeQL analysis itself |

### What CI checks

| Job | Runs when the pull request changes | Checks |
| --- | --- | --- |
| Backend (lint + test) | `backend/`, `contracts/` | ktlint, detekt, every test |
| Backend (Docker image builds) | `backend/`, `contracts/` | Gradle wrapper against Gradle's checksums, the image builds, Trivy finds no fixable HIGH or CRITICAL vulnerability |
| CodeQL (Kotlin) | anything | `security-extended` queries; results go to code scanning |
| Contracts (lint + breaking changes) | `contracts/` | Redocly lint of `openapi.yaml`, AsyncAPI CLI validation of `asyncapi.yaml` (warnings fail), `oasdiff breaking` against the base branch |
| Flyway migrations | `backend/`, `contracts/` | no migration from the base branch is modified or deleted; new ones are named `V<n>__<lower_snake>.sql` and sort after the latest |
| Dependencies (osv-scanner) | `backend/`, `contracts/`, `frontend/` | the resolved Gradle dependencies and the iOS `Package.resolved` |
| Deploy config | `deploy/` | shellcheck, `docker compose config` with `.env.example`, images pinned by digest, `caddy validate`, `promtool check config` |
| Workflows | `.github/` | actionlint, actions pinned by commit SHA |

A change to `ci.yaml` runs all of them. On `develop` all of them run, except
the two that compare with a base branch (oasdiff and the migrations check).

A breaking change to `openapi.yaml` (a removed path, a new required field,
and so on) fails the contracts job. When the break is intended and the iOS
app is ready for it, add the `breaking-api-change` label to the pull request
and re-run the failed jobs; the job then lists the breaking changes without
failing.

Swift has no CodeQL job. CodeQL for Swift has to build the app on macOS,
which costs ten times the Linux minutes, and every Mac job belongs in the iOS
workflow, which this setup leaves to its own owner. The iOS app's
dependencies are still checked: osv-scanner reads `Package.resolved`. The
next step, if wanted, is a weekly scheduled CodeQL Swift job in `ios.yaml`
rather than one on every pull request.

The tool images in `ci.yaml` (actionlint, AsyncAPI CLI, oasdiff,
osv-scanner, Redocly, ShellCheck, Trivy) are pinned by digest in its `env`
block, where Dependabot does not look. Update them by hand.

## Deploying

CI runs on a push to `develop` only when it changes `backend/`, `contracts/`,
`deploy/` or the CI workflow. When that run passes, the Deploy workflow:

1. builds the image for that commit, or reuses the one an earlier run pushed,
   and pushes it as `ghcr.io/app-matcha/matcha-backend:sha-<commit>` with a
   BuildKit SBOM and provenance attached,
2. signs a build provenance attestation for the image digest
   (`actions/attest-build-provenance`) and verifies it with
   `gh attestation verify`,
3. asks the server to run `matcha-deploy` with the commit and the digest,
4. checks `<API_BASE_URL>/health` from the runner, through DNS, TLS and
   Caddy, for up to a minute, and if that fails asks the server to roll back
   and fails the job.

`matcha-deploy`:

1. checks the commit is on `develop`, downloads `deploy/app/compose.yaml`,
   `Caddyfile` and `prometheus.yml` from it, keeps the running release's
   files and `.env` in `/opt/matcha/.previous`, installs the new files and
   sets `IMAGE_DIGEST`,
2. pulls, checks the image's revision label is the commit, and runs
   `docker compose up -d --wait`,
3. if any of that fails or a container is not healthy within 5 minutes, puts
   back the previous files and `.env` and starts them again,
4. removes old images, keeping the current and previous release.

Its exit code says what happened, and the job's error says it in words:

| Exit | Meaning |
| --- | --- |
| 0 | Deployed (or, for `rollback`, rolled back) |
| 1 | Refused or failed before the server changed (another deploy running, commit not on `develop`, GitHub unreachable) |
| 2 | Bad request |
| 3 | The new release failed; the previous release is running again |
| 4 | There is no previous release to go back to; the stack is left as it is |
| 5 | The rollback failed; the stack is in an unknown state. Log in and fix it by hand |

The API container is replaced in place. Caddy holds requests for up to 60
seconds while the new one starts, so clients normally see a slow request. If
a start takes longer, they get 502s until it is up, and a deploy that fails
its health check means several minutes of errors before the rollback is up.
Measure the start time on the server after the first deploy. A commit that
changes only the iOS app does not run CI on `develop` and does not deploy.
If the very first deploy fails there is nothing to roll back to and the stack
is left as it is (exit 4).

The API runs Flyway on start. A rollback does not undo a
migration, so migrations must keep working with the previous release (add
first, remove in a later release).

Flyway is the only thing that changes the schema. Supabase's own migrations
are off in `supabase/config.toml`, and `supabase/migrations` is gone: it held
one file from before the Kotlin backend, a `public.user_profiles` table that
nothing reads (`identity_profile` replaced it). If the hosted project still
has that table, drop it once by hand in the SQL editor:

```sql
drop table if exists public.user_profiles;
drop function if exists public.set_updated_at();
```

## Rolling back

A failed deploy or smoke test rolls back on its own, one release. To go back
further: Actions, Deploy, Run workflow, and enter the full SHA of the commit
to go back to. The workflow refuses a commit that has no passing CI run on
`develop` (a commit that changed only the iOS app, for example; pick the
nearest older commit that ran CI). Its image is reused if it is still in
GHCR. Images pushed before deploys went by digest have no provenance
attestation and are refused, and those commits' `compose.yaml` still expects
`IMAGE_TAG`, so they can't be deployed with the workflow.

## Day to day

On the app server, in `/opt/matcha`:

```bash
docker compose ps
docker compose logs -f --since 10m api
docker compose restart api
```

Logs use Docker's `local` driver, 5 files of 20 MB per container. Caddy's
access log is JSON on stdout and redacts the `Authorization` header.

Metrics: Prometheus scrapes the API, the consumers and both servers every 15
seconds and keeps 15 days (2 GB at most). Open it through SSH:

```bash
ssh -L 9090:127.0.0.1:9090 <you>@<app-server>
```

then <http://localhost:9090>. While the consumers are off, Prometheus logs
that it cannot resolve `consumers`; that is expected. Useful queries: `up`,
`jvm_memory_used_bytes{area="heap"}`, `hikaricp_connections_active`,
`kafka_consumer_fetch_manager_records_lag_max`,
`node_filesystem_avail_bytes{mountpoint="/"}`. There is no alerting yet; the
first alerts to add are disk space on both servers (Kafka data lives on `/`
of the Kafka server), API down, and consumer lag.

Resize triggers from decision 6: memory above 80% for days, Kafka disk above
70%, consumer lag that does not recover.

## Consumers

The consumers container runs the same image with Flyway off and a pool of 5.
It is off until the app has a way to run as consumers only (today it would run
the same code as the API). Turn it on with `COMPOSE_PROFILES=consumers` in
`/opt/matcha/.env` and the next deploy, or `docker compose up -d`.

## Supabase plan and connections

The app connects to Postgres directly (`db.<ref>.supabase.co:5432`), which
Supabase recommends for long-running servers and which every plan has, over
IPv6. No pooler is used, so session features such as advisory locks and
prepared statements work as in plain Postgres.

The API holds 10 connections and the consumers 5, plus one more for Flyway on
each deploy. They count against Postgres `max_connections` (60 on the Free
plan's Nano compute), which is shared with Auth, Storage and the Data API. Keep
the app's total under half of it.

On the Free plan:

- the database is capped at 500 MB,
- there are no automatic backups,
- the project pauses after a week without database activity (the running API
  counts as activity, so this only matters while nothing is deployed),
- compute is shared.

Move to Pro before the public launch for backups and more room. If the app
ever needs more connections than direct ones allow, Pro's dedicated pooler
(`:6543`, transaction mode) is the next step; the outbox lock already works
through it. See <https://supabase.com/pricing> and
<https://supabase.com/docs/guides/database/connecting-to-postgres>.

## Moving Kafka to Confluent Cloud

Set `KAFKA_BOOTSTRAP_SERVERS` to the Confluent endpoint. The app also needs
`SASL_SSL` settings and an API key as a secret file, which is a code change in
`application.yaml`. Then stop the Kafka server. Events not yet sent stay in
the outbox and go out once the API reconnects.
