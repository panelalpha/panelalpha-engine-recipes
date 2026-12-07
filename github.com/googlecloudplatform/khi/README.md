# KHI (github.com/GoogleCloudPlatform/khi)

Kubernetes History Inspector: turns Kubernetes logs into timelines and a
topology view (Go server, embedded Angular UI).

## Deploying

No environment variables are needed. KHI has no login: anyone with the
site's address can use it. Upstream documents it as a local tool
(`docker run -p 127.0.0.1:8080:8080 …`).

Without Google Cloud credentials in the container, KHI can open logs
uploaded as files (kube-apiserver audit logs as JSON lines) and `.khi`
files, but cannot query Cloud Logging.

## What the recipe does

- `overrides/docker-compose.yml` runs
  `gcr.io/kubernetes-history-inspector/release:v0.62.1-slim` on port 8080,
  with `GOMEMLIMIT` lowered from the image's 10000MiB to 3000MiB and
  `KHI_ALLOWED_HOSTS=*`. Without it KHI answers 403 to any Host header other
  than localhost (its guard against DNS rebinding on a workstation), so the
  site's own domain was refused.
- Inspection results live in the container and are gone after a redeploy.
- The repository's Dockerfile is not built: it only packages. The release
  pipeline runs `npm ci` and `make build-web` (generated Go code in
  `pkg/generated`, the UI in `pkg/server/dist/browser`) before
  `docker build`, and `.dockerignore` keeps `web/` out of the context.
  Built from a clone it stops on
  `no required module provides package …/pkg/generated` and
  `pattern dist/browser: no matching files found`.
