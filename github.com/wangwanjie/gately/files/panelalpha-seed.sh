#!/bin/sh
# Closes Gately's first-run onboarding with the login the engine generated for
# this account, so the first visitor lands on the overview instead of the
# "what do you want to do" scene picker (an el-dialog with no close button).
#
# Runs as a one-shot container on the compose network, once the app answers:
# no published port, and the config volume is read only. Idempotent: a closed
# onboarding stays closed, and an install whose password was changed in the app
# is left exactly as it is - the engine's stored password is not written back.
set -eu
: "${GATELY_ADMIN_USER:?missing}" "${GATELY_INITIAL_PASSWORD:?missing}"
URL=${GATELY_SEED_URL:-http://gately:16680}
# The app writes account.json into its config directory before it starts
# listening; on a fresh install the account still carries onboardingPending.
ACCOUNT=${GATELY_SEED_ACCOUNT:-/gately-config/account.json}
JAR=$(mktemp)
trap 'rm -f "$JAR"' EXIT

for _ in $(seq 1 120); do
    curl -fsS -o /dev/null "$URL/api/login/providers" && break
    sleep 1
done
curl -fsS -o /dev/null "$URL/api/login/providers"

# The generated password is alphanumeric, so it needs no JSON escaping.
code=$(curl -s -o /dev/null -b "$JAR" -c "$JAR" -w '%{http_code}' \
    -H 'Content-Type: application/json' \
    -d "{\"username\":\"$GATELY_ADMIN_USER\",\"password\":\"$GATELY_INITIAL_PASSWORD\"}" \
    "$URL/api/login")

if [ "$code" != 200 ]; then
    if grep -Eq '"onboardingPending"[[:space:]]*:[[:space:]]*true' "$ACCOUNT" 2>/dev/null; then
        echo "gately: a fresh install refused the generated login, so nothing a visitor is shown would sign in" >&2
        exit 1
    fi
    echo "gately: the generated login is not this account's password any more (it was changed in the app); onboarding left as it is" >&2
    exit 0
fi

# The UI's own "close" button posts here; an already dismissed onboarding
# answers 200 too.
c=$(curl -s -o /dev/null -w '%{http_code}' -b "$JAR" -X POST "$URL/api/system/onboarding/dismiss")
[ "$c" = 200 ] || { echo "gately: dismissing the first-run onboarding answered $c" >&2; exit 1; }

state=$(curl -fsS -b "$JAR" "$URL/api/system/onboarding" | tr -d ' \t')
case "$state" in
    *'"pending":false'*)
        echo "gately: signed in as $GATELY_ADMIN_USER with the generated login; first-run onboarding closed" ;;
    *)
        echo "gately: the first-run onboarding is still pending: $state" >&2
        exit 1 ;;
esac
