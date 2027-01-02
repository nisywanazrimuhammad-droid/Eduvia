<?php

namespace App\Services;

use App\Models\Course;
use App\Models\Enrollment;
use App\Models\Payment;
use App\Models\PaymentLog;
use App\Models\Transaction;
use App\Models\User;
use App\Models\Wallet;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;
use RuntimeException;

class MidtransService
{
    public function createCourseSnapTransaction(User $buyer, Course $course): array
    {
        if ($course->status !== 'published') {
            throw new RuntimeException('Kursus belum dipublikasikan sehingga belum dapat dibayar.', 422);
        }

        $amount = (int) round((float) $course->price);
        if ($amount <= 0) {
            throw new RuntimeException('Kursus gratis tidak memerlukan pembayaran Midtrans. Silakan daftar langsung melalui endpoint enrollment.', 422);
        }

        $alreadyEnrolled = Enrollment::query()
            ->where('course_id', $course->id)
            ->where('student_id', $buyer->id)
            ->exists();

        if ($alreadyEnrolled) {
            throw new RuntimeException('Anda sudah terdaftar pada kursus ini.', 422);
        }

        $serverKey = trim((string) config('services.midtrans.server_key', ''));
        $clientKey = trim((string) config('services.midtrans.client_key', ''));
        $isProduction = (bool) config('services.midtrans.is_production', false);

        $orderCode = 'EDV-PAY-'.now()->format('YmdHis').'-'.strtoupper(Str::random(5));

        [$transaction, $payment] = DB::transaction(function () use ($buyer, $course, $orderCode, $amount) {
            $transaction = Transaction::query()->create([
                'user_id' => $buyer->id,
                'course_id' => $course->id,
                'order_code' => $orderCode,
                'type' => 'course_purchase',
                'amount' => $amount,
                'status' => 'pending',
                'description' => 'Pembelian kursus: '.$course->title,
            ]);

            $payment = Payment::query()->create([
                'transaction_id' => $transaction->id,
                'gateway' => 'midtrans',
                'payment_method' => 'midtrans_snap',
                'gateway_status' => 'pending',
            ]);

            return [$transaction, $payment];
        });

        $snapToken = null;
        $paymentUrl = null;
        $isSandboxMock = false;
        $eventType = 'snap_created';
        $statusCode = '201';
        $logPayload = [];

        if ($serverKey !== '') {
            $snapEndpoint = $isProduction
                ? 'https://app.midtrans.com/snap/v1/transactions'
                : 'https://app.sandbox.midtrans.com/snap/v1/transactions';

            $requestBody = [
                'transaction_details' => [
                    'order_id' => $orderCode,
                    'gross_amount' => $amount,
                ],
                'item_details' => [
                    [
                        'id' => 'COURSE-'.$course->id,
                        'price' => $amount,
                        'quantity' => 1,
                        'name' => Str::limit($course->title, 50, ''),
                    ],
                ],
                'customer_details' => [
                    'first_name' => $buyer->name,
                    'email' => $buyer->email,
                ],
            ];

            try {
                $response = Http::withBasicAuth($serverKey, '')
                    ->acceptJson()
                    ->timeout(15)
                    ->post($snapEndpoint, $requestBody);

                $statusCode = (string) $response->status();
                $body = $response->json();
                $logPayload = is_array($body) ? $body : ['raw_body' => $response->body()];

                if ($response->successful() && is_array($body) && ! empty($body['token'])) {
                    $snapToken = (string) $body['token'];
                    $paymentUrl = isset($body['redirect_url']) ? (string) $body['redirect_url'] : null;
                } else {
                    Log::warning('Midtrans Snap API returned unexpected response; falling back to sandbox simulation.', [
                        'order_code' => $orderCode,
                        'status' => $response->status(),
                    ]);
                    $isSandboxMock = true;
                    $eventType = 'snap_fallback_mock';
                }
            } catch (\Throwable $e) {
                Log::warning('Midtrans Snap API request failed; falling back to sandbox simulation.', [
                    'order_code' => $orderCode,
                    'error' => $e->getMessage(),
                ]);
                $isSandboxMock = true;
                $eventType = 'snap_fallback_mock';
                $statusCode = '500';
                $logPayload = ['error' => $e->getMessage()];
            }
        } else {
            $isSandboxMock = true;
            $eventType = 'snap_mock_created';
            $logPayload = [
                'note' => 'MIDTRANS_SERVER_KEY belum dikonfigurasi; menggunakan mode simulasi sandbox.',
                'order_id' => $orderCode,
                'gross_amount' => $amount,
            ];
        }

        if ($isSandboxMock) {
            $snapToken = 'MOCK-SNAP-'.strtoupper(Str::random(16));
            $paymentUrl = "https://app.sandbox.midtrans.com/snap/v2/vtweb/{$snapToken}";
        }

        $payment->update([
            'snap_token' => $snapToken,
            'payment_url' => $paymentUrl,
            'payment_method' => $isSandboxMock ? 'midtrans_sandbox_mock' : 'midtrans_snap',
        ]);

        PaymentLog::query()->create([
            'payment_id' => $payment->id,
            'event_type' => $eventType,
            'status_code' => $statusCode,
            'payload_json' => $logPayload,
        ]);

        $transaction->load(['course', 'payment']);

        return [
            'transaction' => $transaction,
            'payment' => $payment->fresh(),
            'snap_token' => $snapToken,
            'payment_url' => $paymentUrl,
            'client_key' => $clientKey !== '' ? $clientKey : null,
            'is_production' => $isProduction,
            'is_sandbox_mock' => $isSandboxMock,
        ];
    }

    /**
     * Handle Midtrans webhook callback idempotently.
     *
     * @param array<string, mixed> $payload
     * @return array{
     *     transaction: Transaction,
     *     payment: Payment,
     *     fulfilled: bool,
     *     mapped_status: string
     * }
     *
     * @throws RuntimeException
     */
    public function handleCallback(array $payload): array
    {
        $orderId = trim((string) ($payload['order_id'] ?? ''));
        $statusCode = trim((string) ($payload['status_code'] ?? ''));
        $grossAmount = trim((string) ($payload['gross_amount'] ?? ''));
        $signatureKey = trim((string) ($payload['signature_key'] ?? ''));
        $transactionStatus = strtolower(trim((string) ($payload['transaction_status'] ?? '')));
        $fraudStatus = strtolower(trim((string) ($payload['fraud_status'] ?? '')));
        $paymentType = trim((string) ($payload['payment_type'] ?? 'midtrans_snap'));

        if ($orderId === '' || $transactionStatus === '') {
            throw new RuntimeException('Payload callback Midtrans tidak lengkap.', 422);
        }

        $serverKey = trim((string) config('services.midtrans.server_key', ''));
        if ($serverKey !== '') {
            $expectedSignature = hash('sha512', $orderId.$statusCode.$grossAmount.$serverKey);
            if ($signatureKey === '' || ! hash_equals($expectedSignature, $signatureKey)) {
                throw new RuntimeException('Signature key Midtrans tidak valid.', 403);
            }
        }

        $mappedStatus = $this->mapGatewayStatus($transactionStatus, $fraudStatus);

        return DB::transaction(function () use (
            $orderId,
            $statusCode,
            $transactionStatus,
            $paymentType,
            $mappedStatus,
            $payload
        ) {
            $transaction = Transaction::query()
                ->with(['course', 'payment', 'user'])
                ->where('order_code', $orderId)
                ->lockForUpdate()
                ->first();

            if (! $transaction) {
                throw new RuntimeException("Transaksi dengan order_code {$orderId} tidak ditemukan.", 404);
            }

            $payment = $transaction->payment ?? Payment::query()->create([
                'transaction_id' => $transaction->id,
                'gateway' => 'midtrans',
                'payment_method' => $paymentType !== '' ? $paymentType : 'midtrans_snap',
                'gateway_status' => 'pending',
            ]);

            PaymentLog::query()->create([
                'payment_id' => $payment->id,
                'event_type' => 'webhook_'.$transactionStatus,
                'status_code' => $statusCode !== '' ? $statusCode : null,
                'payload_json' => $payload,
            ]);

            $wasSuccess = $transaction->status === 'success';
            $fulfilled = false;

            if ($wasSuccess) {
                // Keep finalized success state idempotent against duplicate/late webhooks.
                $payment->update([
                    'gateway_status' => $payment->gateway_status ?? $transactionStatus,
                ]);
            } else {
                $transaction->update([
                    'status' => $mappedStatus,
                ]);

                $payment->update([
                    'payment_method' => $paymentType !== '' ? $paymentType : $payment->payment_method,
                    'gateway_status' => $transactionStatus,
                    'paid_at' => $mappedStatus === 'success' ? now() : $payment->paid_at,
                ]);

                if ($mappedStatus === 'success') {
                    $this->fulfillCoursePurchase($transaction);
                    $fulfilled = true;
                }
            }

            $transaction->load(['course.instructor', 'payment.logs', 'user']);

            return [
                'transaction' => $transaction,
                'payment' => $payment->fresh(),
                'fulfilled' => $fulfilled,
                'mapped_status' => $transaction->status,
            ];
        });
    }

    private function mapGatewayStatus(string $transactionStatus, string $fraudStatus): string
    {
        return match ($transactionStatus) {
            'settlement' => 'success',
            'capture' => ($fraudStatus === '' || $fraudStatus === 'accept') ? 'success' : 'pending',
            'pending' => 'pending',
            'expire' => 'expired',
            'cancel', 'deny', 'failure' => 'failed',
            default => 'pending',
        };
    }

    private function fulfillCoursePurchase(Transaction $transaction): void
    {
        if (! $transaction->course_id) {
            return;
        }

        Enrollment::query()->firstOrCreate(
            [
                'course_id' => $transaction->course_id,
                'student_id' => $transaction->user_id,
            ],
            [
                'progress_percent' => 0,
                'completed_modules' => 0,
                'status' => 'active',
                'enrolled_at' => now(),
            ]
        );

        $course = $transaction->course;
        if (! $course || ! $course->instructor_id) {
            return;
        }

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

        $wallet->update([
            'balance' => round((float) $wallet->balance + (float) $transaction->amount, 2),
            'monthly_income' => round((float) $wallet->monthly_income + (float) $transaction->amount, 2),
        ]);
    }
}
