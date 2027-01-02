<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\FirebaseSyncRequest;
use App\Http\Requests\Api\V1\UpdateProfileRequest;
use App\Http\Resources\Api\V1\UserResource;
use App\Http\Traits\ApiResponse;
use App\Models\DeviceToken;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AuthController extends Controller
{
    use ApiResponse;

    public function firebaseSync(FirebaseSyncRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $firebaseUid = trim($validated['firebase_uid']);
        $email = strtolower(trim($validated['email']));
        $nim = ! empty($validated['nim']) ? trim($validated['nim']) : null;
        $faculty = $validated['faculty'] ?? $validated['fakultas'] ?? null;
        $major = $validated['major'] ?? $validated['jurusan'] ?? null;

        $result = DB::transaction(function () use ($validated, $firebaseUid, $email, $nim, $faculty, $major) {
            $user = User::where('firebase_uid', $firebaseUid)
                ->orWhere('email', $email)
                ->first();

            if ($nim !== null) {
                $nimConflict = User::where('nim', $nim)
                    ->when($user, fn ($q) => $q->where('id', '!=', $user->id))
                    ->exists();
                if ($nimConflict) {
                    return ['error' => 'NIM sudah terdaftar pada akun lain.', 'status' => 422];
                }
            }

            if ($user) {
                if (! $user->is_active) {
                    return ['error' => 'Akun Anda tidak aktif. Silakan hubungi administrator.', 'status' => 403];
                }

                $user->update([
                    'firebase_uid' => $user->firebase_uid ?? $firebaseUid,
                    'auth_provider' => $validated['auth_provider'] ?? $user->auth_provider ?? 'firebase_email',
                    'name' => trim($validated['name']),
                    'nim' => $nim ?? $user->nim,
                    'fakultas' => $faculty !== null ? trim($faculty) : $user->fakultas,
                    'jurusan' => $major !== null ? trim($major) : $user->jurusan,
                ]);
            } else {
                $user = User::create([
                    'firebase_uid' => $firebaseUid,
                    'auth_provider' => $validated['auth_provider'] ?? 'firebase_email',
                    'name' => trim($validated['name']),
                    'nim' => $nim,
                    'fakultas' => $faculty !== null ? trim($faculty) : null,
                    'jurusan' => $major !== null ? trim($major) : null,
                    'email' => $email,
                    'password' => null,
                    'role' => $validated['role'] ?? 'student',
                    'notification_enabled' => true,
                    'is_active' => true,
                ]);
            }

            if (! empty($validated['fcm_token'])) {
                DeviceToken::updateOrCreate(
                    ['fcm_token' => $validated['fcm_token']],
                    [
                        'user_id' => $user->id,
                        'platform' => $validated['platform'] ?? 'android',
                        'device_name' => $validated['device_name'] ?? null,
                        'is_active' => true,
                        'last_used_at' => now(),
                    ]
                );
            }

            $token = $user->createToken($validated['platform'] ?? 'mobile')->plainTextToken;

            return [
                'user' => $user->fresh(),
                'token' => $token,
            ];
        });

        if (isset($result['error'])) {
            return $this->errorResponse($result['error'], $result['status']);
        }

        /** @var User $user */
        $user = $result['user'];
        $profileComplete = ! empty($user->nim) && ! empty($user->fakultas) && ! empty($user->jurusan);

        return $this->successResponse(
            data: [
                'token' => $result['token'],
                'profile_complete' => $profileComplete,
                'user' => new UserResource($user),
            ],
            message: 'Sinkronisasi akun Firebase berhasil.'
        );
    }

    public function me(Request $request): JsonResponse
    {
        return $this->successResponse(
            data: new UserResource($request->user()),
            message: 'Profil pengguna berhasil diambil.'
        );
    }

    public function updateProfile(UpdateProfileRequest $request): JsonResponse
    {
        $user = $request->user();
        $validated = $request->validated();

        if (array_key_exists('nim', $validated)) {
            $nimConflict = User::where('nim', trim($validated['nim']))
                ->where('id', '!=', $user->id)
                ->exists();
            if ($nimConflict) {
                return $this->errorResponse('NIM sudah terdaftar pada akun lain.', 422);
            }
        }

        $faculty = $validated['faculty'] ?? $validated['fakultas'] ?? $user->fakultas;
        $major = $validated['major'] ?? $validated['jurusan'] ?? $user->jurusan;

        $user->update([
            'name' => isset($validated['name']) ? trim($validated['name']) : $user->name,
            'nim' => isset($validated['nim']) ? trim($validated['nim']) : $user->nim,
            'fakultas' => $faculty !== null ? trim($faculty) : null,
            'jurusan' => $major !== null ? trim($major) : null,
            'notification_enabled' => $validated['notification_enabled'] ?? $user->notification_enabled,
        ]);

        return $this->successResponse(
            data: new UserResource($user->fresh()),
            message: 'Profil berhasil diperbarui.'
        );
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()?->delete();

        return $this->successResponse(
            data: null,
            message: 'Token berhasil dicabut.'
        );
    }
}
