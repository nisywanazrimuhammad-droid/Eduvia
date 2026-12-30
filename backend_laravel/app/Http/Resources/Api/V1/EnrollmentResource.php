<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class EnrollmentResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->student_id,
            'course_id' => $this->course_id,
            'order_id' => $this->order_id,
            'status' => $this->status,
            'progress_percent' => (float) $this->progress_percent,
            'certificate_code' => $this->certificate_code,
            'enrolled_at' => $this->enrolled_at?->toIso8601String(),
            'completed_at' => $this->completed_at?->toIso8601String(),
            'course' => new CourseResource($this->whenLoaded('course')),
            'learning_progress' => LearningProgressResource::collection($this->whenLoaded('learningProgress')),
        ];
    }
}
