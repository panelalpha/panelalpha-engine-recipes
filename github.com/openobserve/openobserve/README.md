# OpenObserve (github.com/openobserve/openobserve)

Observability platform for logs, metrics and traces: one Rust server with an
embedded web UI on port 5080, data on local disk.

## Deploying

Nothing to set. Open the site and sign in with the login from
`GET /projects/{name}/app-credentials` (MCP `app_credentials_get`):
`admin@example.com` and a generated password. Send data to the site's address
with that login, e.g. `https://<domain>/api/default/<stream>/_json`.

## What the recipe does

- `overrides/docker-compose.yml` runs `public.ecr.aws/zinclabs/openobserve:v0.92.2`
  as a single local-mode node (`ZO_LOCAL_MODE`, disk storage, no etcd, NATS
  or S3) with `/data` on the named volume `data`, kept across redeploys.
  `ready` makes `compose up -d` wait for `/healthz`; the image is distroless,
  so the probe runs from a curl container.
- The root user comes from the engine's `credentials:` (`ZO_ROOT_USER_EMAIL`,
  `ZO_ROOT_USER_PASSWORD`). OpenObserve creates it on the first start only.
- 2 GB memory, upstream's Kubernetes example; OpenObserve sizes its caches
  from the container's cgroup limit.

## Why not build it

The repository's own image is built in CI: `npm run build` for `web/dist`,
then `cargo build --profile release-prod` (thin LTO) of about 1.5 million
lines of Rust. The Rust recipe's `cargo build --release` ran the engine's
8 GB build container out of memory in `rustc` (crates `infra`, `search`) on a
12-core host, and when memory held, passed the 60-minute step limit.
