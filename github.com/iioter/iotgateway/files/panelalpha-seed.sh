#!/bin/sh
# Gives the application's built-in admin the password the engine generates for
# this project, in the SQLite database the app keeps on the shared volume.
#
# Runs as a one-shot compose service (no published port) before the app starts,
# with /app/data mounted: on an empty volume Docker has just populated it with
# the image's own data/, so the shipped database is there. Idempotent —
#   - the password is set only while the admin still holds the default the
#     release ships (admin / iotgateway.net), so a password changed later is
#     never overwritten and the same deploy twice leaves the same login;
#   - a database that already holds the engine's password is reported and left
#     alone.
set -eu

: "${IOTGATEWAY_ADMIN_PASSWORD:?IOTGATEWAY_ADMIN_PASSWORD is missing}"

DB=/app/data/iotgateway.db
PRISTINE=/opt/iotgateway-seed/iotgateway.db
# MD5 of "iotgateway.net": what DataInit() (IoTGateway.DataAccess/DataContext.cs)
# and the release's data/iotgateway.db seed the admin with. WalkingTec.Mvvm
# stores an unsalted uppercase MD5 (Utils.GetMD5String).
SHIPPED=886D18F95E7AA621FACC1273CB612A69

if [ ! -s "$DB" ]; then
    cp "$PRISTINE" "$DB"
    echo "iotgateway: restored the shipped database into the empty volume"
fi

hash=$(printf '%s' "$IOTGATEWAY_ADMIN_PASSWORD" | md5sum | cut -d' ' -f1 | tr 'a-z' 'A-Z')
# The account the app ships; the recipe declares it as the credential's username.
itcode=${IOTGATEWAY_ADMIN_USERNAME:-admin}

current=$(sqlite3 "$DB" "select Password from FrameworkUsers where ITCode = '$itcode';")
if [ -z "$current" ]; then
    echo "iotgateway: no '$itcode' account in the database, leaving it alone" >&2
    exit 1
elif [ "$current" = "$hash" ]; then
    echo "iotgateway: '$itcode' already has the generated login"
elif [ "$current" != "$SHIPPED" ]; then
    echo "iotgateway: '$itcode' has a password that is not the shipped default, leaving it alone"
else
    sqlite3 "$DB" "update FrameworkUsers set Password = '$hash' where ITCode = '$itcode';"
    echo "iotgateway: '$itcode' now signs in with the generated password"
fi
