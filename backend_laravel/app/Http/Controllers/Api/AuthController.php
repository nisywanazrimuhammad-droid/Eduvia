<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\FirebaseAuthRequest;
use App\Http\Requests\Api\UpdateProfileRequest;
use App\Models\FcmToken;
use App\Models\Role;
use App\Models\User;
use App\Models\Wallet;
use App\Services\FirebaseAuthService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use RuntimeException;

class AuthController extends Controller
{
    public function __construct(
        protected FirebaseAuthService $firebaseAuthService
    ) {
    }

    /**
     * Verify Firebase ID Token, synchronize user to MySQL, and issue a Sanctum API token.
     */
    public function firebaseLogin(FirebaseAuthRequest $request): JsonResponse
    {
        try {
            $claims = $this->firebaseAuthService->verifyIdToken((string) $request->input('id_token'));
        } catch (RuntimeException $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage(),
            ], 401);
        }

        if (empty($claims['email'])) {
            return response()->json([
                'success' => false,
                'message' => 'Akun Firebase harus memiliki alamat email yang valid.',
            ], 422);
        }

        $requestedRole = $request->input('role', 'instructor');
        $role = Role::query()->where('name', $requestedRole)->first()
            ?? Role::query()->where('name', 'instructor')->first();

        $result = DB::transaction(function () use ($claims, $request, $role) {
            $user = User::query()
                ->where('firebase_uid', $claims['uid'])
                ->orWhere('email', $claims['email'])
                ->first();

            $isNewUser = $user === null;

            $fallbackName = $request->filled('name')
                ? trim((string) $request->input('name'))
                : ($claims['name'] ?: explode('@', $claims['email'])[0]);

            if ($isNewUser) {
                $user = User::query()->create([
                    'role_id' => $role?->id,
                    'firebase_uid' => $claims['uid'],
                    'name' => $fallbackName,
                    'email' => $claims['email'],
                    'email_verified_at' => $claims['email_verified'] ? now() : null,
                    'avatar_url' => $claims['picture'],
                    'title' => $role?->name === 'instructor' ? 'Instruktur & Pengajar EduVia' : 'Pelajar EduVia',
                    'university' => 'Universitas Eduvia Indonesia',
                    'is_verified' => true,
                ]);
            } else {
                $updates = [
                    'firebase_uid' => $claims['uid'],
                    'email' => $claims['email'],
                ];

                if ($claims['email_verified'] && $user->email_verified_at === null) {
                    $updates['email_verified_at'] = now();
                }

                if ($request->filled('name') && empty($user->name)) {
                    $updates['name'] = $fallbackName;
                }

                if (empty($user->avatar_url) && ! empty($claims['picture'])) {
                    $updates['avatar_url'] = $claims['picture'];
                }

                if ($user->role_id === null && $role !== null) {
                    $updates['role_id'] = $role->id;
                }

                $user->update($updates);
            }

            $user->load('role');

            if ($user->hasRole('instructor')) {
                Wallet::query()->firstOrCreate(
                    ['user_id' => $user->id],
                    ['balance' => 0, 'monthly_income' => 0]
                );
            }

            $deviceName = (string) ($request->input('device_name') ?: 'flutter_app');
            $token = $user->createToken($deviceName)->plainTextToken;

            $user->load(['role', 'wallet', 'bankAccounts']);

            return [
                'is_new_user' => $isNewUser,
                'token' => $token,
                'user' => $user,
            ];
        });

        return response()->json([
            'success' => true,
            'message' => $result['is_new_user']
                ? 'Registrasi dan sinkronisasi akun Firebase berhasil.'
                : 'Autentikasi Firebase berhasil.',
            'data' => [
                'token' => $result['token'],
                'token_type' => 'Bearer',
                'is_new_user' => $result['is_new_user'],
                'auth_provider' => $claims['provider'],
                'user' => $result['user'],
            ],
        ], $result['is_new_user'] ? 201 : 200);
    }

    /**
     * Revoke current Sanctum access token and deactivate optional device FCM token.
     */
    public function logout(Request $request): JsonResponse
    {
        $user = $request->user();

        if ($request->filled('fcm_token') && $user) {
            $tokenHash = hash('sha256', (string) $request->input('fcm_token'));
            FcmToken::query()
                ->where('user_id', $user->id)
                ->where('token_hash', $tokenHash)
                ->update(['is_active' => false]);
        }

        $user?->currentAccessToken()?->delete();

        return response()->json([
            'success' => true,
            'message' => 'Berhasil keluar dari sesi aplikasi.',
        ]);
    }

    /**
     * Get the authenticated user's full profile.
     */
    public function profile(Request $request): JsonResponse
    {
        $user = $request->user()->load(['role', 'wallet', 'bankAccounts'])
            ->loadCount(['courses', 'enrollments']);

        return response()->json([
            'success' => true,
            'message' => 'Profil pengguna berhasil dimuat.',
            'data' => $user,
        ]);
    }

    /**
     * Update the authenticated user's profile and notification preferences.
     */
    public function updateProfile(UpdateProfileRequest $request): JsonResponse
    {
        $user = $request->user();
        $user->update($request->validated());
        $user->load(['role', 'wallet', 'bankAccounts']);

        return response()->json([
            'success' => true,
            'message' => 'Profil berhasil diperbarui.',
            'data' => $user,
        ]);
    }
}
