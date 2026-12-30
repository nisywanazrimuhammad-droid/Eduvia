<?php

namespace App\Services;

use App\Models\DeviceToken;
use App\Models\User;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class FcmService
{
    /**
     * Mengirim push notification FCM HTTP v1 ke perangkat aktif pengguna
     * apabila Service Account JSON tersedia dan notifikasi pengguna aktif.
     */
    public function sendToUser(User $user, string $title, string $body, array $data = []): array
    {
        if (! $user->notification_enabled) {
            return ['sent_count' => 0, 'skipped_reason' => 'Notifikasi dimatikan oleh pengguna.'];
        }

        $tokens = DeviceToken::where('user_id', $user->id)
            ->where('is_active', true)
            ->pluck('fcm_token')
            ->all();

        if ($tokens === []) {
            return ['sent_count' => 0, 'skipped_reason' => 'Tidak ada token FCM aktif untuk pengguna ini.'];
        }

        return $this->sendToTokens($tokens, $title, $body, $data);
    }

    public function sendToTokens(array $tokens, string $title, string $body, array $data = []): array
    {
        $credentialsPath = (string) config('services.firebase.credentials_path');
        if ($credentialsPath === '' || ! is_file($credentialsPath)) {
            return [
                'sent_count' => 0,
                'skipped_reason' => 'File Firebase Service Account JSON belum dikonfigurasi.',
            ];
        }

        $credentials = json_decode((string) file_get_contents($credentialsPath), true);
        if (! is_array($credentials) || empty($credentials['project_id'])) {
            return [
                'sent_count' => 0,
                'skipped_reason' => 'Format Firebase Service Account JSON tidak valid.',
            ];
        }

        $accessToken = $this->fetchAccessToken($credentials);
        if ($accessToken === null) {
            return [
                'sent_count' => 0,
                'skipped_reason' => 'Gagal memperoleh access token OAuth2 Firebase.',
            ];
        }

        $projectId = $credentials['project_id'];
        $endpoint = "https://fcm.googleapis.com/v1/projects/{$projectId}/messages:send";
        $stringData = collect($data)->map(fn ($v) => (string) $v)->all();

        $sentCount = 0;
        foreach ($tokens as $token) {
            try {
                $response = Http::withToken($accessToken)
                    ->timeout(10)
                    ->post($endpoint, [
                        'message' => [
                            'token' => $token,
                            'notification' => [
                                'title' => $title,
                                'body' => $body,
                            ],
                            'data' => $stringData,
                        ],
                    ]);

                if ($response->successful()) {
                    $sentCount++;
                } elseif ($response->status() === 404 || str_contains($response->body(), 'UNREGISTERED')) {
                    DeviceToken::where('fcm_token', $token)->update(['is_active' => false]);
                }
            } catch (\Throwable $e) {
                Log::warning('FCM send failed for token.', ['error' => $e->getMessage()]);
            }
        }

        return ['sent_count' => $sentCount, 'skipped_reason' => null];
    }

    private function fetchAccessToken(array $credentials): ?string
    {
        try {
            $now = time();
            $header = $this->base64UrlEncode(json_encode(['alg' => 'RS256', 'typ' => 'JWT']));
            $claim = $this->base64UrlEncode(json_encode([
                'iss' => $credentials['client_email'],
                'scope' => 'https://www.googleapis.com/auth/firebase.messaging',
                'aud' => $credentials['token_uri'] ?? 'https://oauth2.googleapis.com/token',
                'iat' => $now,
                'exp' => $now + 3600,
            ]));

            $signatureInput = "{$header}.{$claim}";
            $signature = '';
            $signed = openssl_sign($signatureInput, $signature, $credentials['private_key'], 'sha256WithRSAEncryption');
            if (! $signed) {
                return null;
            }

            $jwt = $signatureInput . '.' . $this->base64UrlEncode($signature);

            $response = Http::asForm()
                ->timeout(10)
                ->post($credentials['token_uri'] ?? 'https://oauth2.googleapis.com/token', [
                    'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
                    'assertion' => $jwt,
                ]);

            return $response->successful() ? $response->json('access_token') : null;
        } catch (\Throwable $e) {
            Log::warning('Failed to obtain Google OAuth2 token for FCM.', ['error' => $e->getMessage()]);
            return null;
        }
    }

    private function base64UrlEncode(string $data): string
    {
        return rtrim(strtr(base64_encode($data), '+/', '-_'), '=');
    }
}
