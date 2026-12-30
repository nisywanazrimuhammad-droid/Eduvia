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
            'video_url' => $this->video_url,
            'thumbnail' => $this->thumbnail,
            'duration_seconds' => $this->duration_seconds,
            'order_index' => $this->order_index,
            'is_preview' => $this->is_preview,
            'is_published' => $this->is_published,
        ];
    }
}
