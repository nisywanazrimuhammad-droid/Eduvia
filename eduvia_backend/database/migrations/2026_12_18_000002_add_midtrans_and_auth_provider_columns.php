<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('auth_provider', 30)->nullable()->default('firebase_email')->after('firebase_uid');
        });

        Schema::table('payments', function (Blueprint $table) {
            $table->string('snap_token', 255)->nullable()->after('payment_reference');
            $table->string('redirect_url', 500)->nullable()->after('snap_token');
        });
    }

    public function down(): void
    {
        Schema::table('payments', function (Blueprint $table) {
            $table->dropColumn(['snap_token', 'redirect_url']);
        });

        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn('auth_provider');
        });
    }
};
