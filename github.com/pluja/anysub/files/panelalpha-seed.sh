#!/bin/sh
# Creates Anysub's one owner account through the app's own first-run form.
#
# A fresh Anysub shows /setup and prints a setup code in its own log, because
# the form is meant for whoever has the server. The code exists only in the
# running process's memory, so this script starts the image's own server here
# (no published port, so nobody else can reach it), reads the code out of its
# log and submits /setup with the login the engine generated. It then signs in
# through /login, the same form a visitor uses, and stops its server; `web`
# starts afterwards on the same database volume. On a redeploy the owner
# already exists: the script only proves the login still signs in, and leaves
# a password the owner changed later alone.
set -eu
: "${ANYSUB_OWNER_EMAIL:?missing}" "${ANYSUB_OWNER_PASSWORD:?missing}"

LOG=/tmp/anysub-seed-web.log
: >"$LOG"
node build >>"$LOG" 2>&1 &
server=$!
trap 'kill "$server" 2>/dev/null || true; wait "$server" 2>/dev/null || true' EXIT

ANYSUB_SEED_LOG="$LOG" node --input-type=module -e '
import { readFileSync } from "node:fs";

const base = "http://127.0.0.1:3000";
const email = process.env.ANYSUB_OWNER_EMAIL;
const password = process.env.ANYSUB_OWNER_PASSWORD;
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
const post = (path, fields) =>
  fetch(base + path, {
    method: "POST",
    redirect: "manual",
    headers: {
      "content-type": "application/x-www-form-urlencoded",
      // A browser posts a form this way; without it SvelteKit answers the
      // redirect as JSON for a fetch client.
      accept: "text/html",
    },
    body: new URLSearchParams(fields),
  });

// SvelteKit answers a form action with a 303 and a Location, or with a JSON
// body describing that redirect when the client asked for JSON.
function redirectTarget(response, text) {
  if (response.status >= 300 && response.status < 400) {
    return response.headers.get("location") ?? "";
  }
  try {
    const answer = JSON.parse(text);
    if (answer.type === "redirect") return answer.location ?? "";
  } catch {
    // not JSON
  }
  return null;
}

let up = false;
for (let attempt = 0; attempt < 180 && !up; attempt += 1) {
  up = await fetch(base + "/api/health").then((r) => r.ok, () => false);
  if (!up) await sleep(1000);
}
if (!up) {
  console.error("anysub: the app never answered on /api/health");
  process.exit(1);
}

// A fresh instance redirects /login to /setup; one with an owner serves it.
const loginPage = await fetch(base + "/login", { redirect: "manual" });
let created = false;
if (loginPage.status !== 200) {
  const log = readFileSync(process.env.ANYSUB_SEED_LOG, "utf8");
  // XXXX-XXXX-XXXX, from an alphabet without 0/O/1/I/L.
  const code = log.match(/\b[A-HJKMNP-Z2-9]{4}(?:-[A-HJKMNP-Z2-9]{4}){2}\b/);
  if (!code) {
    console.error("anysub: no setup code in the server log");
    process.exit(1);
  }
  const setup = await post("/setup", {
    setupCode: code[0],
    name: "Owner",
    email,
    password,
  });
  const body = await setup.text();
  if (redirectTarget(setup, body) !== "/") {
    console.error(`anysub: /setup answered ${setup.status}: ${body.slice(0, 400)}`);
    process.exit(1);
  }
  created = true;
  console.log("anysub: the owner account was created through /setup");
}

const signIn = await post("/login", { email, password });
const signInBody = await signIn.text();
if (redirectTarget(signIn, signInBody) === "/") {
  console.log(`anysub: ${email} signs in through /login`);
  process.exit(0);
}
if (!created) {
  // The instance already had an owner: this deploy must not replace a
  // password the owner changed in the app.
  console.warn(
    `anysub: the owner exists but /login answered ${signIn.status}: ${signInBody.slice(0, 200)}; the stored login is not the current one, leaving it alone`,
  );
  process.exit(0);
}
console.error(`anysub: /login answered ${signIn.status} for the new owner`);
process.exit(1);
'
