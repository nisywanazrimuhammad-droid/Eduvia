<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;

class CheckOngkirRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'destination_city_id' => ['nullable', 'string', 'max:20'],
            'destination_city_name' => ['required_without:destination_city_id', 'nullable', 'string', 'max:120'],
            'weight' => ['nullable', 'integer', 'min:100', 'max:30000'],
            'courier' => ['required', 'string', 'in:jne,pos,tiki,JNE,POS,TIKI'],
        ];
    }
}
