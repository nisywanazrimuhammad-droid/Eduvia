<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;

class CourseIndexRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'category' => ['nullable', 'string', 'max:120'],
            'category_id' => ['nullable', 'integer', 'min:1'],
            'search' => ['nullable', 'string', 'max:150'],
            'q' => ['nullable', 'string', 'max:150'],
            'is_popular' => ['nullable', 'boolean'],
            'is_available' => ['nullable', 'boolean'],
            'sort' => ['nullable', 'string', 'in:latest,popular,price_asc,price_desc,rating_desc'],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:50'],
        ];
    }
}
