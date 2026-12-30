<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreOrderRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'from_cart' => ['nullable', 'boolean'],
            'course_ids' => ['required_unless:from_cart,true', 'array', 'min:1'],
            'course_ids.*' => [
                'required',
                'integer',
                'distinct',
                Rule::exists('courses', 'id')->whereNull('deleted_at'),
            ],
            'payment_method' => ['nullable', 'string', 'in:bca,bsi,cod,qris,mandiri'],
            'notes' => ['nullable', 'string', 'max:500'],
        ];
    }
}
