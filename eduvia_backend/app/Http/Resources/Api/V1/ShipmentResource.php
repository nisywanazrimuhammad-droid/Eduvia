<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ShipmentResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'order_id' => $this->order_id,
            'recipient_name' => $this->recipient_name,
            'address' => $this->address,
            'city_name' => $this->city_name,
            'latitude' => $this->latitude !== null ? (float) $this->latitude : null,
            'longitude' => $this->longitude !== null ? (float) $this->longitude : null,
            'courier' => $this->courier,
            'service' => $this->service,
            'shipping_cost' => (float) $this->shipping_cost,
            'shipping_cost_formatted' => 'Rp. ' . number_format((float) $this->shipping_cost, 0, ',', '.'),
            'tracking_number' => $this->tracking_number,
            'status' => $this->status,
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
