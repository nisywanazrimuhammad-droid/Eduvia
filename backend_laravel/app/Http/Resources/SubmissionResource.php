<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class SubmissionResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'assignment_id' => $this->assignment_id,
            'student_id' => $this->student_id,
            'answer_text' => $this->answer_text,
            'file_url' => $this->file_url,
            'file_name' => $this->file_name,
            'grade' => $this->grade !== null ? (int) $this->grade : null,
            'feedback' => $this->feedback,
            'is_submitted' => (bool) $this->is_submitted,
            'is_graded' => (bool) $this->is_graded,
            'is_late' => (bool) $this->is_late,
            'submitted_at' => $this->submitted_at?->toIso8601String(),
            'graded_at' => $this->graded_at?->toIso8601String(),
            'student' => new UserSummaryResource($this->whenLoaded('student')),
            'assignment' => $this->whenLoaded('assignment', fn () => [
                'id' => $this->assignment->id,
                'course_id' => $this->assignment->course_id,
                'title' => $this->assignment->title,
                'max_points' => (int) $this->assignment->max_points,
            ]),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
