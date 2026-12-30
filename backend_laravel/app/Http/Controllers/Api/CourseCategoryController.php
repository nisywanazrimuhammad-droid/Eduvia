<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\StoreCategoryRequest;
use App\Http\Requests\Api\UpdateCategoryRequest;
use App\Http\Resources\CourseCategoryResource;
use App\Models\CourseCategory;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Str;

class CourseCategoryController extends Controller
{
    use ApiResponses;

    public function index(): JsonResponse
    {
        $categories = CourseCategory::query()
            ->withCount('courses')
            ->orderBy('name')
            ->get();

        return $this->successResponse(
            CourseCategoryResource::collection($categories),
            'Daftar kategori kursus berhasil diambil.'
        );
    }

    public function show(CourseCategory $category): JsonResponse
    {
        $category->loadCount('courses');

        return $this->successResponse(
            new CourseCategoryResource($category),
            'Detail kategori kursus berhasil diambil.'
        );
    }

    public function store(StoreCategoryRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $slug = $validated['slug'] ?? Str::slug($validated['name']);

        $category = CourseCategory::query()->create([
            'name' => $validated['name'],
            'slug' => $slug,
            'icon' => $validated['icon'] ?? 'school',
        ]);

        return $this->successResponse(
            new CourseCategoryResource($category),
            'Kategori kursus berhasil dibuat.',
            201
        );
    }

    public function update(UpdateCategoryRequest $request, CourseCategory $category): JsonResponse
    {
        $validated = $request->validated();
        if (isset($validated['name']) && ! array_key_exists('slug', $validated)) {
            $validated['slug'] = $category->slug;
        }

        $category->update($validated);
        $category->loadCount('courses');

        return $this->successResponse(
            new CourseCategoryResource($category),
            'Kategori kursus berhasil diperbarui.'
        );
    }

    public function destroy(CourseCategory $category): JsonResponse
    {
        $category->delete();

        return $this->successResponse(
            null,
            'Kategori kursus berhasil dihapus.'
        );
    }
}
