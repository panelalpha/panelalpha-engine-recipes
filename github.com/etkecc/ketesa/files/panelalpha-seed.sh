#!/bin/sh
# Registers the engine's admin on the homeserver beside the client.
#
# Synapse's own registration is closed, as upstream ships it, and nothing here
# opens it: the account is made with register_new_matrix_user, which signs the
# request with the registration_shared_secret in the generated homeserver.yaml.
# --exists-ok makes that a no-op for a name that is taken, so a redeploy keeps
# the account it made and a password the owner changed later is not reset.
set -eu
: "${KETESA_ADMIN_USERNAME:?missing}" "${KETESA_ADMIN_PASSWORD:?missing}"
BASE=http://synapse:8008
JAR=/tmp/panelalpha-login.json

i=0
until curl -fsS -o /dev/null "$BASE/health"; do
    i=$((i + 1))
    [ "$i" -lt 120 ] || { echo "ketesa: the homeserver did not answer" >&2; exit 1; }
    sleep 1
done

# The password is read from a 0600 file, never from the argument list.
umask 077
printf '%s' "$KETESA_ADMIN_PASSWORD" > /tmp/panelalpha-admin-password
trap 'rm -f /tmp/panelalpha-admin-password "$JAR"' EXIT

out=$(register_new_matrix_user \
    -u "$KETESA_ADMIN_USERNAME" \
    --password-file /tmp/panelalpha-admin-password \
    -a --exists-ok \
    -c /data/homeserver.yaml \
    "$BASE" 2>&1) || { printf '%s\n' "$out" >&2; exit 1; }
printf '%s\n' "$out" | sed 's/^/ketesa: /'

# Prove the login the engine reports is the one that signs in, and that it is
# an admin: the client's Users list is an admin endpoint.
if ! printf '%s' "$KETESA_ADMIN_PASSWORD" | grep -q '^[A-Za-z0-9]*$'; then
    echo "ketesa: password has characters this check does not encode, skipping the sign-in check"
    exit 0
fi
printf '{"type":"m.login.password","identifier":{"type":"m.id.user","user":"%s"},"password":"%s"}' \
    "$KETESA_ADMIN_USERNAME" "$KETESA_ADMIN_PASSWORD" > "$JAR"
token=$(curl -s -H 'Content-Type: application/json' --data @"$JAR" "$BASE/_matrix/client/v3/login" \
    | sed -n 's/.*"access_token":"\([^"]*\)".*/\1/p')
if [ -z "$token" ]; then
    case "$out" in
        *"already exists"*)
            echo "ketesa: the stored password does not sign in (the account exists with another one), left alone" >&2
            exit 0
            ;;
    esac
    echo "ketesa: @$KETESA_ADMIN_USERNAME was registered but does not sign in" >&2
    exit 1
fi
code=$(curl -s -o /dev/null -w '%{http_code}' \
    -H "Authorization: Bearer $token" \
    "$BASE/_synapse/admin/v2/users?from=0&limit=1")
[ "$code" = 200 ] || { echo "ketesa: the admin user list answered $code" >&2; exit 1; }
echo "ketesa: @$KETESA_ADMIN_USERNAME signs in and reads the admin user list"
