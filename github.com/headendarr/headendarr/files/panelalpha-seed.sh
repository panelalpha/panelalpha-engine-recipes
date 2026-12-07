#!/bin/sh
# Writes the generated admin password into Headendarr's own settings file,
# before the app starts. Headendarr has no sign-up page and no env var for its
# first account: it creates the single `admin` user the first time the login
# form is posted (backend/users.py::ensure_default_admin), hashing the value of
# `settings.admin_password` in /config/.tvh_iptv_config/settings.yml - the same
# key the project's docs tell an operator to leave at "admin" and change in the
# UI afterwards. This script supplies that value per project.
#
# Idempotent: a settings file whose admin_password is set to anything other than
# the shipped default ("admin") is left untouched, so a redeploy never
# overwrites a value an operator set, and the database of an existing account is
# never rewritten (this only ever fills in the *initial* password).
set -eu
: "${HEADENDARR_ADMIN_USERNAME:?missing}" "${HEADENDARR_ADMIN_PASSWORD:?missing}"

DIR=/config/.tvh_iptv_config
CFG="$DIR/settings.yml"
mkdir -p "$DIR"

python3 - "$CFG" "$HEADENDARR_ADMIN_USERNAME" "$HEADENDARR_ADMIN_PASSWORD" <<'PY'
import os
import sys

import yaml

cfg, username, password = sys.argv[1], sys.argv[2], sys.argv[3]

data = {}
if os.path.exists(cfg):
    with open(cfg) as handle:
        data = yaml.safe_load(handle) or {}
settings = data.get("settings")
if not isinstance(settings, dict):
    settings = data["settings"] = {}

# The app hard-codes the account name "admin"; the engine still reports the
# username so the login is a complete pair. Warn rather than silently change it.
if username != "admin":
    print("headendarr: the app's first account is always 'admin'; ignoring %r" % (username,))

current = settings.get("admin_password")
if current not in (None, "", "admin"):
    print("headendarr: settings.yml already holds an admin password; left alone")
    sys.exit(0)

settings["admin_password"] = password
tmp = cfg + ".panelalpha-tmp"
with open(tmp, "w") as handle:
    yaml.safe_dump(data, handle, default_flow_style=False)
os.replace(tmp, cfg)
print("headendarr: initial admin password written to settings.yml")
PY
