<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class CourseResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'instructor_id' => $this->instructor_id,
            'category_id' => $this->category_id,
            'code' => $this->code,
            'title' => $this->title,
            'description' => $this->description,
            'price' => (float) $this->price,
            'thumbnail_url' => $this->thumbnail_url,
            'thumbnail_color' => $this->thumbnail_color,
            'thumbnail_color_end' => $this->thumbnail_color_end,
            'status' => $this->status,
            'semester' => $this->semester,
            'room' => $this->room,
            'schedule_summary' => $this->schedule_summary,
            'location_name' => $this->location_name,
            'latitude' => $this->latitude !== null ? (float) $this->latitude : null,
            'longitude' => $this->longitude !== null ? (float) $this->longitude : null,
            'rating_avg' => (float) $this->rating_avg,
            'category' => new CourseCategoryResource($this->whenLoaded('category')),
            'instructor' => new UserSummaryResource($this->whenLoaded('instructor')),
            'modules' => CourseModuleResource::collection($this->whenLoaded('modules')),
            'schedules' => ScheduleResource::collection($this->whenLoaded('schedules')),
            'modules_count' => $this->whenCounted('modules'),
            'enrollments_count' => $this->whenCounted('enrollments'),
            'assignments_count' => $this->whenCounted('assignments'),
            'discussions_count' => $this->whenCounted('discussions'),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
