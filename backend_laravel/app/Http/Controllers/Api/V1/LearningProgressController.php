<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\UpdateLessonProgressRequest;
use App\Http\Resources\Api\V1\EnrollmentResource;
use App\Http\Resources\Api\V1\LearningProgressResource;
use App\Models\CourseModule;
use App\Models\Enrollment;
use App\Models\LearningProgress;
use App\Services\ProgressService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class LearningProgressController extends Controller
{
    use ApiResponses;

    public function show(Request $request, int $id): JsonResponse
    {
        $lesson = CourseModule::where('is_published', true)->find($id);

        if (! $lesson) {
            return $this->errorResponse('Materi pembelajaran tidak ditemukan.', 404);
        }

        $enrollment = Enrollment::where('student_id', $request->user()->id)
            ->where('course_id', $lesson->course_id)
            ->whereIn('status', ['active', 'completed'])
            ->first();

        if (! $enrollment) {
            return $this->errorResponse('Anda belum memiliki akses ke progres materi kursus ini.', 403);
        }

        $progress = LearningProgress::where('user_id', $request->user()->id)
            ->where('course_module_id', $lesson->id)
            ->first();

        return $this->successResponse(
            data: $progress
                ? new LearningProgressResource($progress)
                : [
                    'id' => null,
                    'user_id' => $request->user()->id,
                    'enrollment_id' => $enrollment->id,
                    'lesson_id' => $lesson->id,
                    'is_completed' => false,
                    'last_watched_second' => 0,
                    'completed_at' => null,
                    'updated_at' => null,
                ],
            message: 'Progres pembelajaran berhasil diambil.'
        );
    }

    public function store(UpdateLessonProgressRequest $request, int $id, ProgressService $progressService): JsonResponse
    {
        $lesson = CourseModule::where('is_published', true)->find($id);

        if (! $lesson) {
            return $this->errorResponse('Materi pembelajaran tidak ditemukan.', 404);
        }

        $result = $progressService->updateLessonProgress($request->user(), $lesson, $request->validated());

        return $this->successResponse(
            data: [
                'progress' => new LearningProgressResource($result['progress']),
                'enrollment' => new EnrollmentResource($result['enrollment']),
            ],
            message: 'Progres pembelajaran berhasil diperbarui.'
        );
    }
}
