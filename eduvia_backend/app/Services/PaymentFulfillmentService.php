<?php

namespace App\Services;

use App\Models\AppNotification;
use App\Models\Cart;
use App\Models\Enrollment;
use App\Models\Order;
use App\Models\PaymentLog;
use App\Models\Wallet;
use Illuminate\Support\Facades\DB;

class PaymentFulfillmentService
{
    public function __construct(
        private readonly FcmService $fcmService
    ) {}

    /**
     * Menandai order & payment sebagai PAID, menerbitkan enrollment,
     * membersihkan item terkait di keranjang, dan mengirim notifikasi.
     */
    public function fulfillPaidOrder(Order $order, ?array $gatewayPayload = null): Order
    {
        $fulfilledOrder = DB::transaction(function () use ($order, $gatewayPayload) {
            $lockedOrder = Order::with(['items.course', 'payments', 'user'])
                ->lockForUpdate()
                ->findOrFail($order->id);

            $wasAlreadyPaid = strtoupper($lockedOrder->status) === 'PAID';

            $lockedOrder->update(['status' => 'PAID']);

            $payment = $lockedOrder->payments()->latest()->first();
            if ($payment) {
                $payment->update([
                    'status' => 'PAID',
                    'paid_at' => $payment->paid_at ?? now(),
                    'payload' => $gatewayPayload ?? $payment->payload,
                ]);
            }

            PaymentLog::create([
                'payment_id' => $payment?->id,
                'order_id' => $lockedOrder->id,
                'event_type' => $wasAlreadyPaid ? 'order_paid_duplicate' : 'order_paid',
                'status_code' => (string) ($gatewayPayload['status_code'] ?? '200'),
                'payload_json' => $gatewayPayload ?? [
                    'order_code' => $lockedOrder->order_code,
                    'status' => 'PAID',
                ],
            ]);

            $courseIds = [];
            foreach ($lockedOrder->items as $item) {
                $courseIds[] = $item->course_id;
                Enrollment::firstOrCreate(
                    [
                        'user_id' => $lockedOrder->user_id,
                        'course_id' => $item->course_id,
                    ],
                    [
                        'order_id' => $lockedOrder->id,
                        'status' => 'active',
                        'progress_percent' => 0.00,
                        'enrolled_at' => now(),
                    ]
                );

                // Credit instructor wallet idempotently only on first transition to PAID.
                if (! $wasAlreadyPaid && $item->course?->instructor_id) {
                    $wallet = Wallet::where('user_id', $item->course->instructor_id)
                        ->lockForUpdate()
                        ->first();

                    if (! $wallet) {
                        $wallet = Wallet::create([
                            'user_id' => $item->course->instructor_id,
                            'balance' => 0,
                            'monthly_income' => 0,
                        ]);
                    }

                    $earning = (float) $item->price;
                    if ($earning > 0) {
                        $wallet->update([
                            'balance' => round((float) $wallet->balance + $earning, 2),
                            'monthly_income' => round((float) $wallet->monthly_income + $earning, 2),
                        ]);
                    }
                }
            }

            if ($courseIds !== []) {
                $cart = Cart::where('user_id', $lockedOrder->user_id)->first();
                if ($cart) {
                    $cart->items()->whereIn('course_id', $courseIds)->delete();
                }
            }

            if (! $wasAlreadyPaid) {
                AppNotification::create([
                    'user_id' => $lockedOrder->user_id,
                    'title' => 'Pembayaran Berhasil!',
                    'body' => "Pembayaran untuk pesanan {$lockedOrder->order_code} telah lunas. Kursus kini aktif di Kursus Saya.",
                    'type' => 'payment',
                    'data' => [
                        'order_id' => $lockedOrder->id,
                        'order_code' => $lockedOrder->order_code,
                    ],
                    'is_read' => false,
                    'sent_at' => now(),
                ]);
            }

            return $lockedOrder->fresh(['items.course', 'payments', 'shipment']);
        });

        // Push notification non-blocking setelah transaksi database commit
        if ($fulfilledOrder->user) {
            $this->fcmService->sendToUser(
                $fulfilledOrder->user,
                'Pembayaran Berhasil!',
                "Pembayaran untuk pesanan {$fulfilledOrder->order_code} telah dikonfirmasi.",
                ['order_code' => $fulfilledOrder->order_code, 'type' => 'payment']
            );
        }

        return $fulfilledOrder;
    }
}
