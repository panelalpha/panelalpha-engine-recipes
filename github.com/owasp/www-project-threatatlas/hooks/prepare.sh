#!/bin/bash
# Generates the database password and SECRET_KEY once, outside ~/project (wiped
# every deploy): sessions and JWTs are signed with SECRET_KEY, so rotating it
# would sign everyone out, and the Postgres volume keeps the password it was
# initialised with.
set -e
DIR="${HOME}/.panelalpha/threatatlas"
mkdir -p "${DIR}"
chmod 700 "${HOME}/.panelalpha" "${DIR}"
if [ ! -f "${DIR}/secrets.env" ]; then
    ( umask 077; cat > "${DIR}/secrets.env" <<ENV
POSTGRES_USER=threatatlas
POSTGRES_DB=threatatlas
POSTGRES_PASSWORD=$(openssl rand -hex 24)
SECRET_KEY=$(openssl rand -hex 32)
ENV
    )
    echo "[threatatlas] generated the database password and SECRET_KEY -> ${DIR}/secrets.env" >&2
fi
chmod 600 "${DIR}/secrets.env"
