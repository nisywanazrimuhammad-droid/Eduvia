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
            'course' => fn ($q) => $q->with(['category', 'instructor'])->withCount([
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
            'course' => fn ($q) => $q->with(['category', 'instructor'])->withCount([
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
}
