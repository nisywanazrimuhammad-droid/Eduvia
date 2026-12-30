<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class AssignmentResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'course_id' => $this->course_id,
            'title' => $this->title,
            'description' => $this->description,
            'type' => $this->type,
            'deadline' => $this->deadline?->toIso8601String(),
            'max_points' => (int) $this->max_points,
            'course' => $this->whenLoaded('course', fn () => [
                'id' => $this->course->id,
                'code' => $this->course->code,
                'title' => $this->course->title,
                'instructor_id' => $this->course->instructor_id,
            ]),
            'questions' => QuestionResource::collection($this->whenLoaded('questions')),
            'my_submission' => new SubmissionResource($this->whenLoaded('mySubmission')),
            'questions_count' => $this->whenCounted('questions'),
            'submissions_count' => $this->whenCounted('submissions'),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
