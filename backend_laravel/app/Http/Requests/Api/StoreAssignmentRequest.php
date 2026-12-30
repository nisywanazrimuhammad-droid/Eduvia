<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class StoreAssignmentRequest extends FormRequest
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
            'title' => ['required', 'string', 'max:255'],
            'description' => ['nullable', 'string'],
            'type' => ['required', 'string', 'in:assignment,quiz,exam'],
            'deadline' => ['nullable', 'date'],
            'max_points' => ['nullable', 'integer', 'min:1', 'max:1000'],
            'questions' => ['nullable', 'array'],
            'questions.*.question_text' => ['required_with:questions', 'string'],
            'questions.*.type' => ['nullable', 'string', 'in:multiple_choice,essay,true_false'],
            'questions.*.options_json' => ['nullable', 'array'],
            'questions.*.correct_answer_index' => ['nullable', 'integer', 'min:0', 'max:20'],
            'questions.*.points' => ['nullable', 'integer', 'min:1', 'max:500'],
        ];
    }
}
