<?php
/*
 * Sets the daloRADIUS operator password to the engine's generated one.
 *
 * The bundled schema (contrib/db/mariadb-daloradius.sql) creates one operator,
 * `administrator` with the password `radius`, which README.docker.md documents.
 * app/operators/library/operator_auth.php verifies a stored value with
 * password_verify() and falls back to a plaintext comparison, rehashing on the
 * operator's next login; so the generated password is stored as a
 * password_hash() digest here and never as plaintext.
 *
 * Runs in the one-shot `seed` service (no published port) after the app's own
 * init.sh --migrate-only, with OPERATOR_USERNAME / OPERATOR_PASSWORD from
 * ~/.panelalpha/app-credentials.env and the MariaDB secrets from
 * ~/.panelalpha/daloradius/secrets.env.
 *
 * Guarded, so a redeploy is harmless and an owner's change is kept: the row is
 * updated only while its stored value still verifies the shipped `radius`, and
 * a row that already verifies the generated password is left alone.
 */

function fail(string $message): void
{
    fwrite(STDERR, "daloRADIUS seed: {$message}\n");
    exit(1);
}

function env(string $name, ?string $default = null): string
{
    $value = getenv($name);
    if (is_string($value) && $value !== '') {
        return $value;
    }
    if ($default !== null) {
        return $default;
    }

    fail("{$name} is not set");
}

$username = env('OPERATOR_USERNAME', 'administrator');
$password = env('OPERATOR_PASSWORD');
$host = env('MYSQL_HOST', 'db');
$port = env('MYSQL_PORT', '3306');
$database = env('MYSQL_DATABASE', 'radius');
$user = env('MYSQL_USER', 'radius');
$databasePassword = env('MYSQL_PASSWORD');

try {
    $pdo = new PDO(
        "mysql:host={$host};port={$port};dbname={$database};charset=utf8mb4",
        $user,
        $databasePassword,
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
    );

    $select = $pdo->prepare('SELECT id, password FROM operators WHERE username = ? ORDER BY id LIMIT 1');
    $select->execute([$username]);
    $operator = $select->fetch(PDO::FETCH_ASSOC);

    if ($operator === false) {
        // The schema import creates this row; without it the generated login
        // would name an operator that does not exist, so say so instead.
        fail("operator '{$username}' is missing, so the bundled schema was not imported");
    }

    $stored = (string) $operator['password'];

    if ($stored !== '' && password_verify($password, $stored)) {
        echo "daloRADIUS seed: operator '{$username}' already has the generated password\n";
        exit(0);
    }

    $untouched = $stored === '' || $stored === 'radius' || password_verify('radius', $stored);
    if (! $untouched) {
        echo "daloRADIUS seed: operator '{$username}' has a password changed in the app, left as it is\n";
        exit(0);
    }

    $update = $pdo->prepare('UPDATE operators SET password = ?, updatedate = NOW() WHERE id = ?');
    $update->execute([password_hash($password, PASSWORD_DEFAULT), (int) $operator['id']]);
    echo "daloRADIUS seed: operator '{$username}' now has the generated password\n";
} catch (Throwable $e) {
    fail($e->getMessage());
}
