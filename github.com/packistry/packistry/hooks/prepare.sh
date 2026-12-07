#!/bin/bash
# The login is the engine's (`credentials:` in panelalpha.yaml), written to
# ~/.panelalpha/app-credentials.env before this hook runs. This hook keeps the
# app's own key: the container runs the published image with no .env at all, so
# APP_KEY has to reach it as an environment variable, and ~/project is emptied
# on every deploy. A new key on every deploy would decrypt nothing that was
# stored under the old one. The file is read by both compose services through
# `env_file:`.
set -e
cd ~/project

DIR="$HOME/.panelalpha/packistry"
mkdir -p "$DIR"
chmod 700 "$DIR"
if [ ! -s "$DIR/env" ]; then
    ( umask 077; printf 'APP_KEY=base64:%s\n' "$(openssl rand -base64 32)" > "$DIR/env" )
fi
chmod 600 "$DIR/env"

chmod 755 panelalpha-seed.sh
