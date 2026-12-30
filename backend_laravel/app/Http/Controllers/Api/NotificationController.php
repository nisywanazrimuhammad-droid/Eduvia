<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\DeactivateFcmTokenRequest;
use App\Http\Requests\Api\RegisterFcmTokenRequest;
use App\Http\Requests\Api\SendTestNotificationRequest;
use App\Models\Notification;
use App\Services\FcmService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    public function __construct(
        protected FcmService $fcmService
    ) {
    }

    /**
     * List notifications for the authenticated user with optional category/unread filters.
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = Notification::query()->where('user_id', $user->id);

        $category = $request->query('category');
        if (is_string($category) && $category !== '' && $category !== 'all') {
            $query->where('category', $category);
        }

        if ($request->boolean('unread_only')) {
            $query->where('is_read', false);
        }

        $perPage = min(max((int) $request->integer('per_page', 20), 1), 100);
        $paginator = $query->orderByDesc('sent_at')->orderByDesc('id')->paginate($perPage);

        $unreadCount = Notification::query()
            ->where('user_id', $user->id)
            ->where('is_read', false)
            ->count();

        return response()->json([
            'success' => true,
            'message' => 'Daftar notifikasi berhasil diambil.',
            'data' => [
                'notifications' => $paginator->items(),
                'unread_count' => $unreadCount,
                'pagination' => [
                    'current_page' => $paginator->currentPage(),
                    'last_page' => $paginator->lastPage(),
                    'per_page' => $paginator->perPage(),
                    'total' => $paginator->total(),
                ],
            ],
        ]);
    }

    /**
     * Store or refresh the authenticated user's device FCM token.
     */
    public function registerToken(RegisterFcmTokenRequest $request): JsonResponse
    {
        $validated = $request->validated();

        $fcmToken = $this->fcmService->registerToken(
            user: $request->user(),
            token: $validated['token'],
            deviceType: $validated['device_type'] ?? 'android',
        );

        return response()->json([
            'success' => true,
            'message' => 'FCM token perangkat berhasil disimpan.',
            'data' => [
                'id' => $fcmToken->id,
                'device_type' => $fcmToken->device_type,
                'is_active' => $fcmToken->is_active,
                'last_used_at' => $fcmToken->last_used_at?->toIso8601String(),
            ],
        ]);
    }

    /**
     * Deactivate an FCM token belonging to the authenticated user.
     */
    public function deactivateToken(DeactivateFcmTokenRequest $request): JsonResponse
    {
        $validated = $request->validated();

        $deactivatedCount = $this->fcmService->deactivateToken(
            user: $request->user(),
            token: $validated['token'],
        );

        return response()->json([
            'success' => true,
            'message' => 'FCM token perangkat berhasil dinonaktifkan.',
            'data' => [
                'deactivated_count' => $deactivatedCount,
            ],
        ]);
    }

    /**
     * Mark a specific user notification as read.
     */
    public function markAsRead(Request $request, int $id): JsonResponse
    {
        $notification = Notification::query()
            ->where('user_id', $request->user()->id)
            ->find($id);

        if (! $notification) {
            return response()->json([
                'success' => false,
                'message' => 'Notifikasi tidak ditemukan.',
            ], 404);
        }

        if (! $notification->is_read) {
            $notification->update(['is_read' => true]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Notifikasi ditandai sudah dibaca.',
            'data' => $notification->fresh(),
        ]);
    }

    /**
     * Mark all unread notifications for the authenticated user as read.
     */
    public function markAllAsRead(Request $request): JsonResponse
    {
        $updatedCount = Notification::query()
            ->where('user_id', $request->user()->id)
            ->where('is_read', false)
            ->update(['is_read' => true]);

        return response()->json([
            'success' => true,
            'message' => 'Semua notifikasi ditandai sudah dibaca.',
            'data' => [
                'updated_count' => $updatedCount,
            ],
        ]);
    }

    /**
     * Persist and send a test push notification to all active FCM tokens of the user.
     */
    public function testPush(SendTestNotificationRequest $request): JsonResponse
    {
        $validated = $request->validated();

        $result = $this->fcmService->sendToUser(
            user: $request->user(),
            title: $validated['title'] ?? 'Notifikasi Uji EduVia Pengajar',
            body: $validated['body'] ?? 'Integrasi Firebase Cloud Messaging berhasil terhubung dengan backend Laravel 13.',
            category: $validated['category'] ?? 'system',
            data: $validated['data'] ?? ['source' => 'test_push'],
        );

        return response()->json([
            'success' => true,
            'message' => 'Permintaan push notification diproses.',
            'data' => [
                'notification' => $result['notification'],
                'total_tokens' => $result['total_tokens'],
                'sent_count' => $result['sent_count'],
                'failed_count' => $result['failed_count'],
                'deactivated_invalid_count' => count($result['deactivated_tokens']),
                'fcm_status' => $result['fcm_status'],
                'error' => $result['error'],
            ],
        ]);
    }
}
