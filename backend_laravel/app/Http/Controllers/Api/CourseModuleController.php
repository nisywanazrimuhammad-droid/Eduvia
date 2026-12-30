<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\StoreCourseModuleRequest;
use App\Http\Requests\Api\UpdateCourseModuleRequest;
use App\Http\Resources\CourseModuleResource;
use App\Models\Course;
use App\Models\CourseModule;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class CourseModuleController extends Controller
{
    use ApiResponses;

    public function index(Request $request, Course $course): JsonResponse
    {
        $user = $request->user();
        $canView = $course->status === 'active'
            || $this->isOwnerOrAdmin($user, $course->instructor_id)
            || $course->enrollments()->where('student_id', $user->id)->exists();

        if (! $canView) {
            return $this->errorResponse('Anda tidak memiliki akses ke modul kelas ini.', 403);
        }

        $modules = $course->modules()->orderBy('sort_order')->orderBy('id')->get();

        return $this->successResponse(
            CourseModuleResource::collection($modules),
            'Daftar modul kelas berhasil diambil.'
        );
    }

    public function store(StoreCourseModuleRequest $request, Course $course): JsonResponse
    {
        if (! $this->isOwnerOrAdmin($request->user(), $course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat menambahkan modul ke kelas milik Anda sendiri.', 403);
        }

        $validated = $request->validated();
        $nextOrder = ((int) $course->modules()->max('sort_order')) + 1;

        $module = $course->modules()->create([
            'title' => $validated['title'],
            'description' => $validated['description'] ?? null,
            'type' => $validated['type'],
            'file_url' => $validated['file_url'] ?? null,
            'duration_label' => $validated['duration_label'] ?? null,
            'sort_order' => $validated['sort_order'] ?? $nextOrder,
        ]);

        return $this->successResponse(
            new CourseModuleResource($module),
            'Modul pembelajaran berhasil ditambahkan.',
            201
        );
    }

    public function update(
        UpdateCourseModuleRequest $request,
        Course $course,
        CourseModule $module
    ): JsonResponse {
        if ($module->course_id !== $course->id) {
            return $this->errorResponse('Modul tidak ditemukan pada kelas ini.', 404);
        }

        if (! $this->isOwnerOrAdmin($request->user(), $course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat mengubah modul kelas milik Anda sendiri.', 403);
        }

        $module->update($request->validated());

        return $this->successResponse(
            new CourseModuleResource($module->fresh()),
            'Modul pembelajaran berhasil diperbarui.'
        );
    }

    public function destroy(
        Request $request,
        Course $course,
        CourseModule $module
    ): JsonResponse {
        if ($module->course_id !== $course->id) {
            return $this->errorResponse('Modul tidak ditemukan pada kelas ini.', 404);
        }

        if (! $this->isOwnerOrAdmin($request->user(), $course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat menghapus modul kelas milik Anda sendiri.', 403);
        }

        $module->delete();

        return $this->successResponse(
            null,
            'Modul pembelajaran berhasil dihapus.'
        );
    }
}
