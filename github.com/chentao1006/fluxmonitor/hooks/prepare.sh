#!/bin/bash
# Runs in the account shell after the clone (overrides/ and files/ already in
# place) and before the build and `docker compose up`, every deploy.
#
# Flux Monitor keeps its accounts in config.json and has no sign-up at all, so
# the only way in is a user written before the app starts. The login is the
# engine's (`credentials:` in panelalpha.yaml), delivered to
# ~/.panelalpha/app-credentials.env before this hook runs. Both files live in
# ~/.panelalpha/fluxmonitor because ~/project is emptied on every deploy, and
# each is written once only: an existing config.json belongs to whoever changed
# the password in Settings, and a regenerated JWT_SECRET would log them out.
set -eu

cd ~/project

STORE_DIR="${HOME}/.panelalpha/fluxmonitor"
APP_ENV="${STORE_DIR}/app.env"
CONFIG="${STORE_DIR}/config.json"

say() { echo "[fluxmonitor] $*" >&2; }

# The generated values: FLUX_ADMIN_USERNAME and FLUX_ADMIN_PASSWORD.
. "${HOME}/.panelalpha/app-credentials.env"
: "${FLUX_ADMIN_USERNAME:?app-credentials.env has no FLUX_ADMIN_USERNAME}"
: "${FLUX_ADMIN_PASSWORD:?app-credentials.env has no FLUX_ADMIN_PASSWORD}"

mkdir -p "${STORE_DIR}"
chmod 700 "${HOME}/.panelalpha" "${STORE_DIR}"

if [ ! -s "${APP_ENV}" ]; then
    # src/lib/auth.ts signs session cookies with JWT_SECRET and falls back to a
    # constant in the source when it is unset, so every deployment would share
    # one signing key. Hex only: it is read back from an unquoted env file.
    (
        umask 077
        printf 'JWT_SECRET=%s\n' "$(openssl rand -hex 32)" > "${APP_ENV}"
    )
    say "wrote a JWT secret to ${APP_ENV}"
else
    say "keeping the JWT secret in ${APP_ENV}"
fi

if [ ! -s "${CONFIG}" ]; then
    # config.json's `users` is the whole account list (src/lib/config.ts,
    # src/app/api/auth/login/route.ts). Feature keys are omitted on purpose:
    # the app fills them from the checkout's config.example.json. Escaped so a
    # username or password set through the project's env_vars cannot break the
    # JSON.
    json() { printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g'; }
    (
        umask 077
        cat > "${CONFIG}.new" <<EOF
{
  "users": [
    {
      "username": "$(json "${FLUX_ADMIN_USERNAME}")",
      "password": "$(json "${FLUX_ADMIN_PASSWORD}")"
    }
  ],
  "ai": {
    "url": "https://api.openai.com/v1",
    "key": "",
    "model": "gpt-4o-mini"
  },
  "features": {}
}
EOF
        mv "${CONFIG}.new" "${CONFIG}"
    )
    say "wrote the generated login to ${CONFIG}"
else
    say "keeping the existing ${CONFIG}"
fi

chmod 600 "${APP_ENV}" "${CONFIG}"
