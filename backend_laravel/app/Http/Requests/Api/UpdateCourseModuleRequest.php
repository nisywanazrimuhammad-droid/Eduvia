<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class UpdateCourseModuleRequest extends FormRequest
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
            'title' => ['sometimes', 'required', 'string', 'max:255'],
            'description' => ['sometimes', 'nullable', 'string'],
            'type' => ['sometimes', 'required', 'string', 'in:video,pdf,article,quiz'],
            'file_url' => ['sometimes', 'nullable', 'string', 'max:500'],
            'pdf_file' => ['sometimes', 'nullable', 'file', 'mimes:pdf', 'max:20480'],
            'duration_label' => ['sometimes', 'nullable', 'string', 'max:100'],
            'sort_order' => ['sometimes', 'integer', 'min:1', 'max:10000'],
        ];
    }
}
