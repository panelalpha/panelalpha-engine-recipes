#!/bin/sh
# hamachill has no public sign-up: server/README_ACCOUNT_MANAGEMENT.md says
# "Accounts can only be created here; there is no public sign-up", and
# server/manage.js is that tool. This runs inside the built image, against the
# same /data volume the server uses, before the app publishes its port, and
# creates the one account with the login the engine generated. ADMIN_IDS is
# empty, so the first account created is the admin.
#
# Idempotent: an account that is already there is left exactly as it is, so a
# password the owner changed in the app is never overwritten.
set -eu

ID="${HAMACHILL_ADMIN_USERNAME:?HAMACHILL_ADMIN_USERNAME is not set}"
PW="${HAMACHILL_ADMIN_PASSWORD:?HAMACHILL_ADMIN_PASSWORD is not set}"
NAME="${HAMACHILL_ADMIN_DISPLAY_NAME:-Admin}"

# Same database and environment the server reads (DATA_DIR=/data in the image).
cd /app/server

# Read the app's own table with the app's own sqlite dependency: 0 when the
# account exists, 3 when it does not (or the database has no accounts table
# yet, which manage.js creates).
has_account() {
    PA_SEED_ID="$ID" node -e '
        const sqlite3 = require("sqlite3");
        const { open } = require("sqlite");
        open({ filename: (process.env.DATA_DIR || "/data") + "/db.db", driver: sqlite3.Database })
            .then(async (db) => {
                const row = await db.get("SELECT accountId FROM accounts WHERE accountId = ?", [process.env.PA_SEED_ID]).catch(() => null);
                await db.close();
                process.exit(row ? 0 : 3);
            })
            .catch(() => process.exit(3));
    '
}

if has_account; then
    echo "hamachill: the account ${ID} is already there; leaving it and its password alone"
    exit 0
fi

# The password goes in on stdin instead of a command line, and manage.js echoes
# it back, so its output is kept out of the container log. The lines are spaced
# out because manage.js's prompts are readline questions behind an async
# database open: lines that arrive before the first question is listening are
# dropped, and with all of them written at once the account was never created.
LOG=/tmp/panelalpha-seed.log
{
    printf '%s\n' "$ID"
    sleep 1
    printf '%s\n' "$PW"
    sleep 1
    printf '%s\n' "$NAME"
    sleep 1
    printf '\n'
} | node manage.js add >"$LOG" 2>&1 || true

if has_account; then
    rm -f "$LOG"
    echo "hamachill: created the account ${ID} (the admin) with the engine's login"
    exit 0
fi

echo "hamachill: could not create the account ${ID}; manage.js said:" >&2
# Lines carrying the password are dropped: sed cannot fail the pipe.
sed -e '/[Pp]assword/d' -e '/パスワード/d' "$LOG" >&2 || true
exit 1
