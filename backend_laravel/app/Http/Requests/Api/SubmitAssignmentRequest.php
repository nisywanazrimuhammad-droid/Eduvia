<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class SubmitAssignmentRequest extends FormRequest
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
            'answer_text' => ['required_without_all:file_url,file_name,submission_file', 'nullable', 'string'],
            'file_url' => ['nullable', 'string', 'max:500'],
            'file_name' => ['nullable', 'string', 'max:255'],
            'submission_file' => ['nullable', 'file', 'mimes:pdf,doc,docx,zip,png,jpg,jpeg', 'max:10240'],
        ];
    }
}
