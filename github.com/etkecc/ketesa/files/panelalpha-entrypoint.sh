#!/bin/sh
# Ketesa is served from one origin, and that origin is also the homeserver the
# browser talks to. config.json is what fixes it: a single restrictBaseUrl
# removes the homeserver field from the login form, so the visitor (and any
# automated sign-in) only has to type the username and password the engine
# generated.
set -eu
: "${PA_PUBLIC_URL:?missing}"
root=/usr/share/nginx/html
url="${PA_PUBLIC_URL%/}"

printf '{"restrictBaseUrl":["%s"]}\n' "$url" > "$root/config.json"

# Restricting a URL still resolves it through /.well-known/matrix/client, so
# serve what the homeserver has no delegation to publish.
mkdir -p "$root/.well-known/matrix"
printf '{"m.homeserver":{"base_url":"%s"}}\n' "$url" > "$root/.well-known/matrix/client"

exec nginx -g 'daemon off;'
