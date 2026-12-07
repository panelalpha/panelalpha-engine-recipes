#!/bin/sh
# PanelAlpha setup for Cypht (github.com/cypht-org/cypht).
#
# Runs inside the app container on the install and upgrade stages, from /app,
# before Apache binds -- the staged entrypoint execs the serve command last, and
# the document root (`site/`, docroot: site) does not exist until this has run.
# Every step is idempotent, so a redeploy replays it and changes nothing.
#
# Named panelalpha-* on purpose and kept outside `site/`: the generated vhost
# denies `^(?:docker-compose\.ya?ml|panelalpha[-.])` and this script is never
# web-reachable anyway, the document root being the compiled site/.
set -eu

# ~/.panelalpha/cypht, mounted by overrides/docker-compose.override.yml.
PA_DATA=/pa-data/cypht
# The engine's generated login, mounted read-only beside it.
CREDS=/pa-data/app-credentials.env

say() { printf '[cypht] %s\n' "$1" >&2; }

if [ ! -d "${PA_DATA}" ]; then
    echo "[cypht] ${PA_DATA} is not mounted; the compose override did not apply" >&2
    exit 1
fi

cd /app

# ---------------------------------------------------------------------------
# 1. Cypht's spelling of the connection.
#
# The engine hands a PHP app DB_DATABASE/DB_USERNAME/DB_PASSWORD (and DB_HOST,
# DB_PORT, which Cypht reads under the same names); Cypht's config/database.php
# reads DB_NAME/DB_USER/DB_PASS. Exported here for the CLI runs below, and again
# by the recipe's own `cypht-database-env` command in the entrypoint's shell so
# Apache inherits them -- see panelalpha.yaml.
if [ -z "${DB_DATABASE:-}" ] || [ -z "${DB_USERNAME:-}" ]; then
    echo "[cypht] DB_DATABASE/DB_USERNAME are not set; no database to install into" >&2
    exit 1
fi
DB_NAME="${DB_DATABASE}"
DB_USER="${DB_USERNAME}"
DB_PASS="${DB_PASSWORD:-}"
export DB_NAME DB_USER DB_PASS

# ---------------------------------------------------------------------------
# 2. Wait for the database.
#
# The engine prepends its own wait-for-mysql to this stage, so the first attempt
# normally succeeds. It is repeated because that probe answers as soon as the
# server accepts connections, and the account's database and user are created
# around the same moment: the failure it prevents is `Access denied` or
# `Unknown database`, once, at the start of a deploy with no retry above it.
say "waiting for ${DB_HOST:-127.0.0.1}"
php -r '
$dsn = sprintf("mysql:host=%s;port=%s;dbname=%s",
    getenv("DB_HOST"), getenv("DB_PORT") ?: "3306", getenv("DB_NAME"));
for ($i = 1; $i <= 45; $i++) {
    try {
        new PDO($dsn, getenv("DB_USER"), getenv("DB_PASS"),
            [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
        exit(0);
    } catch (Throwable $e) {
        if ($i === 45) {
            fwrite(STDERR, "[cypht] database never became reachable: ".$e->getMessage()."\n");
            exit(1);
        }
        sleep(2);
    }
}'
say "database reachable"

# ---------------------------------------------------------------------------
# 3. Schema, or the migrations since.
#
# An empty database gets database/mysql_schema.sql -- hm_user, hm_user_session,
# hm_user_settings, hm_login_attempts -- and a database that already holds it
# gets every migration after its recorded version. There is no web installer to
# leave open: this ref ships install.php.disabled, nothing routes to
# lib/web_installer.php, and scripts/create_config.php is a CLI wizard as well.
say "applying the schema"
php scripts/setup_database.php

# ---------------------------------------------------------------------------
# 4. The account the login form needs.
#
# Cypht has no registration: the only paths to an account are the CLI and the
# admin's own Accounts page, which needs a signed-in admin first. The engine
# generated this login once per project and keeps it (GET
# /projects/{name}/app-credentials); cypht-admin.php creates it with
# create_user_account(), the same function scripts/create_account.php calls, and
# that function returns "already exists" before writing anything -- so a password
# the owner has since changed is never reset.
if [ ! -f "${CREDS}" ]; then
    echo "[cypht] ${CREDS} is not there; the engine did not deliver a login" >&2
    exit 1
fi
CYPHT_ADMIN_USER="$(. "${CREDS}"; printf '%s' "${CYPHT_ADMIN_USER:-}")"
CYPHT_ADMIN_PASSWORD="$(. "${CREDS}"; printf '%s' "${CYPHT_ADMIN_PASSWORD:-}")"
if [ -z "${CYPHT_ADMIN_USER}" ] || [ -z "${CYPHT_ADMIN_PASSWORD}" ]; then
    echo "[cypht] ${CREDS} names no CYPHT_ADMIN_USER/CYPHT_ADMIN_PASSWORD" >&2
    exit 1
fi
export CYPHT_ADMIN_USER CYPHT_ADMIN_PASSWORD CYPHT_ADMIN_STORE="${PA_DATA}/admin.env"

say "creating the admin account if it is missing"
php panelalpha/cypht-admin.php
unset CYPHT_ADMIN_PASSWORD

# ---------------------------------------------------------------------------
# 5. The site/ compile.
#
# Upstream serves the output of scripts/config_gen.php, never the checkout:
# it writes site/index.php with the constants filled in (APP_PATH, a per-build
# CACHE_ID and SITE_ID, the JS/CSS hashes), compiles the enabled module sets into
# site/site.js and site/site.css, and copies every module's assets next to them.
# The engine's vhost serves PA_DOCROOT, which `docroot: site` points here.
# Regenerated on every deploy because ~/project is re-cloned and the module list
# can differ between refs.
say "building site/"
php scripts/config_gen.php

say "setup complete"
