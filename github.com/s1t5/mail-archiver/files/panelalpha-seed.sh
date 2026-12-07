#!/bin/sh
# Gives the admin account the app created (Authentication__Username, with the
# password the app was started with: the generated one plus -panelalpha-setup,
# see overrides/docker-compose.yml) the login the engine generated and reports
# in ~/.panelalpha/app-credentials.env.
#
# The app stores PBKDF2 (Services/UserService.cs HashPassword). Computing that
# needs 600k HMAC-SHA512 rounds, which this image has no tool for, so the hash
# written here is the legacy SHA-256 one the same file still verifies and
# upgrades to PBKDF2 on the first successful sign-in (VerifyPasswordWithUpgrade).
#
# Only a row the app created itself and nobody has signed into is touched:
# the app creates it with the e-mail <username>@local (Program.cs) and stamps
# LastLoginAt on every sign-in, so a password changed later - which needs a
# sign-in - is left alone, and a database an earlier deploy seeded keeps it.
set -eu

username="${Authentication__Username:?}"
password="${Authentication__Password:?}"

hash() {
  printf '%s' "$1" | sha256sum | cut -d' ' -f1 | xxd -r -p | base64 | tr -d '\n'
}
login_hash="$(hash "$password")"

# The app migrates its schema and creates the admin before it accepts a
# request (Program.cs "Datenbank initialisieren", before app.Run()), so wait
# for that row rather than probing the port.
attempt=0
while :; do
  stored="$(psql -Atq -v ON_ERROR_STOP=1 -v u="$username" 2>/dev/null <<'SQL' || true
SELECT "PasswordHash" FROM mail_archiver."Users" WHERE lower("Username") = lower(:'u') LIMIT 1;
SQL
)"
  if [ -n "$stored" ]; then
    break
  fi
  attempt=$((attempt + 1))
  if [ "$attempt" -ge 90 ]; then
    echo "panelalpha-seed: the app did not create the admin user '$username' within 180s" >&2
    exit 1
  fi
  sleep 2
done

updated="$(psql -Atq -v ON_ERROR_STOP=1 -v u="$username" -v h="$login_hash" <<'SQL'
UPDATE mail_archiver."Users"
   SET "PasswordHash" = :'h'
 WHERE lower("Username") = lower(:'u')
   AND "LastLoginAt" IS NULL
   AND lower("Email") = lower(:'u') || '@local'
RETURNING "Id";
SQL
)"

if [ -n "$updated" ]; then
  echo "panelalpha-seed: the admin user '$username' now has the generated password"
else
  echo "panelalpha-seed: the admin user '$username' already has a password of its own; left as it is"
fi
