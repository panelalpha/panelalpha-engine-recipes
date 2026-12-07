#!/bin/sh
# Walks Kimai's first-login wizard once, with the login the engine generated.
#
# Kimai shows /wizard/intro and /wizard/profile to a super admin on its first
# sign-in and redirects every other page there until it is finished, so a
# visitor given the generated login would land on "Welcome to Kimai" and not on
# the app. There is no console command and no env var for that state: the only
# writer is the wizard's own HTTP flow (WizardController marks a step seen and
# saves the user), so this script drives it — sign in, GET /wizard/intro (the
# GET is what marks "intro"), then POST /wizard/profile with the values the
# form already has selected, which marks "profile".
#
# Run by the `seed` service: after the app started (the image's entrypoint has
# installed Kimai and created the admin by the time Apache binds 8001), against
# http://app:8001 on the compose network, with the generated login in its
# environment. No published port, and it changes nothing but that one user's
# wizard state.
#
# It is idempotent by construction: on a redeploy every step is already seen
# (the GET re-renders, the POST re-saves the values the form shows) and the
# last check still passes. A password the operator changed later is left alone:
# the sign-in is refused, and the script says so and exits 0 rather than
# failing the deploy or touching the account.
set -eu

BASE="http://app:8001"
JAR=/tmp/kimai-seed-cookies
HTML=/tmp/kimai-seed.html
LOGIN="$BASE/en/login"

ADMINMAIL="${ADMINMAIL:?ADMINMAIL is not set in the seed service's environment}"
ADMINPASS="${ADMINPASS:?ADMINPASS is not set in the seed service's environment}"

say() { printf '%s\n' "$*" >&2; }
fail() { say "kimai seed: $*"; exit 1; }

curl_() {
  curl -sS --connect-timeout 5 --max-time 30 "$@"
}

# 1. Wait for the app. The image's entrypoint runs `kimai:install` and creates
#    the admin *before* it starts Apache, so an answer on /en/login means both
#    have happened. 240 * 2s = 8 minutes, past the deploy's own wait.
i=0
until curl_ -fsS -o /dev/null "$LOGIN"; do
  i=$((i + 1))
  [ "$i" -ge 240 ] && fail "Kimai did not answer at $LOGIN within 8 minutes"
  sleep 2
done

# 2. Sign in through the form: a CSRF token from the page, then the POST.
token="$(curl_ -fsS -c "$JAR" "$LOGIN" | sed -n 's/.*name="_csrf_token" value="\([^"]*\)".*/\1/p' | head -1)"
[ -n "$token" ] || fail "no CSRF token on $LOGIN"

target="$(curl_ -o /dev/null -w '%{redirect_url}' -b "$JAR" -c "$JAR" \
  --data-urlencode "_username=$ADMINMAIL" \
  --data-urlencode "_password=$ADMINPASS" \
  --data-urlencode "_csrf_token=$token" \
  "$BASE/en/login_check")"

case "$target" in
  */login*)
    # The form sends a refused sign-in back to the login page. That is the
    # operator's own password now, not the engine's: leave the account alone.
    say 'kimai seed: the generated admin could not sign in (password changed later?), the wizard is left as it is'
    exit 0
    ;;
esac

# 3. GET /wizard/intro marks "intro" as seen.
curl_ -fsS -b "$JAR" -c "$JAR" -o /dev/null "$BASE/en/wizard/intro" \
  || fail 'the wizard intro did not answer'

# 4. The profile step needs its own CSRF token and the four selects; the form
#    renders the user's current values as `selected`, so re-posting them is a
#    no-op for an operator who changed them later.
curl_ -fsS -b "$JAR" -c "$JAR" -o "$HTML" "$BASE/en/wizard/profile" \
  || fail 'the wizard profile form did not answer'

ptoken="$(sed -n 's/.*name="form\[_token\]" value="\([^"]*\)".*/\1/p' "$HTML" | head -1)"
[ -n "$ptoken" ] || fail 'no CSRF token on the wizard profile form'

# One value per select, read from the option that select marks as selected.
# The whole form is rendered on one line, so the page is cut at this select's
# opening tag and then at its own `</select>` before the option is read; a
# page-wide pattern would keep only the last select's value.
select_markup() {
  rest="$(sed -n 's/.*<select id="form_'"$1"'"[^>]*>//p' "$HTML")"
  printf '%s' "${rest%%</select>*}"
}

selected_value() {
  select_markup "$1" \
    | grep -o '<option value="[^"]*" selected[^>]*>' | head -1 \
    | sed 's/<option value="\([^"]*\)".*/\1/'
}

language="$(selected_value language)"
locale="$(selected_value locale)"
timezone="$(selected_value timezone)"
skin="$(selected_value skin)"

for pair in "language=$language" "locale=$locale" "timezone=$timezone" "skin=$skin"; do
  [ -n "${pair#*=}" ] || fail "the wizard profile form has no selected ${pair%%=*} option"
done

curl_ -fsS -b "$JAR" -c "$JAR" -o /dev/null \
  --data-urlencode "form[language]=$language" \
  --data-urlencode "form[locale]=$locale" \
  --data-urlencode "form[timezone]=$timezone" \
  --data-urlencode "form[skin]=$skin" \
  --data-urlencode "form[reload]=0" \
  --data-urlencode "form[_token]=$ptoken" \
  "$BASE/en/wizard/profile" \
  || fail 'the wizard profile form was not accepted'

# 5. With every step seen, the wizard's forward route goes to its finish page
#    instead of to the first unseen step.
next="$(curl_ -o /dev/null -w '%{redirect_url}' -b "$JAR" "$BASE/en/wizard/next/")"
case "$next" in
  */wizard/finish*) say 'kimai seed: the first-login wizard is closed for the generated admin' ;;
  *) fail "the wizard still opens at $next" ;;
esac
