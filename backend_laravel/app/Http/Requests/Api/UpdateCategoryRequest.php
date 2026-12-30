<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateCategoryRequest extends FormRequest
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
        $categoryId = $this->route('category');
        if (is_object($categoryId) && method_exists($categoryId, 'getKey')) {
            $categoryId = $categoryId->getKey();
        }

        return [
            'name' => ['sometimes', 'required', 'string', 'max:100'],
            'slug' => [
                'sometimes',
                'nullable',
                'string',
                'max:120',
                Rule::unique('course_categories', 'slug')->ignore($categoryId),
            ],
            'icon' => ['sometimes', 'nullable', 'string', 'max:80'],
        ];
    }
}
