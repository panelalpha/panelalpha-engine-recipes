#!/bin/bash
# Runs inside the application image, with no published port, before the app
# service starts (overrides/docker-compose.yml).
#
# An empty database makes Sun-Panel create its own admin on start-up --
# `admin` with the password `123456` (initialize/database/connect.go,
# NotFoundAndCreateUser, and README.md prints the pair). There is no browser
# registration to replace it with: the SPA's register view has no route and the
# API has no /register/* endpoint. So this starts the binary so it creates that
# database and account, then changes the password through the application's own
# API to the one the engine generated (~/.panelalpha/app-credentials.env).
#
# Idempotent: on a database that already carries this account's login it only
# signs in; a password changed later inside the app is left alone.
set -u

: "${SUNPANEL_ADMIN_PASSWORD:?missing SUNPANEL_ADMIN_PASSWORD}"
USERNAME="${SUNPANEL_ADMIN_USER:-admin}"
PASSWORD="$SUNPANEL_ADMIN_PASSWORD"
SHIPPED_PASSWORD=123456
URL=http://127.0.0.1:3002
DB=/app/database/database.db

# A file that was not there before this start means the application is creating
# its database -- and with it the shipped admin -- in this run.
FRESH=no
[ -f "$DB" ] || FRESH=yes

# The application echoes every password it is handed to its own log
# ("DEBUG LOGIN: Received Username=[...], Password=[...]"), so its output goes
# to a file rather than to the deploy log.
./sun-panel >/tmp/sun-panel.log 2>&1 &
APP=$!
stop() { kill "$APP" 2>/dev/null; wait "$APP" 2>/dev/null; }
trap stop EXIT

# The API answers 200 with `{"code":0,"msg":"OK","data":...}`; code 1003 is a
# wrong username/password, 1000 a missing token. No jq in this image.
code() { sed -n 's/^{"code":\(-\{0,1\}[0-9][0-9]*\).*/\1/p' <<< "$1" | head -n 1; }
field() { sed -n "s/.*\"$2\":\"\([^\"]*\)\".*/\1/p" <<< "$1" | head -n 1; }
api() { # api <path> [json body] [token]
    local args=(-q -O - -T 15 --header='Content-Type: application/json')
    [ -n "${2:-}" ] && args+=(--post-data="$2")
    [ -n "${3:-}" ] && args+=(--header="token: $3")
    wget "${args[@]}" "$URL$1" 2>/dev/null
}
login() { api /api/login "{\"username\":\"$USERNAME\",\"password\":\"$1\"}"; }
ok() { [ "$(code "$1")" = 0 ]; }

for _ in $(seq 1 120); do
    wget -q -O /dev/null "$URL/" 2>/dev/null && break
    kill -0 "$APP" 2>/dev/null || break
    sleep 1
done
if ! wget -q -O /dev/null "$URL/" 2>/dev/null; then
    echo "sun-panel: the binary did not answer on $URL; it said:" >&2
    grep -v 'DEBUG LOGIN' /tmp/sun-panel.log | tail -n 5 >&2
    exit 1
fi

shipped=$(login "$SHIPPED_PASSWORD")
if ok "$shipped"; then
    token=$(field "$shipped" token)
    if [ -z "$token" ]; then
        echo "sun-panel: login answered without a token: $shipped" >&2
        exit 1
    fi
    changed=$(api /api/user/updatePassword \
        "{\"oldPassword\":\"$SHIPPED_PASSWORD\",\"newPassword\":\"$PASSWORD\"}" "$token")
    if ! ok "$changed"; then
        echo "sun-panel: POST /api/user/updatePassword refused the generated password: $changed" >&2
        exit 1
    fi
    echo "sun-panel: replaced the shipped admin/$SHIPPED_PASSWORD login with the engine's"
elif ok "$(login "$PASSWORD")"; then
    echo "sun-panel: the database already carries this account's login, nothing to change"
elif [ "$FRESH" = yes ]; then
    echo "sun-panel: a fresh database did not accept the shipped $USERNAME/$SHIPPED_PASSWORD login: $shipped" >&2
    exit 1
else
    echo "sun-panel: $USERNAME signs in with neither the shipped nor the generated password (it was changed in the app); leaving it as it is" >&2
    exit 0
fi

if ! ok "$(login "$PASSWORD")"; then
    echo "sun-panel: $USERNAME still refuses the generated password after seeding" >&2
    exit 1
fi
echo "sun-panel: $USERNAME signs in with the generated password"
