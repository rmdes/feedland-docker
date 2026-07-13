# CLAUDE.md

## Project Overview

Production-ready Docker Compose deployment for [FeedLand](https://docs.feedland.com/), a feed reading and sharing platform by Dave Winer.

## Architecture

Three services: `feedland` (Node.js app), `mysql` (MySQL 8.0), `caddy` (reverse proxy with automatic HTTPS).

Network segmentation:
- `frontend` network: caddy + feedland
- `backend` network: feedland + mysql
- Only Caddy exposes ports (80, 443)

Mailpit's `/mail` UI is HTTP basic-auth protected in the Caddyfile (it exposes users' passwordless sign-in links); credentials live in `.env` as `MAILPIT_USER` / `MAILPIT_PASSWORD` / `MAILPIT_PASSWORD_HASH`.

Config generation: `entrypoint.sh` generates `config.json` from env vars at startup (no init containers).

Schema: vendored in `db/init/01-schema.sql` (not fetched from GitHub at runtime).

## Key Files

- `docker-compose.yml` — service definitions
- `entrypoint.sh` — generates config.json, starts FeedLand
- `Caddyfile` — reverse proxy with WebSocket routing
- `.env.example` — all configurable env vars
- `db/init/01-schema.sql` — vendored database schema
- `db/conf/my.cnf` — MySQL utf8mb4 configuration
- `scripts/generate-env.sh` — creates .env with random passwords
- `scripts/backup.sh` — mysqldump backup with retention
- `scripts/migrate.sh` — apply SQL migrations

## Commands

```bash
# Generate .env with random passwords
./scripts/generate-env.sh

# Start all services
docker compose up -d

# View logs
docker compose logs -f

# Backup database
./scripts/backup.sh

# Apply schema migration
./scripts/migrate.sh path/to/migration.sql

# Stop
docker compose down
```

## Database

FeedLand is MySQL-only (uses `davesql` with `mysql2` driver). No database abstraction layer exists. Schema changes come from upstream and are applied via `scripts/migrate.sh`.
