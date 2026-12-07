# Sync-in (github.com/Sync-in/server)

File storage, sync and sharing with real-time collaboration: the released
`syncin/server` image (NestJS + Angular on :8080) with MariaDB, following
upstream's `docker/docker-compose.yaml`.

## Deploying

No variable is required. Sync-in has no registration page, so on a fresh
account the login page is the only screen and no account exists to sign in
with. The engine generates the first administrator (`credentials:` in
`panelalpha.yaml`): login `admin`, a 24-character password, written on every
deploy to `~/.panelalpha/app-credentials.env`, which the app service reads as
`INIT_ADMIN_LOGIN` / `INIT_ADMIN_PASSWORD`; the recipe sets `INIT_ADMIN` so the
image's init script runs upstream's `create-user.js`. Upstream creates the
admin once, when the database has not been initialised yet, and skips an
account that already exists, so a redeploy never overwrites a changed password.
The login and its URL (`/#/auth/login`) are returned by
`GET /projects/{name}/app-credentials` and shown on the project page.

Set `INIT_ADMIN_LOGIN` or `INIT_ADMIN_PASSWORD` as project env vars to choose
the login before the first deploy; an env var wins over the generated value.
Further users are created by an administrator under Administration > Users.

Mail: `SYNCIN_MAIL_HOST`, `SYNCIN_MAIL_PORT`, `SYNCIN_MAIL_SENDER`,
`SYNCIN_MAIL_AUTH_USER`, `SYNCIN_MAIL_AUTH_PASS`, `SYNCIN_MAIL_SECURE`.

## What the recipe does

- `overrides/docker-compose.yml` replaces the repository's development setup
  (the root Dockerfile's monorepo build is OOM-killed at 2500 MB) with
  upstream's compose: image pinned to `2.5.2`, `mariadb:11.8`, and the
  configuration as `SYNCIN_*` env vars instead of a bind-mounted
  `environment.yaml`; `SYNCIN_SERVER_PUBLICURL` is the site's address. The
  optional OnlyOffice / Collabora / draw.io sidecars are left out. The app
  service reads `~/.panelalpha/app-credentials.env` and sets `INIT_ADMIN=true`,
  so the image's init script creates the generated administrator on the first
  start of a new database.
- `hooks/prepare.sh` writes the JWT access/refresh secrets, the MFA encryption
  key and the MariaDB root password once into `~/.panelalpha/sync-in/`.
- A `ready` service waits for the image's own readiness check (`/healthz/ready`).
- Data: named volumes `data` (users' files) and `mariadb_data`.
