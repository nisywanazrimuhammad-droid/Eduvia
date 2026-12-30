<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class StoreCourseRequest extends FormRequest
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
            'category_id' => ['nullable', 'integer', 'exists:course_categories,id'],
            'code' => ['nullable', 'string', 'max:50', 'unique:courses,code'],
            'title' => ['required', 'string', 'max:255'],
            'instructor_name' => ['nullable', 'string', 'max:150'],
            'summary' => ['nullable', 'string'],
            'description' => ['nullable', 'string'],
            'price' => ['required', 'numeric', 'min:0', 'max:99999999'],
            'original_price' => ['nullable', 'numeric', 'min:0', 'max:99999999'],
            'thumbnail_url' => ['nullable', 'string', 'max:500'],
            'thumbnail_file' => ['nullable', 'file', 'image', 'mimes:jpg,jpeg,png,webp', 'max:5120'],
            'thumbnail_color' => ['nullable', 'string', 'max:20'],
            'thumbnail_color_end' => ['nullable', 'string', 'max:20'],
            'status' => ['nullable', 'string', 'in:active,draft,archived'],
            'tag' => ['nullable', 'string', 'max:50'],
            'is_available' => ['nullable', 'boolean'],
            'semester' => ['nullable', 'string', 'max:80'],
            'room' => ['nullable', 'string', 'max:100'],
            'schedule_summary' => ['nullable', 'string', 'max:120'],
            'location_name' => ['nullable', 'string', 'max:150'],
            'latitude' => ['nullable', 'numeric', 'between:-90,90'],
            'longitude' => ['nullable', 'numeric', 'between:-180,180'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'title.required' => 'Judul kelas wajib diisi.',
            'price.required' => 'Harga kelas wajib diisi.',
            'status.in' => 'Status kelas harus active, draft, atau archived.',
        ];
    }
}
