<?php

/**
 * Installs Ecommerce-CodeIgniter-Bootstrap from the deploy, before Apache
 * binds, without the first-visitor-wins web installer.
 *
 * Runs inside the application container on the `install` and `upgrade` stages,
 * as the account uid, with the DB_* variables the engine sets for the database
 * `database: mysql` provisioned and the generated administrator login exported
 * from ~/.panelalpha/app-credentials.env by the compose override.
 *
 * Three jobs, all idempotent because a redeploy re-clones ~/project and takes
 * the two files below with it:
 *
 *   1. application/config/database.php from the environment. ~/project is
 *      emptied on every deploy, so there is never a file here to preserve and
 *      nothing a deploy writes into it survives anyway.
 *
 *   2. database.sql, into an empty database only. The application has no
 *      migrations: an existing installation is the schema, and re-importing
 *      would duplicate its rows. The guard is the schema itself.
 *
 *   3. The administrator's password, in the run that imports the dump and
 *      never again. database.sql seeds `admin` with the hash of `admin123`,
 *      a password printed in the README; this replaces it with the login the
 *      engine generated. An owner who changes the password later is not
 *      overwritten, because the update only happens beside the import.
 *
 * It does not reimplement upstream's installation.php; that file's only
 * interface is a web form, and its GET page publishes the database password
 * into the HTML. The dump is executed unchanged, statement by statement, and
 * the import runs only when the database is empty.
 */

const APP_ROOT = '/app';
const DB_CONFIG = APP_ROOT.'/application/config/database.php';
const LOCK_FILE = APP_ROOT.'/application/config/installed.lock';
const DUMP_FILE = APP_ROOT.'/database.sql';

/** The dump's first table; index.php asks the database for it too. */
const FIRST_TABLE = 'active_pages';

/** The dump's last table. Both present mean the import finished. */
const LAST_TABLE = 'keys';

function say(string $message): void
{
    fwrite(STDERR, '[ecommerce-codeigniter] '.$message."\n");
}

function fail(string $message): never
{
    say('FAILED: '.$message);
    exit(1);
}

$host = getenv('DB_HOST') ?: '';
$port = getenv('DB_PORT') ?: '3306';
$database = getenv('DB_DATABASE') ?: '';
$username = getenv('DB_USERNAME') ?: '';
$password = getenv('DB_PASSWORD') ?: '';

if ($host === '' || $database === '' || $username === '') {
    fail("no DB_HOST/DB_DATABASE/DB_USERNAME in the environment; is 'database: mysql' still in panelalpha.yaml?");
}

$adminUser = getenv('ECOMMERCE_ADMIN_USERNAME') ?: '';
$adminPassword = getenv('ECOMMERCE_ADMIN_PASSWORD') ?: '';

if ($adminUser === '' || $adminPassword === '') {
    fail('no ECOMMERCE_ADMIN_USERNAME/ECOMMERCE_ADMIN_PASSWORD in the environment; the composer override should load ~/.panelalpha/app-credentials.env');
}

/**
 * Writes the config CodeIgniter reads. Generated rather than patched into the
 * shipped file: the shipped one carries the author's localhost credentials and
 * is replaced whole, the same way the application's own installer replaces
 * just four values and leaves the rest as they are.
 *
 * `db_debug` is off, unlike the shipped file's `(ENVIRONMENT !== 'production')`
 * with index.php:24 hardcoding `development`: the database error page prints
 * the failing query and the connection settings into a public response.
 */
function writeDatabaseConfig(string $host, string $port, string $database, string $username, string $password): void
{
    $template = <<<'PHP'
<?php
defined('BASEPATH') OR exit('No direct script access allowed');

/*
 * Written by PanelAlpha on every deploy, from the DB_* variables of the
 * database `database: mysql` provisioned on the account's own MySQL server.
 * ~/project is cleared and re-cloned on every deploy, so edits here do not
 * survive one. The data is in that database, not in this file.
 */
$active_group = 'default';
$query_builder = TRUE;

$db['default'] = array(
	'dsn'	=> '',
	'hostname' => {{host}},
	'port' => {{port}},
	'username' => {{username}},
	'password' => {{password}},
	'database' => {{database}},
	'dbdriver' => 'mysqli',
	'dbprefix' => '',
	'pconnect' => FALSE,
	'db_debug' => FALSE,
	'cache_on' => FALSE,
	'cachedir' => '',
	'char_set' => 'utf8',
	'dbcollat' => 'utf8_general_ci',
	'swap_pre' => '',
	'encrypt' => FALSE,
	'compress' => FALSE,
	'stricton' => FALSE,
	'failover' => array(),
	'save_queries' => TRUE
);
PHP;

    $contents = strtr($template, [
        '{{host}}' => var_export($host, true),
        '{{port}}' => var_export($port, true),
        '{{username}}' => var_export($username, true),
        '{{password}}' => var_export($password, true),
        '{{database}}' => var_export($database, true),
    ]);

    $temporary = DB_CONFIG.'.tmp';
    if (@file_put_contents($temporary, $contents."\n", LOCK_EX) === false) {
        fail('cannot write '.$temporary);
    }
    @chmod($temporary, 0640);
    if (! @rename($temporary, DB_CONFIG)) {
        @unlink($temporary);
        fail('cannot replace '.DB_CONFIG);
    }

    say('wrote application/config/database.php from DB_*');
}

/**
 * MySQL statements out of a dump: `;` outside quotes ends one, `--`, `#` and
 * `/* *\/` comments are skipped. database.sql contains none of the constructs
 * that need a delimiter (no triggers, procedures or functions), so no
 * DELIMITER handling is needed — and upstream's own installer refuses a dump
 * that has one.
 *
 * @return list<string>
 */
function statements(string $sql): array
{
    $out = [];
    $buffer = '';
    $inSingle = false;
    $inDouble = false;
    $inBacktick = false;
    $inLineComment = false;
    $inBlockComment = false;
    $length = strlen($sql);

    for ($i = 0; $i < $length; $i++) {
        $char = $sql[$i];
        $next = $i + 1 < $length ? $sql[$i + 1] : '';

        if ($inLineComment) {
            if ($char === "\n") {
                $inLineComment = false;
                $buffer .= $char;
            }
            continue;
        }
        if ($inBlockComment) {
            if ($char === '*' && $next === '/') {
                $inBlockComment = false;
                $i++;
            }
            continue;
        }
        if (! $inSingle && ! $inDouble && ! $inBacktick) {
            if ($char === '-' && $next === '-') {
                $inLineComment = true;
                $i++;
                continue;
            }
            if ($char === '#') {
                $inLineComment = true;
                continue;
            }
            if ($char === '/' && $next === '*') {
                $inBlockComment = true;
                $i++;
                continue;
            }
        }
        if ($char === '\\') {
            // Keep the escaped character inside the literal, whatever it is.
            $buffer .= $char.$next;
            $i++;
            continue;
        }
        if ($char === "'" && ! $inDouble && ! $inBacktick) {
            $inSingle = ! $inSingle;
            $buffer .= $char;
            continue;
        }
        if ($char === '"' && ! $inSingle && ! $inBacktick) {
            $inDouble = ! $inDouble;
            $buffer .= $char;
            continue;
        }
        if ($char === '`' && ! $inSingle && ! $inDouble) {
            $inBacktick = ! $inBacktick;
            $buffer .= $char;
            continue;
        }
        if ($char === ';' && ! $inSingle && ! $inDouble && ! $inBacktick) {
            $statement = trim($buffer);
            if ($statement !== '') {
                $out[] = $statement;
            }
            $buffer = '';
            continue;
        }
        $buffer .= $char;
    }

    $statement = trim($buffer);
    if ($statement !== '') {
        $out[] = $statement;
    }

    return $out;
}

function tableExists(mysqli $db, string $table): bool
{
    $result = $db->query("SHOW TABLES LIKE '".$db->real_escape_string($table)."'");

    return $result instanceof mysqli_result && $result->num_rows > 0;
}

/**
 * @return list<string>
 */
function tables(mysqli $db): array
{
    $names = [];
    $result = $db->query('SHOW TABLES');
    if ($result instanceof mysqli_result) {
        while ($row = $result->fetch_row()) {
            $names[] = (string) $row[0];
        }
    }

    return $names;
}

function import(mysqli $db): void
{
    $sql = @file_get_contents(DUMP_FILE);
    if (! is_string($sql) || trim($sql) === '') {
        fail('cannot read '.DUMP_FILE);
    }

    $statements = statements($sql);
    if ($statements === []) {
        fail(DUMP_FILE.' holds no statements');
    }

    foreach ($statements as $index => $statement) {
        if ($db->query($statement)) {
            continue;
        }
        $number = $index + 1;
        $excerpt = strlen($statement) > 300 ? substr($statement, 0, 300).'…' : $statement;
        fail(sprintf('statement %d of %d failed (errno %d): %s | %s', $number, count($statements), $db->errno, $db->error, $excerpt));
    }

    say(sprintf('imported database.sql: %d statements', count($statements)));
}

function seedAdministrator(mysqli $db, string $username, string $password): void
{
    $stmt = $db->prepare('SELECT id FROM users WHERE username = ? LIMIT 1');
    if ($stmt === false) {
        fail('cannot ask for the administrator row: '.$db->error);
    }
    $stmt->bind_param('s', $username);
    $stmt->execute();
    $result = $stmt->get_result();
    $row = $result instanceof mysqli_result ? $result->fetch_assoc() : null;
    $stmt->close();

    if ($row === null) {
        fail(sprintf("database.sql seeded no '%s' administrator; not replacing a password that is not there", $username));
    }

    $hash = password_hash($password, PASSWORD_DEFAULT);
    $stmt = $db->prepare('UPDATE users SET password = ? WHERE id = ?');
    if ($stmt === false) {
        fail('cannot update the administrator password: '.$db->error);
    }
    $id = (int) $row['id'];
    $stmt->bind_param('si', $hash, $id);
    if (! $stmt->execute()) {
        fail('cannot update the administrator password: '.$stmt->error);
    }
    $stmt->close();

    say(sprintf("set the administrator '%s' (id %d) password to the generated one", $username, $id));
}

writeDatabaseConfig($host, $port, $database, $username, $password);

mysqli_report(MYSQLI_REPORT_OFF);
$db = @new mysqli($host, $username, $password, $database, (int) $port);
if ($db->connect_errno) {
    fail(sprintf('cannot connect to %s:%s/%s: %s', $host, $port, $database, $db->connect_error));
}
$db->set_charset('utf8');

$first = tableExists($db, FIRST_TABLE);
$last = tableExists($db, LAST_TABLE);

if ($first && $last) {
    say('the database already holds this application\'s schema; data and login left alone');
} elseif (! $first && ! $last && tables($db) === []) {
    import($db);

    if (! tableExists($db, FIRST_TABLE) || ! tableExists($db, LAST_TABLE)) {
        fail('the import finished but the schema is not there (either '.FIRST_TABLE.' or '.LAST_TABLE.' is missing)');
    }

    seedAdministrator($db, $adminUser, $adminPassword);
} else {
    $held = tables($db);
    fail(sprintf(
        'the database holds %d table(s) but not a complete copy of this application\'s schema (%s: %s, %s: %s) — a previous import was interrupted; drop the database %s and redeploy',
        count($held),
        FIRST_TABLE,
        $first ? 'present' : 'missing',
        LAST_TABLE,
        $last ? 'present' : 'missing',
        $database
    ));
}

$db->close();

if (@file_put_contents(LOCK_FILE, 'installed_at='.date('c')."\n", LOCK_EX) === false) {
    fail('cannot write '.LOCK_FILE);
}

say('installed.lock written; / no longer redirects to the installer');
