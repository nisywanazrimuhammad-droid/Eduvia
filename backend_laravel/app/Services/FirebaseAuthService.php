<?php

namespace App\Services;

use Kreait\Firebase\Contract\Auth as FirebaseAuthContract;
use Kreait\Firebase\Exception\Auth\FailedToVerifyToken;
use Kreait\Firebase\Exception\Auth\RevokedIdToken;
use RuntimeException;

class FirebaseAuthService
{
    public function __construct(
        protected ?FirebaseAuthContract $firebaseAuth = null
    ) {
    }

    /**
     * Verify a Firebase ID Token via Firebase Admin SDK and return normalized claims.
     *
     * @return array{
     *     uid: string,
     *     email: string|null,
     *     name: string|null,
     *     picture: string|null,
     *     email_verified: bool,
     *     provider: string|null
     * }
     *
     * @throws RuntimeException
     */
    public function verifyIdToken(string $idToken): array
    {
        $auth = $this->firebaseAuth ?? app('firebase.auth');

        try {
            $verifiedToken = $auth->verifyIdToken($idToken, true);
        } catch (FailedToVerifyToken|RevokedIdToken $e) {
            throw new RuntimeException('Token autentikasi Firebase tidak valid atau telah kedaluwarsa.', 401, $e);
        } catch (\Throwable $e) {
            throw new RuntimeException('Gagal memverifikasi token Firebase: '.$e->getMessage(), 401, $e);
        }

        $claims = $verifiedToken->claims();
        $uid = (string) $claims->get('sub');

        if ($uid === '') {
            throw new RuntimeException('Token Firebase tidak memiliki UID yang valid.', 401);
        }

        $firebaseClaim = $claims->get('firebase');
        $provider = is_array($firebaseClaim) ? ($firebaseClaim['sign_in_provider'] ?? null) : null;

        return [
            'uid' => $uid,
            'email' => $claims->get('email') ? (string) $claims->get('email') : null,
            'name' => $claims->get('name') ? (string) $claims->get('name') : null,
            'picture' => $claims->get('picture') ? (string) $claims->get('picture') : null,
            'email_verified' => (bool) $claims->get('email_verified', false),
            'provider' => $provider ? (string) $provider : null,
        ];
    }
}
