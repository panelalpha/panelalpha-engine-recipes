#!/bin/sh
# Demo data for SOLECTRUS, which shows only what collectors write to InfluxDB
# and ships no demo mode. Runs in the influxdb image (influx CLI + busybox awk).
#
# It writes a made-up 10 kWp system (PV, house, a 10 kWh battery, grid,
# outdoor temperature, forecasts) into its own bucket `demo`, never into the
# bucket real collectors use: the days since DEMO_START_EPOCH at 5-minute steps
# first, then the current values every 10 s, and the forecast of the next three
# days every hour. /state keeps where it stopped, so a restart fills the gap.
#
# SOLECTRUS_DEMO_DATA=false (a project env var) turns it off; the app then
# reads the bucket `solectrus`.
set -e

if [ "${SOLECTRUS_DEMO_DATA:-true}" = "false" ]; then
    echo "[demo] SOLECTRUS_DEMO_DATA=false: no demo data"
    touch /tmp/ready
    exec sleep 2147483647
fi

: "${INFLUX_HOST:?}" "${INFLUX_TOKEN:?}" "${INFLUX_ORG:?}" "${DEMO_START_EPOCH:?}"
BUCKET="${DEMO_BUCKET:-demo}"
export INFLUX_HOST INFLUX_TOKEN INFLUX_ORG

until influx ping >/dev/null 2>&1; do
    echo "[demo] waiting for InfluxDB ..."
    sleep 2
done

if ! influx bucket list --name "${BUCKET}" >/dev/null 2>&1; then
    influx bucket create --name "${BUCKET}" --retention 0 >/dev/null
    echo "[demo] created the bucket ${BUCKET}"
fi

mkdir -p /state
echo "[demo] writing demo data into the bucket ${BUCKET}"

exec awk -v bucket="${BUCKET}" -v start="${DEMO_START_EPOCH}" '
function frac(v) { v = v - int(v); return v < 0 ? v + 1 : v }
function hash(x) { return frac(sin(x * 12.9898 + 78.233) * 43758.5453) }
function now(   t, c) { c = "date +%s"; c | getline t; close(c); return t + 0 }
function min(a, b) { return a < b ? a : b }
function max(a, b) { return a > b ? a : b }

# Seasonal angle: cos() is 1 at the summer solstice.
function season(t) { return 2 * PI * ((t / 86400) % 365.2425 - 172) / 365.2425 }

# How much of a clear sky a day gets: some grey days, mostly fair ones.
function cloud(d,   c) {
    c = hash(d)
    return c < 0.25 ? 0.12 + c : 0.55 + 0.45 * hash(d + 0.5)
}

# Clear-sky PV power (W) of a 10 kWp roof in central Europe.
function clearsky(t,   a, half, h, x) {
    a = season(t)
    half = 6 + 2.2 * cos(a)
    h = (t % 86400) / 3600
    x = (h - (11.3 - half)) / (2 * half)
    if (x <= 0 || x >= 1) return 0
    return 9500 * (0.62 + 0.38 * cos(a)) * exp(1.3 * log(sin(PI * x)))
}

function temperature(t,   a, h, d) {
    a = season(t)
    h = (t % 86400) / 3600
    d = int(t / 86400)
    return 9.5 + 8.5 * cos(2 * PI * ((t / 86400) % 365.2425 - 200) / 365.2425) \
        + (3 + 2 * cos(a)) * sin(2 * PI * (h - 9) / 24) + 4 * (hash(d + 0.25) - 0.5)
}

function bump(h, from, to) { return (h > from && h < to) ? sin(PI * (h - from) / (to - from)) : 0 }

# One measurement at t, dt seconds after the last one; soc carries on.
function emit(t, dt, live,   d, c, n, pv, h, house, surplus, room, avail, ch, dis, exp_, imp) {
    d = int(t / 86400)
    c = cloud(d)
    n = hash(int(t / 300) + 0.125)
    pv = clearsky(t) * c * (c < 0.6 ? 0.6 + 0.4 * n : 0.93 + 0.07 * n)

    h = (t % 86400) / 3600
    house = 280 + 160 * hash(int(t / 600) + 0.375) + 900 * bump(h, 5, 7.5) + 1300 * bump(h, 16, 20.5)
    if (hash(int(t / 900) + 0.625) > 0.93) house += 1800

    surplus = pv - house
    ch = 0; dis = 0; exp_ = 0; imp = 0
    if (surplus > 0) {
        room = max((95 - soc) / 100 * 10000 * 3600 / dt, 0)
        ch = min(min(surplus, 4500), room)
        exp_ = surplus - ch
    } else {
        avail = max((soc - 8) / 100 * 10000 * 3600 / dt, 0)
        dis = min(min(-surplus, 4500), avail)
        imp = -surplus - dis
    }
    soc += (ch * 0.95 - dis / 0.95) * dt / 3600 / 10000 * 100
    soc = max(min(soc, 100), 0)

    printf "inverter power=%.1f %d\n", pv, t | w
    printf "house power=%.1f %d\n", house, t | w
    printf "grid import_power=%.1f,export_power=%.1f %d\n", imp, exp_, t | w
    printf "battery charging_power=%.1f,discharging_power=%.1f,soc=%.1f %d\n", ch, dis, soc, t | w
    printf "case temperature=%.1f %d\n", 21 + (ch + dis) / 450, t | w
    printf "outdoor temperature=%.1f %d\n", temperature(t), t | w
    # The past days get their forecast too; the next days come from future().
    if (!live) forecast(t)
}

function forecast(t,   cs) {
    cs = clearsky(t)
    printf "inverter_forecast power=%.1f %d\n", cs * cloud(int(t / 86400)), t | w
    printf "inverter_forecast_clearsky power=%.1f %d\n", cs, t | w
    printf "outdoor_forecast temperature=%.1f %d\n", temperature(t), t | w
}

function save(t) {
    printf "%d\n", t > "/state/last"; close("/state/last")
    printf "%.3f\n", soc > "/state/soc"; close("/state/soc")
}

function future(t,   f) {
    for (f = t - t % 900 + 900; f <= t + 3 * 86400; f += 900) forecast(f)
    close(w)
}

BEGIN {
    PI = 3.14159265358979
    w = "influx write --bucket " bucket " --precision s --format lp"
    last = 0; soc = 50
    if ((getline line < "/state/last") > 0) last = line + 0
    close("/state/last")
    if ((getline line < "/state/soc") > 0) soc = line + 0
    close("/state/soc")
    if (last < start) last = start - start % 300

    t1 = now(); count = 0
    for (t = last + 300; t <= t1; t += 300) {
        emit(t, 300, 0); last = t
        if (++count % 2000 == 0) { close(w); save(last) }
    }
    close(w); save(last)
    printf "[demo] wrote %d past measurements\n", count
    future(t1); lastfc = t1
    system("touch /tmp/ready")

    while (1) {
        system("sleep 10")
        t = now()
        if (t <= last) continue
        emit(t, min(t - last, 300), 1); close(w)
        last = t; save(last)
        if (t - lastfc >= 3600) { future(t); lastfc = t }
    }
}'
