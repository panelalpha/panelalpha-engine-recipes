#!/usr/bin/env node
// Creates GymSynk's first admin through its own first-run endpoint --
// POST /api/v1/setup, the call the /setup wizard's last step makes -- with the
// login the engine generated into ~/.panelalpha/app-credentials.env.
//
// Runs as a one-shot `seed` service with no published port, before the web
// service starts, so /setup is never open to a visitor. On a database that is
// already set up (the named volume survives a redeploy) the endpoint answers
// 400 "First-run setup has already been completed" and this exits 0 without
// touching the existing account or its password.
const API = process.env.GYMSYNK_API || 'http://api:8080/api/v1';
const email = process.env.GYMSYNK_ADMIN_EMAIL;
const password = process.env.GYMSYNK_ADMIN_PASSWORD;

if (!email || !password) {
  console.error('gymsynk: GYMSYNK_ADMIN_EMAIL / GYMSYNK_ADMIN_PASSWORD missing');
  process.exit(1);
}

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function status() {
  const res = await fetch(`${API}/setup/status`);
  if (!res.ok) throw new Error(`setup/status answered ${res.status}`);
  return res.json();
}

async function main() {
  // The API is a Spring Boot app: it migrates Postgres through Flyway before
  // it binds 8080, so this is also the wait for the schema.
  let state;
  for (let i = 0; i < 180; i++) {
    try {
      state = await status();
      break;
    } catch (e) {
      if (i === 0) console.log(`gymsynk: waiting for the API (${e.message})`);
      await sleep(2000);
    }
  }
  if (!state) throw new Error('the API did not answer within 6 minutes');

  if (state.setupComplete) {
    console.log('gymsynk: an organisation is already set up, leaving it alone');
    return;
  }

  const hours = [];
  for (let day = 0; day < 7; day++) {
    for (const [sessionType, openTime, closeTime] of [
      ['MORNING', '06:00:00', '14:00:00'],
      ['EVENING', '14:00:00', '23:00:00'],
    ]) {
      hours.push({ dayOfWeek: day, sessionType, openTime, closeTime, isActive: true });
    }
  }

  const payload = {
    orgName: 'GymSynk',
    currency: 'USD',
    timezone: 'UTC',
    paymentMode: 'CASH_ONLY',
    locationName: 'Main Branch',
    geofenceRadiusMeters: 100,
    operatingHours: hours,
    plans: [
      {
        name: 'Daily',
        price: 5,
        currency: 'USD',
        durationType: 'DAILY',
        durationValue: 1,
        allowedSessions: 'MORNING,EVENING',
        allowedDays: '0,1,2,3,4,5,6',
        maxCheckinsPerDay: 1,
      },
      {
        name: 'Monthly',
        price: 60,
        currency: 'USD',
        durationType: 'MONTHLY',
        durationValue: 1,
        allowedSessions: 'MORNING,EVENING',
        allowedDays: '0,1,2,3,4,5,6',
        maxCheckinsPerDay: 1,
      },
    ],
    adminFirstName: 'GymSynk',
    adminLastName: 'Admin',
    adminEmail: email,
    adminPassword: password,
  };

  const res = await fetch(`${API}/setup`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
  });
  const body = await res.text();

  if (res.status === 200) {
    console.log(`gymsynk: created the admin ${email}`);
  } else if (res.status === 400 && body.includes('already been completed')) {
    console.log('gymsynk: setup was completed by another request, leaving it alone');
  } else {
    throw new Error(`setup answered ${res.status}: ${body.slice(0, 400)}`);
  }

  const after = await status();
  if (!after.setupComplete) throw new Error('setup is still open after this run');
  console.log('gymsynk: /setup is closed (setupComplete: true)');
}

main().catch((e) => {
  console.error(`gymsynk: ${e.message}`);
  process.exit(1);
});
