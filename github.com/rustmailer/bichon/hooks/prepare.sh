#!/bin/bash
# BICHON_ENCRYPT_PASSWORD, created once in ~/.panelalpha: ~/project is emptied on
# every deploy, and a new key would make every stored IMAP credential unreadable.
# The administrator login is the engine's now (`credentials:` in panelalpha.yaml),
# written to ~/.panelalpha/app-credentials.env before this hook runs.
set -e
STORE="${HOME}/.panelalpha/bichon"
mkdir -p "${STORE}"
chmod 700 "${HOME}/.panelalpha" "${STORE}"
if [ ! -s "${STORE}/app.env" ]; then
    (umask 077; printf 'BICHON_ENCRYPT_PASSWORD=%s\n' "$(openssl rand -hex 32)" > "${STORE}/app.env")
fi
chmod 600 "${STORE}/app.env"

cd ~/project
chmod +r panelalpha-seed.sh
