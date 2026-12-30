<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class LessonResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'course_id' => $this->course_id,
            'title' => $this->title,
            'description' => $this->description,
            'type' => $this->type ?? 'video',
            'video_url' => $this->file_url,
            'file_url' => $this->file_url,
            'thumbnail' => $this->thumbnail,
            'duration_label' => $this->duration_label,
            'duration_seconds' => (int) ($this->duration_seconds ?? 0),
            'order_index' => (int) ($this->sort_order ?? 1),
            'is_preview' => (bool) $this->is_preview,
            'is_published' => (bool) $this->is_published,
        ];
    }
}
