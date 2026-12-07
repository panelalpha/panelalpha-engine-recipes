#!/usr/bin/env python3
"""Create the first administrator through Agentic Resource Registry's own
first-run endpoint (POST /api/v1/auth/init), with the login the engine generated.

Runs in a private one-shot container (no published port) after the API reports
ready, before the load balancer publishes its port. Idempotent in the way that
matters: the endpoint refuses to create a second account, and this script treats
that refusal as success, so a redeploy never touches an account or a password the
owner changed later.
"""

import json
import os
import sys
import time
import urllib.error
import urllib.request

BASE = os.environ.get("OBSERVAL_API_URL", "http://observal-api:8000")
EMAIL = os.environ.get("OBSERVAL_ADMIN_EMAIL", "")
PASSWORD = os.environ.get("OBSERVAL_ADMIN_PASSWORD", "")
# The app derives a username from the e-mail unless one is given; this one is
# what the sign-in page's "Email or username" field accepts either way.
NAME = "PanelAlpha admin"

READY_TIMEOUT = 600


def call(path, payload=None, timeout=15):
    """(status, parsed body) for a JSON request; HTTP errors come back, not raise."""
    data = None if payload is None else json.dumps(payload).encode()
    request = urllib.request.Request(
        BASE + path,
        data=data,
        headers={"Content-Type": "application/json", "Accept": "application/json"},
        method="POST" if data is not None else "GET",
    )
    try:
        with urllib.request.urlopen(request, timeout=timeout) as response:
            return response.status, json.loads(response.read() or b"{}")
    except urllib.error.HTTPError as error:
        body = error.read().decode("utf-8", "replace")
        try:
            return error.code, json.loads(body or "{}")
        except ValueError:
            return error.code, {"detail": body}


def detail(body):
    return str(body.get("detail") or body)[:300]


def fail(message):
    print("observal: " + message, file=sys.stderr)
    sys.exit(1)


if not EMAIL or not PASSWORD:
    fail("OBSERVAL_ADMIN_EMAIL / OBSERVAL_ADMIN_PASSWORD are missing from app-credentials.env")

# /readyz answers 503 until PostgreSQL is reachable, and carries whether any
# account exists yet. Compose already waits for the API's healthcheck; this is
# for the case where it flaps right after.
deadline = time.time() + READY_TIMEOUT
ready = None
while time.time() < deadline:
    try:
        status, body = call("/readyz")
        if status == 200:
            ready = body
            break
    except Exception:  # noqa: BLE001 - still starting
        pass
    time.sleep(3)

if ready is None:
    fail("the API did not report ready within %ds" % READY_TIMEOUT)

if ready.get("initialized"):
    print("observal: an account already exists; leaving it alone")
    sys.exit(0)

status, body = call(
    "/api/v1/auth/init",
    {"email": EMAIL, "name": NAME, "password": PASSWORD},
)

if status == 200:
    print("observal: created the first administrator %s" % EMAIL)
elif status == 400 and "initialized" in detail(body).lower():
    # Another process won the race between /readyz and this call; the account
    # that exists is not ours to change.
    print("observal: an account already exists; leaving it alone")
    sys.exit(0)
else:
    fail("POST /api/v1/auth/init answered %d: %s" % (status, detail(body)))

# Prove the generated login works while the port is still closed. Only on a
# fresh creation: on a later deploy the owner may have changed the password.
status, body = call("/api/v1/auth/login", {"email": EMAIL, "password": PASSWORD})
if status != 200:
    fail("the new account does not sign in (POST /api/v1/auth/login answered %d: %s)" % (status, detail(body)))

print("observal: the generated login signs in; the load balancer opens next")
