<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Services\PaymentFulfillmentService;
use Illuminate\Http\RedirectResponse;
use Illuminate\View\View;

class OrderController extends Controller
{
    public function index(): View
    {
        $orders = Order::with(['user', 'items', 'payments', 'shipment'])
            ->latest()
            ->paginate(15);

        return view('admin.orders.index', compact('orders'));
    }

    public function verify(int $id, PaymentFulfillmentService $fulfillmentService): RedirectResponse
    {
        $order = Order::findOrFail($id);

        if (strtoupper($order->status) === 'PAID') {
            return back()->with('success', "Pesanan {$order->order_code} sudah berstatus PAID.");
        }

        $fulfillmentService->fulfillPaidOrder($order, ['verified_by_admin' => true, 'verified_at' => now()->toIso8601String()]);

        return back()->with('success', "Pesanan {$order->order_code} berhasil diverifikasi PAID, enrollment aktif & notifikasi terkirim.");
    }
}
