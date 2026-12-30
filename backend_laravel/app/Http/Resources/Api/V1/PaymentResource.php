<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PaymentResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $amount = (float) ($this->amount ?? 0);

        return [
            'id' => $this->id,
            'order_id' => $this->order_id,
            'payment_reference' => $this->payment_reference,
            'snap_token' => $this->snap_token,
            'redirect_url' => $this->payment_url,
            'payment_method' => $this->payment_method,
            'amount' => $amount,
            'amount_formatted' => 'Rp. ' . number_format($amount, 0, ',', '.'),
            'status' => $this->status ?? $this->gateway_status ?? 'pending',
            'paid_at' => $this->paid_at?->toIso8601String(),
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
