<?php
declare(strict_types=1);

/**
 * Poznote's first administrator, created from the login the engine generated.
 *
 * A fresh install creates one profile, `admin_change_me`, with no password
 * hash, so it answers to the password hardcoded in auth.php (`admin`) until
 * somebody signs in and changes it. Poznote has no sign-up, no first-run form
 * and no environment variable for the administrator (README, "Default
 * account": passwords are managed only through the UI), so the profile is
 * created here, before the web server starts and with no way for a visitor to
 * reach the instance in between.
 *
 * The app's own bootstrap and its own password path are used rather than SQL:
 * users/db_master.php creates master.db, its schema and the default profile,
 * updateUserProfile() renames it, and setUserPasswordHash() stores the bcrypt
 * hash the login form verifies. Only the untouched profile is changed: an
 * install whose owner already set a password or renamed the profile is left
 * alone, and a redeploy changes nothing.
 *
 * Runs as `php /panelalpha-seed.php` with ~/.panelalpha/app-credentials.env in
 * the environment (POZNOTE_ADMIN_USERNAME, POZNOTE_ADMIN_PASSWORD) and the
 * project's data volume at /var/www/html/data.
 */

$username = trim((string) (getenv('POZNOTE_ADMIN_USERNAME') ?: ''));
$password = (string) (getenv('POZNOTE_ADMIN_PASSWORD') ?: '');
if ($username === '' || $password === '') {
    fwrite(STDERR, "poznote-seed: POZNOTE_ADMIN_USERNAME and POZNOTE_ADMIN_PASSWORD must be set\n");
    exit(1);
}

require '/var/www/html/users/db_master.php';

// Creates master.db, its schema and the shipped `admin_change_me` profile on
// a fresh volume; an existing database is only migrated.
getMasterConnection();

$profile = getUserProfileByUsername('admin_change_me');
$rename = $profile !== null;
if ($profile === null) {
    // A previous run renamed the profile but did not finish storing the
    // password. Finish that, and only that.
    $profile = getUserProfileByUsername($username);
    if ($profile === null || getUserPasswordHash((int) $profile['id']) !== null) {
        echo "poznote-seed: no untouched default profile, leaving the login alone\n";
        exit(0);
    }
}

$id = (int) $profile['id'];

// A hash means somebody set a password: the default is no longer in use, and
// overwriting it would undo the owner's change.
if (getUserPasswordHash($id) !== null) {
    echo "poznote-seed: the default profile already has a password, leaving it alone\n";
    exit(0);
}

if ($rename) {
    $renamed = updateUserProfile($id, ['username' => $username]);
    if (empty($renamed['success'])) {
        fwrite(STDERR, 'poznote-seed: could not rename the default profile: '
            .(string) ($renamed['error'] ?? 'unknown error')."\n");
        exit(1);
    }
}

if (!setUserPasswordHash($id, $password)) {
    fwrite(STDERR, "poznote-seed: could not store the administrator password\n");
    exit(1);
}

echo "poznote-seed: the administrator {$username} is ready\n";
