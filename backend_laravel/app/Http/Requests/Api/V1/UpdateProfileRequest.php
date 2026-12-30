<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;

class UpdateProfileRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'name' => ['sometimes', 'string', 'max:255'],
            'nim' => ['sometimes', 'required', 'string', 'max:30'],
            'faculty' => ['sometimes', 'nullable', 'string', 'max:100'],
            'fakultas' => ['sometimes', 'nullable', 'string', 'max:100'],
            'major' => ['sometimes', 'nullable', 'string', 'max:100'],
            'jurusan' => ['sometimes', 'nullable', 'string', 'max:100'],
            'notification_enabled' => ['sometimes', 'boolean'],
        ];
    }
}
