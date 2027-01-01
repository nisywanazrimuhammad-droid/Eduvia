<?php

namespace App\Services;

use App\Models\Order;
use App\Models\Payment;
use App\Models\Shipment;
use App\Models\User;
use Illuminate\Http\Exceptions\HttpResponseException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;

class MidtransService
{
    public function __construct(
        private readonly PaymentFulfillmentService $fulfillmentService
    ) {}

    public function createSnapTransaction(
        User $user,
        Order $order,
        ?array $shipmentData = null,
        ?string $paymentMethod = null
    ): array {
        return DB::transaction(function () use ($user, $order, $shipmentData, $paymentMethod) {
            $lockedOrder = Order::with(['items', 'payments', 'shipment'])
                ->lockForUpdate()
                ->findOrFail($order->id);

            if ($lockedOrder->user_id !== $user->id) {
                throw new HttpResponseException(response()->json([
                    'success' => false,
                    'message' => 'Anda tidak memiliki izin memproses pembayaran pesanan ini.',
                ], 403));
            }

            if (strtoupper((string) $lockedOrder->status) === 'PAID') {
                throw new HttpResponseException(response()->json([
                    'success' => false,
                    'message' => 'Pesanan ini sudah lunas.',
                ], 422));
            }

            $itemsSubtotal = (float) $lockedOrder->items->sum('price');
            $shippingCost = 0.00;

            if ($shipmentData !== null) {
                $shippingCost = (float) ($shipmentData['shipping_cost'] ?? 0);
                Shipment::updateOrCreate(
                    ['order_id' => $lockedOrder->id],
                    [
                        'recipient_name' => $shipmentData['recipient_name'],
                        'address' => $shipmentData['address'],
                        'city_name' => $shipmentData['city_name'],
                        'latitude' => $shipmentData['latitude'] ?? null,
                        'longitude' => $shipmentData['longitude'] ?? null,
                        'courier' => strtoupper($shipmentData['courier']),
                        'service' => $shipmentData['service'],
                        'shipping_cost' => $shippingCost,
                        'status' => 'MENUNGGU',
                    ]
                );
            } elseif ($lockedOrder->shipment) {
                $shippingCost = (float) $lockedOrder->shipment->shipping_cost;
            }

            $grossAmount = (int) round($itemsSubtotal + $shippingCost);
            $lockedOrder->update(['total_amount' => $itemsSubtotal + $shippingCost]);

            $serverKey = (string) config('services.midtrans.server_key');
            $isProduction = (bool) config('services.midtrans.is_production', false);
            $snapUrl = $isProduction
                ? 'https://app.midtrans.com/snap/v1/transactions'
                : 'https://app.sandbox.midtrans.com/snap/v1/transactions';

            $snapToken = null;
            $redirectUrl = null;
            $isSandboxMock = true;

            $existingPayment = $lockedOrder->payments()->latest('id')->first();
            $selectedMethod = strtolower((string) ($paymentMethod ?: $existingPayment?->payment_method ?: ''));

            if ($serverKey !== '') {
                $itemDetails = $lockedOrder->items->map(fn ($item) => [
                    'id' => 'COURSE-' . $item->course_id,
                    'price' => (int) round((float) $item->price),
                    'quantity' => 1,
                    'name' => Str::limit($item->course_title, 48, ''),
                ])->values()->all();

                if ($shippingCost > 0) {
                    $itemDetails[] = [
                        'id' => 'SHIPPING',
                        'price' => (int) round($shippingCost),
                        'quantity' => 1,
                        'name' => 'Ongkos Kirim Modul Cetak',
                    ];
                }

                // Regenerate order_code if this pending order already had a prior Snap attempt
                // so Midtrans never rejects with "order_id has already been taken" on retry.
                if ($existingPayment && ! empty($existingPayment->snap_token)) {
                    $lockedOrder->update([
                        'order_code' => 'EDV-' . now()->format('Ymd') . '-' . strtoupper(Str::random(6)),
                    ]);
                }

                try {
                    $enabledPayments = match ($selectedMethod) {
                        'qris' => ['other_qris', 'gopay'],
                        'ewallet', 'gopay' => ['gopay', 'shopeepay'],
                        'bca' => ['bca_va'],
                        'mandiri' => ['echannel'],
                        'bsi' => ['permata_va', 'bni_va', 'bri_va', 'other_va'],
                        default => [
                            'bca_va',
                            'echannel',
                            'bni_va',
                            'bri_va',
                            'permata_va',
                            'other_va',
                            'other_qris',
                            'gopay',
                            'shopeepay',
                        ],
                    };

                    $buildSnapPayload = static function (string $orderCode, bool $includeChannelFilter) use (
                        $grossAmount,
                        $user,
                        $itemDetails,
                        $enabledPayments
                    ): array {
                        $payload = [
                            'transaction_details' => [
                                'order_id' => $orderCode,
                                'gross_amount' => $grossAmount,
                            ],
                            'customer_details' => [
                                'first_name' => $user->name,
                                'email' => $user->email,
                            ],
                            'item_details' => $itemDetails,
                            'callbacks' => [
                                'finish' => url('/api/v1/payments/midtrans/finish'),
                            ],
                        ];
                        if ($includeChannelFilter) {
                            $payload['enabled_payments'] = $enabledPayments;
                        }
                        return $payload;
                    };

                    $response = Http::withBasicAuth($serverKey, '')
                        ->acceptJson()
                        ->timeout(15)
                        ->post($snapUrl, $buildSnapPayload($lockedOrder->order_code, true));

                    if ($response->status() === 400 && str_contains($response->body(), 'already been taken')) {
                        $lockedOrder->update([
                            'order_code' => 'EDV-' . now()->format('Ymd') . '-' . strtoupper(Str::random(6)),
                        ]);
                        $response = Http::withBasicAuth($serverKey, '')
                            ->acceptJson()
                            ->timeout(15)
                            ->post($snapUrl, $buildSnapPayload($lockedOrder->order_code, true));
                    }

                    if ($response->status() === 400) {
                        $response = Http::withBasicAuth($serverKey, '')
                            ->acceptJson()
                            ->timeout(15)
                            ->post($snapUrl, $buildSnapPayload($lockedOrder->order_code, false));
                    }

                    if ($response->successful()) {
                        $snapToken = $response->json('token');
                        $redirectUrl = $response->json('redirect_url');
                        $isSandboxMock = false;
                    } else {
                        Log::warning('Midtrans Snap API error response', [
                            'status' => $response->status(),
                            'body' => $response->body(),
                        ]);
                        throw new HttpResponseException(response()->json([
                            'success' => false,
                            'message' => 'Gagal membuat transaksi Midtrans Snap. Periksa kunci Sandbox atau coba ulangi.',
                        ], 502));
                    }
                } catch (HttpResponseException $e) {
                    throw $e;
                } catch (\Throwable $e) {
                    Log::warning('Midtrans Snap connection failed.', [
                        'error' => $e->getMessage(),
                    ]);
                    throw new HttpResponseException(response()->json([
                        'success' => false,
                        'message' => 'Tidak dapat menghubungi server Midtrans Sandbox saat ini.',
                    ], 502));
                }
            }

            if ($snapToken === null) {
                $snapToken = 'SNAP-MOCK-' . strtoupper(Str::random(16));
                $redirectUrl = "https://app.sandbox.midtrans.com/snap/v2/vtweb/{$snapToken}";
                $isSandboxMock = true;
            }

            $payment = $existingPayment;
            $paymentReference = $payment?->payment_reference ?? ('PAY-' . now()->format('Ymd') . '-' . strtoupper(Str::random(8)));

            if ($payment) {
                $payment->update([
                    'payment_reference' => $paymentReference,
                    'snap_token' => $snapToken,
                    'payment_url' => $redirectUrl,
                    'gateway' => 'midtrans',
                    'payment_method' => $selectedMethod !== '' ? $selectedMethod : 'midtrans_snap',
                    'amount' => $lockedOrder->total_amount,
                    'status' => 'pending',
                    'gateway_status' => 'pending',
                ]);
            } else {
                $payment = Payment::create([
                    'order_id' => $lockedOrder->id,
                    'user_id' => $user->id,
                    'payment_reference' => $paymentReference,
                    'snap_token' => $snapToken,
                    'payment_url' => $redirectUrl,
                    'gateway' => 'midtrans',
                    'payment_method' => $selectedMethod !== '' ? $selectedMethod : 'midtrans_snap',
                    'amount' => $lockedOrder->total_amount,
                    'status' => 'pending',
                    'gateway_status' => 'pending',
                ]);
            }

            return [
                'is_sandbox_mock' => $isSandboxMock,
                'snap_token' => $snapToken,
                'redirect_url' => $redirectUrl,
                'payment' => $payment->fresh(),
                'order' => $lockedOrder->fresh(['items.course.category', 'payments', 'shipment']),
            ];
        });
    }

    public function handleCallback(array $payload): Order
    {
        $orderCode = (string) ($payload['order_id'] ?? '');
        $statusCode = (string) ($payload['status_code'] ?? '');
        $grossAmount = (string) ($payload['gross_amount'] ?? '');
        $signatureKey = (string) ($payload['signature_key'] ?? '');
        $transactionStatus = strtolower((string) ($payload['transaction_status'] ?? ''));
        $fraudStatus = strtolower((string) ($payload['fraud_status'] ?? 'accept'));

        $serverKey = (string) config('services.midtrans.server_key');
        if ($serverKey !== '') {
            $expectedSignature = hash('sha512', $orderCode . $statusCode . $grossAmount . $serverKey);
            if (! hash_equals($expectedSignature, $signatureKey)) {
                throw new HttpResponseException(response()->json([
                    'success' => false,
                    'message' => 'Signature callback Midtrans tidak valid.',
                ], 403));
            }
        }

        $order = Order::with(['payments'])->where('order_code', $orderCode)->first();
        if (! $order) {
            throw new HttpResponseException(response()->json([
                'success' => false,
                'message' => 'Pesanan tidak ditemukan.',
            ], 404));
        }

        return $this->applyGatewayStatus($order, $payload);
    }

    /**
     * Poll Midtrans Status API for pending real-Snap orders (works on localhost even without webhook tunneling).
     */
    public function syncTransactionStatus(Order $order): Order
    {
        if (strtoupper((string) $order->status) !== 'PENDING') {
            return $order;
        }

        $serverKey = trim((string) config('services.midtrans.server_key', ''));
        if ($serverKey === '') {
            return $order;
        }

        $latestPayment = $order->payments()->latest('id')->first();
        $snapToken = (string) ($latestPayment?->snap_token ?? '');
        if ($snapToken === '' || str_starts_with($snapToken, 'SNAP-MOCK-')) {
            return $order;
        }

        $isProduction = (bool) config('services.midtrans.is_production', false);
        $statusBaseUrl = $isProduction
            ? 'https://api.midtrans.com/v2'
            : 'https://api.sandbox.midtrans.com/v2';

        try {
            $response = Http::withBasicAuth($serverKey, '')
                ->acceptJson()
                ->timeout(10)
                ->get("{$statusBaseUrl}/{$order->order_code}/status");

            if ($response->successful()) {
                $payload = $response->json();
                if (is_array($payload)) {
                    return $this->applyGatewayStatus($order, $payload);
                }
            }
        } catch (\Throwable $e) {
            Log::warning('Midtrans status check failed.', [
                'order_code' => $order->order_code,
                'error' => $e->getMessage(),
            ]);
        }

        return $order;
    }

    private function applyGatewayStatus(Order $order, array $payload): Order
    {
        $transactionStatus = strtolower((string) ($payload['transaction_status'] ?? ''));
        $fraudStatus = strtolower((string) ($payload['fraud_status'] ?? 'accept'));

        if ($transactionStatus === 'settlement' || ($transactionStatus === 'capture' && $fraudStatus === 'accept')) {
            return $this->fulfillmentService->fulfillPaidOrder($order, $payload);
        }

        if (in_array($transactionStatus, ['deny', 'cancel', 'expire'], true)) {
            $mapped = match ($transactionStatus) {
                'expire' => 'EXPIRED',
                'cancel' => 'CANCELLED',
                default => 'FAILED',
            };

            $order->update(['status' => $mapped]);
            $payment = $order->payments()->latest('id')->first();
            if ($payment) {
                $payment->update([
                    'status' => $mapped,
                    'gateway_status' => $transactionStatus,
                    'payload' => $payload,
                ]);
            }
        }

        return $order->fresh(['items.course.category', 'payments', 'shipment']);
    }
}
