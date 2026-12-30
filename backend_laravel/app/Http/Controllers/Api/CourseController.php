<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\StoreCourseRequest;
use App\Http\Requests\Api\UpdateCourseRequest;
use App\Http\Resources\CourseResource;
use App\Models\Course;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class CourseController extends Controller
{
    use ApiResponses;

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = Course::query()
            ->with(['category', 'instructor.role'])
            ->withCount(['modules', 'enrollments', 'assignments', 'discussions']);

        $scope = (string) $request->query('scope', '');
        if ($user->hasRole('admin')) {
            if ($request->filled('instructor_id')) {
                $query->where('instructor_id', $request->integer('instructor_id'));
            }
        } elseif ($user->hasRole('instructor') && $scope !== 'catalog') {
            $query->where('instructor_id', $user->id);
        } else {
            $query->where('status', 'active');
        }

        if ($request->filled('status') && $request->query('status') !== 'all') {
            $query->where('status', (string) $request->query('status'));
        }

        if ($request->filled('category_id')) {
            $query->where('category_id', $request->integer('category_id'));
        }

        if ($request->filled('search')) {
            $search = trim((string) $request->query('search'));
            $query->where(function ($sub) use ($search) {
                $sub->where('title', 'like', "%{$search}%")
                    ->orWhere('code', 'like', "%{$search}%")
                    ->orWhere('description', 'like', "%{$search}%");
            });
        }

        $paginator = $query->orderByDesc('updated_at')->orderByDesc('id')->paginate(
            $this->resolvePerPage($request, 15)
        );

        return $this->paginatedResponse(
            $paginator,
            CourseResource::collection($paginator->getCollection()),
            'Daftar kelas berhasil diambil.'
        );
    }

    public function store(StoreCourseRequest $request): JsonResponse
    {
        $user = $request->user();
        $validated = $request->validated();

        $code = $validated['code'] ?? ('EDV-' . strtoupper(Str::random(6)));

        $course = Course::query()->create([
            'instructor_id' => $user->id,
            'category_id' => $validated['category_id'] ?? null,
            'code' => $code,
            'title' => $validated['title'],
            'description' => $validated['description'] ?? null,
            'price' => $validated['price'],
            'thumbnail_url' => $validated['thumbnail_url'] ?? null,
            'thumbnail_color' => $validated['thumbnail_color'] ?? '#6C52F0',
            'thumbnail_color_end' => $validated['thumbnail_color_end'] ?? '#8C76FF',
            'status' => $validated['status'] ?? 'active',
            'semester' => $validated['semester'] ?? null,
            'room' => $validated['room'] ?? null,
            'schedule_summary' => $validated['schedule_summary'] ?? null,
            'location_name' => $validated['location_name'] ?? null,
            'latitude' => $validated['latitude'] ?? null,
            'longitude' => $validated['longitude'] ?? null,
        ]);

        $course->load(['category', 'instructor.role'])
            ->loadCount(['modules', 'enrollments', 'assignments', 'discussions']);

        return $this->successResponse(
            new CourseResource($course),
            'Kelas baru berhasil dibuat.',
            201
        );
    }

    public function show(Request $request, Course $course): JsonResponse
    {
        $user = $request->user();
        $isOwnerOrAdmin = $this->isOwnerOrAdmin($user, $course->instructor_id);
        $isEnrolled = $course->enrollments()->where('student_id', $user->id)->exists();

        if ($course->status !== 'active' && ! $isOwnerOrAdmin && ! $isEnrolled) {
            return $this->errorResponse('Anda tidak memiliki akses untuk melihat kelas ini.', 403);
        }

        $course->load(['category', 'instructor.role', 'modules', 'schedules'])
            ->loadCount(['modules', 'enrollments', 'assignments', 'discussions']);

        return $this->successResponse(
            new CourseResource($course),
            'Detail kelas berhasil diambil.'
        );
    }

    public function update(UpdateCourseRequest $request, Course $course): JsonResponse
    {
        if (! $this->isOwnerOrAdmin($request->user(), $course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat mengubah kelas milik Anda sendiri.', 403);
        }

        $course->update($request->validated());
        $course->load(['category', 'instructor.role'])
            ->loadCount(['modules', 'enrollments', 'assignments', 'discussions']);

        return $this->successResponse(
            new CourseResource($course),
            'Data kelas berhasil diperbarui.'
        );
    }

    public function destroy(Request $request, Course $course): JsonResponse
    {
        if (! $this->isOwnerOrAdmin($request->user(), $course->instructor_id)) {
            return $this->errorResponse('Anda hanya dapat menghapus kelas milik Anda sendiri.', 403);
        }

        $course->delete();

        return $this->successResponse(
            null,
            'Kelas berhasil dihapus.'
        );
    }
}
