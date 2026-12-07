#!/bin/bash
# The login is the engine's (`credentials:` in panelalpha.yaml), written to
# ~/.panelalpha/app-credentials.env before this hook runs. This hook keeps the
# one secret the engine does not own: the Postgres password the app and the db
# service share. ~/project is emptied on every deploy, so it lives in
# ~/.panelalpha/xavia-ota/ and is generated once — a new password would lock
# the app out of the volume initdb already created.
set -e
cd ~/project

DIR="$HOME/.panelalpha/xavia-ota"
mkdir -p "$DIR"
chmod 700 "$DIR"
if [ ! -s "$DIR/db.env" ]; then
    ( umask 077
      printf 'POSTGRES_PASSWORD=%s\n' "$(openssl rand -hex 24)" > "$DIR/db.env" )
fi
chmod 600 "$DIR/db.env"

# The key release uploads must carry (/api/upload). Generated once; a key an
# older deploy of this recipe stored among the engine's credentials is kept.
if [ ! -s "$DIR/upload.env" ]; then
    KEY=$(grep -s '^UPLOAD_KEY=' "$HOME/.panelalpha/app-credentials.env" | head -1 | cut -d= -f2- | tr -d "'\"")
    [ -n "$KEY" ] || KEY=$(openssl rand -hex 24)
    ( umask 077; printf 'UPLOAD_KEY=%s\n' "$KEY" > "$DIR/upload.env" )
fi
chmod 600 "$DIR/upload.env"
