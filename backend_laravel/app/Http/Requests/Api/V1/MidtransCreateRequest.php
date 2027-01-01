<?php

namespace App\Http\Requests\Api\V1;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class MidtransCreateRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'order_id' => ['required', 'integer', Rule::exists('orders', 'id')],
            'payment_method' => ['nullable', 'string', 'in:bca,bsi,cod,qris,mandiri,ewallet,gopay'],
            'send_physical_module' => ['nullable', 'boolean'],
            'shipment' => ['required_if:send_physical_module,true', 'nullable', 'array'],
            'shipment.recipient_name' => ['required_with:shipment', 'string', 'max:150'],
            'shipment.address' => ['required_with:shipment', 'string', 'max:1000'],
            'shipment.city_name' => ['required_with:shipment', 'string', 'max:120'],
            'shipment.latitude' => ['nullable', 'numeric', 'between:-90,90'],
            'shipment.longitude' => ['nullable', 'numeric', 'between:-180,180'],
            'shipment.courier' => ['required_with:shipment', 'string', 'in:jne,pos,tiki,JNE,POS,TIKI'],
            'shipment.service' => ['required_with:shipment', 'string', 'max:60'],
            'shipment.shipping_cost' => ['required_with:shipment', 'numeric', 'min:0'],
        ];
    }
}
