#!/bin/bash
# After the clone, before `docker compose up`. The login itself is the engine's
# (`credentials:` in panelalpha.yaml), written to
# ~/.panelalpha/app-credentials.env before this hook runs; nothing to generate
# for it. This hook keeps the one secret the application needs of its own.
#
# SECRET_KEY signs Flask's session cookie. The container generates nothing:
# config.py raises when it is unset, and a fresh value on every start would
# sign every session out. ~/project is emptied on every deploy, so it lives in
# ~/.panelalpha/dockpeek/ and is generated once, on the first deploy.
set -e

DIR="$HOME/.panelalpha/dockpeek"
mkdir -p "$DIR"
chmod 700 "$DIR"

if [ ! -s "$DIR/secrets.env" ]; then
    ( umask 077
      printf 'SECRET_KEY=%s\n' "$(openssl rand -hex 32)" > "$DIR/secrets.env" )
    echo "[panelalpha] dockpeek: generated SECRET_KEY in ~/.panelalpha/dockpeek/secrets.env" >&2
fi
chmod 600 "$DIR/secrets.env"

echo "[panelalpha] dockpeek: prepare complete" >&2
