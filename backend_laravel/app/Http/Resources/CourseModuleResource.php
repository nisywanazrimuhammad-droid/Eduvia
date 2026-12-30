<?php

namespace App\Http\Resources;

use App\Services\YouTubeService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class CourseModuleResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $youtube = app(YouTubeService::class);
        $videoId = $youtube->extractVideoId($this->file_url);

        return [
            'id' => $this->id,
            'course_id' => $this->course_id,
            'title' => $this->title,
            'description' => $this->description,
            'type' => $this->type,
            'file_url' => $this->file_url,
            'youtube_video_id' => $videoId,
            'embed_url' => $videoId ? $youtube->buildEmbedUrl($videoId) : null,
            'thumbnail' => $this->thumbnail ?: ($videoId ? $youtube->buildThumbnailUrl($videoId) : null),
            'duration_label' => $this->duration_label,
            'duration_seconds' => (int) ($this->duration_seconds ?? 0),
            'sort_order' => (int) $this->sort_order,
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
