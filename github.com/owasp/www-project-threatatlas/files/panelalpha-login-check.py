"""Proves the generated login answers ThreatAtlas' own POST /api/auth/login.

Runs in the seed container against the app that seed.sh started on a private
port, before the frontend publishes anything.
"""

import json
import os
import sys
import urllib.error
import urllib.request

email = (os.environ.get("THREATATLAS_ADMIN_EMAIL") or "").strip()
password = os.environ.get("THREATATLAS_ADMIN_PASSWORD") or ""

request = urllib.request.Request(
    "http://127.0.0.1:8010/api/auth/login",
    data=json.dumps({"email": email, "password": password}).encode("utf-8"),
    headers={"Content-Type": "application/json"},
    method="POST",
)
try:
    with urllib.request.urlopen(request, timeout=30) as response:
        body = json.loads(response.read().decode("utf-8"))
except urllib.error.HTTPError as error:
    print(f"threatatlas: /api/auth/login answered {error.code}: {error.read()[:300]!r}", file=sys.stderr)
    sys.exit(1)
except Exception as error:  # noqa: BLE001 - any failure here is a failed seed
    print(f"threatatlas: /api/auth/login failed: {error}", file=sys.stderr)
    sys.exit(1)

if not body.get("access_token"):
    print(f"threatatlas: /api/auth/login answered without an access token: {body}", file=sys.stderr)
    sys.exit(1)

print(f"threatatlas: {email} signs in through /api/auth/login", file=sys.stderr)
