#!/bin/bash
# The operator login is the engine's (`credentials:` in panelalpha.yaml),
# written to ~/.panelalpha/app-credentials.env before this hook runs. Everything
# else the compose file needs is generated here, once, where a redeploy will not
# wipe it (~/project is emptied on every deploy).
set -e
cd ~/project

STORE="${HOME}/.panelalpha/daloradius"
mkdir -p "${STORE}"
chmod 700 "${HOME}/.panelalpha" "${STORE}"

# MariaDB passwords and the FreeRADIUS shared secret. The named volume that
# holds the database is created with these, so a redeploy must reuse them.
if [ ! -s "${STORE}/secrets.env" ]; then
    (
        umask 077
        cat > "${STORE}/secrets.env" <<ENV_EOF
MYSQL_PASSWORD=$(openssl rand -hex 24)
MYSQL_ROOT_PASSWORD=$(openssl rand -hex 24)
DEFAULT_CLIENT_SECRET=$(openssl rand -hex 24)
ENV_EOF
    )
    echo "[daloradius] database and RADIUS secrets written to ${STORE}" >&2
else
    echo "[daloradius] reusing the secrets in ${STORE}" >&2
fi

chmod a+r panelalpha-seed.php
