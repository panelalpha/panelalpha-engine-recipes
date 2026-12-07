#!/bin/sh
# Completes Magic Cloud's own first-run setup with the login the engine
# generated, from ~/.panelalpha/app-credentials.env.
#
# The all-in-one image's entrypoint execs the backend; here the backend is a
# child process of this script instead, in a container with no published port,
# so the hard-coded root/root login the backend accepts until setup has run is
# never reachable from outside the account. The setup endpoint rotates the JWT
# secret (which is what makes root/root stop working) and sets the root
# password to the generated one.
set -eu
: "${MAGIC_ADMIN_USERNAME:?missing}" "${MAGIC_ADMIN_EMAIL:?missing}" "${MAGIC_ADMIN_PASSWORD:?missing}"

URL=http://127.0.0.1:4444
BODY=$(mktemp)

cd /magic
dotnet backend.dll &
BACKEND=$!
trap 'kill "$BACKEND" 2>/dev/null || true; rm -f "$BODY"' EXIT INT TERM

# [ticket] of an /authenticate answer, or nothing when it refused.
ticket_of() {
    sed -n 's/.*"ticket"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p'
}

# 200 only once the magic database (and its users table) is in place.
for _ in $(seq 1 120); do
    curl -fsS -o /dev/null "$URL/magic/system/healthz" 2>/dev/null && break
    sleep 1
done
curl -fsS -o /dev/null "$URL/magic/system/healthz"

# Until /system/config/setup has run the JWT secret is a placeholder and
# root/root is accepted. Refused means this installation already has a root
# password of its own, and it is left exactly as it is.
root_ticket=$(curl -s "$URL/magic/system/auth/authenticate?username=root&password=root" | ticket_of)

if [ -n "$root_ticket" ]; then
    # Written to a file rather than a command line: the password is in it.
    cat > "$BODY" <<EOF
{"username":"$MAGIC_ADMIN_USERNAME","password":"$MAGIC_ADMIN_PASSWORD","name":"Root","email":"$MAGIC_ADMIN_EMAIL","is_hashed":false,"subscribe":false}
EOF
    status=$(curl -s -o "$BODY.out" -w '%{http_code}' -X POST \
        -H "Authorization: Bearer $root_ticket" \
        -H 'Content-Type: application/json' \
        --data-binary "@$BODY" \
        "$URL/magic/system/config/setup")
    case "$status" in
        200)
            echo "magic: setup completed for $MAGIC_ADMIN_EMAIL (root password set)" ;;
        409)
            echo "magic: setup already completed; the root password is left alone" ;;
        *)
            echo "magic: setup answered HTTP $status: $(cat "$BODY.out" 2>/dev/null)" >&2
            exit 1 ;;
    esac
else
    echo "magic: root/root is refused; this installation is already set up"
fi

# Proves the login the engine reports signs in: an installation that was just
# set up must, an older one only when its password was not changed since.
if curl -s "$URL/magic/system/auth/authenticate?username=$MAGIC_ADMIN_USERNAME&password=$MAGIC_ADMIN_PASSWORD" |
    ticket_of | grep -q .; then
    echo "magic: $MAGIC_ADMIN_USERNAME signs in with the generated password"
elif [ -n "$root_ticket" ]; then
    echo "magic: the generated password does not sign in" >&2
    exit 1
else
    echo "magic: the generated password does not sign in; this installation keeps the root password it already had" >&2
fi

# And that the setup flag the dashboard reads is set, so a visitor is never
# sent into the first-run wizard behind the sign-in form.
status_ticket=$(curl -s "$URL/magic/system/auth/authenticate?username=$MAGIC_ADMIN_USERNAME&password=$MAGIC_ADMIN_PASSWORD" | ticket_of)
if [ -n "$status_ticket" ]; then
    curl -fsS -H "Authorization: Bearer $status_ticket" "$URL/magic/system/config/status" > "$BODY.out"
    grep -q '"result"[[:space:]]*:[[:space:]]*true' "$BODY.out" ||
        { echo "magic: the system still reports itself as not set up: $(cat "$BODY.out")" >&2; exit 1; }
    echo "magic: /magic/system/config/status reports the system is set up"
fi

echo "magic: seeded, the app service starts next"
