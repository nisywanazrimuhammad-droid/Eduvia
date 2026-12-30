<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Services\PaymentFulfillmentService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class AdminOrderController extends Controller
{
    public function index(Request $request): View
    {
        $statusFilter = strtoupper(trim((string) $request->query('status', 'ALL')));

        $query = Order::with(['user', 'items', 'payments', 'shipment'])
            ->latest('id');

        if ($statusFilter !== '' && $statusFilter !== 'ALL') {
            $query->where('status', $statusFilter);
        }

        $orders = $query->paginate(15)->withQueryString();

        return view('admin.orders.index', compact('orders', 'statusFilter'));
    }

    public function verify(Order $order, PaymentFulfillmentService $fulfillmentService): RedirectResponse
    {
        if (strtoupper((string) $order->status) === 'PAID') {
            return back()->with('success', "Pesanan {$order->order_code} sudah berstatus PAID.");
        }

        $fulfillmentService->fulfillPaidOrder($order, [
            'verified_by_admin' => true,
            'verified_at' => now()->toIso8601String(),
        ]);

        return back()->with(
            'success',
            "Pesanan {$order->order_code} berhasil diverifikasi PAID, enrollment aktif, saldo pengajar diperbarui & notifikasi terkirim."
        );
    }
}
