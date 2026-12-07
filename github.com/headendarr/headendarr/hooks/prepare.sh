#!/bin/bash
# After the clone, before `docker compose up`. The admin login is the engine's
# (`credentials:` in panelalpha.yaml), written to ~/.panelalpha/app-credentials.env
# before this hook runs; the seed service reads it, nothing to generate here.
set -e
cd ~/project

chmod +r panelalpha-seed.sh
echo "[panelalpha] headendarr: prepare complete" >&2
