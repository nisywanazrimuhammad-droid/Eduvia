<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class StoreBankAccountRequest extends FormRequest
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
            'bank_name' => ['required', 'string', 'max:60'],
            'account_number' => ['required', 'string', 'min:5', 'max:50'],
            'account_holder' => ['required', 'string', 'max:120'],
            'account_type' => ['nullable', 'string', 'in:bank,ewallet'],
            'is_primary' => ['nullable', 'boolean'],
        ];
    }
}
