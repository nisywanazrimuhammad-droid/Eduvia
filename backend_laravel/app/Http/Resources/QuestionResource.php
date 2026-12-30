<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class QuestionResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $user = $request->user();
        $canSeeAnswerKey = $user && ($user->hasRole('instructor') || $user->hasRole('admin'));

        return [
            'id' => $this->id,
            'assignment_id' => $this->assignment_id,
            'question_text' => $this->question_text,
            'type' => $this->type,
            'options_json' => $this->options_json ?? [],
            'correct_answer_index' => $this->when(
                $canSeeAnswerKey,
                fn () => (int) $this->correct_answer_index
            ),
            'points' => (int) $this->points,
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
