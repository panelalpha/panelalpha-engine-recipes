#!/bin/sh
# ffmpeg web gui takes one shared password and only as a bcrypt hash: config.php
# `password_hash`, FFMPEG_GUI_PASSWORD_HASH, or the file FFMPEG_GUI_PASSWORD_HASH_FILE
# names. It has no CLI, API, env or first-run form that takes the plaintext --
# src/views/setup.php only tells an operator to paste a hash into
# config.local.php -- so the engine-generated login is hashed here, with the
# application's own password_hash(), as the container starts.
#
# FFMPEG_GUI_PASSWORD comes from ~/.panelalpha/app-credentials.env, which compose
# reads through the service's env_file:. The plaintext never reaches the image,
# a command line, or the image's config.local.php, and the hash is not written
# anywhere the app keeps: a redeploy re-runs this against the stored password, so
# what /projects/{name}/app-credentials reports is what this page accepts.
set -eu

: "${FFMPEG_GUI_PASSWORD:?app-credentials.env did not supply FFMPEG_GUI_PASSWORD}"

FFMPEG_GUI_PASSWORD_HASH="$(php -r 'echo password_hash(getenv("FFMPEG_GUI_PASSWORD"), PASSWORD_DEFAULT);')"
case "$FFMPEG_GUI_PASSWORD_HASH" in
	'$2y$'*) ;;
	*) echo "panelalpha: password_hash() returned no bcrypt hash" >&2; exit 1 ;;
esac
export FFMPEG_GUI_PASSWORD_HASH
unset FFMPEG_GUI_PASSWORD

# The image's own CMD, so Apache (mod_php, in the foreground) starts exactly as
# php:8.4-apache starts it.
exec apache2-foreground
