<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class DiscussionResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'course_id' => $this->course_id,
            'user_id' => $this->user_id,
            'module_info' => $this->module_info,
            'question_title' => $this->question_title,
            'question_body' => $this->question_body,
            'attachment_name' => $this->attachment_name,
            'is_answered' => (bool) $this->is_answered,
            'official_answer' => $this->official_answer,
            'answered_by' => $this->answered_by,
            'likes_count' => (int) $this->likes_count,
            'user' => new UserSummaryResource($this->whenLoaded('user')),
            'answerer' => new UserSummaryResource($this->whenLoaded('answerer')),
            'course' => $this->whenLoaded('course', fn () => [
                'id' => $this->course->id,
                'code' => $this->course->code,
                'title' => $this->course->title,
                'instructor_id' => $this->course->instructor_id,
            ]),
            'comments' => DiscussionCommentResource::collection($this->whenLoaded('comments')),
            'comments_count' => $this->whenCounted('comments'),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
