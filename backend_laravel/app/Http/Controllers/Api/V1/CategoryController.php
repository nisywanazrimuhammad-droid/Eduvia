<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\CategoryResource;
use App\Models\CourseCategory;
use Illuminate\Http\JsonResponse;

class CategoryController extends Controller
{
    use ApiResponses;

    public function index(): JsonResponse
    {
        $categories = CourseCategory::query()
            ->where('is_active', true)
            ->withCount('courses')
            ->orderBy('id')
            ->get();

        return $this->successResponse(
            data: CategoryResource::collection($categories),
            message: 'Daftar kategori berhasil diambil.'
        );
    }
}
