<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\CategoryResource;
use App\Http\Traits\ApiResponse;
use App\Models\Category;
use Illuminate\Http\JsonResponse;

class CategoryController extends Controller
{
    use ApiResponse;

    public function index(): JsonResponse
    {
        $categories = Category::where('is_active', true)
            ->withCount('courses')
            ->orderBy('id')
            ->get();

        return $this->successResponse(
            data: CategoryResource::collection($categories),
            message: 'Daftar kategori berhasil diambil.'
        );
    }
}
