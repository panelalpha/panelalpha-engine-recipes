#!/bin/sh
# Clears Borg UI's first-login password change for the admin the app itself
# creates, using the login the engine generated into
# ~/.panelalpha/app-credentials.env (INITIAL_ADMIN_PASSWORD, and
# BORG_UI_USERNAME naming the app's fixed admin). The image's own entrypoint
# runs in the background here, against the same /data volume the app service
# uses, so the admin exists and answers before this container has a port.
#
# The only write is the app's own POST /api/auth/password-setup/skip (the call
# FirstLoginPasswordSetup.tsx makes for "Skip"): it clears
# must_change_password without changing the password. Nothing is overwritten:
# an account whose password no longer matches is left alone, and the engine's
# stored login stays the one that works.
set -eu
: "${INITIAL_ADMIN_PASSWORD:?missing}"
URL=http://127.0.0.1:8081
# The engine's password is never on a command line: python reads it from the
# environment, the heredoc keeps it out of argv and out of a temp file.
export URL INITIAL_ADMIN_PASSWORD
export BORG_UI_USERNAME="${BORG_UI_USERNAME:-admin}"

# Whether the database is older than this container: a fresh volume means the
# admin we create is ours, an existing one means the account is not.
DB_EXISTED=0
[ -f /data/borg.db ] && DB_EXISTED=1
export DB_EXISTED

# The image's own entrypoint: UID/GID, database upgrade, gunicorn on :8081.
/entrypoint.sh &

for _ in $(seq 1 120); do
    curl -fs -o /dev/null "$URL/health" && break
    sleep 1
done
curl -fsS -o /dev/null "$URL/health"

python3 - <<'PY'
import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request

base = os.environ["URL"]
user = os.environ["BORG_UI_USERNAME"]
password = os.environ["INITIAL_ADMIN_PASSWORD"]
fresh_volume = os.environ["DB_EXISTED"] == "0"


def call(path, form=None, token=None):
    data = urllib.parse.urlencode(form).encode() if form is not None else None
    req = urllib.request.Request(base + path, data=data)
    if data is not None:
        req.add_header("Content-Type", "application/x-www-form-urlencoded")
    if token:
        req.add_header("Authorization", "Bearer " + token)
    with urllib.request.urlopen(req, timeout=120) as response:
        return json.loads(response.read().decode() or "{}")


def sign_in():
    return call(
        "/api/auth/login", {"username": user, "password": password}
    )


try:
    payload = sign_in()
except urllib.error.HTTPError as error:
    body = error.read().decode(errors="replace")
    print(
        "borg-ui: sign-in as {} answered {}: {}".format(user, error.code, body),
        file=sys.stderr,
    )
    if fresh_volume:
        # The admin this container just created does not take the engine's
        # password, so no generated login could work.
        print("borg-ui: the admin on a fresh /data rejected it", file=sys.stderr)
        sys.exit(1)
    print(
        "borg-ui: /data already held this account with another password; "
        "left alone",
        file=sys.stderr,
    )
    sys.exit(0)

if payload.get("totp_required"):
    print(
        "borg-ui: {} now uses TOTP; left alone".format(user), file=sys.stderr
    )
    sys.exit(0)

if not payload.get("must_change_password"):
    print("borg-ui: {} already signs in; nothing to skip".format(user))
    sys.exit(0)

skipped = call(
    "/api/auth/password-setup/skip", {}, token=payload["access_token"]
)
if skipped.get("must_change_password") is not False:
    print("borg-ui: skip answered {}".format(skipped), file=sys.stderr)
    sys.exit(1)

again = sign_in()
if again.get("must_change_password"):
    print("borg-ui: still asks for a new password after skip", file=sys.stderr)
    sys.exit(1)

print(
    "borg-ui: {} signs in with the engine's password and opens the dashboard"
    .format(user)
)
PY
