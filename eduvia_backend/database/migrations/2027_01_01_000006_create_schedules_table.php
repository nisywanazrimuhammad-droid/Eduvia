<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        if (! Schema::hasTable('schedules')) {
            Schema::create('schedules', function (Blueprint $table) {
                $table->id();
                $table->foreignId('course_id')->constrained('courses')->cascadeOnDelete();
                $table->foreignId('instructor_id')->nullable()->constrained('users')->nullOnDelete();
                $table->string('title', 180);
                $table->text('description')->nullable();
                $table->dateTime('scheduled_at')->index();
                $table->unsignedInteger('duration_minutes')->default(90);
                $table->string('mode', 20)->default('online');
                $table->string('room', 120)->nullable();
                $table->string('meeting_url', 500)->nullable();
                $table->string('status', 20)->default('scheduled')->index();
                $table->timestamps();
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('schedules');
    }
};
