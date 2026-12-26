# derrops-server

Local development infrastructure for Derrops. A single Docker Compose stack that runs the backing services the app develops against — OpenSearch, LocalStack (DynamoDB + S3), and PostgreSQL, plus dashboards for browsing them.

## Prerequisites

- Docker + Docker Compose v2 (`docker compose`)

## Quick start

```bash
docker compose up -d      # start everything in the background
docker compose ps         # check status / ports
docker compose down       # stop (add -v to also delete volumes)
```

## Services

| Service | URL | Credentials |
|---|---|---|
| OpenSearch | http://localhost:9200 | security disabled (no auth) |
| OpenSearch Dashboards | http://localhost:5601 | — |
| LocalStack (DynamoDB, S3) | http://localhost:4566 | `test` / `test`, region `ap-southeast-2` |
| PostgreSQL | localhost:5432 | user `postgres`, db `derrops` |
| pgAdmin | http://localhost:5050 | `admin@derrops.com` |

Passwords are read from files in `./secrets/` — see below.

## Secrets

Service passwords are stored as one-line files under `./secrets/` and injected via Docker Compose secrets, so they are never committed to git (`./secrets/` is gitignored).

Create the files before the first `docker compose up`:

```bash
mkdir -p secrets
echo 'SaltKup12()' > secrets/opensearch_initial_admin_password.txt
echo 'postgres'    > secrets/postgres_password.txt
echo 'postgres'    > secrets/pgadmin_default_password.txt
```

## LocalStack

- Drop shell scripts in `localstack/init/` to auto-create DynamoDB tables / S3 buckets on startup (they run when LocalStack reports ready).
- Persisted state lives in `localstack-data/` — delete it to start from a clean slate.

## Resetting data

```bash
docker compose down -v    # removes postgres / opensearch / pgadmin volumes
rm -rf localstack-data/*  # clears LocalStack state
```
