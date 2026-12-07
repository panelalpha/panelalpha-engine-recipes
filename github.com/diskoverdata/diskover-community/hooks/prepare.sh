#!/bin/bash
# The login is the engine's now (`credentials:` in panelalpha.yaml), written to
# ~/.panelalpha/app-credentials.env before this hook runs; `seed` and `ready`
# read it through env_file. Both scripts are bind-mounted read-only into
# containers that run as root, but the account writes them, so make them
# readable either way.
set -e
cd ~/project

chmod 644 panelalpha-seed.php panelalpha-verify.php
