<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Services\CourseMediaStorageService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class MediaUploadController extends Controller
{
    use ApiResponses;

    public function storeCourseMedia(
        Request $request,
        CourseMediaStorageService $mediaStorage
    ): JsonResponse {
        $baseValidated = $request->validate([
            'type' => ['required', 'string', 'in:thumbnail,pdf'],
        ], [
            'type.in' => 'Tipe unggahan server hanya mendukung thumbnail (gambar) atau pdf.',
        ]);

        $type = $baseValidated['type'];

        if ($type === 'thumbnail') {
            $request->validate([
                'file' => ['required', 'file', 'image', 'mimes:jpg,jpeg,png,webp', 'max:5120'],
            ]);
            $stored = $mediaStorage->storeThumbnail($request->file('file'));
        } else {
            $request->validate([
                'file' => ['required', 'file', 'mimes:pdf', 'max:20480'],
            ]);
            $stored = $mediaStorage->storePdfModule($request->file('file'));
        }

        return $this->successResponse(
            $stored,
            'File berhasil diunggah ke Laravel Storage.',
            201
        );
    }
}
