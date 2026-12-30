<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Shipment;
use App\Services\FcmService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class AdminShipmentController extends Controller
{
    public function index(): View
    {
        $shipments = Shipment::with(['order.user'])
            ->latest('id')
            ->paginate(15);

        return view('admin.shipments.index', compact('shipments'));
    }

    public function update(Request $request, Shipment $shipment, FcmService $fcmService): RedirectResponse
    {
        $shipment->loadMissing('order.user');

        $validated = $request->validate([
            'tracking_number' => ['nullable', 'string', 'max:100'],
            'status' => ['required', 'string', 'in:MENUNGGU,DIPROSES,DIKIRIM,SELESAI'],
        ]);

        $shipment->update([
            'tracking_number' => ! empty($validated['tracking_number']) ? trim($validated['tracking_number']) : null,
            'status' => $validated['status'],
        ]);

        if ($shipment->order?->user) {
            $resiInfo = $shipment->tracking_number ? " (Resi: {$shipment->tracking_number})" : '';
            $fcmService->safeSendToUser(
                user: $shipment->order->user,
                title: 'Update Pengiriman Modul',
                body: "Status pengiriman pesanan {$shipment->order->order_code} sekarang: {$shipment->status}{$resiInfo}.",
                category: 'shipment',
                data: [
                    'order_code' => $shipment->order->order_code,
                    'tracking_number' => $shipment->tracking_number,
                    'status' => $shipment->status,
                ]
            );
        }

        return back()->with('success', "Pengiriman pesanan {$shipment->order?->order_code} berhasil diperbarui.");
    }
}
