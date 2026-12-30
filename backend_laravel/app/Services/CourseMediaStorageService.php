<?php

namespace App\Services;

use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;

class CourseMediaStorageService
{
    public function storeThumbnail(UploadedFile $file): array
    {
        return $this->storePublicFile($file, 'courses/thumbnails');
    }

    public function storePdfModule(UploadedFile $file): array
    {
        return $this->storePublicFile($file, 'courses/modules/pdfs');
    }

    public function storeSubmissionFile(UploadedFile $file): array
    {
        return $this->storePublicFile($file, 'submissions');
    }

    private function storePublicFile(UploadedFile $file, string $directory): array
    {
        $path = Storage::disk('public')->putFile($directory, $file);
        $url = asset('storage/' . ltrim((string) $path, '/'));

        return [
            'path' => $path,
            'url' => $url,
            'file_name' => $file->getClientOriginalName(),
            'mime_type' => $file->getClientMimeType(),
            'size_bytes' => $file->getSize(),
        ];
    }
}
