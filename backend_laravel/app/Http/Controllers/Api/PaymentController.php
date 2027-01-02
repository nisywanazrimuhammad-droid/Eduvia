<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Resources\TransactionResource;
use App\Models\Course;
use App\Models\Transaction;
use App\Services\MidtransService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use RuntimeException;

class PaymentController extends Controller
{
    use ApiResponses;

    public function __construct(
        private readonly MidtransService $midtransService
    ) {}

    /**
     * Create a Midtrans Snap payment transaction for a published paid course.
     */
    public function createMidtransSnap(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'course_id' => ['required', 'integer', 'exists:courses,id'],
        ]);

        $course = Course::query()->findOrFail($validated['course_id']);

        try {
            $result = $this->midtransService->createCourseSnapTransaction($request->user(), $course);
        } catch (RuntimeException $e) {
            $code = $e->getCode();
            $status = ($code >= 400 && $code < 600) ? $code : 422;

            return $this->errorResponse($e->getMessage(), $status);
        }

        return $this->successResponse([
            'transaction' => new TransactionResource($result['transaction']),
            'snap_token' => $result['snap_token'],
            'payment_url' => $result['payment_url'],
            'client_key' => $result['client_key'],
            'is_production' => $result['is_production'],
            'is_sandbox_mock' => $result['is_sandbox_mock'],
        ], 'Transaksi pembayaran Midtrans berhasil dibuat.', 201);
    }

    /**
     * Handle Midtrans payment status webhook notification.
     */
    public function midtransCallback(Request $request): JsonResponse
    {
        try {
            $result = $this->midtransService->handleCallback($request->all());
        } catch (RuntimeException $e) {
            $code = $e->getCode();
            $status = ($code >= 400 && $code < 600) ? $code : 400;

            return $this->errorResponse($e->getMessage(), $status);
        }

        if ($result['fulfilled']) {
            $transaction = $result['transaction'];
            $courseTitle = $transaction->course?->title ?? 'Kursus EduVia';

            $this->safeNotifyUser(
                recipient: $transaction->user,
                title: 'Pembayaran Berhasil',
                body: "Pembayaran {$transaction->order_code} untuk kelas \"{$courseTitle}\" telah dikonfirmasi. Anda sudah terdaftar di kelas!",
                category: 'payment',
                data: [
                    'transaction_id' => $transaction->id,
                    'order_code' => $transaction->order_code,
                    'course_id' => $transaction->course_id,
                    'route' => '/courses',
                ]
            );

            $this->safeNotifyUser(
                recipient: $transaction->course?->instructor,
                title: 'Pendapatan Kelas Masuk',
                body: 'Pembayaran Rp '.number_format((float) $transaction->amount, 0, ',', '.')." untuk kelas \"{$courseTitle}\" berhasil masuk ke saldo dompet Anda.",
                category: 'wallet',
                data: [
                    'transaction_id' => $transaction->id,
                    'order_code' => $transaction->order_code,
                    'course_id' => $transaction->course_id,
                    'route' => '/wallet',
                ]
            );
        }

        return $this->successResponse([
            'order_code' => $result['transaction']->order_code,
            'transaction_status' => $result['mapped_status'],
            'gateway_status' => $result['payment']->gateway_status,
            'fulfilled' => $result['fulfilled'],
        ], 'Callback Midtrans berhasil diproses.');
    }

    /**
     * Get payment details and webhook audit logs for a transaction.
     */
    public function show(Request $request, Transaction $transaction): JsonResponse
    {
        if (! $this->isOwnerOrAdmin($request->user(), $transaction->user_id)) {
            return $this->errorResponse('Anda tidak memiliki akses ke detail pembayaran ini.', 403);
        }

        $transaction->load(['course', 'payment.logs']);

        return $this->successResponse(
            new TransactionResource($transaction),
            'Detail pembayaran berhasil diambil.'
        );
    }
}
