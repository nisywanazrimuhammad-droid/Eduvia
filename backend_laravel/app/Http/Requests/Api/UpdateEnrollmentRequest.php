<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class UpdateEnrollmentRequest extends FormRequest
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
            'progress_percent' => ['sometimes', 'integer', 'min:0', 'max:100'],
            'completed_modules' => ['sometimes', 'integer', 'min:0'],
            'status' => ['sometimes', 'string', 'in:active,completed,dropped'],
            'issue_certificate' => ['sometimes', 'boolean'],
        ];
    }
}
