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
                                   │  └─ Flyway on start, direct connection :5432
                                   ├─ dedicated pooler :6543 (IPv6) ──> Supabase Postgres
                                   └─ 10.0.0.3:9092 (private network) ──> Kafka
```

Memory limits on the app server: API 2 GB (heap 1.25 GB), consumers 1.5 GB
(heap 1 GB), Prometheus 512 MB, Caddy 128 MB, node exporter 64 MB. Kafka gets
a 2 GB heap in a 3 GB container, and each partition keeps at most 512 MB
(about 30 GB for 10 topics of 6 partitions).

Files:

| Path | What it is |
| --- | --- |
| `app/compose.yaml` | App server stack |
| `app/Caddyfile` | TLS and reverse proxy |
| `app/prometheus.yml` | Metrics scraping |
| `app/.env.example` | Settings for the app server, no secrets |
| `kafka/compose.yaml`, `kafka/.env.example` | Kafka server stack |
| `bin/matcha-deploy` | The only command the CI deploy key may run |
| `../.github/workflows/deploy.yaml` | Pushes the image to GHCR and deploys |

## What is needed before the first deploy

- Supabase on the Pro plan, so the project has the dedicated pooler.
- The Supabase project ref, its database password and its SSL certificate
  (Dashboard, Database settings, SSL configuration, Download certificate).
- A domain for the API, for example `api.matcha.app`, with DNS you can edit.
- An email address for Let's Encrypt.
- The app server must be a Hetzner Cloud server (private networks only join
  Cloud servers) and must have a public IPv6 address, because the Supabase
  database is reached over IPv6 unless the project buys the IPv4 add-on.

## 1. Hetzner: network and firewalls

With the `hcloud` CLI, or the same steps in the Cloud Console:

```bash
hcloud network create --name matcha --ip-range 10.0.0.0/16
hcloud network add-subnet matcha --network-zone eu-central --type cloud --ip-range 10.0.0.0/24
hcloud server attach-to-network <app-server> --network matcha --ip 10.0.0.2
hcloud server create --name matcha-kafka --type cx33 --image ubuntu-24.04 --location fsn1 --ssh-key <key> --network matcha
hcloud server attach-to-network matcha-kafka --network matcha --ip 10.0.0.3
```

If `server create --network` already gave the Kafka server an address, detach
it and attach again with `--ip 10.0.0.3`. The IPs are fixed in the compose
files and `prometheus.yml`.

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
```

## 3. App server

Create the deploy user and the folder:

```bash
useradd --create-home --shell /bin/bash deploy
usermod -aG docker deploy
install -d -o deploy -g deploy -m 750 /opt/matcha /opt/matcha/bin
install -d -o root -g root -m 755 /opt/matcha/secrets
```

Membership of the `docker` group is equivalent to root on this server, which
is why the key below is locked to one command.

Copy `bin/matcha-deploy` to `/opt/matcha/bin/matcha-deploy`, owned by root,
mode 755. Make an SSH key for CI on your laptop
(`ssh-keygen -t ed25519 -f matcha-deploy -C github-actions`) and put the public
key in `/home/deploy/.ssh/authorized_keys` like this:

```
restrict,command="/opt/matcha/bin/matcha-deploy" ssh-ed25519 AAAA... github-actions
```

Settings, from `app/.env.example`:

```bash
cp .env.example /opt/matcha/.env
chown deploy:deploy /opt/matcha/.env && chmod 600 /opt/matcha/.env
```

Fill in `API_DOMAIN`, `ACME_EMAIL` and `SUPABASE_PROJECT_REF`. Leave
`IMAGE_TAG` empty; the deploy script sets it. `COMPOSE_PROFILES=consumers`
starts the consumers container (see "Consumers" below).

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

Check IPv6 from the host and from a container before the first deploy:

```bash
curl -6 -sS -o /dev/null -w '%{http_code}\n' https://ipv6.google.com
docker network create --ipv6 ipv6-check
docker run --rm --network ipv6-check alpine nc -z -w 5 db.<project-ref>.supabase.co 6543 && echo ok
docker network rm ipv6-check
```

The compose network has IPv6 on with a private ULA range; Docker translates it
to the server's public IPv6 address on the way out.

## 4. Kafka server

```bash
install -d -m 750 /opt/matcha-kafka && cd /opt/matcha-kafka
```

Copy `kafka/compose.yaml` here. Make the cluster id once and keep it:

```bash
printf 'KAFKA_CLUSTER_ID=%s\n' "$(docker run --rm apache/kafka:4.3.2 /opt/kafka/bin/kafka-storage.sh random-uuid)" > .env
chmod 600 .env
docker compose up -d --wait
```

Allow only the app server to reach Kafka and the node exporter:

```bash
ufw default deny incoming
ufw allow OpenSSH
ufw allow from 10.0.0.2 to 10.0.0.3 port 9092 proto tcp
ufw allow from 10.0.0.2 to 10.0.0.3 port 9100 proto tcp
ufw enable
```

Kafka uses host networking here, so ufw does apply. The API creates its topics
on start (6 partitions, 30 days retention); automatic topic creation is off.

From the app server, check the broker answers:

```bash
docker run --rm apache/kafka:4.3.2 /opt/kafka/bin/kafka-broker-api-versions.sh --bootstrap-server 10.0.0.3:9092 | head -1
```

## 5. DNS

Point an `A` record and an `AAAA` record for `API_DOMAIN` at the app server's
public addresses. Caddy gets the certificate on first start; ports 80 and 443
must be open by then.

## 6. GitHub

In the repository settings:

| Where | Name | Value |
| --- | --- | --- |
| Environments, `production`, secrets | `DEPLOY_SSH_KEY` | the private key from step 3 |
| Environments, `production`, secrets | `DEPLOY_KNOWN_HOSTS` | output of `ssh-keyscan -t ed25519 <app-server-ip>`, checked against the server's own key |
| Environments, `production`, variables | `DEPLOY_HOST` | the app server's IP or name |
| Actions, variables (repository) | `DEPLOY_ENABLED` | `true` once steps 1 to 5 are done |

Until `DEPLOY_ENABLED` is `true`, the workflow only pushes images to GHCR. The
`production` environment can require a reviewer before each deploy.

The image is `ghcr.io/app-matcha/matcha-backend`, private, linked to this
repository. The server never stores a registry password: each deploy passes
the job's short-lived `GITHUB_TOKEN`, used once and logged out.

## Deploying

Every push to `develop` whose CI passes builds `ghcr.io/app-matcha/matcha-backend:sha-<commit>`
and deploys it. The workflow sends `app/compose.yaml`, `Caddyfile` and
`prometheus.yml` from that commit and runs `matcha-deploy`, which:

1. installs the files in `/opt/matcha` and sets `IMAGE_TAG`,
2. pulls and runs `docker compose up -d --wait`,
3. if the pull fails or a container is not healthy within 5 minutes, puts back
   the previous files and tag, starts them again and fails the job.

The API container is replaced in place. Caddy holds requests for up to 30
seconds while the new one starts, so clients see a slow request, not an error.
A commit that changes only the iOS app also redeploys, with the same pause.

The API runs Flyway on start over the direct connection (`:5432`); the
dedicated pooler is transaction mode only. A rollback does not undo a
migration, so migrations must keep working with the previous release (add
first, remove in a later release).

## Rolling back

Actions, Deploy, Run workflow, and enter the full SHA of the commit to go back
to. Its image is reused if it is still in GHCR.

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

then <http://localhost:9090>. Useful queries: `up`,
`jvm_memory_used_bytes{area="heap"}`, `hikaricp_connections_active`,
`kafka_consumer_fetch_manager_records_lag_max`,
`node_filesystem_avail_bytes{mountpoint="/"}`. There is no alerting yet.

Resize triggers from decision 6: memory above 80% for days, Kafka disk above
70%, consumer lag that does not recover.

## Consumers

The consumers container runs the same image with Flyway off and a pool of 5.
It is off until the app has a way to run as consumers only (today it would run
the same code as the API). Turn it on with `COMPOSE_PROFILES=consumers` in
`/opt/matcha/.env` and the next deploy, or `docker compose up -d`.

## Connection budget

API 10 and consumers 5 connections through the dedicated pooler, plus one
short Flyway connection on each deploy. Keep the total under half the plan's
direct connection limit (decision 5).

## Moving Kafka to Confluent Cloud

Set `KAFKA_BOOTSTRAP_SERVERS` to the Confluent endpoint. The app also needs
`SASL_SSL` settings and an API key as a secret file, which is a code change in
`application.yaml`. Then stop the Kafka server. Events not yet sent stay in
the outbox and go out once the API reconnects.
