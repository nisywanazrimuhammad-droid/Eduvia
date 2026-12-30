<?php

namespace App\Services;

use App\Models\Cart;
use App\Models\Course;
use App\Models\Enrollment;
use App\Models\Order;
use App\Models\Transaction;
use App\Models\User;
use App\Models\Wallet;
use Illuminate\Support\Facades\DB;

class PaymentFulfillmentService
{
    public function __construct(
        private readonly FcmService $fcmService
    ) {}

    /**
     * Mark order & payment as PAID, activate student enrollments,
     * credit instructor wallets + record income transactions (idempotently),
     * clear cart items, and send notifications.
     */
    public function fulfillPaidOrder(Order $order, ?array $gatewayPayload = null): Order
    {
        $result = DB::transaction(function () use ($order, $gatewayPayload) {
            $lockedOrder = Order::with(['items.course.instructor', 'payments', 'user'])
                ->lockForUpdate()
                ->findOrFail($order->id);

            $wasAlreadyPaid = strtoupper((string) $lockedOrder->status) === 'PAID';

            $lockedOrder->update(['status' => 'PAID']);

            $payment = $lockedOrder->payments()->latest('id')->first();
            if ($payment) {
                $payment->update([
                    'status' => 'PAID',
                    'gateway_status' => 'settlement',
                    'paid_at' => $payment->paid_at ?? now(),
                    'payload' => $gatewayPayload ?? $payment->payload,
                ]);
            }

            $courseIds = [];
            $instructorAlerts = [];

            foreach ($lockedOrder->items as $item) {
                $courseIds[] = $item->course_id;
                Enrollment::firstOrCreate(
                    [
                        'student_id' => $lockedOrder->user_id,
                        'course_id' => $item->course_id,
                    ],
                    [
                        'order_id' => $lockedOrder->id,
                        'progress_percent' => 0,
                        'completed_modules' => 0,
                        'status' => 'active',
                        'enrolled_at' => now(),
                    ]
                );

                if (! $wasAlreadyPaid) {
                    $course = $item->course ?? Course::query()->with('instructor')->find($item->course_id);
                    if ($course) {
                        $course->increment('student_count');

                        $amount = round((float) $item->price, 2);
                        if ($course->instructor_id && $amount > 0) {
                            $wallet = Wallet::query()
                                ->where('user_id', $course->instructor_id)
                                ->lockForUpdate()
                                ->first();

                            if (! $wallet) {
                                $wallet = Wallet::query()->create([
                                    'user_id' => $course->instructor_id,
                                    'balance' => 0,
                                    'monthly_income' => 0,
                                ]);
                            }

                            $wallet->increment('balance', $amount);
                            $wallet->increment('monthly_income', $amount);

                            $txOrderCode = sprintf('%s-C%d', $lockedOrder->order_code, $course->id);
                            $tx = Transaction::query()->firstOrCreate(
                                ['order_code' => $txOrderCode],
                                [
                                    'user_id' => $course->instructor_id,
                                    'course_id' => $course->id,
                                    'type' => 'instructor_income',
                                    'amount' => $amount,
                                    'status' => 'paid',
                                    'description' => "Penjualan Kelas {$item->course_title} ({$lockedOrder->order_code})",
                                ]
                            );

                            if ($payment && $payment->transaction_id === null && $lockedOrder->items->count() === 1) {
                                $payment->update(['transaction_id' => $tx->id]);
                            }

                            if ($course->instructor) {
                                $instructorAlerts[] = [
                                    'user' => $course->instructor,
                                    'amount' => $amount,
                                    'course_title' => $item->course_title,
                                    'course_id' => $course->id,
                                    'order_code' => $lockedOrder->order_code,
                                ];
                            }
                        }
                    }
                }
            }

            if ($courseIds !== []) {
                $cart = Cart::where('user_id', $lockedOrder->user_id)->first();
                if ($cart) {
                    $cart->items()->whereIn('course_id', $courseIds)->delete();
                }
            }

            return [
                'order' => $lockedOrder->fresh(['items.course.category', 'payments', 'shipment']),
                'should_notify' => ! $wasAlreadyPaid,
                'instructor_alerts' => $instructorAlerts,
            ];
        });

        /** @var Order $fulfilledOrder */
        $fulfilledOrder = $result['order'];

        if ($result['should_notify']) {
            if ($fulfilledOrder->user instanceof User) {
                $this->fcmService->safeSendToUser(
                    user: $fulfilledOrder->user,
                    title: 'Pembayaran Berhasil!',
                    body: "Pembayaran untuk pesanan {$fulfilledOrder->order_code} telah lunas. Kursus kini aktif di Kursus Saya.",
                    category: 'payment',
                    data: [
                        'order_id' => $fulfilledOrder->id,
                        'order_code' => $fulfilledOrder->order_code,
                    ]
                );
            }

            foreach ($result['instructor_alerts'] as $alert) {
                $formattedAmount = number_format((float) $alert['amount'], 0, ',', '.');
                $this->fcmService->safeSendToUser(
                    user: $alert['user'],
                    title: 'Pendapatan Masuk',
                    body: "Rp {$formattedAmount} dari pembelian kelas {$alert['course_title']} ({$alert['order_code']}).",
                    category: 'transaction',
                    data: [
                        'course_id' => $alert['course_id'],
                        'order_code' => $alert['order_code'],
                    ]
                );
            }
        }

        return $fulfilledOrder;
    }
}
