<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\NotificationResource;
use App\Http\Traits\ApiResponse;
use App\Models\AppNotification;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    use ApiResponse;

    public function index(Request $request): JsonResponse
    {
        $perPage = min(max((int) $request->query('per_page', 15), 1), 50);

        $paginator = AppNotification::where('user_id', $request->user()->id)
            ->latest()
            ->paginate($perPage);

        return $this->paginatedResponse(
            $paginator,
            NotificationResource::collection($paginator->items()),
            'Daftar notifikasi berhasil diambil.'
        );
    }

    public function markAsRead(Request $request, int $id): JsonResponse
    {
        $notification = AppNotification::find($id);

        if (! $notification) {
            return $this->errorResponse('Notifikasi tidak ditemukan.', 404);
        }

        if ($notification->user_id !== $request->user()->id) {
            return $this->errorResponse('Anda tidak memiliki izin untuk mengakses notifikasi ini.', 403);
        }

        if (! $notification->is_read) {
            $notification->update([
                'is_read' => true,
                'read_at' => now(),
            ]);
        }

        return $this->successResponse(
            data: new NotificationResource($notification->fresh()),
            message: 'Notifikasi berhasil ditandai sudah dibaca.'
        );
    }
}
