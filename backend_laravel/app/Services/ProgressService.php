<?php

namespace App\Services;

use App\Models\CourseModule;
use App\Models\Enrollment;
use App\Models\LearningProgress;
use App\Models\User;
use Illuminate\Http\Exceptions\HttpResponseException;
use Illuminate\Support\Facades\DB;

class ProgressService
{
    public function updateLessonProgress(User $user, CourseModule $module, array $validated): array
    {
        return DB::transaction(function () use ($user, $module, $validated) {
            $enrollment = Enrollment::where('student_id', $user->id)
                ->where('course_id', $module->course_id)
                ->whereIn('status', ['active', 'completed'])
                ->lockForUpdate()
                ->first();

            if (! $enrollment) {
                throw new HttpResponseException(response()->json([
                    'success' => false,
                    'message' => 'Anda belum memiliki enrollment aktif untuk kursus ini.',
                ], 403));
            }

            $isCompleted = (bool) $validated['is_completed'];
            $existing = LearningProgress::where('user_id', $user->id)
                ->where('course_module_id', $module->id)
                ->first();

            $progress = LearningProgress::updateOrCreate(
                [
                    'user_id' => $user->id,
                    'course_module_id' => $module->id,
                ],
                [
                    'enrollment_id' => $enrollment->id,
                    'is_completed' => $isCompleted,
                    'last_watched_second' => $validated['last_watched_second'] ?? ($existing?->last_watched_second ?? 0),
                    'completed_at' => $isCompleted ? ($existing?->completed_at ?? now()) : null,
                ]
            );

            $totalPublishedLessons = CourseModule::where('course_id', $module->course_id)
                ->where('is_published', true)
                ->count();

            $completedCount = LearningProgress::where('enrollment_id', $enrollment->id)
                ->where('is_completed', true)
                ->count();

            $progressPercent = $totalPublishedLessons > 0
                ? (int) min(100, round(($completedCount / $totalPublishedLessons) * 100))
                : 0;

            $isCourseCompleted = $totalPublishedLessons > 0 && $completedCount >= $totalPublishedLessons;
            $certificateCode = $enrollment->certificate_code;
            if ($isCourseCompleted && empty($certificateCode)) {
                $certificateCode = Enrollment::generateCertificateCodeFor($enrollment->id);
            }

            $enrollment->update([
                'progress_percent' => $progressPercent,
                'completed_modules' => $completedCount,
                'status' => $isCourseCompleted ? 'completed' : 'active',
                'certificate_code' => $certificateCode,
                'completed_at' => $isCourseCompleted ? ($enrollment->completed_at ?? now()) : null,
            ]);

            return [
                'progress' => $progress,
                'enrollment' => $enrollment->fresh(),
            ];
        });
    }
}
