<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class UpdateBankAccountRequest extends FormRequest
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
            'bank_name' => ['sometimes', 'required', 'string', 'max:60'],
            'account_number' => ['sometimes', 'required', 'string', 'min:5', 'max:50'],
            'account_holder' => ['sometimes', 'required', 'string', 'max:120'],
            'account_type' => ['sometimes', 'string', 'in:bank,ewallet'],
            'is_primary' => ['sometimes', 'boolean'],
        ];
    }
}
