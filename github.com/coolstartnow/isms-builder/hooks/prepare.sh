#!/bin/bash
# The login is the engine's (`credentials:` in panelalpha.yaml), written to
# ~/.panelalpha/app-credentials.env before this hook runs; the seed service
# reads it from there.
#
# JWT_SECRET is the app's own session-signing secret and the server exits in
# production while it is missing, short or still .env.docker's placeholder.
# ~/project is emptied on every deploy, so it is generated once and kept in
# ~/.panelalpha/isms-builder/.
set -e
cd ~/project

DIR="$HOME/.panelalpha/isms-builder"
mkdir -p "$DIR"
chmod 700 "$DIR"
if [ ! -s "$DIR/secrets.env" ]; then
    ( umask 077
      printf 'JWT_SECRET=%s\n' "$(openssl rand -hex 32)" > "$DIR/secrets.env" )
fi
chmod 600 "$DIR/secrets.env"

chmod 755 panelalpha-seed.sh
