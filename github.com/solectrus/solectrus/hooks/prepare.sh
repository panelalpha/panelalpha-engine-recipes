#!/bin/bash
# Runs after the clone, before `docker compose up`. Generates the secrets once
# into ~/.panelalpha/solectrus (~/project is emptied on every deploy; new ones
# would lock the app out of its surviving PostgreSQL and InfluxDB volumes and
# log everyone out). The admin password is the engine's (`credentials:`), in
# ~/.panelalpha/app-credentials.env.
set -e
cd ~/project

say() { echo "[solectrus] $*" >&2; }

STORE="${HOME}/.panelalpha/solectrus"
mkdir -p "${STORE}"
chmod 700 "${HOME}/.panelalpha" "${STORE}"

if [ ! -f "${STORE}/app.env" ]; then
    DB_PASS="$(openssl rand -hex 24)"
    INFLUX_PASS="$(openssl rand -hex 24)"
    INFLUX_TOKEN="$(openssl rand -hex 32)"
    (
        umask 077
        printf 'POSTGRES_PASSWORD=%s\n' "${DB_PASS}" > "${STORE}/db.env"
        printf 'INFLUX_ADMIN_PASSWORD=%s\nINFLUX_TOKEN=%s\n' \
            "${INFLUX_PASS}" "${INFLUX_TOKEN}" > "${STORE}/influx.env"
        printf 'SECRET_KEY_BASE=%s\nDB_PASSWORD=%s\nINFLUX_TOKEN=%s\n' \
            "$(openssl rand -hex 64)" "${DB_PASS}" "${INFLUX_TOKEN}" > "${STORE}/app.env"
    )
    say "secrets written to ${STORE}"
else
    say "reusing the secrets in ${STORE}"
fi

# The demo data starts 60 days before the first deploy, and so does the
# installation date the app shows with it.
if [ ! -f "${STORE}/demo.env" ]; then
    START=$(( $(date -u +%s) / 86400 * 86400 - 60 * 86400 ))
    (
        umask 077
        printf 'DEMO_START_EPOCH=%s\nDEMO_INSTALLATION_DATE=%s\n' \
            "${START}" "$(date -u -d "@${START}" +%F)" > "${STORE}/demo.env"
    )
fi
chmod 600 "${STORE}"/*.env
