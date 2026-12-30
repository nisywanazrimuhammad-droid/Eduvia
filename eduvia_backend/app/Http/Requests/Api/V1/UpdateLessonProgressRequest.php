<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;

class UpdateLessonProgressRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'is_completed' => ['required', 'boolean'],
            'last_watched_second' => ['nullable', 'integer', 'min:0', 'max:86400'],
        ];
    }
}
