<?php

namespace App\Http\Resources\Api\V1;

use App\Services\YouTubeService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class LessonResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $youtube = app(YouTubeService::class);
        $videoId = $youtube->extractVideoId($this->file_url);

        return [
            'id' => $this->id,
            'course_id' => $this->course_id,
            'title' => $this->title,
            'description' => $this->description,
            'type' => $this->type ?? 'video',
            'video_url' => $this->file_url,
            'file_url' => $this->file_url,
            'youtube_video_id' => $videoId,
            'embed_url' => $videoId ? $youtube->buildEmbedUrl($videoId) : null,
            'thumbnail' => $this->thumbnail ?: ($videoId ? $youtube->buildThumbnailUrl($videoId) : null),
            'duration_label' => $this->duration_label,
            'duration_seconds' => (int) ($this->duration_seconds ?? 0),
            'order_index' => (int) ($this->sort_order ?? 1),
            'is_preview' => (bool) $this->is_preview,
            'is_published' => (bool) $this->is_published,
        ];
    }
}
