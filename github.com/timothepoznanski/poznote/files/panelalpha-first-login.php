<?php
declare(strict_types=1);

/**
 * Closes Poznote's first-run startup guide for the account the seed created.
 *
 * A brand new account database is seeded with `welcome_setup = 'pending'`, and
 * index.php sends its owner to /welcome.php (language, theme, date format,
 * timezone) until the guide is submitted. That is the app's onboarding for the
 * person who installs Poznote by hand; on this engine the login is generated,
 * so a visitor who signs in with it should land on the notes, not on a setup
 * screen. The seed's admin already exists by the time this runs.
 *
 * Uses the app's own routes with the generated login: an authenticated
 * request creates and bootstraps the account database (db_connect.php), then
 * PUT /api/v1/settings/welcome_setup — the same call welcome-page.js makes when
 * the guide is submitted — marks it done. Idempotent: a redeploy puts the same
 * value again, and nothing else about the account is touched.
 */

$username = trim((string) (getenv('POZNOTE_ADMIN_USERNAME') ?: ''));
$password = (string) (getenv('POZNOTE_ADMIN_PASSWORD') ?: '');
$poznoteUserId = null;
if ($username === '' || $password === '') {
    fwrite(STDERR, "poznote-first-login: POZNOTE_ADMIN_USERNAME and POZNOTE_ADMIN_PASSWORD must be set\n");
    exit(1);
}

const BASE = 'http://webserver:80';

/**
 * @return array{0: int, 1: string, 2: ?string} status, body, transport error
 */
function poznoteRequest(string $method, string $path, ?array $json = null): array
{
    global $username, $password, $poznoteUserId;

    $headers = ['Accept: application/json'];
    // Data endpoints (the settings store is one) take the profile from
    // X-User-ID when the credential is HTTP Basic; /users/me did not need it.
    if ($poznoteUserId !== null) {
        $headers[] = 'X-User-ID: '.$poznoteUserId;
    }
    if ($json !== null) {
        $headers[] = 'Content-Type: application/json';
    }

    $ch = curl_init(BASE.$path);
    curl_setopt_array($ch, [
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_CUSTOMREQUEST => $method,
        CURLOPT_HTTPAUTH => CURLAUTH_BASIC,
        CURLOPT_USERPWD => $username.':'.$password,
        CURLOPT_CONNECTTIMEOUT => 5,
        CURLOPT_TIMEOUT => 30,
        CURLOPT_HTTPHEADER => $headers,
    ]);
    if ($json !== null) {
        curl_setopt($ch, CURLOPT_POSTFIELDS, json_encode($json));
    }
    $body = curl_exec($ch);
    $status = (int) curl_getinfo($ch, CURLINFO_RESPONSE_CODE);
    $error = $body === false ? curl_error($ch) : null;
    curl_close($ch);

    return [$status, is_string($body) ? $body : '', $error];
}

// The web server was just started; give it the same few seconds the engine's
// own health check does.
$healthy = false;
for ($attempt = 0; $attempt < 60; $attempt++) {
    [$status] = poznoteRequest('GET', '/api/health');
    if ($status === 200) {
        $healthy = true;
        break;
    }
    sleep(1);
}
if (! $healthy) {
    fwrite(STDERR, "poznote-first-login: the web server never answered /api/health\n");
    exit(1);
}

// The account database does not exist yet; this authenticated request creates
// and bootstraps it, exactly as the visitor's first sign-in would.
$status = 0;
for ($attempt = 0; $attempt < 30; $attempt++) {
    [$status, $body, $error] = poznoteRequest('GET', '/api/v1/users/me');
    if ($status === 200) {
        break;
    }
    if ($status === 401 || $status === 403) {
        fwrite(STDERR, "poznote-first-login: the generated login was refused (HTTP {$status})"
            .($error !== null ? ': '.$error : '')."\n");
        exit(1);
    }
    sleep(1);
}
if ($status !== 200) {
    fwrite(STDERR, "poznote-first-login: could not open the account (HTTP {$status})\n");
    exit(1);
}
$profile = json_decode($body, true);
$poznoteUserId = is_array($profile) ? (int) ($profile['id'] ?? 0) : 0;
if ($poznoteUserId <= 0) {
    fwrite(STDERR, "poznote-first-login: the account answered without a profile id: ".trim($body)."\n");
    exit(1);
}

[$status, $body] = poznoteRequest('PUT', '/api/v1/settings/welcome_setup', ['value' => 'done']);
if ($status !== 200) {
    fwrite(STDERR, "poznote-first-login: marking the startup guide done failed (HTTP {$status}): ".trim($body)."\n");
    exit(1);
}

[$status, $body] = poznoteRequest('GET', '/api/v1/settings/welcome_setup');
$read = json_decode($body, true);
if ($status !== 200 || ! is_array($read) || ($read['value'] ?? null) !== 'done') {
    fwrite(STDERR, "poznote-first-login: the startup guide still reads back as not done (HTTP {$status}): ".trim($body)."\n");
    exit(1);
}

echo "poznote-first-login: the startup guide is closed, the account opens on the notes\n";
