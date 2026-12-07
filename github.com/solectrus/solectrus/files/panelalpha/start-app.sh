#!/bin/sh
# The app's start: the image's own entrypoint (waits for Redis, InfluxDB and
# PostgreSQL, runs db:prepare, refuses root), with the bucket and installation
# date of the demo data unless SOLECTRUS_DEMO_DATA=false.
set -e
if [ "${SOLECTRUS_DEMO_DATA:-true}" != "false" ]; then
    export INFLUX_BUCKET=demo
    export INSTALLATION_DATE="${DEMO_INSTALLATION_DATE}"
fi
exec docker/entrypoint.sh ./bin/rails server
