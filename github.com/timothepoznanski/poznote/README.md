# Poznote (github.com/timothepoznanski/poznote)

Self-hosted note-taking app: PHP-FPM + nginx in one image, SQLite and
attachments under `/var/www/html/data`, plus an optional MCP server for AI
clients.

## Why a recipe

The repository's `docker-compose.yml` publishes the web server as
`"${HTTP_WEB_PORT}:80"` (the value is only in `.env.template`) and the MCP
sidecar as `"127.0.0.1:${POZNOTE_MCP_PORT:-8045}:8045"`. The engine cannot
resolve the first and drops the loopback host from the second, so it routed the
domain to the MCP sidecar (HTTP 404). Its `./data` bind mount would also be
wiped with `~/project` on every redeploy.

Poznote also has no way for a visitor to get an account: no sign-up, no
first-run form, and a fresh install ships one administrator,
`admin_change_me`, with no password hash, which answers to the password
hardcoded in `auth.php` (`admin`) until somebody signs in and changes it. The
README's "Default account" says passwords are managed only through the UI; no
environment variable creates the first one.

## What the recipe does

`overrides/docker-compose.yml` replaces the compose file with the same two
services and settings, except:

- images pinned to the current release, `6.100.0` (upstream uses `:6`);
- the web server published on `8040:80` (upstream's default port), the only
  published port;
- `mcp-server` not published (upstream keeps it on localhost); it still reaches
  the web server on the compose network;
- `/var/www/html/data` on the named volume `poznote-data` (kept across
  redeploys), mounted read-only into `mcp-server` as upstream does;
- a one-shot `seed` service runs the image's PHP CLI against that volume
  before the web server starts, so it has no published port and the instance
  never answers with the shipped default login;
- a one-shot `first-login` service signs in with the generated login over the
  app's own API and marks the first-run startup guide done, so a visitor lands
  on the notes instead of `/welcome.php`; `ready` keeps `compose up` waiting.

`files/panelalpha-seed.php` uses Poznote's own bootstrap and password path:
`users/db_master.php` creates `master.db`, its schema and the default profile,
`updateUserProfile()` renames the profile, and `setUserPasswordHash()` stores
the bcrypt hash the login form verifies. It only changes the untouched profile:
once a username or a password has been set, a redeploy does nothing, so a
password the owner changes later is never overwritten.

`files/panelalpha-first-login.php` uses `GET /api/v1/users/me` (which creates
and bootstraps the account database) and
`PUT /api/v1/settings/welcome_setup` — the call `js/welcome-page.js` makes when
the guide is submitted — so nothing about the guide is reproduced here.

`credentials:` in `panelalpha.yaml` declares the username and password the
engine generates and writes to `~/.panelalpha/app-credentials.env` before the
seed runs. They are returned by `GET /projects/{name}/app-credentials` and sign
in at `/login.php`.

Optional settings from `.env.template` (OIDC, `POZNOTE_SETTINGS_PASSWORD`, ...)
go in the project's environment variables.
