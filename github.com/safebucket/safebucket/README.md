# Safebucket (github.com/safebucket/safebucket)

File sharing platform: a Go API that serves its own web UI on :8080, with
uploads and downloads going directly between the browser and S3-compatible
storage through presigned URLs.

## Deploying

Nothing is required to start. The generated admin login is delivered to the
account as `~/.panelalpha/app-credentials.env` (the app service's `env_file`)
and returned by `GET /projects/{name}/app-credentials`:

- `APP__ADMIN_EMAIL` (fixed, `admin@safebucket.io`)
- `APP__ADMIN_PASSWORD` (generated once per project)

Sign in at `/auth/login`. The app re-applies this pair from its environment on
every start, so the published one always works; setting `APP__ADMIN_PASSWORD`
as a project environment variable replaces the generated value.

## What the recipe does

- `overrides/docker-compose.yml` follows upstream's `deployments/local/lite`:
  `ghcr.io/safebucket/safebucket:0.7.5` with SQLite, in-memory cache and
  events, filesystem notifier and activity log; `rustfs/rustfs:1.0.0` as the
  bucket, created with its CORS rule by a one-shot `amazon/aws-cli` job.
- The app's `APP__ADMIN_EMAIL` / `APP__ADMIN_PASSWORD` come from the engine's
  `~/.panelalpha/app-credentials.env`; `CreateAdminUser()` upserts that account
  at every start. That is the only way in: there is no sign-up route, no
  first-run form, and creating users or invites is admin-only.
- An nginx gateway (`files/panelalpha/safebucket-nginx.conf`) is the only
  published port: `/safebucket/` (the path-style presigned URLs, Host kept
  for the signature) goes to RustFS, everything else to the app, so the
  external S3 endpoint is the site's own address.
- `hooks/prepare.sh` generates the token and MFA secrets and the RustFS keys
  once into `~/.panelalpha/safebucket/`.
- App data (SQLite, notifications, activity) and objects are on named
  volumes.
