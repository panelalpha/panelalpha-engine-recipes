#!/bin/bash
# Account shell, after the clone and after overrides/ and files/ have been
# written, before the build.
#
# One job: the Postgres role's password, generated once and kept somewhere the
# next clone cannot delete. ProjectTree::clearContents() empties ~/project
# before every clone, so a guard on a file in there never fires; ~/.panelalpha/
# nextflux/ survives it. A regenerated password does not change the role, it
# only locks Miniflux out of a volume it already owns.
#
# The admin login is not here: it is the engine's (`credentials:` in
# panelalpha.yaml), in ~/.panelalpha/app-credentials.env, which Miniflux reads
# through its own env_file.
set -e
cd ~/project

say() { echo "[nextflux] $*" >&2; }

if [ ! -f Caddyfile ] || [ ! -f package.json ]; then
    say "WARNING: this does not look like electh/nextflux"
fi

DATA="${HOME}/.panelalpha/nextflux"
ENV_FILE="${DATA}/miniflux.env"

mkdir -p "${DATA}"
chmod 700 "${HOME}/.panelalpha" "${DATA}" 2>/dev/null || true

if [ ! -s "${ENV_FILE}" ]; then
    (
        umask 077
        # No '/', '+' or '=' so the value survives an env file read back a line
        # at a time, and URL-safe inside DATABASE_URL.
        PASSWORD="$(openssl rand -hex 24)"
        cat > "${ENV_FILE}" <<EOF
# Written by PanelAlpha on the first deploy and never regenerated: Postgres
# stores this password in the miniflux-db volume on first boot, and Miniflux
# connects with the DATABASE_URL below on every start.
POSTGRES_PASSWORD=${PASSWORD}
DATABASE_URL=postgres://miniflux:${PASSWORD}@db:5432/miniflux?sslmode=disable
EOF
    )
    say "database password generated in ${ENV_FILE}"
else
    say "reusing the database password in ${ENV_FILE}"
fi

# Re-applied every deploy rather than trusted from the umask at creation. Not
# with a bare `chmod` under `set -e`: it cannot run on a file the operator has
# taken ownership of with a root shell, and that must not end a deploy.
chmod 600 "${ENV_FILE}" 2>/dev/null || true
mode="$(stat -c '%a' "${ENV_FILE}" 2>/dev/null || echo '')"
case "${mode}" in
    600|400) ;;
    '') say "WARNING: cannot stat ${ENV_FILE}" ;;
    *)
        say "${ENV_FILE} is mode ${mode} and cannot be changed; it holds this account's database password"
        exit 1
        ;;
esac
