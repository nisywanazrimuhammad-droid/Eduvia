<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\LessonResource;
use App\Models\Course;
use App\Models\CourseModule;
use App\Models\Enrollment;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class LessonController extends Controller
{
    use ApiResponses;

    public function indexByCourse(Request $request, int $id): JsonResponse
    {
        $course = Course::find($id);
        if (! $course) {
            return $this->errorResponse('Kursus tidak ditemukan.', 404);
        }

        if ((float) $course->price > 0 && ! $this->hasValidEnrollment($request->user()->id, $course->id)) {
            return $this->errorResponse(
                'Anda harus memiliki enrollment aktif pada kursus ini untuk mengakses materi pembelajaran.',
                403
            );
        }

        $lessons = CourseModule::where('course_id', $course->id)
            ->where('is_published', true)
            ->orderBy('sort_order')
            ->get();

        return $this->successResponse(
            data: LessonResource::collection($lessons),
            message: 'Daftar materi pembelajaran berhasil diambil.'
        );
    }

    public function show(Request $request, int $id): JsonResponse
    {
        $lesson = CourseModule::with('course')
            ->where('is_published', true)
            ->find($id);

        if (! $lesson || ! $lesson->course) {
            return $this->errorResponse('Materi pembelajaran tidak ditemukan.', 404);
        }

        if (! $lesson->is_preview && (float) $lesson->course->price > 0) {
            if (! $this->hasValidEnrollment($request->user()->id, $lesson->course_id)) {
                return $this->errorResponse(
                    'Anda tidak memiliki akses ke materi berbayar ini sebelum membeli kursus.',
                    403
                );
            }
        }

        return $this->successResponse(
            data: new LessonResource($lesson),
            message: 'Detail materi pembelajaran berhasil diambil.'
        );
    }

    private function hasValidEnrollment(int $userId, int $courseId): bool
    {
        return Enrollment::where('student_id', $userId)
            ->where('course_id', $courseId)
            ->whereIn('status', ['active', 'completed'])
            ->exists();
    }
}
