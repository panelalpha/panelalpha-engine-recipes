<?php
/**
 * Create Cypht's DB-authenticated account from the login the engine generated.
 *
 * Called by panelalpha/cypht-setup.sh on the install and upgrade stages, before
 * Apache binds. It is scripts/create_account.php with its argv replaced by the
 * environment (so the password is not visible in `ps`) and with one addition:
 * the values it created the account with are recorded for `credentials:
 * adopt_from`, so an account whose stored credential record is lost keeps the
 * password its database actually holds instead of minting a new one it cannot
 * log in with.
 *
 * No shebang on purpose: it is never executed directly, only `php`-run.
 */

if (mb_strtolower((string) php_sapi_name()) !== 'cli') {
    die("Must be run from the command line\n");
}

$user = (string) getenv('CYPHT_ADMIN_USER');
$pass = (string) getenv('CYPHT_ADMIN_PASSWORD');
$store = (string) getenv('CYPHT_ADMIN_STORE');
if ($user === '' || $pass === '') {
    fwrite(STDERR, "[cypht] CYPHT_ADMIN_USER/CYPHT_ADMIN_PASSWORD are empty\n");
    exit(1);
}

define('APP_PATH', '/app/');
define('WEB_ROOT', '');
require APP_PATH.'lib/define_vendor_path.php';

require VENDOR_PATH.'autoload.php';
require APP_PATH.'lib/framework.php';
require APP_PATH.'lib/account_manager.php';

$environment = Hm_Environment::getInstance();
$environment->load();

/* Define DEBUG_MODE from environment variable */
define('DEBUG_MODE', filter_var(env('ENABLE_DEBUG', false), FILTER_VALIDATE_BOOLEAN));

$config = new Hm_Site_Config_File();
$environment->define_default_constants($config);

try {
    $result = create_user_account($user, $pass, $config);
}
catch (Throwable $e) {
    fwrite(STDERR, '[cypht] '.$e->getMessage()."\n");
    exit(2);
}
fwrite(STDOUT, '[cypht] '.$result['message']."\n");

/* The adopt record, written once: the account the database holds was created
 * with these values, and a later deploy that lost the stored record must adopt
 * them rather than generate a new password the database does not know. */
if ($result['created'] && $store !== '' && !file_exists($store)) {
    $dir = dirname($store);
    if (!is_dir($dir)) {
        mkdir($dir, 0700, true);
    }
    $umask = umask(0077);
    $written = file_put_contents($store, sprintf(
        "# Written by the PanelAlpha Cypht recipe: the login this database was created with.\n"
        ."CYPHT_ADMIN_USER=%s\nCYPHT_ADMIN_PASSWORD=%s\n",
        $user,
        $pass
    ));
    umask($umask);
    if ($written === false) {
        fwrite(STDERR, "[cypht] could not record {$store}; continuing\n");
    }
    else {
        chmod($store, 0600);
    }
}

exit(0);
