<?php

namespace App\Http\Resources\Api\V1;

use App\Http\Resources\ScheduleResource;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class CourseResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $instructorDisplay = $this->instructor?->name
            ?? $this->instructor_name
            ?? 'Instruktur EduVia';

        return [
            'id' => $this->id,
            'instructor_id' => $this->instructor_id,
            'category_id' => $this->category_id,
            'category' => new CategoryResource($this->whenLoaded('category')),
            'title' => $this->title,
            'slug' => $this->slug,
            'instructor' => $instructorDisplay,
            'summary' => $this->summary,
            'description' => $this->description,
            'price' => (float) $this->price,
            'price_formatted' => 'Rp. ' . number_format((float) $this->price, 0, ',', '.'),
            'original_price' => $this->original_price !== null ? (float) $this->original_price : null,
            'original_price_formatted' => $this->original_price !== null
                ? 'Rp. ' . number_format((float) $this->original_price, 0, ',', '.')
                : null,
            'rating' => (float) ($this->rating_avg ?? 0),
            'review_count' => (int) ($this->review_count ?? 0),
            'student_count' => (int) ($this->student_count ?? 0),
            'thumbnail' => $this->thumbnail_url,
            'tag' => $this->tag,
            'updated_label' => $this->updated_label,
            'is_popular' => (bool) $this->is_popular,
            'is_available' => (bool) $this->is_available,
            'lessons_count' => $this->whenCounted('lessons'),
            'preview_lessons' => LessonResource::collection($this->whenLoaded('lessons')),
            'schedules' => ScheduleResource::collection($this->whenLoaded('schedules')),
        ];
    }
}
