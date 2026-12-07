<?php

declare(strict_types=1);

/*
 * Packistry's first account, made the way `php artisan add:user` makes it:
 * through App\Actions\Users\StoreUser, the action behind the command and
 * behind an admin's POST /api/users, so the password is hashed by the model's
 * own `hashed` cast and the role is a real Role::ADMIN.
 *
 * Nothing else in the application creates a user: routes/api.php has
 * POST /api/login and, behind auth:sanctum, the users resource -- so a fresh
 * deploy is a login page with no account behind it.
 */

use App\Actions\Users\Inputs\StoreUserInput;
use App\Actions\Users\StoreUser;
use App\Enums\Role;
use App\Models\User;
use Illuminate\Contracts\Console\Kernel;

$email = (string) getenv('PACKISTRY_ADMIN_EMAIL');
$password = (string) getenv('PACKISTRY_ADMIN_PASSWORD');

if ($email === '' || $password === '') {
    fwrite(STDERR, "packistry-seed: PACKISTRY_ADMIN_EMAIL and PACKISTRY_ADMIN_PASSWORD are not set\n");
    exit(1);
}

require '/var/www/html/vendor/autoload.php';

/** @var \Illuminate\Foundation\Application $app */
$app = require '/var/www/html/bootstrap/app.php';
$app->make(Kernel::class)->bootstrap();

// An instance that already has users keeps them: the login the engine holds is
// the one this seed created, and a password changed in the UI afterwards is not
// the engine's to overwrite.
if (User::query()->exists()) {
    $known = User::query()->where('email', $email)->exists();
    echo $known
        ? "packistry-seed: {$email} already exists, nothing to do\n"
        : "packistry-seed: this instance already has users, left alone\n";
    exit(0);
}

$user = $app->make(StoreUser::class)->handle(new StoreUserInput(
    name: 'Admin',
    email: $email,
    role: Role::ADMIN,
    password: $password,
));

echo "packistry-seed: created the admin {$user->email}\n";
