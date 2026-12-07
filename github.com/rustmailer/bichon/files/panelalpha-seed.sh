#!/bin/sh
# Gives Bichon's built-in administrator the password the engine generated, using
# the app's own REST API and the login the engine wrote to
# ~/.panelalpha/app-credentials.env. Runs in a container with no published port,
# after the app is healthy, so /sign-in is never reachable while the shipped
# default (admin@bichon) still works.
#
# Idempotent: the generated password is tried first, so a redeploy over a
# database that already holds it changes nothing. A password changed in the app
# afterwards is never overwritten.
set -eu
: "${BICHON_ADMIN_PASSWORD:?missing BICHON_ADMIN_PASSWORD}"
USERNAME="${BICHON_ADMIN_USERNAME:-admin}"
URL=http://app:15630
# The shipped default (crates/core/src/users/mod.rs, DEFAULT_ADMIN_PASSWORD) and
# the id of the administrator it creates (DEFAULT_ADMIN_USER_ID).
DEFAULT_PASSWORD='admin@bichon'
ADMIN_ID=100000000000000
MARKER=/data/.panelalpha/admin-password-set

for _ in $(seq 1 120); do
    curl -fs -o /dev/null "$URL/api/status" && break
    sleep 1
done
curl -fsS -o /dev/null "$URL/api/status"

# The access token POST /api/login answers, or empty when the password is wrong.
# The JSON goes in on stdin, so neither password appears in the container's
# process list.
login() {
    printf '{"username":"%s","password":"%s"}' "$1" "$2" |
        curl -sS -H 'Content-Type: application/json' --data-binary @- "$URL/api/login" |
        sed -n 's/.*"access_token":"\([^"]*\)".*/\1/p'
}

if [ -n "$(login "$USERNAME" "$BICHON_ADMIN_PASSWORD")" ]; then
    mkdir -p "${MARKER%/*}"
    : >"$MARKER"
    echo "bichon: the administrator password is already the generated one"
    exit 0
fi

token=$(login "$USERNAME" "$DEFAULT_PASSWORD")
if [ -z "$token" ]; then
    if [ -e "$MARKER" ]; then
        echo "bichon: the administrator password was changed in the app; leaving it alone"
        exit 0
    fi
    echo "bichon: neither the generated nor the shipped default password signed in as $USERNAME" >&2
    exit 1
fi

code=$(printf '{"password":"%s"}' "$BICHON_ADMIN_PASSWORD" |
    curl -sS -o /dev/null -w '%{http_code}' \
        -H 'Content-Type: application/json' -H "Authorization: Bearer $token" \
        --data-binary @- "$URL/api/v1/users/$ADMIN_ID")
if [ "$code" != 200 ]; then
    echo "bichon: setting the administrator password answered HTTP $code" >&2
    exit 1
fi

if [ -z "$(login "$USERNAME" "$BICHON_ADMIN_PASSWORD")" ]; then
    echo "bichon: the new administrator password does not sign in" >&2
    exit 1
fi

mkdir -p "${MARKER%/*}"
: >"$MARKER"
echo "bichon: administrator password set from the engine's generated login"
