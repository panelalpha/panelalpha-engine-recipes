#!/bin/bash
# Account shell, after the clone and before detection, the build and compose.
#
# Nothing here can reach the database: the account's MySQL is provisioned while
# the compose file is written, long after this hook. The work that needs a
# connection lives in panelalpha/cypht-setup.sh, which runs inside the container
# on the install/upgrade stages, before Apache binds.
set -e
cd "${HOME}/project"

STORE="${HOME}/.panelalpha"
# Account homes are root-owned 755, so this directory is created here rather
# than written into $HOME directly. It is also the only place a generated
# secret survives a deploy: the clone empties ~/project, while ~/.panelalpha
# stays.
mkdir -p "${STORE}/cypht/attachments" "${STORE}/cypht/users"
chmod 700 "${STORE}" "${STORE}/cypht"

# ---------------------------------------------------------------------------
# 1. The repository's development compose file, out of the checkout.
#
# docker-compose.dev.yaml is "for development, not production" in its own
# header: it builds docker/Dockerfile, publishes MariaDB on 3306, bind-mounts
# the source for live editing, and sets AUTH_USERNAME=admin /
# AUTH_PASSWORD=admin for that image's entrypoint. The php strategy runs no
# compose file but does mine docker-compose.*.yaml for backing services, so left
# in place it contributes a second database (with a published port and a
# password from the repository) beside the account's own. The glob covers the
# other names the miner can see; this recipe's own override is excluded, since
# whether it is written before or after this hook is not something a recipe
# should depend on.
mkdir -p "${STORE}/upstream-compose"
for f in docker-compose.yml docker-compose.yaml docker-compose.*.yml docker-compose.*.yaml compose.yml compose.yaml; do
    case "$f" in
        # The engine writes this recipe's override as docker-compose.panelalpha.override.yml.
        docker-compose.override.yml|docker-compose.override.yaml|docker-compose.panelalpha.*) continue ;;
    esac
    [ -f "$f" ] || continue
    mv -f "$f" "${STORE}/upstream-compose/"
    echo "[cypht] moved $f out of the checkout" >&2
done

# No .env is written here on purpose. The engine builds one from .env.example,
# and the two keys it carries that this recipe must not inherit (DB_NAME=cypht_db,
# DB_USER=cypht_test, DB_PASS=cypht_test) are outranked at run time by the
# DB_NAME/DB_USER/DB_PASS the entrypoint exports from the account's own
# credentials -- a real environment variable, which Dotenv does not overwrite.

echo "[cypht] prepare finished" >&2
