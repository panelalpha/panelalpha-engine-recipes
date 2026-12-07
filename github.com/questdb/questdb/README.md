# QuestDB (github.com/questdb/questdb)

Time-series database: a Java server with a Rust native library (`libquestdbr`).
Web console and REST API on `:9000` (the routed port), PostgreSQL wire on
`:8812` and InfluxDB line protocol on `:9009` inside the account.

## Deploying

Deploy as is, open the site and sign in to the web console with the login the
engine generates (`QDB_HTTP_USER`, default `admin`, and `QDB_HTTP_PASSWORD`):
read it with `GET /projects/{name}/app-credentials` (MCP
`app_credentials_get`). The same login is basic auth for the REST API
(`/exec`, `/imp`, `/exp`).

The first deploy builds QuestDB from source, so it is slow: about 20 minutes
on a 3-core test engine (Engine 2.4.0, build memory 2962 MB), 14 of them in
the Maven/Rust step. A redeploy of the same commit reuses the cached layers
(about 2 minutes).

## Why a recipe

Detection picks the java strategy (`pom.xml` at the root), whose
`mvn package` cannot build QuestDB:

- Between releases `core/pom.xml` pins the test-scoped `questdb-client` to a
  `-SNAPSHOT` that no Maven repository serves. Upstream builds it from the
  `java-questdb-client` submodule with `-P local-client` (CONTRIBUTING.md,
  "Developing with the Java ILP client"); its CI and `core/Dockerfile` add the
  profile themselves when the version is a snapshot. Without it:
  `Could not find artifact org.questdb:questdb-client:jar:<n>-SNAPSHOT`.
- The build needs JDK 25 and the Rust nightly pinned in
  `core/rust/qdbr/rust-toolchain.toml`; the java strategy's Maven image has
  neither.
- The root pom is `packaging: pom`, so there is no `target/*.jar` to start.
  The server runs as a module (`-m io.questdb/io.questdb.ServerMain`).

## What the recipe does

- Builds upstream's own `core/Dockerfile` from the repository root (the
  context its `COPY` lines expect), last stage `questdb`: the runtime that
  `build-binaries` produces, started by `core/docker-entrypoint.sh`.
- `credentials` makes the engine generate `QDB_HTTP_USER` and
  `QDB_HTTP_PASSWORD`; `overrides/docker-compose.override.yml` reads them from
  `~/.panelalpha/app-credentials.env`. QuestDB maps `QDB_<KEY>` to its
  `server.conf` keys, so they set `http.user` and `http.password`. Without
  them the open-source console has no login at all.
- `/var/lib/questdb` (database, `conf/`, WAL) is on the named volume
  `questdb-data`, so a redeploy keeps the data.
- `container_name: questdb` makes a redeploy replace the server in place.
  QuestDB holds an exclusive lock on its database directory
  (`db/tables.d.lock`), so the zero-downtime copy the engine would start beside
  the running server dies with `cannot lock table name registry file` and the
  redeploy fails (the old version keeps serving). A named container exists
  only once, and the engine then redeploys in place: one writer, a restart of
  about 30 s.

## Not configured

The PostgreSQL wire port keeps QuestDB's default login (`admin` / `quest`).
It is not published outside the account; set `QDB_PG_USER` and
`QDB_PG_PASSWORD` in the project's environment before you publish `:8812`.
