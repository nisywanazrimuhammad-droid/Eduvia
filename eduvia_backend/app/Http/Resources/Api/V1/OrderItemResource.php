<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class OrderItemResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'order_id' => $this->order_id,
            'course_id' => $this->course_id,
            'course_title' => $this->course_title,
            'price' => (float) $this->price,
            'price_formatted' => 'Rp. ' . number_format((float) $this->price, 0, ',', '.'),
            'course' => new CourseResource($this->whenLoaded('course')),
        ];
    }
}
