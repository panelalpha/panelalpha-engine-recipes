#!/bin/bash
# The login is the engine's now (`credentials:` in panelalpha.yaml), written to
# ~/.panelalpha/app-credentials.env before this hook runs; the seed service
# reads it from there.
#
# The server exits on start when JWT_SECRET is missing or shorter than 32
# characters, and the image ships no default. Generate one per account, once,
# in ~/.panelalpha rather than ~/project: every deploy empties the checkout, and
# a secret regenerated against a surviving database would invalidate sessions.
set -e
cd ~/project

chmod +r panelalpha-seed.sh

STORE="${HOME}/.panelalpha/hamachill"
mkdir -p "${STORE}"
chmod 700 "${HOME}/.panelalpha" "${STORE}"
if [ ! -s "${STORE}/app.env" ]; then
    (umask 077; printf 'JWT_SECRET=%s\n' "$(openssl rand -hex 32)" > "${STORE}/app.env")
    echo "[panelalpha] hamachill: generated JWT_SECRET into ${STORE}/app.env" >&2
fi
chmod 600 "${STORE}/app.env"
