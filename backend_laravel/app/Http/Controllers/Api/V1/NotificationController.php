<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\NotificationResource;
use App\Models\Notification;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    use ApiResponses;

    public function index(Request $request): JsonResponse
    {
        $perPage = min(max((int) $request->query('per_page', 15), 1), 50);

        $paginator = Notification::where('user_id', $request->user()->id)
            ->latest('id')
            ->paginate($perPage);

        return $this->paginatedResponse(
            $paginator,
            NotificationResource::collection($paginator->items()),
            'Daftar notifikasi berhasil diambil.'
        );
    }

    public function markAsRead(Request $request, int $id): JsonResponse
    {
        $notification = Notification::find($id);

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
