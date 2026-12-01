<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

class AdminUserSeeder extends Seeder
{
    /**
     * Create the admin panel user from config/admin.php (.env: ADMIN_NAME, ADMIN_EMAIL, ADMIN_PASSWORD).
     * Safe to run repeatedly: an existing user is left untouched (its password is never overwritten).
     */
    public function run(): void
    {
        $email = config('admin.email');

        if (blank($email)) {
            $this->command?->warn('ADMIN_EMAIL is not set in .env — admin user not created.');

            return;
        }

        if (User::where('email', $email)->exists()) {
            $this->command?->info("Admin user {$email} already exists — left unchanged.");

            return;
        }

        $password = config('admin.password');
        $generated = blank($password);

        if ($generated) {
            $password = Str::password(16, symbols: false);
        }

        User::create([
            'name' => config('admin.name'),
            'email' => $email,
            'password' => $password,
        ]);

        $this->command?->info("Admin user created: {$email}");

        if ($generated) {
            $this->command?->warn("Generated password (shown only once, save it now): {$password}");
        }
    }
}
