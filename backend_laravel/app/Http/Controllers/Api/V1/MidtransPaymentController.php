<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\MidtransCreateRequest;
use App\Http\Resources\Api\V1\OrderResource;
use App\Http\Resources\Api\V1\PaymentResource;
use App\Models\Order;
use App\Services\MidtransService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Response;

class MidtransPaymentController extends Controller
{
    use ApiResponses;

    public function create(MidtransCreateRequest $request, MidtransService $midtransService): JsonResponse
    {
        $validated = $request->validated();
        $order = Order::findOrFail((int) $validated['order_id']);
        $shipmentData = (! empty($validated['send_physical_module']) && ! empty($validated['shipment']))
            ? $validated['shipment']
            : null;

        $result = $midtransService->createSnapTransaction(
            $request->user(),
            $order,
            $shipmentData,
            $validated['payment_method'] ?? null
        );

        return $this->successResponse(
            data: [
                'is_sandbox_mock' => $result['is_sandbox_mock'],
                'snap_token' => $result['snap_token'],
                'redirect_url' => $result['redirect_url'],
                'payment' => new PaymentResource($result['payment']),
                'order' => new OrderResource($result['order']),
            ],
            message: 'Transaksi pembayaran Midtrans Snap berhasil dibuat.'
        );
    }

    public function callback(Request $request, MidtransService $midtransService): JsonResponse
    {
        $validated = $request->validate([
            'order_id' => ['required', 'string', 'max:40'],
            'transaction_status' => ['required', 'string', 'max:40'],
            'status_code' => ['nullable', 'string', 'max:10'],
            'gross_amount' => ['nullable', 'string', 'max:30'],
            'signature_key' => ['nullable', 'string', 'max:255'],
            'fraud_status' => ['nullable', 'string', 'max:30'],
        ]);

        $order = $midtransService->handleCallback(array_merge($request->all(), $validated));

        return $this->successResponse(
            data: new OrderResource($order),
            message: 'Callback pembayaran berhasil diproses.'
        );
    }

    public function finish(Request $request): Response
    {
        $orderCode = e((string) $request->query('order_id', ''));
        $status = e((string) $request->query('transaction_status', 'pending'));

        return response(
            "<!DOCTYPE html><html><head><meta name='viewport' content='width=device-width,initial-scale=1'><title>EduVia Midtrans</title></head>"
            . "<body style='font-family:sans-serif;text-align:center;padding:36px 20px;'>"
            . "<h3>Pembayaran Diproses</h3>"
            . "<p>Order: <strong>{$orderCode}</strong> ({$status})</p>"
            . "<p>Silakan tekan tombol <strong>Cek Status Bayar</strong> di bawah jika belum kembali otomatis.</p>"
            . "</body></html>",
            200,
            ['Content-Type' => 'text/html; charset=UTF-8']
        );
    }
}
