<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class StoreQuestionRequest extends FormRequest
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
            'question_text' => ['required', 'string'],
            'type' => ['nullable', 'string', 'in:multiple_choice,essay,true_false'],
            'options_json' => ['nullable', 'array'],
            'correct_answer_index' => ['nullable', 'integer', 'min:0', 'max:20'],
            'points' => ['nullable', 'integer', 'min:1', 'max:500'],
        ];
    }
}
