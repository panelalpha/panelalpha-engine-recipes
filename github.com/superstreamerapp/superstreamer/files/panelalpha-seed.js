// The account's login, written with the application's own hashing.
//
// The shipped migration (apps/api/src/db/migrations/2024_10_26_init.ts)
// inserts `admin` with the password `admin`, and nothing in the browser
// creates a user: the only auth route is POST /token. So the admin row is
// rewritten in place with the engine's generated password -- hashed by
// Bun.password, which is what the API verifies with -- and only while it still
// verifies the shipped default, so a password an operator changed later is
// never reset.
//
// Runs in the API's own image (oven/bun) with no published port, before the
// dashboard publishes its port. Nothing is printed but the outcome: the
// password reaches this process through the environment, never argv.
const user = process.env.SUPERSTREAMER_ADMIN_USER;
const password = process.env.SUPERSTREAMER_ADMIN_PASSWORD;
const databaseUrl = process.env.DATABASE_URI;
const apiUrl = "http://superstreamer-api:3000";

for (const [name, value] of Object.entries({
  SUPERSTREAMER_ADMIN_USER: user,
  SUPERSTREAMER_ADMIN_PASSWORD: password,
  DATABASE_URI: databaseUrl,
})) {
  if (!value) {
    console.error(`seed: ${name} is not set`);
    process.exit(1);
  }
}

const sql = new Bun.SQL(databaseUrl);

// The API runs the kysely migrations while starting; the table exists only
// after them.
let ready = false;
for (let i = 0; i < 180; i++) {
  try {
    await sql`select 1 from users limit 1`;
    ready = true;
    break;
  } catch {
    await Bun.sleep(1000);
  }
}
if (!ready) {
  console.error("seed: the users table never appeared; the API's migrations did not run");
  process.exit(1);
}

const hash = await Bun.password.hash(password);
const rows = await sql`select id, password from users where username = ${user} order by id`;

let action;
if (rows.length === 0) {
  await sql`insert into users (username, password) values (${user}, ${hash})`;
  action = `created ${user}`;
} else {
  const shipped = [];
  for (const row of rows) {
    if (await Bun.password.verify("admin", row.password)) {
      shipped.push(row);
    }
  }
  if (shipped.length === 0) {
    action = `${user} already exists with a password that is not the shipped default: left alone`;
  } else {
    const updated = await sql`update users set password = ${hash} where id = ${shipped[0].id} returning id`;
    if (updated.length !== 1) {
      console.error(`seed: the update of ${user} (id ${shipped[0].id}) changed ${updated.length} rows`);
      process.exit(1);
    }
    // getUserIdByCredentials takes the first match by username, so a second
    // row would shadow the generated login.
    for (const row of shipped.slice(1)) {
      await sql`delete from users where id = ${row.id}`;
    }
    action = `replaced the shipped admin password for ${user}`;
    if (rows.length > shipped.length) {
      console.warn(`seed: ${rows.length - shipped.length} other row(s) named ${user} were left as they are`);
    }
  }
}
console.log(`seed: ${action}`);

// What the database holds now: every row with this username and whether it
// verifies the generated password. The API takes the first row by username.
async function stored() {
  const now = await sql`select id, password from users where username = ${user}`;
  const verified = [];
  for (const row of now) {
    verified.push(`${row.id}:${await Bun.password.verify(password, row.password)}`);
  }
  return `${now.length} row(s) named ${user} [${verified.join(", ")}]`;
}

const written = action.startsWith("created") || action.startsWith("replaced");
if (written) {
  const state = await stored();
  if (!state.includes(":true")) {
    console.error(`seed: the generated password is not what the database holds: ${state}`);
    process.exit(1);
  }
}

// Prove the login against the application's own endpoint before the dashboard
// is published. The API may still be settling (it serves while its migrations
// run), so a refusal is retried for half a minute; a login the database holds
// but the API keeps refusing is reported and does not hold the app back. A row
// this seed did not write belongs to the operator and is never touched.
let refusals = 0;
for (let i = 0; i < 90; i++) {
  try {
    const response = await fetch(`${apiUrl}/token`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ username: user, password }),
    });
    const body = await response.json();
    if (response.ok && typeof body.token === "string") {
      console.log("seed: POST /token accepted the login");
      break;
    }
    refusals++;
    if (!written || refusals >= 30) {
      console.warn(`seed: POST /token answered ${response.status} ${JSON.stringify(body)}; database: ${await stored()}`);
      break;
    }
    await Bun.sleep(1000);
  } catch (error) {
    if (i === 89) {
      console.warn(`seed: POST /token did not answer: ${error}`);
      break;
    }
    await Bun.sleep(1000);
  }
}

await sql.close();
