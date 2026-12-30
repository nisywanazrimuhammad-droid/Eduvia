<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class StoreDiscussionRequest extends FormRequest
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
            'module_info' => ['nullable', 'string', 'max:120'],
            'question_title' => ['required', 'string', 'max:255'],
            'question_body' => ['required', 'string'],
            'attachment_name' => ['nullable', 'string', 'max:255'],
        ];
    }
}
