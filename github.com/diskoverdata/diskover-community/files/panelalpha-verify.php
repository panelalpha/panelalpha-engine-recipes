<?php
/*
 * The deploy gate: signs in through diskover-web's own login form
 * (public/login.php, a POST of username/password) with the login in
 * ~/.panelalpha/app-credentials.env, and passes only when the app answers the
 * way it answers a correct login -- a 302 to index.php. Anything else (the 200
 * with the form and "Incorrect username or password", or the 302 to
 * password.php?initial the app sends while an account still has the published
 * default password) fails the deploy instead of leaving a login page that
 * rejects the credentials GO! hands the visitor.
 *
 * Runs inside the published image, after `app` is healthy, with the credentials
 * passed as environment (never on a command line), and exits.
 */

declare(strict_types=1);

$username = (string) getenv('DISKOVER_ADMIN_USERNAME');
$password = (string) getenv('DISKOVER_ADMIN_PASSWORD');
$url = 'http://app/login.php';

if ($username === '' || $password === '') {
    fwrite(STDERR, "panelalpha-verify: DISKOVER_ADMIN_USERNAME and DISKOVER_ADMIN_PASSWORD are required\n");
    exit(1);
}

$context = stream_context_create(['http' => [
    'method' => 'POST',
    'header' => "Content-Type: application/x-www-form-urlencoded\r\n",
    'content' => http_build_query(['username' => $username, 'password' => $password]),
    'ignore_errors' => true,
    'follow_location' => 0,
    'timeout' => 30,
]]);

$body = @file_get_contents($url, false, $context);
$headers = $http_response_header ?? [];
$status = 0;
$location = '';
foreach ($headers as $header) {
    if (preg_match('#^HTTP/\S+\s+(\d{3})#', $header, $match) === 1) {
        $status = (int) $match[1];
    } elseif ($status !== 0 && stripos($header, 'location:') === 0) {
        $location = trim(substr($header, strlen('location:')));
    }
}

if ($body === false) {
    fwrite(STDERR, "panelalpha-verify: {$url} did not answer\n");
    exit(1);
}

if ($status !== 302 || ! str_contains($location, 'index.php')) {
    $why = $status === 302
        ? "redirected to {$location} instead of index.php"
        : "answered {$status} instead of a 302 to index.php (the login was refused)";
    fwrite(STDERR, "panelalpha-verify: signing in as {$username} {$why}\n");
    exit(1);
}

echo "panelalpha-verify: {$username} signs in, {$url} redirects to index.php\n";
