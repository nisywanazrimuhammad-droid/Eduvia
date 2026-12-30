<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\AppNotification;
use App\Models\Shipment;
use App\Services\FcmService;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class ShipmentController extends Controller
{
    public function index(): View
    {
        $shipments = Shipment::with(['order.user'])
            ->latest()
            ->paginate(15);

        return view('admin.shipments.index', compact('shipments'));
    }

    public function update(Request $request, int $id, FcmService $fcmService): RedirectResponse
    {
        $shipment = Shipment::with('order.user')->findOrFail($id);

        $validated = $request->validate([
            'tracking_number' => ['nullable', 'string', 'max:100'],
            'status' => ['required', 'string', 'in:MENUNGGU,DIPROSES,DIKIRIM,SELESAI'],
        ]);

        $shipment->update([
            'tracking_number' => $validated['tracking_number'] ? trim($validated['tracking_number']) : null,
            'status' => $validated['status'],
        ]);

        if ($shipment->order?->user) {
            $resiInfo = $shipment->tracking_number ? " (Resi: {$shipment->tracking_number})" : '';
            $title = 'Update Pengiriman Modul';
            $body = "Status pengiriman pesanan {$shipment->order->order_code} sekarang: {$shipment->status}{$resiInfo}.";

            AppNotification::create([
                'user_id' => $shipment->order->user->id,
                'title' => $title,
                'body' => $body,
                'type' => 'shipment',
                'data' => [
                    'order_code' => $shipment->order->order_code,
                    'tracking_number' => $shipment->tracking_number,
                    'status' => $shipment->status,
                ],
                'is_read' => false,
                'sent_at' => now(),
            ]);

            $fcmService->sendToUser($shipment->order->user, $title, $body, [
                'type' => 'shipment',
                'order_code' => $shipment->order->order_code,
            ]);
        }

        return back()->with('success', "Pengiriman pesanan {$shipment->order?->order_code} berhasil diperbarui.");
    }
}
