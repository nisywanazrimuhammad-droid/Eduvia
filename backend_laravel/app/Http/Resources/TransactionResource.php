<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class TransactionResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'course_id' => $this->course_id,
            'bank_account_id' => $this->bank_account_id,
            'order_code' => $this->order_code,
            'type' => $this->type,
            'amount' => (float) $this->amount,
            'status' => $this->status,
            'description' => $this->description,
            'course' => $this->whenLoaded('course', fn () => [
                'id' => $this->course->id,
                'code' => $this->course->code,
                'title' => $this->course->title,
            ]),
            'bank_account' => new BankAccountResource($this->whenLoaded('bankAccount')),
            'payment' => $this->whenLoaded('payment', fn () => [
                'id' => $this->payment->id,
                'gateway' => $this->payment->gateway,
                'payment_method' => $this->payment->payment_method,
                'snap_token' => $this->payment->snap_token,
                'payment_url' => $this->payment->payment_url,
                'gateway_status' => $this->payment->gateway_status,
                'paid_at' => $this->payment->paid_at?->toIso8601String(),
                'logs' => $this->when(
                    $this->payment->relationLoaded('logs'),
                    fn () => $this->payment->logs->map(fn ($log) => [
                        'id' => $log->id,
                        'event_type' => $log->event_type,
                        'status_code' => $log->status_code,
                        'created_at' => $log->created_at?->toIso8601String(),
                    ])->values()
                ),
            ]),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
