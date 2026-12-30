<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\CourseIndexRequest;
use App\Http\Resources\Api\V1\CourseResource;
use App\Http\Traits\ApiResponse;
use App\Models\Course;
use Illuminate\Http\JsonResponse;

class CourseController extends Controller
{
    use ApiResponse;

    public function index(CourseIndexRequest $request): JsonResponse
    {
        return $this->fetchCourses($request);
    }

    public function search(CourseIndexRequest $request): JsonResponse
    {
        return $this->fetchCourses($request, 'Hasil pencarian kursus berhasil diambil.');
    }

    public function show(int $id): JsonResponse
    {
        $course = Course::with([
            'category',
            'lessons' => fn ($query) => $query
                ->where('is_published', true)
                ->where('is_preview', true)
                ->orderBy('order_index'),
        ])
            ->withCount(['lessons' => fn ($query) => $query->where('is_published', true)])
            ->find($id);

        if (! $course) {
            return $this->errorResponse('Kursus tidak ditemukan.', 404);
        }

        return $this->successResponse(
            data: new CourseResource($course),
            message: 'Detail kursus berhasil diambil.'
        );
    }

    private function fetchCourses(CourseIndexRequest $request, string $message = 'Daftar kursus berhasil diambil.'): JsonResponse
    {
        $validated = $request->validated();
        $query = Course::with('category')
            ->withCount(['lessons' => fn ($q) => $q->where('is_published', true)]);

        if (! empty($validated['category_id'])) {
            $query->where('category_id', (int) $validated['category_id']);
        } elseif (! empty($validated['category']) && strtolower($validated['category']) !== 'semua') {
            $catFilter = strtolower(trim($validated['category']));
            $query->whereHas('category', function ($q) use ($catFilter) {
                $q->whereRaw('LOWER(slug) = ?', [$catFilter])
                    ->orWhereRaw('LOWER(name) = ?', [$catFilter]);
            });
        }

        $search = $validated['search'] ?? $validated['q'] ?? null;
        if ($search !== null && trim($search) !== '') {
            $term = '%' . trim($search) . '%';
            $query->where(function ($q) use ($term) {
                $q->where('title', 'like', $term)
                    ->orWhere('instructor', 'like', $term)
                    ->orWhere('description', 'like', $term);
            });
        }

        if (array_key_exists('is_popular', $validated)) {
            $query->where('is_popular', (bool) $validated['is_popular']);
        }

        if (array_key_exists('is_available', $validated)) {
            $query->where('is_available', (bool) $validated['is_available']);
        }

        $sort = $validated['sort'] ?? 'latest';
        match ($sort) {
            'popular' => $query->orderByDesc('is_popular')->orderByDesc('student_count'),
            'price_asc' => $query->orderBy('price'),
            'price_desc' => $query->orderByDesc('price'),
            'rating_desc' => $query->orderByDesc('rating')->orderByDesc('review_count'),
            default => $query->orderBy('id'),
        };

        $perPage = (int) ($validated['per_page'] ?? 10);
        $paginator = $query->paginate($perPage);

        return $this->paginatedResponse(
            $paginator,
            CourseResource::collection($paginator->items()),
            $message
        );
    }
}
