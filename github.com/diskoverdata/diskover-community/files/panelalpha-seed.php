<?php
/*
 * Creates diskover-web's login from ~/.panelalpha/app-credentials.env
 * (DISKOVER_ADMIN_USERNAME / DISKOVER_ADMIN_PASSWORD) before the app publishes
 * its port. Runs inside the published linuxserver/diskover image, as root,
 * against the same /config volume the app keeps its SQLite database on; the
 * app's own init chowns /config to abc on start, so the file the seed writes
 * ends up owned by the process that has to write it.
 *
 * There is no sign-up, installer or setup API in diskover-web: a user only
 * exists because src/diskover/UserDatabase.php::setupDatabase() inserts one row
 * (username `diskover`, password `darkdata`, from config_defaults_web.php) the
 * first time a page opens a database without a users table. The seed writes the
 * row itself, with the same `password_hash($password, PASSWORD_DEFAULT)` the
 * app's src/diskover/User.php uses, so the app never creates the published
 * default account: the table already exists by the time a request reaches it,
 * and setupDatabase() returns before inserting anything.
 *
 * On a database deployed before this recipe the default row exists. It is
 * rewritten to the generated password only while its hash still verifies the
 * published default (`darkdata`) -- an account whose password was changed is
 * left alone, and so is a login of this recipe's username that already has a
 * password of its own. Running it again changes nothing.
 */

declare(strict_types=1);

const UPSTREAM_DEFAULT_USER = 'diskover';
const UPSTREAM_DEFAULT_PASSWORD = 'darkdata';

$username = (string) getenv('DISKOVER_ADMIN_USERNAME');
$password = (string) getenv('DISKOVER_ADMIN_PASSWORD');
$database = (string) (getenv('DATABASE') ?: '/config/diskoverdb.sqlite3');

if ($username === '' || $password === '') {
    fwrite(STDERR, "panelalpha-seed: DISKOVER_ADMIN_USERNAME and DISKOVER_ADMIN_PASSWORD are required\n");
    exit(1);
}

try {
    $db = new SQLite3($database);
    $db->enableExceptions(true);
    $db->busyTimeout(30000);

    // The table src/diskover/UserDatabase.php::setupDatabase() would create.
    $db->exec("CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        password TEXT NOT NULL
    )");

    $find = $db->prepare('SELECT id, password FROM users WHERE username = :username');
    $find->bindValue(':username', $username, SQLITE3_TEXT);
    $existing = $find->execute()->fetchArray(SQLITE3_ASSOC);

    if (is_array($existing)) {
        $hash = (string) $existing['password'];
        if (password_verify($password, $hash)) {
            echo "panelalpha-seed: {$username} already signs in with the generated password; nothing to do\n";
        } elseif ($username === UPSTREAM_DEFAULT_USER && password_verify(UPSTREAM_DEFAULT_PASSWORD, $hash)) {
            $update = $db->prepare('UPDATE users SET password = :password WHERE id = :id');
            $update->bindValue(':password', password_hash($password, PASSWORD_DEFAULT), SQLITE3_TEXT);
            $update->bindValue(':id', (int) $existing['id'], SQLITE3_INTEGER);
            $update->execute();
            echo "panelalpha-seed: {$username} still had the published default password; set the generated one\n";
        } else {
            echo "panelalpha-seed: {$username} exists with a password of its own; left alone\n";
        }
    } else {
        $insert = $db->prepare('INSERT INTO users (username, password) VALUES (:username, :password)');
        $insert->bindValue(':username', $username, SQLITE3_TEXT);
        $insert->bindValue(':password', password_hash($password, PASSWORD_DEFAULT), SQLITE3_TEXT);
        $insert->execute();
        echo "panelalpha-seed: created {$username}\n";
    }

    $db->close();
} catch (Throwable $e) {
    fwrite(STDERR, "panelalpha-seed: {$database}: {$e->getMessage()}\n");
    exit(1);
}
