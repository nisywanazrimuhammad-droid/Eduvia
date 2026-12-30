<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class CartResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $items = $this->relationLoaded('items') ? $this->items : collect();
        $totalAmount = $items->sum(fn ($item) => (float) ($item->course?->price ?? 0));

        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'items_count' => $items->count(),
            'total_amount' => $totalAmount,
            'total_amount_formatted' => 'Rp. ' . number_format($totalAmount, 0, ',', '.'),
            'items' => CartItemResource::collection($this->whenLoaded('items')),
        ];
    }
}
