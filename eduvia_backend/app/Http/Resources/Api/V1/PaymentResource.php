<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PaymentResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'order_id' => $this->order_id,
            'payment_reference' => $this->payment_reference,
            'snap_token' => $this->snap_token,
            'redirect_url' => $this->redirect_url,
            'payment_method' => $this->payment_method,
            'amount' => (float) $this->amount,
            'amount_formatted' => 'Rp. ' . number_format((float) $this->amount, 0, ',', '.'),
            'status' => $this->status,
            'paid_at' => $this->paid_at?->toIso8601String(),
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
