#!/bin/bash
# The login is the engine's (`credentials:` in panelalpha.yaml), written to
# ~/.panelalpha/app-credentials.env before this hook runs. This hook keeps the
# stack's own secrets: ~/project is emptied on every deploy, so they live in
# ~/.panelalpha/superstreamer/ and are generated once.
#
# DATABASE_URI carries the Postgres password, so the compose file interpolates
# no secret: every service that needs one reads this file with `env_file`.
# SUPER_SECRET signs the API's JWTs (apps/api/src/middleware.ts); a new one on
# every start would sign everybody out.
set -e

DIR="$HOME/.panelalpha/superstreamer"
mkdir -p "$DIR"
chmod 700 "$DIR"

if [ ! -s "$DIR/secrets.env" ]; then
    password=$(openssl rand -hex 24)
    ( umask 077
      printf 'POSTGRES_PASSWORD=%s\nSUPER_SECRET=%s\nDATABASE_URI=postgresql://postgres:%s@superstreamer-postgres:5432/sprs\n' \
          "$password" "$(openssl rand -hex 32)" "$password" > "$DIR/secrets.env" )
fi
chmod 600 "$DIR/secrets.env"
