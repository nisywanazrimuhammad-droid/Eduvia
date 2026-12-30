<?php

namespace App\Services;

use App\Models\FcmToken;
use App\Models\Notification;
use App\Models\User;
use Illuminate\Support\Facades\Log;
use Kreait\Firebase\Contract\Messaging;
use Kreait\Firebase\Messaging\AndroidConfig;
use Kreait\Firebase\Messaging\CloudMessage;
use Kreait\Firebase\Messaging\Notification as FcmNotification;

class FcmService
{
    public const string ANDROID_CHANNEL_ID = 'eduvia_high_importance';

    private const int MULTICAST_CHUNK_SIZE = 500;

    public function __construct(
        protected ?Messaging $messaging = null
    ) {
    }

    protected function messaging(): Messaging
    {
        return $this->messaging ?? app(Messaging::class);
    }

    /**
     * Save or refresh a device FCM token for the authenticated user.
     */
    public function registerToken(User $user, string $token, string $deviceType = 'android'): FcmToken
    {
        $tokenHash = hash('sha256', $token);

        return FcmToken::query()->updateOrCreate(
            ['token_hash' => $tokenHash],
            [
                'user_id' => $user->id,
                'token' => $token,
                'device_type' => $deviceType,
                'is_active' => true,
                'last_used_at' => now(),
            ]
        );
    }

    /**
     * Mark an existing device FCM token as inactive for the given user.
     */
    public function deactivateToken(User $user, string $token): int
    {
        $tokenHash = hash('sha256', $token);

        return FcmToken::query()
            ->where('user_id', $user->id)
            ->where('token_hash', $tokenHash)
            ->update(['is_active' => false]);
    }

    /**
     * Persist a notification record to MySQL and push it via FCM to all active user tokens.
     *
     * @param array<string, mixed> $data
     * @return array{
     *     notification: Notification,
     *     total_tokens: int,
     *     sent_count: int,
     *     failed_count: int,
     *     deactivated_tokens: list<string>,
     *     fcm_status: string,
     *     error: string|null
     * }
     */
    public function sendToUser(
        User $user,
        string $title,
        string $body,
        string $category = 'general',
        array $data = []
    ): array {
        $notification = Notification::query()->create([
            'user_id' => $user->id,
            'title' => $title,
            'body' => $body,
            'category' => $category,
            'data_json' => $data,
            'is_read' => false,
            'sent_at' => now(),
        ]);

        $activeTokens = $user->fcmTokens()
            ->where('is_active', true)
            ->pluck('token')
            ->filter(fn ($token) => is_string($token) && $token !== '')
            ->values()
            ->all();

        if ($activeTokens === []) {
            return [
                'notification' => $notification,
                'total_tokens' => 0,
                'sent_count' => 0,
                'failed_count' => 0,
                'deactivated_tokens' => [],
                'fcm_status' => 'skipped_no_tokens',
                'error' => null,
            ];
        }

        $message = $this->buildCloudMessage($notification, $title, $body, $category, $data);

        $sentCount = 0;
        $failedCount = 0;
        $validTokens = [];
        $deactivatedTokens = [];

        try {
            $messaging = $this->messaging();

            foreach (array_chunk($activeTokens, self::MULTICAST_CHUNK_SIZE) as $chunk) {
                $report = $messaging->sendMulticast($message, $chunk);

                $sentCount += $report->successes()->count();
                $failedCount += $report->failures()->count();

                $validTokens = array_merge($validTokens, $report->validTokens());
                $invalidChunkTokens = array_merge(
                    $report->unknownTokens(),
                    $report->invalidTokens()
                );

                if ($invalidChunkTokens !== []) {
                    $deactivatedTokens = array_merge($deactivatedTokens, $invalidChunkTokens);
                }
            }

            if ($validTokens !== []) {
                $validHashes = array_map(fn (string $t) => hash('sha256', $t), array_unique($validTokens));
                FcmToken::query()
                    ->where('user_id', $user->id)
                    ->whereIn('token_hash', $validHashes)
                    ->update(['last_used_at' => now()]);
            }

            $deactivatedTokens = array_values(array_unique($deactivatedTokens));
            if ($deactivatedTokens !== []) {
                $invalidHashes = array_map(fn (string $t) => hash('sha256', $t), $deactivatedTokens);
                FcmToken::query()
                    ->where('user_id', $user->id)
                    ->whereIn('token_hash', $invalidHashes)
                    ->update(['is_active' => false]);
            }

            return [
                'notification' => $notification,
                'total_tokens' => count($activeTokens),
                'sent_count' => $sentCount,
                'failed_count' => $failedCount,
                'deactivated_tokens' => $deactivatedTokens,
                'fcm_status' => $failedCount === 0 ? 'sent' : ($sentCount > 0 ? 'partial' : 'failed'),
                'error' => null,
            ];
        } catch (\Throwable $e) {
            Log::warning('FCM multicast delivery failed', [
                'user_id' => $user->id,
                'notification_id' => $notification->id,
                'error' => $e->getMessage(),
            ]);

            return [
                'notification' => $notification,
                'total_tokens' => count($activeTokens),
                'sent_count' => $sentCount,
                'failed_count' => count($activeTokens) - $sentCount,
                'deactivated_tokens' => $deactivatedTokens,
                'fcm_status' => 'error',
                'error' => $e->getMessage(),
            ];
        }
    }

    /**
     * Build a high-priority CloudMessage payload compatible with Android heads-up notifications.
     *
     * @param array<string, mixed> $data
     */
    protected function buildCloudMessage(
        Notification $notification,
        string $title,
        string $body,
        string $category,
        array $data
    ): CloudMessage {
        $stringData = [
            'notification_id' => (string) $notification->id,
            'category' => $category,
            'click_action' => 'FLUTTER_NOTIFICATION_CLICK',
        ];

        foreach ($data as $key => $value) {
            if (is_scalar($value) || $value === null) {
                $stringData[(string) $key] = (string) ($value ?? '');
            } else {
                $stringData[(string) $key] = (string) json_encode($value);
            }
        }

        return CloudMessage::new()
            ->withNotification(FcmNotification::create($title, $body))
            ->withData($stringData)
            ->withAndroidConfig(AndroidConfig::fromArray([
                'priority' => 'high',
                'notification' => [
                    'channel_id' => self::ANDROID_CHANNEL_ID,
                    'sound' => 'default',
                    'click_action' => 'FLUTTER_NOTIFICATION_CLICK',
                ],
            ]));
    }

    /**
     * Dispatch a notification without throwing exceptions if FCM is unavailable.
     *
     * @param array<string, mixed> $data
     * @return array<string, mixed>|null
     */
    public function safeSendToUser(
        ?User $user,
        string $title,
        string $body,
        string $category = 'general',
        array $data = []
    ): ?array {
        if (! $user) {
            return null;
        }

        try {
            return $this->sendToUser(
                user: $user,
                title: $title,
                body: $body,
                category: $category,
                data: $data
            );
        } catch (\Throwable $e) {
            Log::warning('Safe FCM notification dispatch failed.', [
                'user_id' => $user->id,
                'category' => $category,
                'error' => $e->getMessage(),
            ]);

            return null;
        }
    }
}
