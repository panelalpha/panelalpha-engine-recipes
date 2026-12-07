#!/bin/bash
# SerpBear signs every session with SECRET and its cron job calls the app's own
# API with APIKEY; both come from the environment and neither can be generated
# by the engine. Generate them once into ~/.panelalpha/serpbear (~/project is
# emptied every deploy, and a new SECRET would log everybody out). The login
# itself is the engine's (`credentials:` in panelalpha.yaml), written to
# ~/.panelalpha/app-credentials.env before this hook runs.
set -e
STORE_DIR="${HOME}/.panelalpha/serpbear"
mkdir -p "${STORE_DIR}"
chmod 700 "${HOME}/.panelalpha" "${STORE_DIR}"
if [ ! -f "${STORE_DIR}/app.env" ]; then
    ( umask 077
      printf 'SECRET=%s\nAPIKEY=%s\n' \
          "$(openssl rand -hex 40)" "$(openssl rand -hex 20)" > "${STORE_DIR}/app.env" )
    echo "[serpbear] SECRET and APIKEY written to ${STORE_DIR}/app.env" >&2
fi
