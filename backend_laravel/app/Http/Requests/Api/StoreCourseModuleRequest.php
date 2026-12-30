<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class StoreCourseModuleRequest extends FormRequest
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
            'type' => ['required', 'string', 'in:video,pdf,article,quiz'],
            'file_url' => ['nullable', 'string', 'max:500'],
            'pdf_file' => ['nullable', 'file', 'mimes:pdf', 'max:20480'],
            'duration_label' => ['nullable', 'string', 'max:100'],
            'sort_order' => ['nullable', 'integer', 'min:1', 'max:10000'],
        ];
    }
}
