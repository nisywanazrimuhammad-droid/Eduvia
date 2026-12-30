<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Services\YouTubeService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class YouTubeController extends Controller
{
    use ApiResponses;

    public function inspect(Request $request, YouTubeService $youtubeService): JsonResponse
    {
        $validated = $request->validate([
            'url' => ['required', 'string', 'max:500'],
        ]);

        $metadata = $youtubeService->inspectUrl($validated['url'], true);

        if ($metadata === null) {
            return $this->errorResponse(
                'Link YouTube tidak valid. Gunakan format https://www.youtube.com/watch?v=... atau https://youtu.be/...',
                422
            );
        }

        return $this->successResponse(
            $metadata,
            'Informasi video YouTube berhasil diambil.'
        );
    }
}
