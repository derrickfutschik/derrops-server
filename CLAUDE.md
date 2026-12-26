# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

`derrops-server` is **local development infrastructure only** — a single `docker-compose.yml` that stands up the backing services the Derrops app develops against. There is no application source code here; those live in separate repos and connect to the services exposed below.

## Commands

```bash
docker compose up -d          # start the full stack
docker compose down           # stop (add -v to also wipe named volumes)
docker compose config         # validate compose syntax + resolve secrets — run after edits
docker compose logs -f <svc>  # tail a service (opensearch | postgres | localstack | ...)
docker compose ps             # show running services + published ports
```

## Services & ports (all bound to 0.0.0.0)

| Service | Port | Notes |
|---|---|---|
| opensearch | 9200 / 9600 | single-node; security plugin **disabled** — plain HTTP, no auth on the API |
| opensearch-dashboards | 5601 | security dashboards plugin disabled |
| localstack | 4566 | emulates `dynamodb` + `s3`; region `ap-southeast-2` |
| postgres | 5432 | user `postgres`, db `derrops` |
| pgadmin | 5050 | login `admin@derrops.com`; server-mode off |

## Secrets mechanism

Passwords are **not inlined** in `docker-compose.yml`. Each lives in a one-line file under `./secrets/` (gitignored) and is wired in via a top-level `secrets:` block:

- `postgres` / `pgadmin` use the images' native `*_FILE` env vars (`POSTGRES_PASSWORD_FILE`, `PGADMIN_DEFAULT_PASSWORD_FILE`).
- `opensearch` has no `_FILE` variant, so its `entrypoint` is overridden to `cat` the secret into `OPENSEARCH_INITIAL_ADMIN_PASSWORD` before exec'ing the real entrypoint. In compose, `$` must be escaped as `$$` inside that wrapper.

When adding a secret: create `./secrets/<name>.txt`, add a `secrets:` entry pointing at it, reference it from the service, and consume it via the image's `_FILE` var (or an entrypoint wrapper if the image lacks one). `./secrets/` is already gitignored — keep it that way.

## LocalStack

- Init scripts placed in `localstack/init/` (mounted to `/etc/localstack/init/ready.d`) run once LocalStack is ready — use these to pre-create DynamoDB tables / S3 buckets. The dir is currently empty.
- `localstack-data/` is the persisted state volume (mounted to `/data/localstack`) — treat as disposable; delete to reset.
- LocalStack uses its built-in default credentials (`test`/`test`); clients must point at `http://localhost:4566` with those creds and region `ap-southeast-2`.
