#!/bin/bash
# The login is the engine's (`credentials:` in panelalpha.yaml), already written
# to ~/.panelalpha/app-credentials.env before this hook runs. This hook keeps
# the app's own secrets: ~/project is emptied on every deploy, so they live in
# ~/.panelalpha/pricebuddy/ and are generated once.
#
#   APP_KEY          Laravel's encryption key. A new one invalidates every
#                    session and makes whatever the app encrypted with it
#                    unreadable.
#   DB_PASSWORD      Baked into the MySQL data volume on its first init; a new
#   DB_ROOT_PASSWORD one would leave the app unable to reach the database.
#
# docker compose reads ./.env from the project directory for ${VAR}
# interpolation, so the file is copied there after being generated.
set -e
cd ~/project

DIR="$HOME/.panelalpha/pricebuddy"
FILE="$DIR/secrets.env"
mkdir -p "$DIR"
chmod 700 "$HOME/.panelalpha" "$DIR" 2>/dev/null || true

if [ ! -s "$FILE" ]; then
    ( umask 077
      printf 'APP_KEY=base64:%s\nDB_PASSWORD=%s\nDB_ROOT_PASSWORD=%s\n' \
          "$(openssl rand -base64 32)" "$(openssl rand -hex 24)" "$(openssl rand -hex 24)" \
          > "$FILE" )
fi
chmod 600 "$FILE"

cp "$FILE" .env
chmod 600 .env
