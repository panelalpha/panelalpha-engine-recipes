#!/bin/sh
# Gives the administrator the engine's login through the app's own password
# write (server/rbacStore.setPasswordHash, the call scripts/set-password.js
# makes - its readline prompts cannot be answered from a pipe: they swallow
# the second line and the script exits 0 without writing), and records the
# answer the first admin login would otherwise ask for (the demo-data language
# picker) as "Skip - start with empty system". Runs as the built image's own
# entrypoint replacement in a container with no published port, against the
# same volume, before the app starts.
set -eu
: "${ISMS_ADMIN_EMAIL:?missing}" "${ISMS_ADMIN_PASSWORD:?missing}"
DATA_DIR="${DATA_DIR:-/app/data}"
export DATA_DIR
USERS="$DATA_DIR/rbac_users.json"

# First run on a fresh volume: the repository's demo dataset (rbac_users.json
# with the documented demo accounts, the demo documents and language bundles)
# that upstream's own compose bind-mounts from ./data. An installed instance is
# never overwritten.
if [ ! -f "$USERS" ]; then
    mkdir -p "$DATA_DIR"
    cp -a /seed-data/. "$DATA_DIR"/
    echo "isms-builder: fresh volume, copied the repository's demo dataset"
fi

# Which password does admin carry: the engine's (a redeploy), the public demo
# default the app ships, one somebody set (leave it alone), or no account?
state=$(node -e '
const fs = require("fs");
const bcrypt = require("./node_modules/bcryptjs");
let user = null;
try { user = JSON.parse(fs.readFileSync(process.env.DATA_DIR + "/rbac_users.json", "utf8")).admin || null } catch {}
if (!user || !user.passwordHash) { process.stdout.write("missing"); process.exit(0) }
process.stdout.write(
  bcrypt.compareSync(process.env.ISMS_ADMIN_PASSWORD, user.passwordHash) ? "ours"
  : bcrypt.compareSync("adminpass", user.passwordHash) ? "demo" : "set-by-someone");
')

case "$state" in
    ours)
        echo "isms-builder: admin already signs in with the engine's password"
        ;;
    demo|missing)
        if [ "$state" = missing ]; then
            # No such account (an admin deleted it): create it the way the app's
            # seed does, then set the password below.
            node -e '
const rbac = require("./server/rbacStore");
rbac.createUser({
  username: "admin", email: process.env.ISMS_ADMIN_EMAIL, domain: "Global", role: "admin",
  functions: ["ciso", "dso"], password: process.env.ISMS_ADMIN_PASSWORD,
  sections: ["Guidance","Risk","Admin","Legal","Incident","Privacy","Training","Reports","Settings"],
}).then(() => process.exit(0), e => { console.error(e.message); process.exit(1) });
'
        fi
        # The password stays in the environment, never on a command line. Ends
        # the account's sessions and leaves mustChangePassword unset, so the
        # login form leads straight into the dashboard.
        node -e '
const rbac = require("./server/rbacStore");
rbac.setPasswordHash("admin", process.env.ISMS_ADMIN_PASSWORD).then(ok => {
  if (!ok) { console.error("isms-builder: no admin account to set a password on"); process.exit(1) }
  try { require("./server/sessionStore").flushNow() } catch {}
  console.log("isms-builder: admin password set for " + process.env.ISMS_ADMIN_EMAIL);
}).catch(e => { console.error("isms-builder: " + e.message); process.exit(1) });
'
        ;;
    set-by-someone)
        echo "isms-builder: admin has a password somebody changed; left alone"
        ;;
esac

# The demo-data language picker ("Choose your preferred language for the demo
# data") is what /login answers with while data/.demo_lang_set is missing, for
# the admin only. Its own skip button writes exactly this.
printf '{"lang":"skip","setAt":"%s"}\n' "$(date -u '+%Y-%m-%dT%H:%M:%S.000Z')" > "$DATA_DIR/.demo_lang_set"
echo "isms-builder: demo-language picker answered (skip)"
