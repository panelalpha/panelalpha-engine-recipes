#!/bin/bash
# Closes SUB/WAVE's first-run wizard with the app's own demo library, so the
# console's main screen is what the admin login lands on.
#
# The station has one account and it comes from ADMIN_USER/ADMIN_PASS in the
# environment — there is nothing to create here. What is left after a fresh
# boot is the wizard at /onboarding, which the console redirects every signed-in
# admin to until the station has a music source. The wizard offers a built-in
# "Demo library" (the router's `mock` source: generated tones, no server) for
# exactly this case — trying SUB/WAVE before connecting a real library — and
# this script saves that choice through the same POST /onboarding/save the
# wizard's last step uses, with the engine's admin login as Basic auth.
#
# It is a no-op on any station someone has already set up: needsSetup false
# means a library is configured (the owner's own Navidrome, Jellyfin, Plex or
# router source), and a setupCompletedAt means a person finished or skipped the
# wizard — either way the demo library is not put in their way.
set -eu

: "${ADMIN_USER:?missing ADMIN_USER}" "${ADMIN_PASS:?missing ADMIN_PASS}"
URL=http://subwave
AUTH="$ADMIN_USER:$ADMIN_PASS"

status() { curl -fsS --max-time 10 "$URL/api/onboarding/status"; }

# The app answers only once its controller is up; compose starts this after the
# service's healthcheck, but a restart can still race it.
for _ in $(seq 1 120); do
    status >/dev/null 2>&1 && break
    sleep 2
done
state=$(status)

case "$state" in
    *'"needsSetup":false'*)
        echo "[panelalpha] subwave: already set up — a music source is configured, nothing to do" >&2
        exit 0
        ;;
    *'"setupCompletedAt":null'*) ;;
    *)
        echo "[panelalpha] subwave: the wizard was already completed by someone; leaving its music source alone" >&2
        exit 0
        ;;
esac

body='{"music":{"mode":"router","merge":false,"sources":[{"plugin":"mock","config":{}}]}}'
code=$(curl -sS -o /tmp/seed.json -w '%{http_code}' --max-time 60 \
    -u "$AUTH" -H 'content-type: application/json' --data "$body" \
    "$URL/api/onboarding/save")

echo "[panelalpha] subwave: onboarding save (demo library) answered HTTP $code" >&2
if [ "$code" != 200 ]; then
    sed -n '1,5p' /tmp/seed.json >&2
    exit 1
fi

state=$(status)
case "$state" in
    *'"needsSetup":false'*)
        echo "[panelalpha] subwave: setup complete — the console's Dash is reachable" >&2
        ;;
    *)
        echo "[panelalpha] subwave: setup still reports $state" >&2
        exit 1
        ;;
esac
