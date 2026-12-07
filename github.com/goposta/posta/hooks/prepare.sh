#!/bin/bash
# Runs in the account shell after the clone and after files/ and overrides/ are
# in place, before `docker compose up`. The admin login is the engine's
# (`credentials:` in panelalpha.yaml), written to
# ~/.panelalpha/app-credentials.env before this hook runs; nothing to do for it.
#
# What the compose file cannot do for itself: keep this account's secrets where
# a redeploy will not delete them. ~/project is emptied on every deploy, so a
# secret written there would be regenerated each time — a new JWT secret signs
# every dashboard session out and breaks the tracking links already sent, and a
# new database password locks Posta out of the volume that still holds the old.
set -e
cd ~/project

say() { echo "[posta] $*" >&2; }

STORE="${HOME}/.panelalpha/posta"
SECRETS="${STORE}/secrets.env"
mkdir -p "${STORE}"
chmod 700 "${HOME}/.panelalpha" "${STORE}"

if [ ! -f "${SECRETS}" ]; then
    # hex only: no '/', '+', '=' or '#' to quote, and both compose and the shell
    # read it back from an unquoted env file. 32 bytes of hex is 64 characters,
    # twice the 32 production recommends for POSTA_JWT_SECRET.
    JWT_SECRET="$(openssl rand -hex 32)"
    ENCRYPTION_KEY="$(openssl rand -hex 32)"
    DB_PASSWORD="$(openssl rand -hex 24)"
    (
        umask 077
        cat > "${SECRETS}" <<EOF
# Source of truth for this account's Posta secrets. Written once on the first
# deploy and never regenerated; a redeploy reuses these values.
POSTA_JWT_SECRET=${JWT_SECRET}
# Encrypts stored SMTP server passwords (AES-256-GCM, key derived from this).
POSTA_ENCRYPTION_KEY=${ENCRYPTION_KEY}
POSTA_DB_PASSWORD=${DB_PASSWORD}
POSTGRES_PASSWORD=${DB_PASSWORD}
EOF
    )
    say "secrets written to ${STORE}"
else
    say "reusing the secrets in ${STORE}"
fi
chmod 600 "${SECRETS}"

say "prepare complete"
