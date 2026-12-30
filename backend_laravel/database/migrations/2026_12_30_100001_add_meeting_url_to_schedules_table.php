<?php

use App\Services\JitsiMeetService;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        if (! Schema::hasColumn('schedules', 'meeting_url')) {
            Schema::table('schedules', function (Blueprint $table) {
                $table->string('meeting_url')->nullable()->after('is_offline');
            });
        }

        $jitsiService = app(JitsiMeetService::class);
        $existingSchedules = DB::table('schedules')
            ->select(['id', 'course_id', 'meeting_url'])
            ->where(function ($query) {
                $query->whereNull('meeting_url')
                    ->orWhere('meeting_url', '');
            })
            ->orderBy('id')
            ->get();

        foreach ($existingSchedules as $schedule) {
            DB::table('schedules')
                ->where('id', $schedule->id)
                ->update([
                    'meeting_url' => $jitsiService->generateMeetingUrl((int) $schedule->course_id),
                ]);
        }
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        if (Schema::hasColumn('schedules', 'meeting_url')) {
            Schema::table('schedules', function (Blueprint $table) {
                $table->dropColumn('meeting_url');
            });
        }
    }
};
