<?php

namespace Tests\Feature;

use App\Models\User;
use Database\Seeders\AdminUserSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AdminUserSeederTest extends TestCase
{
    use RefreshDatabase;

    public function test_creates_admin_from_config(): void
    {
        config(['admin.name' => 'Reza', 'admin.email' => 'admin@example.test', 'admin.password' => 'secret-pass-123']);

        $this->seed(AdminUserSeeder::class);

        $user = User::sole();
        $this->assertSame('Reza', $user->name);
        $this->assertTrue(Hash::check('secret-pass-123', $user->password));
    }

    public function test_generates_password_when_empty(): void
    {
        config(['admin.email' => 'admin@example.test', 'admin.password' => null]);

        $this->seed(AdminUserSeeder::class);

        $this->assertNotEmpty(User::sole()->password);
    }

    public function test_does_nothing_without_email(): void
    {
        config(['admin.email' => null]);

        $this->seed(AdminUserSeeder::class);

        $this->assertSame(0, User::count());
    }

    public function test_never_overwrites_existing_user_password(): void
    {
        $user = User::factory()->create(['email' => 'admin@example.test', 'password' => 'original-pass']);
        config(['admin.email' => 'admin@example.test', 'admin.password' => 'new-pass-999']);

        $this->seed(AdminUserSeeder::class);

        $this->assertSame(1, User::count());
        $this->assertTrue(Hash::check('original-pass', $user->fresh()->password));
    }
}
