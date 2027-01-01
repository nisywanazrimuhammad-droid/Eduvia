<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\StoreOrderRequest;
use App\Http\Resources\Api\V1\OrderResource;
use App\Models\Order;
use App\Services\MidtransService;
use App\Services\OrderService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class OrderController extends Controller
{
    use ApiResponses;

    public function index(Request $request): JsonResponse
    {
        $perPage = min(max((int) $request->query('per_page', 10), 1), 50);

        $paginator = Order::with(['items.course.category', 'items.course.instructor', 'payments', 'shipment'])
            ->where('user_id', $request->user()->id)
            ->latest()
            ->paginate($perPage);

        return $this->paginatedResponse(
            $paginator,
            OrderResource::collection($paginator->items()),
            'Riwayat pesanan berhasil diambil.'
        );
    }

    public function store(StoreOrderRequest $request, OrderService $orderService): JsonResponse
    {
        $order = $orderService->createOrder($request->user(), $request->validated());

        return $this->successResponse(
            data: new OrderResource($order),
            message: 'Pesanan berhasil dibuat dengan status menunggu pembayaran.',
            status: 201
        );
    }

    public function show(Request $request, int $id, MidtransService $midtransService): JsonResponse
    {
        $order = Order::with(['items.course.category', 'items.course.instructor', 'payments', 'shipment'])->find($id);

        if (! $order) {
            return $this->errorResponse('Pesanan tidak ditemukan.', 404);
        }

        if ($order->user_id !== $request->user()->id) {
            return $this->errorResponse('Anda tidak memiliki izin untuk melihat pesanan ini.', 403);
        }

        $order = $midtransService->syncTransactionStatus($order);

        return $this->successResponse(
            data: new OrderResource($order),
            message: 'Detail pesanan berhasil diambil.'
        );
    }
}
