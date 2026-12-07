#!/bin/bash
# Generates the Meilisearch master key once, in ~/.panelalpha/kanka (survives
# redeploys; ~/project does not), for the meilisearch service of
# overrides/docker-compose.override.yml and for the app. The database password
# is the laravel strategy's own, already wired into the app.
set -e

STORE="${HOME}/.panelalpha/kanka"
mkdir -p "${STORE}"
chmod 700 "${HOME}/.panelalpha" "${STORE}"
umask 077

if [ ! -f "${STORE}/meilisearch.key" ]; then
    openssl rand -hex 24 > "${STORE}/meilisearch.key"
fi
key=$(cat "${STORE}/meilisearch.key")
printf 'MEILI_MASTER_KEY=%s\n' "${key}" > "${STORE}/meilisearch.env"
printf 'MEILISEARCH_KEY=%s\n' "${key}" > "${STORE}/app.env"
chmod 600 "${STORE}"/*
