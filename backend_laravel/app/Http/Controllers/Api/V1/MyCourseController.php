<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\EnrollmentResource;
use App\Models\Enrollment;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MyCourseController extends Controller
{
    use ApiResponses;

    public function index(Request $request): JsonResponse
    {
        $perPage = min(max((int) $request->query('per_page', 10), 1), 50);

        $paginator = Enrollment::with([
            'course' => fn ($q) => $q->with([
                'category',
                'instructor',
                'schedules' => fn ($sq) => $sq->orderBy('id'),
            ])->withCount([
                'lessons' => fn ($l) => $l->where('is_published', true),
            ]),
        ])
            ->where('student_id', $request->user()->id)
            ->whereIn('status', ['active', 'completed'])
            ->latest('enrolled_at')
            ->paginate($perPage);

        return $this->paginatedResponse(
            $paginator,
            EnrollmentResource::collection($paginator->items()),
            'Daftar kursus saya berhasil diambil.'
        );
    }

    public function show(Request $request, int $id): JsonResponse
    {
        $enrollment = Enrollment::with([
            'course' => fn ($q) => $q->with([
                'category',
                'instructor',
                'schedules' => fn ($sq) => $sq->orderBy('id'),
            ])->withCount([
                'lessons' => fn ($l) => $l->where('is_published', true),
            ]),
            'learningProgress',
        ])->find($id);

        if (! $enrollment) {
            return $this->errorResponse('Data enrollment tidak ditemukan.', 404);
        }

        if ($enrollment->student_id !== $request->user()->id) {
            return $this->errorResponse('Anda tidak memiliki izin untuk mengakses kursus ini.', 403);
        }

        return $this->successResponse(
            data: new EnrollmentResource($enrollment),
            message: 'Detail kursus saya berhasil diambil.'
        );
    }

    public function certificate(Request $request, int $id): JsonResponse
    {
        $enrollment = Enrollment::with(['course.instructor', 'student'])->find($id);

        if (! $enrollment) {
            return $this->errorResponse('Data enrollment tidak ditemukan.', 404);
        }

        if ($enrollment->student_id !== $request->user()->id) {
            return $this->errorResponse('Anda tidak memiliki izin untuk mengakses sertifikat ini.', 403);
        }

        $isCompleted = $enrollment->status === 'completed'
            || (int) $enrollment->progress_percent >= 100
            || ! empty($enrollment->certificate_code);

        if (! $isCompleted) {
            return $this->errorResponse(
                'Sertifikat belum tersedia. Selesaikan seluruh materi kelas terlebih dahulu.',
                422
            );
        }

        if (empty($enrollment->certificate_code)) {
            $enrollment->update([
                'progress_percent' => 100,
                'status' => 'completed',
                'certificate_code' => Enrollment::generateCertificateCodeFor($enrollment->id),
                'completed_at' => $enrollment->completed_at ?? now(),
            ]);
            $enrollment->refresh();
        }

        $instructorName = $enrollment->course?->instructor?->name
            ?? $enrollment->course?->instructor_name
            ?? 'Instruktur EduVia';

        return $this->successResponse(
            data: [
                'enrollment_id' => $enrollment->id,
                'course_id' => $enrollment->course_id,
                'certificate_code' => $enrollment->certificate_code,
                'student_name' => $enrollment->student?->name ?? 'Mahasiswa EduVia',
                'student_nim' => $enrollment->student?->nim,
                'course_title' => $enrollment->course?->title ?? 'Kursus EduVia',
                'instructor_name' => $instructorName,
                'progress_percent' => (float) $enrollment->progress_percent,
                'completed_at' => $enrollment->completed_at?->toIso8601String(),
            ],
            message: 'Sertifikat kelulusan berhasil diambil.'
        );
    }
}
