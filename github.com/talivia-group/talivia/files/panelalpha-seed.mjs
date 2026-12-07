// Puts the login the engine generated (credentials: in panelalpha.yaml, written
// to ~/.panelalpha/app-credentials.env) on Talivia's one bootstrap account.
//
// A fresh database has exactly that account and nothing else: the baseline
// migration inserts user "admin" with the bcrypt hash of "admin"
// (prisma/migrations/0001_oss_baseline/migration.sql), the README documents
// signing in with admin/admin and changing the password, and the checkout has
// no register page, no first-run form and no unauthenticated POST /api/users
// (canCreateUser). The app reads no environment variable for this account, so
// the only way to give a visitor a working login is to change it on the
// account itself.
//
// This runs in the one-shot `seed` service, in the app's own image with no
// published port, before the app service starts. It runs the app's own start
// path (`pnpm start-docker`: check-env, check-db -> prisma migrate deploy, then
// the standalone Next server) on 127.0.0.1 and then uses the login form's own
// endpoints: POST /api/auth/login as the bootstrap account,
// POST /api/users/{id} to rename it when the generated username is not
// "admin", POST /api/me/password to set the generated password, and a second
// login with the new login as proof. Nothing is written to the database
// directly.
//
// Idempotent: when the generated password already signs in (a redeploy), it
// changes nothing, and when neither login works -- the operator changed the
// password in the app -- it reports that and leaves the account alone instead
// of resetting it.
import { spawn } from "node:child_process";

const BOOTSTRAP = { username: "admin", password: "admin" };

const username = process.env.TALIVIA_ADMIN_USERNAME;
const password = process.env.TALIVIA_ADMIN_PASSWORD;

if (!username || !password) {
  console.error("talivia seed: TALIVIA_ADMIN_USERNAME/TALIVIA_ADMIN_PASSWORD missing");
  process.exit(1);
}

const base = `http://127.0.0.1:${process.env.PORT || 3000}`;

// The image's own CMD, which is migrations and then the server.
const server = spawn("pnpm", ["start-docker"], { cwd: "/app", stdio: "inherit" });
let serverExit = null;
server.on("exit", (code) => (serverExit = code ?? 1));

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

async function call(method, path, body, token) {
  const headers = {};
  if (body) headers["content-type"] = "application/json";
  if (token) headers.authorization = `Bearer ${token}`;

  const res = await fetch(base + path, {
    method,
    headers,
    body: body ? JSON.stringify(body) : undefined,
  });

  let json = null;
  try {
    json = await res.json();
  } catch {}

  return { status: res.status, json };
}

const login = (credentials) => call("POST", "/api/auth/login", credentials);

async function stop(code) {
  if (serverExit === null) {
    server.kill("SIGTERM");
    for (let i = 0; i < 50 && serverExit === null; i++) await sleep(100);
  }
  process.exit(code);
}

// GET /api/heartbeat answers 200 once check-db has migrated and the server is
// listening.
let up = false;
for (let i = 0; i < 300 && !up; i++) {
  if (serverExit !== null) {
    console.error(`talivia seed: the server exited (${serverExit})`);
    process.exit(1);
  }
  try {
    up = (await call("GET", "/api/heartbeat")).status === 200;
  } catch {}
  if (!up) await sleep(1000);
}
if (!up) {
  console.error("talivia seed: the server did not answer in 300 s");
  await stop(1);
}

// A redeploy: the generated login is already the account's login.
const existing = await login({ username, password });
if (existing.status === 200) {
  console.log(`talivia seed: ${username} already signs in with the generated login`);
  await stop(0);
}

// The published bootstrap login the migration inserts.
const bootstrap = await login(BOOTSTRAP);
if (bootstrap.status !== 200) {
  console.warn(
    `talivia seed: neither the generated login nor the bootstrap ${BOOTSTRAP.username} signs in ` +
      `(${bootstrap.status}); the account's password was changed outside the engine, leaving it alone`,
  );
  await stop(0);
}

const token = bootstrap.json?.token;
const userId = bootstrap.json?.user?.id;
if (!token || !userId) {
  console.error("talivia seed: the bootstrap login answered no token");
  await stop(1);
}

if (username !== BOOTSTRAP.username) {
  const renamed = await call("POST", `/api/users/${userId}`, { username }, token);
  if (renamed.status !== 200) {
    console.error(`talivia seed: renaming ${BOOTSTRAP.username} to ${username} answered ${renamed.status}`);
    await stop(1);
  }
  console.log(`talivia seed: renamed ${BOOTSTRAP.username} to ${username}`);
}

const changed = await call(
  "POST",
  "/api/me/password",
  { currentPassword: BOOTSTRAP.password, newPassword: password },
  token,
);
if (changed.status !== 200) {
  console.error(`talivia seed: setting the generated password answered ${changed.status}`);
  await stop(1);
}

// Proof the login a visitor is handed works, not just that the call returned.
const proof = await login({ username, password });
if (proof.status !== 200) {
  console.error(`talivia seed: the generated login does not sign in (${proof.status})`);
  await stop(1);
}

console.log(`talivia seed: ${username} now signs in with the generated login`);
await stop(0);
