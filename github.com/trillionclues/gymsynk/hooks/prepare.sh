#!/bin/bash
# The login is the engine's (`credentials:` in panelalpha.yaml): it is written
# to ~/.panelalpha/app-credentials.env before this hook runs, and the seed
# service reads it from there.
#
# These two are the application's own secrets and they live outside ~/project
# on purpose: the checkout is emptied on every deploy, while the Postgres
# volume and its password have to outlive it. Generated once, so a redeploy
# does not change the password the running database was created with.
set -e
DIR="$HOME/.panelalpha/gymsynk"
mkdir -p "$DIR"
chmod 700 "$DIR"
if [ ! -s "$DIR/secrets.env" ]; then
    ( umask 077
      printf 'POSTGRES_PASSWORD=%s\nAPP_JWT_SECRET=%s\n' \
          "$(openssl rand -hex 24)" "$(openssl rand -hex 32)" > "$DIR/secrets.env" )
fi
chmod 600 "$DIR/secrets.env"
