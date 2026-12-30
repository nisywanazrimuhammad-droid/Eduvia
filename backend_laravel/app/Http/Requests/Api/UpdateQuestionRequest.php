<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class UpdateQuestionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'question_text' => ['sometimes', 'required', 'string'],
            'type' => ['sometimes', 'string', 'in:multiple_choice,essay,true_false'],
            'options_json' => ['sometimes', 'nullable', 'array'],
            'correct_answer_index' => ['sometimes', 'integer', 'min:0', 'max:20'],
            'points' => ['sometimes', 'integer', 'min:1', 'max:500'],
        ];
    }
}
