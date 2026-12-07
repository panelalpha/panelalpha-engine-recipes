#!/bin/bash
# Account shell, after the clone and after overrides/docker-compose.yml has been
# written, before detection. The login is the engine's (`credentials:` in
# panelalpha.yaml), written to ~/.panelalpha/app-credentials.env before this hook
# runs.
#
# The rest is the app's own secrets. They cannot live in ~/project: every deploy
# empties the checkout, and the engine republishes a checkout's .env as
# .env.default at mode 644. So they are generated once into
# ~/.panelalpha/observal/observal.env (0600 in a 0700 directory), which survives
# the clone and is read by the datastores and the API as a second env_file.
#
# Regenerating any of them is data loss, not a rotation:
#   SECRET_KEY          encrypts stored values in PostgreSQL
#   POSTGRES_PASSWORD   is in the observal-pgdata volume's pg_authid
#   CLICKHOUSE_PASSWORD is in the ClickHouse user config written on first boot
set -e
cd ~/project

DIR="$HOME/.panelalpha/observal"
mkdir -p "$DIR"
chmod 700 "$DIR"

if [ ! -s "$DIR/observal.env" ]; then
    PG_PASSWORD=$(openssl rand -hex 24)
    CH_PASSWORD=$(openssl rand -hex 24)
    (
        umask 077
        cat > "$DIR/observal.env" <<EOF
# Written by PanelAlpha on the first deploy and never regenerated. Read by
# observal-db, observal-clickhouse, observal-init, observal-api and
# observal-worker as a second env_file; hooks/prepare.sh explains why it is not
# in ~/project.
POSTGRES_USER=postgres
POSTGRES_PASSWORD=${PG_PASSWORD}
CLICKHOUSE_PASSWORD=${CH_PASSWORD}
SECRET_KEY=$(openssl rand -hex 32)
DATABASE_URL=postgresql+asyncpg://postgres:${PG_PASSWORD}@observal-db:5432/observal
CLICKHOUSE_URL=clickhouse://default:${CH_PASSWORD}@observal-clickhouse:8123/observal
REDIS_URL=redis://observal-redis:6379
EOF
    )
fi
chmod 600 "$DIR/observal.env"

# Mounted and read by the one-shot seed container and the load balancer; the
# account's files are root-owned, so say the modes rather than assume them.
chmod 644 panelalpha-seed.py panelalpha-nginx.conf
