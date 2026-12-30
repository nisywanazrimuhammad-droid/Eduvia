<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateCourseRequest extends FormRequest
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
        $courseId = $this->route('course');
        if (is_object($courseId) && method_exists($courseId, 'getKey')) {
            $courseId = $courseId->getKey();
        }

        return [
            'category_id' => ['sometimes', 'nullable', 'integer', 'exists:course_categories,id'],
            'code' => [
                'sometimes',
                'nullable',
                'string',
                'max:50',
                Rule::unique('courses', 'code')->ignore($courseId),
            ],
            'title' => ['sometimes', 'required', 'string', 'max:255'],
            'description' => ['sometimes', 'nullable', 'string'],
            'price' => ['sometimes', 'required', 'numeric', 'min:0', 'max:99999999'],
            'thumbnail_url' => ['sometimes', 'nullable', 'string', 'max:500'],
            'thumbnail_color' => ['sometimes', 'nullable', 'string', 'max:20'],
            'thumbnail_color_end' => ['sometimes', 'nullable', 'string', 'max:20'],
            'status' => ['sometimes', 'required', 'string', 'in:active,draft,archived'],
            'semester' => ['sometimes', 'nullable', 'string', 'max:80'],
            'room' => ['sometimes', 'nullable', 'string', 'max:100'],
            'schedule_summary' => ['sometimes', 'nullable', 'string', 'max:120'],
            'location_name' => ['sometimes', 'nullable', 'string', 'max:150'],
            'latitude' => ['sometimes', 'nullable', 'numeric', 'between:-90,90'],
            'longitude' => ['sometimes', 'nullable', 'numeric', 'between:-180,180'],
        ];
    }
}
