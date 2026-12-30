<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            if (! Schema::hasColumn('users', 'auth_provider')) {
                $table->string('auth_provider', 30)->nullable()->default('firebase_email')->after('firebase_uid');
            }
            if (! Schema::hasColumn('users', 'nim')) {
                $table->string('nim', 30)->nullable()->unique()->after('nip');
            }
            if (! Schema::hasColumn('users', 'notification_enabled')) {
                $table->boolean('notification_enabled')->default(true)->after('is_verified');
            }
            if (! Schema::hasColumn('users', 'is_active')) {
                $table->boolean('is_active')->default(true)->index()->after('notification_enabled');
            }
        });

        Schema::table('course_categories', function (Blueprint $table) {
            if (! Schema::hasColumn('course_categories', 'is_active')) {
                $table->boolean('is_active')->default(true)->index()->after('icon');
            }
        });

        Schema::table('courses', function (Blueprint $table) {
            if (! Schema::hasColumn('courses', 'slug')) {
                $table->string('slug', 191)->nullable()->unique()->after('title');
            }
            if (! Schema::hasColumn('courses', 'instructor_name')) {
                $table->string('instructor_name', 150)->nullable()->after('instructor_id');
            }
            if (! Schema::hasColumn('courses', 'summary')) {
                $table->text('summary')->nullable()->after('instructor_name');
            }
            if (! Schema::hasColumn('courses', 'original_price')) {
                $table->decimal('original_price', 12, 2)->nullable()->after('price');
            }
            if (! Schema::hasColumn('courses', 'review_count')) {
                $table->unsignedInteger('review_count')->default(0)->after('rating_avg');
            }
            if (! Schema::hasColumn('courses', 'student_count')) {
                $table->unsignedInteger('student_count')->default(0)->after('review_count');
            }
            if (! Schema::hasColumn('courses', 'tag')) {
                $table->string('tag', 50)->nullable()->after('student_count');
            }
            if (! Schema::hasColumn('courses', 'updated_label')) {
                $table->string('updated_label', 100)->nullable()->after('tag');
            }
            if (! Schema::hasColumn('courses', 'is_popular')) {
                $table->boolean('is_popular')->default(false)->index()->after('updated_label');
            }
            if (! Schema::hasColumn('courses', 'is_available')) {
                $table->boolean('is_available')->default(true)->index()->after('is_popular');
            }
        });

        // Backfill missing slugs on existing courses without touching other fields
        $courses = DB::table('courses')->select(['id', 'title', 'slug'])->whereNull('slug')->get();
        foreach ($courses as $course) {
            $base = Str::slug((string) $course->title) ?: 'course';
            $candidate = $base;
            if (DB::table('courses')->where('slug', $candidate)->where('id', '!=', $course->id)->exists()) {
                $candidate = "{$base}-{$course->id}";
            }
            DB::table('courses')->where('id', $course->id)->update(['slug' => $candidate]);
        }

        Schema::table('course_modules', function (Blueprint $table) {
            if (! Schema::hasColumn('course_modules', 'thumbnail')) {
                $table->string('thumbnail', 255)->nullable()->after('file_url');
            }
            if (! Schema::hasColumn('course_modules', 'duration_seconds')) {
                $table->unsignedInteger('duration_seconds')->default(0)->after('duration_label');
            }
            if (! Schema::hasColumn('course_modules', 'is_preview')) {
                $table->boolean('is_preview')->default(false)->after('sort_order');
            }
            if (! Schema::hasColumn('course_modules', 'is_published')) {
                $table->boolean('is_published')->default(true)->after('is_preview');
            }
        });

        Schema::table('notifications', function (Blueprint $table) {
            if (! Schema::hasColumn('notifications', 'read_at')) {
                $table->timestamp('read_at')->nullable()->after('is_read');
            }
        });

        Schema::table('fcm_tokens', function (Blueprint $table) {
            if (! Schema::hasColumn('fcm_tokens', 'device_name')) {
                $table->string('device_name', 120)->nullable()->after('device_type');
            }
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('fcm_tokens', function (Blueprint $table) {
            if (Schema::hasColumn('fcm_tokens', 'device_name')) {
                $table->dropColumn('device_name');
            }
        });

        Schema::table('notifications', function (Blueprint $table) {
            if (Schema::hasColumn('notifications', 'read_at')) {
                $table->dropColumn('read_at');
            }
        });

        Schema::table('course_modules', function (Blueprint $table) {
            $cols = array_filter(['thumbnail', 'duration_seconds', 'is_preview', 'is_published'], fn ($c) => Schema::hasColumn('course_modules', $c));
            if ($cols !== []) {
                $table->dropColumn($cols);
            }
        });

        Schema::table('courses', function (Blueprint $table) {
            $cols = array_filter([
                'slug',
                'instructor_name',
                'summary',
                'original_price',
                'review_count',
                'student_count',
                'tag',
                'updated_label',
                'is_popular',
                'is_available',
            ], fn ($c) => Schema::hasColumn('courses', $c));
            if ($cols !== []) {
                $table->dropColumn($cols);
            }
        });

        Schema::table('course_categories', function (Blueprint $table) {
            if (Schema::hasColumn('course_categories', 'is_active')) {
                $table->dropColumn('is_active');
            }
        });

        Schema::table('users', function (Blueprint $table) {
            $cols = array_filter(['auth_provider', 'nim', 'notification_enabled', 'is_active'], fn ($c) => Schema::hasColumn('users', $c));
            if ($cols !== []) {
                $table->dropColumn($cols);
            }
        });
    }
};
