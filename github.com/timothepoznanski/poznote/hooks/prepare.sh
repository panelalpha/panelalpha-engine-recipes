#!/bin/bash
# The login is the engine's now (`credentials:` in panelalpha.yaml), written to
# ~/.panelalpha/app-credentials.env before this hook runs. The two one-shot
# seed services read that file: `seed` creates the administrator before the web
# server starts, `first-login` closes the startup guide after it.
set -e
cd ~/project

chmod +r panelalpha-seed.php panelalpha-first-login.php
