# SOLECTRUS (github.com/solectrus/solectrus)

Photovoltaic dashboard (Rails 8, Ruby 4): generation, consumption, battery
and grid from InfluxDB, settings and summaries in PostgreSQL, Redis as cache.

## Why a recipe

The repository has a Dockerfile (on ledermann/rails-base-*), a
`Procfile.dev` and no compose file. A plain deploy runs it as a bare Rails app
with no database beside it; the release step fails with
`ActiveRecord::DatabaseConnectionError: There is an issue connecting to your
database with your username/password, username: postgres`. Even with a
database it would show nothing: SOLECTRUS only reads what collectors (hardware
adapters such as senec-collector or mqtt-collector) write to InfluxDB, and it
ships no demo mode or seed data.

## What the recipe does

- `overrides/docker-compose.yml`: upstream's hosting stack
  (solectrus/hosting, `guide/external-server`) without watchtower and the
  forecast collector, on `ghcr.io/solectrus/solectrus:1.3.6` (current
  release), `postgres:18.7-alpine`, `redis:7.4.12-alpine` and
  `influxdb:2.10.1-alpine`, each on a named volume. Only the app publishes a
  port (3000). `FORCE_SSL=true` (assume_ssl behind the engine's TLS),
  `APP_HOST=${PA_PUBLIC_HOST}`.
- `influxdb-setup` (`files/panelalpha/influx-setup.sh`): one-shot `influx
  setup` (org and bucket `solectrus`, the generated admin token), asked again
  until it is taken. The image's own `DOCKER_INFLUXDB_INIT_MODE=setup` asks
  right after the first ping; on Engine #4 that got `503 Service Unavailable`
  while the metadata migrations still ran, and the entrypoint then wiped the
  data directory and looped until the healthcheck gave up.
- `demo-data` (`files/panelalpha/demo-data.sh`, the influxdb image's CLI and
  busybox awk): a made-up 10 kWp roof with a 10 kWh battery, house load, grid
  import/export, outdoor and battery temperature and PV/temperature forecasts,
  into its own bucket `demo`. The 60 days before the first deploy at 5-minute
  steps (about 17,000 steps, a few seconds), then live values every 10 s and
  the next three days' forecast every hour. `/state` (volume `demo-state`)
  keeps where it stopped, so a restart fills the gap. The app waits for it, so
  the first visit already has the charts filled.
- `files/panelalpha/start-app.sh`: the image's entrypoint (waits for the
  services, `db:prepare`), with `INFLUX_BUCKET=demo` and `INSTALLATION_DATE`
  set to the first day of the demo data unless `SOLECTRUS_DEMO_DATA=false`.
- `hooks/prepare.sh`: SECRET_KEY_BASE, the PostgreSQL password, the InfluxDB
  password and token, and the demo start date, generated once into
  `~/.panelalpha/solectrus/` (0600).
- `credentials:` ADMIN_PASSWORD (engine-generated, in
  `~/.panelalpha/app-credentials.env`), login at `/login`; the username is
  always `admin` (ADMIN_USERNAME is only there so the login API names it).
- The sensors mapped are the ones the demo writes; each `INFLUX_SENSOR_*` can
  be changed with a project env var.

## Real data

Set the project env var `SOLECTRUS_DEMO_DATA=false`: the demo service stops
writing and the app reads the bucket `solectrus`, which the demo never
touched. Collectors then need to reach InfluxDB, which this stack does not
publish; add them as services of the stack. Summaries already built from the
demo data are reset from the admin's settings.

## First visit

The dashboard (public, as upstream's) on "Now", with the demo data live.
Settings need the admin login. A fresh install shows upstream's trial banner
and later asks to register at solectrus.de; nothing is enforced before
upstream's update server sets a deadline.

Bumping: change the image tag (`ghcr.io/solectrus/solectrus:<version>`); the
entrypoint migrates on start.
