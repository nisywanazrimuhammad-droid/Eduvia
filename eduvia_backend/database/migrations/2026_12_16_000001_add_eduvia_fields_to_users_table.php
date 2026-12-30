<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('firebase_uid', 128)->nullable()->unique()->after('id');
            $table->string('nim', 30)->nullable()->unique()->after('name');
            $table->string('fakultas', 100)->nullable()->after('nim');
            $table->string('jurusan', 100)->nullable()->after('fakultas');
            $table->string('password')->nullable()->change();
            $table->string('role', 20)->default('student')->index()->after('password');
            $table->boolean('notification_enabled')->default(true)->after('role');
            $table->boolean('is_active')->default(true)->after('notification_enabled');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropUnique(['firebase_uid']);
            $table->dropUnique(['nim']);
            $table->dropIndex(['role']);
            $table->dropColumn([
                'firebase_uid',
                'nim',
                'fakultas',
                'jurusan',
                'role',
                'notification_enabled',
                'is_active',
            ]);
        });
    }
};
