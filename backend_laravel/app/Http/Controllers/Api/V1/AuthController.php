<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Api\Concerns\ApiResponses;
use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\FirebaseSyncRequest;
use App\Http\Requests\Api\V1\UpdateProfileRequest;
use App\Http\Resources\Api\V1\UserResource;
use App\Models\FcmToken;
use App\Models\Role;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AuthController extends Controller
{
    use ApiResponses;

    public function firebaseSync(FirebaseSyncRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $firebaseUid = trim($validated['firebase_uid']);
        $email = strtolower(trim($validated['email']));
        $nim = ! empty($validated['nim']) ? trim($validated['nim']) : null;
        $faculty = $validated['faculty'] ?? $validated['fakultas'] ?? null;
        $major = $validated['major'] ?? $validated['jurusan'] ?? null;

        $studentRole = Role::query()->firstOrCreate(
            ['name' => 'student'],
            ['display_name' => 'Pelajar / Mahasiswa']
        );

        $result = DB::transaction(function () use ($validated, $firebaseUid, $email, $nim, $faculty, $major, $studentRole) {
            $user = User::query()
                ->where('firebase_uid', $firebaseUid)
                ->orWhere('email', $email)
                ->first();

            if ($nim !== null) {
                $nimConflict = User::query()
                    ->where('nim', $nim)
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
                    'role_id' => $user->role_id ?? $studentRole->id,
                    'firebase_uid' => $user->firebase_uid ?? $firebaseUid,
                    'auth_provider' => $validated['auth_provider'] ?? $user->auth_provider ?? 'firebase_email',
                    'name' => trim($validated['name']),
                    'nim' => $nim ?? $user->nim,
                    'faculty' => $faculty !== null ? trim($faculty) : $user->faculty,
                    'department' => $major !== null ? trim($major) : $user->department,
                ]);
            } else {
                $user = User::query()->create([
                    'role_id' => $studentRole->id,
                    'firebase_uid' => $firebaseUid,
                    'auth_provider' => $validated['auth_provider'] ?? 'firebase_email',
                    'name' => trim($validated['name']),
                    'nim' => $nim,
                    'faculty' => $faculty !== null ? trim($faculty) : null,
                    'department' => $major !== null ? trim($major) : null,
                    'email' => $email,
                    'password' => null,
                    'university' => 'Universitas Eduvia Indonesia',
                    'is_verified' => true,
                    'notification_enabled' => true,
                    'is_active' => true,
                ]);
            }

            if (! empty($validated['fcm_token'])) {
                $rawToken = trim((string) $validated['fcm_token']);
                FcmToken::query()->updateOrCreate(
                    ['token_hash' => hash('sha256', $rawToken)],
                    [
                        'user_id' => $user->id,
                        'token' => $rawToken,
                        'device_type' => $validated['platform'] ?? 'android',
                        'device_name' => $validated['device_name'] ?? null,
                        'is_active' => true,
                        'last_used_at' => now(),
                    ]
                );
            }

            $token = $user->createToken($validated['platform'] ?? 'mobile')->plainTextToken;

            return [
                'user' => $user->fresh('role'),
                'token' => $token,
            ];
        });

        if (isset($result['error'])) {
            return $this->errorResponse($result['error'], $result['status']);
        }

        /** @var User $user */
        $user = $result['user'];
        $profileComplete = ! empty($user->nim) && ! empty($user->faculty) && ! empty($user->department);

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
            data: new UserResource($request->user()->loadMissing('role')),
            message: 'Profil pengguna berhasil diambil.'
        );
    }

    public function updateProfile(UpdateProfileRequest $request): JsonResponse
    {
        $user = $request->user();
        $validated = $request->validated();

        if (array_key_exists('nim', $validated)) {
            $nimConflict = User::query()
                ->where('nim', trim($validated['nim']))
                ->where('id', '!=', $user->id)
                ->exists();
            if ($nimConflict) {
                return $this->errorResponse('NIM sudah terdaftar pada akun lain.', 422);
            }
        }

        $faculty = $validated['faculty'] ?? $validated['fakultas'] ?? $user->faculty;
        $major = $validated['major'] ?? $validated['jurusan'] ?? $user->department;

        $user->update([
            'name' => isset($validated['name']) ? trim($validated['name']) : $user->name,
            'nim' => isset($validated['nim']) ? trim($validated['nim']) : $user->nim,
            'faculty' => $faculty !== null ? trim($faculty) : null,
            'department' => $major !== null ? trim($major) : null,
            'notification_enabled' => $validated['notification_enabled'] ?? $user->notification_enabled,
        ]);

        return $this->successResponse(
            data: new UserResource($user->fresh('role')),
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
