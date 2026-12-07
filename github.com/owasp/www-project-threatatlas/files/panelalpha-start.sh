#!/bin/sh
# The application reads the whole URL only. POSTGRES_USER / _PASSWORD / _DB
# come from ~/.panelalpha/threatatlas/secrets.env (env_file), generated once.
set -e
export DATABASE_URL="${DATABASE_URL:-postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@postgres:5432/${POSTGRES_DB}}"
exec /app/entrypoint.sh
