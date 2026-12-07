#!/bin/sh
# Proves the login the engine generated signs in, through the app's own
# POST /api/v1/auth/login, before the site is published. Runs in the `ready`
# gate container (no published port); `web` depends on it completing
# successfully, so a deploy whose admin bootstrap failed fails here instead of
# publishing a password nobody can use.
#
# The api image is distroless (no shell, no curl), which is why this gate exists
# at all: nothing inside the api container can be asked whether the bootstrap
# created the admin. The password never reaches a command line — the JSON body
# is written to a file and wget reads it with --post-file.
set -eu
: "${ADMIN_EMAIL:?ADMIN_EMAIL missing}" "${ADMIN_PASSWORD:?ADMIN_PASSWORD missing}"
URL=http://api:8080/api/v1/auth/login
BODY=/tmp/lastro-login.json
OUT=/tmp/lastro-login.out
HEAD=/tmp/lastro-login.head

# 90 tries: the API migrates and bootstraps its first admin on every cold
# start, and `connection refused` is not an HTTP status.
try=1
while [ "$try" -le 90 ]; do
    printf '{"email":"%s","password":"%s"}' "$ADMIN_EMAIL" "$ADMIN_PASSWORD" > "$BODY"
    wget -q -S -O "$OUT" --header='Content-Type: application/json' \
        --post-file="$BODY" "$URL" 2> "$HEAD" || true
    code=$(sed -n 's|.*HTTP/[0-9.]* \([0-9][0-9][0-9]\).*|\1|p' "$HEAD" | tail -n 1)
    case "$code" in
        200)
            if grep -q '"token"' "$OUT"; then
                echo "lastro: $ADMIN_EMAIL signs in with the generated password"
                exit 0
            fi
            echo "lastro: the login answered 200 without a token" >&2
            exit 1
            ;;
        502|503|504|"")
            # The API has not answered yet (connection refused has no status).
            ;;
        *)
            # Any other status is the API itself refusing the generated login.
            # busybox wget keeps no body of an error response, so the code is
            # all there is to report: 401 means no such account or a changed
            # password, 429 the login throttle, 500 the API's own failure.
            echo "lastro: the generated login was refused (HTTP $code)" >&2
            exit 1
            ;;
    esac
    sleep 2
    try=$((try + 1))
done

echo "lastro: the API did not accept the generated login within 180s" >&2
exit 1
