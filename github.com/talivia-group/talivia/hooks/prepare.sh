#!/bin/bash
# The login is the engine's (`credentials:` in panelalpha.yaml), written to
# ~/.panelalpha/app-credentials.env before this hook runs; the seed service
# reads it from there.
#
# APP_SECRET is the app's only other required setting: it signs sessions and
# encrypts the payment-provider credentials saved under Website settings ->
# Payments. ~/project is emptied on every deploy, so it lives in
# ~/.panelalpha/talivia/ and is generated once -- a new secret signs everybody
# out and makes every saved Stripe/LemonSqueezy/Polar/Dodo/Yolfi key
# unreadable. The app refuses to start on a secret shorter than 32 bytes or on
# the .env.example placeholder, so this is a 64-character hex value.
set -e
cd ~/project

DIR="$HOME/.panelalpha/talivia"
mkdir -p "$DIR"
chmod 700 "$DIR"
if [ ! -s "$DIR/secrets.env" ] || ! grep -q '^APP_SECRET=.\{32,\}' "$DIR/secrets.env"; then
    ( umask 077
      printf 'APP_SECRET=%s\n' "$(openssl rand -hex 32)" > "$DIR/secrets.env" )
fi
chmod 600 "$DIR/secrets.env"
