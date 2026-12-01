<?php

namespace App\Console\Commands;

use App\Models\User;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Validator;

use function Laravel\Prompts\password;
use function Laravel\Prompts\text;

class CreateAdminUser extends Command
{
    protected $signature = 'admin:create-user';

    protected $description = 'Create an admin panel user (or reset the password of an existing one)';

    public function handle(): int
    {
        $name = text('Name', required: true);
        $email = text('Email', required: true, validate: fn (string $v) => Validator::make(['e' => $v], ['e' => 'email'])->fails() ? 'Enter a valid email.' : null);
        $password = password('Password', required: true, validate: fn (string $v) => strlen($v) < 8 ? 'At least 8 characters.' : null);

        $user = User::updateOrCreate(['email' => $email], ['name' => $name, 'password' => $password]);

        $this->info(($user->wasRecentlyCreated ? 'Created' : 'Updated')." admin user: {$email}");

        return self::SUCCESS;
    }
}
