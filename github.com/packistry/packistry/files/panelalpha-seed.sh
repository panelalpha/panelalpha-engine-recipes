#!/bin/sh
# Creates Packistry's first account from ~/.panelalpha/app-credentials.env and
# then exits. Runs as the image's CMD in a container with no published port,
# against the same packistry_data volume as the app, so the login exists before
# anyone can reach the login page.
set -eu
cd /var/www/html

# The two links setup.sh makes in the app service, repeated here so this
# container reads and writes the same database and package archives.
touch /data/database.sqlite
[ -e database/database.sqlite ] || ln -s /data/database.sqlite database/database.sqlite
mkdir -p /data/archives storage/app
[ -e storage/app/private ] || ln -s /data/archives storage/app/private

php artisan migrate --force --no-interaction

exec php /panelalpha-seed.php
