#!/bin/sh
# Runs before the app, from ~/.panelalpha/app-credentials.env, in a container
# with no published port: first start writes Oblecto's config, then the account
# the visitor signs in with is created. `oblecto init` leaves an existing config
# alone and `oblecto adduser` refuses an existing username, so a redeploy keeps
# the secret, the database, the accounts and any password changed later.
set -eu

: "${OBLECTO_ADMIN_USERNAME:?missing}" "${OBLECTO_ADMIN_PASSWORD:?missing}" "${OBLECTO_ADMIN_EMAIL:?missing}"

CLI=/opt/oblecto/dist/bin/oblecto.js

# Config, signing secret, artwork directories and federation keys; the app's
# own entrypoint does the same thing on a first start.
node "$CLI" init

# The password goes on stdin ("-" asks for it) so it stays out of the process
# list and the log, as `adduser` itself asks callers to do.
printf '%s\n' "$OBLECTO_ADMIN_PASSWORD" \
    | node "$CLI" adduser "$OBLECTO_ADMIN_USERNAME" - "Administrator" "$OBLECTO_ADMIN_EMAIL" Administrators
