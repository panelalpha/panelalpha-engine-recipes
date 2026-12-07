#!/bin/sh
# One-shot: the InfluxDB setup (user, org `solectrus`, bucket `solectrus`, the
# admin token the app reads with). The image's own DOCKER_INFLUXDB_INIT_MODE
# asks /api/v2/setup as soon as the first ping answers, which can be before the
# metadata migrations are done, gets a 503 and wipes the data directory; this
# asks again until InfluxDB answers.
set -e
: "${INFLUX_HOST:?}" "${INFLUX_TOKEN:?}" "${INFLUX_ADMIN_PASSWORD:?}"

i=0
while :; do
    if out=$(influx setup --force --host "${INFLUX_HOST}" --username admin \
        --password "${INFLUX_ADMIN_PASSWORD}" --token "${INFLUX_TOKEN}" \
        --org solectrus --bucket solectrus --retention 0 2>&1); then
        echo "[influx-setup] InfluxDB is set up"
        exit 0
    fi
    case "${out}" in
        *"already been set up"*) echo "[influx-setup] InfluxDB was set up before"; exit 0 ;;
    esac
    i=$((i + 1))
    if [ "${i}" -ge 90 ]; then
        echo "[influx-setup] InfluxDB did not accept the setup: ${out}" >&2
        exit 1
    fi
    sleep 2
done
