#!/bin/bash
# The login is the engine's (`credentials:` in panelalpha.yaml), written to
# ~/.panelalpha/app-credentials.env before this hook runs; the app service
# reads it as its env_file. This hook supplies the one secret the app reads
# that is not a login -- Flask's SECRET_KEY, which the app otherwise takes from
# a fresh random value on every start -- into ~/.panelalpha/fractalcore/env
# (0600), outside the checkout, which every deploy empties. Generated once and
# kept: a value that changed on every deploy would be no more stable than the
# fallback the app already has.
set -e
mkdir -p ~/.panelalpha/fractalcore
if [ ! -s ~/.panelalpha/fractalcore/env ]; then
  umask 077
  printf 'SECRET_KEY=%s\n' "$(head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n')" \
    > ~/.panelalpha/fractalcore/env
fi
chmod 600 ~/.panelalpha/fractalcore/env
