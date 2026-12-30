<?php

namespace App\Services;

use App\Models\AppNotification;
use App\Models\Cart;
use App\Models\Enrollment;
use App\Models\Order;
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
            $lockedOrder = Order::with(['items', 'payments', 'user'])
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
