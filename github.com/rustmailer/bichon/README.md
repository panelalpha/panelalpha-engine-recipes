# Bichon (github.com/rustmailer/bichon)

Email archiving server (Rust): pulls mail from IMAP accounts, indexes it with
Tantivy and serves a web UI and REST API. No external database.

## Deploying

Nothing to set. Open the site, sign in at `/sign-in` with the login under
`GET /projects/{name}/app-credentials` (also `~/.panelalpha/app-credentials.env`
and `pae`'s app-credentials output): username `admin` and the password the
engine generated for this project. Change it under Settings -> Profile and the
seed leaves the new one alone. The embedded SMTP receiver stays off (upstream
default).

## What the recipe does

- `overrides/docker-compose.yml` runs `rustmailer/bichon:2.0.3` on port 15630
  with `/data` (metadata DB, index, mail blobs) on the named volume
  `bichon-data`, kept across redeploys. `ready` makes `compose up -d` wait for
  `/api/status`. The repository's `docker/Dockerfile` copies CI-built binaries,
  and a plain `cargo build` needs pnpm for the web UI (`crates/server/build.rs`).
- `hooks/prepare.sh` generates `BICHON_ENCRYPT_PASSWORD` once into
  `~/.panelalpha/bichon/app.env` (0600). The server refuses to start without
  it, and it encrypts stored IMAP passwords and OAuth tokens, so it must never
  change: a new value makes every stored credential unreadable.
- `files/panelalpha-seed.sh` runs as the one-shot `seed` service, after `app`
  answers, with no published port. Bichon has no sign-up and creates nothing in
  the browser: it ships one administrator (`admin`) whose password is the
  published default `admin@bichon` (`DEFAULT_ADMIN_PASSWORD` in
  `crates/core/src/users/mod.rs`). The seed signs in with that default through
  `POST /api/login` and sets the engine's generated password with
  `POST /api/v1/users/100000000000000` (`DEFAULT_ADMIN_USER_ID`).
  It is idempotent: the generated password is tried first, so a redeploy
  changes nothing, and a password changed in the app afterwards makes the seed
  leave the account alone. `ready` waits for the seed, so a deploy is only
  reported once the login works.
