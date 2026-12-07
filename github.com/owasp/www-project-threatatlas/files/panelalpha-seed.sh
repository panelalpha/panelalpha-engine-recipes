#!/bin/sh
# Runs in the backend image with no published port, before the app service is
# started: migrate the schema, give the migration's published admin account the
# login the engine generated, then prove that login answers the app's own
# POST /api/auth/login.
set -e
# `pdm run python <script>` puts the script's own directory on sys.path, not the
# working directory, so the app package under /app has to be named explicitly.
export PYTHONPATH=/app
export DATABASE_URL="${DATABASE_URL:-postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@postgres:5432/${POSTGRES_DB}}"

echo "[threatatlas] alembic upgrade head" >&2
i=0
until pdm run alembic upgrade head; do
    i=$((i + 1))
    if [ "$i" -ge 10 ]; then
        echo "[threatatlas] the database never accepted the migrations" >&2
        exit 1
    fi
    sleep 3
done

pdm run python /panelalpha-seed.py

# The app itself (its startup also seeds the knowledge base) on a private port,
# to check the generated login before anything is exposed.
pdm run uvicorn app.main:app --host 127.0.0.1 --port 8010 --log-level warning &
SERVER=$!
trap 'kill "$SERVER" 2>/dev/null || true' EXIT

i=0
until pdm run python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8010/health', timeout=5)" 2>/dev/null; do
    i=$((i + 1))
    if [ "$i" -ge 90 ]; then
        echo "[threatatlas] the application never answered /health in the seed container" >&2
        exit 1
    fi
    sleep 2
done

pdm run python /panelalpha-login-check.py
