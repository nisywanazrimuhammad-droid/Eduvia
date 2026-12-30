<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;

class AdminSeeder extends Seeder
{
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => 'admin@eduvia.test'],
            [
                'name' => 'Admin Eduvia',
                'nim' => null,
                'fakultas' => 'Sistem Informasi',
                'jurusan' => 'Administrasi Akademik',
                'password' => 'admin12345',
                'role' => 'admin',
                'notification_enabled' => true,
                'is_active' => true,
            ]
        );
    }
}
