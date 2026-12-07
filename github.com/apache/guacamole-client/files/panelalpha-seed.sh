#!/bin/sh
# Sets the login the engine generated (~/.panelalpha/app-credentials.env) on
# Guacamole's built-in administrator, through the web application's own REST
# API: the schema (002-create-admin-user.sql) creates guacadmin / guacadmin and
# grants it every permission, and a visitor can neither register nor be made the
# first administrator.
#
# Runs after the app answered its health check and before the `ready` gate, so
# a deploy finishes only once the default password is gone. The container has no
# published port. Idempotent: the generated password is left alone when it
# already signs in, and a password the owner changed is never overwritten.
set -eu
: "${GUACAMOLE_ADMIN_PASSWORD:?missing}"
ADMIN="${GUACAMOLE_ADMIN_USERNAME:-guacadmin}"
BASE=http://app:8080
DATA_SOURCE=postgresql
DEFAULT_PASSWORD=guacadmin

token_for() {
    code=$(curl -sS -o /tmp/token.json -w '%{http_code}' \
        --data-urlencode "username=$ADMIN" --data-urlencode "password=$1" \
        "$BASE/api/tokens")
    [ "$code" = 200 ] || return 1
    sed -n 's/.*"authToken":"\([^"]*\)".*/\1/p' /tmp/token.json
}

# The app's healthcheck gates this service, but a slow start is cheap to wait for.
tries=0
until curl -fsS -o /dev/null "$BASE/api/languages"; do
    tries=$((tries + 1))
    [ "$tries" -lt 60 ] || { echo "[guacamole] the web application is not answering" >&2; exit 1; }
    sleep 1
done

if token_for "$GUACAMOLE_ADMIN_PASSWORD" >/dev/null; then
    echo "[guacamole] $ADMIN already signs in with the generated password; left as it is"
    exit 0
fi

if ! token=$(token_for "$DEFAULT_PASSWORD"); then
    echo "[guacamole] $ADMIN has a password that is neither the default nor the generated one; left as it is" >&2
    exit 0
fi

# The administrator changing its own password must name the current one.
code=$(curl -sS -o /dev/null -w '%{http_code}' -X PUT \
    -H "Guacamole-Token: $token" -H 'Content-Type: application/json' \
    --data "$(printf '{"oldPassword":"%s","newPassword":"%s"}' "$DEFAULT_PASSWORD" "$GUACAMOLE_ADMIN_PASSWORD")" \
    "$BASE/api/session/data/$DATA_SOURCE/users/$ADMIN/password")
[ "$code" = 204 ] || { echo "[guacamole] the password change answered $code" >&2; exit 1; }

if ! token_for "$GUACAMOLE_ADMIN_PASSWORD" >/dev/null; then
    echo "[guacamole] the generated password does not sign in after the change" >&2
    exit 1
fi

if token_for "$DEFAULT_PASSWORD" >/dev/null; then
    echo "[guacamole] the default password still signs in after the change" >&2
    exit 1
fi

echo "[guacamole] $ADMIN signs in with the generated password; the default no longer does"
