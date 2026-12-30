<?php

namespace App\Http\Requests\Api;

use Illuminate\Foundation\Http\FormRequest;

class RegisterFcmTokenRequest extends FormRequest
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
            'token' => ['required', 'string', 'min:10', 'max:500'],
            'device_type' => ['nullable', 'string', 'in:android,ios,web'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'token.required' => 'Token FCM perangkat wajib disertakan.',
            'token.max' => 'Panjang token FCM melebihi batas maksimal 500 karakter.',
            'device_type.in' => 'Tipe perangkat harus android, ios, atau web.',
        ];
    }
}
