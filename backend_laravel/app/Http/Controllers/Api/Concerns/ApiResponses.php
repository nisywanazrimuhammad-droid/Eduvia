<?php

namespace App\Http\Controllers\Api\Concerns;

use App\Models\User;
use App\Services\FcmService;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

trait ApiResponses
{
    protected function successResponse(
        mixed $data = null,
        string $message = 'Permintaan berhasil diproses.',
        int $status = 200,
        array $extra = []
    ): JsonResponse {
        $payload = [
            'success' => true,
            'message' => $message,
            'data' => $data,
        ];

        return response()->json(array_merge($payload, $extra), $status);
    }

    protected function errorResponse(
        string $message,
        int $status = 400,
        mixed $errors = null
    ): JsonResponse {
        $payload = [
            'success' => false,
            'message' => $message,
        ];

        if ($errors !== null) {
            $payload['errors'] = $errors;
        }

        return response()->json($payload, $status);
    }

    protected function paginatedResponse(
        LengthAwarePaginator $paginator,
        mixed $resourceCollection,
        string $message = 'Data berhasil diambil.',
        array $extraMeta = []
    ): JsonResponse {
        return response()->json([
            'success' => true,
            'message' => $message,
            'data' => $resourceCollection,
            'meta' => array_merge([
                'current_page' => $paginator->currentPage(),
                'last_page' => $paginator->lastPage(),
                'per_page' => $paginator->perPage(),
                'total' => $paginator->total(),
            ], $extraMeta),
        ]);
    }

    protected function resolvePerPage(Request $request, int $default = 15): int
    {
        return min(max((int) $request->integer('per_page', $default), 1), 100);
    }

    /**
     * Check whether the authenticated user owns the target user ID or holds the admin role.
     */
    protected function isOwnerOrAdmin(User $user, int $ownerId): bool
    {
        return $user->id === $ownerId || $user->hasRole('admin');
    }

    /**
     * Persist and send an FCM notification safely without breaking the primary transaction.
     *
     * @param array<string, mixed> $data
     */
    protected function safeNotifyUser(
        ?User $recipient,
        string $title,
        string $body,
        string $category = 'general',
        array $data = []
    ): void {
        if (! $recipient) {
            return;
        }

        try {
            app(FcmService::class)->sendToUser(
                user: $recipient,
                title: $title,
                body: $body,
                category: $category,
                data: $data,
            );
        } catch (\Throwable $e) {
            Log::warning('Safe notification dispatch skipped due to error', [
                'recipient_id' => $recipient->id,
                'category' => $category,
                'error' => $e->getMessage(),
            ]);
        }
    }
}
