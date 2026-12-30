<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class CourseResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'category_id' => $this->category_id,
            'category' => new CategoryResource($this->whenLoaded('category')),
            'title' => $this->title,
            'slug' => $this->slug,
            'instructor' => $this->instructor,
            'summary' => $this->summary,
            'description' => $this->description,
            'price' => (float) $this->price,
            'price_formatted' => 'Rp. ' . number_format((float) $this->price, 0, ',', '.'),
            'original_price' => $this->original_price !== null ? (float) $this->original_price : null,
            'original_price_formatted' => $this->original_price !== null
                ? 'Rp. ' . number_format((float) $this->original_price, 0, ',', '.')
                : null,
            'rating' => (float) $this->rating,
            'review_count' => $this->review_count,
            'student_count' => $this->student_count,
            'thumbnail' => $this->thumbnail,
            'tag' => $this->tag,
            'updated_label' => $this->updated_label,
            'is_popular' => $this->is_popular,
            'is_available' => $this->is_available,
            'lessons_count' => $this->whenCounted('lessons'),
            'preview_lessons' => LessonResource::collection($this->whenLoaded('lessons')),
        ];
    }
}
