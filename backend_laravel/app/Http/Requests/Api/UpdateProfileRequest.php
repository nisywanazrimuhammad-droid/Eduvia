<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class UpdateProfileRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user() !== null;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'name' => ['sometimes', 'required', 'string', 'max:255'],
            'avatar_url' => ['sometimes', 'nullable', 'string', 'max:500'],
            'nip' => ['sometimes', 'nullable', 'string', 'max:60'],
            'title' => ['sometimes', 'nullable', 'string', 'max:150'],
            'department' => ['sometimes', 'nullable', 'string', 'max:150'],
            'faculty' => ['sometimes', 'nullable', 'string', 'max:150'],
            'university' => ['sometimes', 'nullable', 'string', 'max:180'],
            'phone' => ['sometimes', 'nullable', 'string', 'max:40'],
            'bio' => ['sometimes', 'nullable', 'string', 'max:2000'],
            'address' => ['sometimes', 'nullable', 'string', 'max:1000'],
            'latitude' => ['sometimes', 'nullable', 'numeric', 'between:-90,90'],
            'longitude' => ['sometimes', 'nullable', 'numeric', 'between:-180,180'],
            'notify_new_submission' => ['sometimes', 'boolean'],
            'notify_forum_discussion' => ['sometimes', 'boolean'],
            'notify_deadline_reminder' => ['sometimes', 'boolean'],
        ];
    }
}
