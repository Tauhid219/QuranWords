<?php

return [
    /*
    | Initial admin panel user, created by AdminUserSeeder.
    | Set these in .env (never commit real credentials).
    | If ADMIN_PASSWORD is empty, the seeder generates a random one and prints it once.
    */
    'name' => env('ADMIN_NAME', 'Admin'),
    'email' => env('ADMIN_EMAIL'),
    'password' => env('ADMIN_PASSWORD'),
];
