<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\StoreCourseModuleRequest;
use App\Http\Requests\Api\UpdateCourseModuleRequest;
use App\Http\Resources\CourseModuleResource;
use App\Models\Course;
use App\Models\CourseModule;
use App\Services\CourseMediaStorageService;
use App\Services\YouTubeService;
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

    public function store(
        StoreCourseModuleRequest $request,
        Course $course,
        CourseMediaStorageService $mediaStorage,
        YouTubeService $youtubeService
    ): JsonResponse {
        if (! $this->isOwnerOrAdmin($request->user(), $course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat menambahkan modul ke kelas milik Anda sendiri.', 403);
        }

        $validated = $request->validated();
        $type = $validated['type'];
        $fileUrl = $validated['file_url'] ?? null;
        $thumbnail = null;
        $durationLabel = $validated['duration_label'] ?? null;
        $durationSeconds = 0;

        if ($request->hasFile('pdf_file')) {
            if ($type !== 'pdf') {
                return $this->errorResponse(
                    'Unggahan berkas server hanya didukung untuk modul PDF. Modul video wajib menggunakan tautan URL/YouTube.',
                    422
                );
            }
            $stored = $mediaStorage->storePdfModule($request->file('pdf_file'));
            $fileUrl = $stored['url'];
        } elseif ($type === 'video' && is_string($fileUrl) && trim($fileUrl) !== '') {
            $hasYouTubeApiKey = trim((string) config('services.youtube.api_key', '')) !== '';
            $ytMeta = $youtubeService->inspectUrl($fileUrl, $hasYouTubeApiKey);
            if ($ytMeta !== null) {
                $thumbnail = $ytMeta['thumbnail_url'] ?? null;
                $durationSeconds = (int) ($ytMeta['duration_seconds'] ?? 0);
                if (($durationLabel === null || trim($durationLabel) === '') && ! empty($ytMeta['duration_label'])) {
                    $durationLabel = $ytMeta['duration_label'];
                }
            }
        }

        $nextOrder = ((int) $course->modules()->max('sort_order')) + 1;

        $module = $course->modules()->create([
            'title' => $validated['title'],
            'description' => $validated['description'] ?? null,
            'type' => $type,
            'file_url' => $fileUrl,
            'thumbnail' => $thumbnail,
            'duration_label' => $durationLabel,
            'duration_seconds' => $durationSeconds,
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
        CourseModule $module,
        CourseMediaStorageService $mediaStorage,
        YouTubeService $youtubeService
    ): JsonResponse {
        if ($module->course_id !== $course->id) {
            return $this->errorResponse('Modul tidak ditemukan pada kelas ini.', 404);
        }

        if (! $this->isOwnerOrAdmin($request->user(), $course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat mengubah modul kelas milik Anda sendiri.', 403);
        }

        $validated = $request->validated();
        unset($validated['pdf_file']);
        $targetType = $validated['type'] ?? $module->type;

        if ($request->hasFile('pdf_file')) {
            if ($targetType !== 'pdf') {
                return $this->errorResponse(
                    'Unggahan berkas server hanya didukung untuk modul PDF. Modul video wajib menggunakan tautan URL/YouTube.',
                    422
                );
            }
            $stored = $mediaStorage->storePdfModule($request->file('pdf_file'));
            $validated['file_url'] = $stored['url'];
        } elseif ($targetType === 'video' && array_key_exists('file_url', $validated)) {
            $newUrl = is_string($validated['file_url']) ? trim($validated['file_url']) : '';
            if ($newUrl !== '') {
                $hasYouTubeApiKey = trim((string) config('services.youtube.api_key', '')) !== '';
                $ytMeta = $youtubeService->inspectUrl($newUrl, $hasYouTubeApiKey);
                if ($ytMeta !== null) {
                    $validated['thumbnail'] = $ytMeta['thumbnail_url'] ?? $module->thumbnail;
                    if (($ytMeta['duration_seconds'] ?? 0) > 0) {
                        $validated['duration_seconds'] = (int) $ytMeta['duration_seconds'];
                    }
                    if (empty($validated['duration_label']) && empty($module->duration_label) && ! empty($ytMeta['duration_label'])) {
                        $validated['duration_label'] = $ytMeta['duration_label'];
                    }
                }
            }
        }

        $module->update($validated);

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
