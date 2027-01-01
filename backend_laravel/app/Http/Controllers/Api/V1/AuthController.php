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
use Illuminate\Support\Facades\Hash;

class AuthController extends Controller
{
    use ApiResponses;

    public function register(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'max:255'],
            'password' => ['required', 'string', 'min:6', 'max:128'],
            'nim' => ['nullable', 'string', 'max:30'],
            'faculty' => ['nullable', 'string', 'max:100'],
            'fakultas' => ['nullable', 'string', 'max:100'],
            'major' => ['nullable', 'string', 'max:100'],
            'jurusan' => ['nullable', 'string', 'max:100'],
            'fcm_token' => ['nullable', 'string', 'max:255'],
            'platform' => ['nullable', 'string', 'in:android,ios,web'],
            'device_name' => ['nullable', 'string', 'max:120'],
        ]);

        $email = strtolower(trim($validated['email']));
        if (User::query()->where('email', $email)->exists()) {
            return $this->errorResponse('Email ini sudah terdaftar. Silakan masuk atau gunakan email lain.', 422);
        }

        $nim = ! empty($validated['nim']) ? trim($validated['nim']) : null;
        if ($nim !== null && User::query()->where('nim', $nim)->exists()) {
            return $this->errorResponse('NIM sudah terdaftar pada akun lain.', 422);
        }

        $studentRole = Role::query()->firstOrCreate(
            ['name' => 'student'],
            ['display_name' => 'Pelajar / Mahasiswa']
        );

        $faculty = $validated['faculty'] ?? $validated['fakultas'] ?? null;
        $major = $validated['major'] ?? $validated['jurusan'] ?? null;

        $result = DB::transaction(function () use ($validated, $email, $nim, $faculty, $major, $studentRole) {
            $user = User::query()->create([
                'role_id' => $studentRole->id,
                'auth_provider' => 'email',
                'name' => trim($validated['name']),
                'nim' => $nim,
                'faculty' => $faculty !== null ? trim($faculty) : null,
                'department' => $major !== null ? trim($major) : null,
                'email' => $email,
                'password' => Hash::make($validated['password']),
                'university' => 'Universitas Eduvia Indonesia',
                'is_verified' => true,
                'notification_enabled' => true,
                'is_active' => true,
            ]);

            $this->upsertFcmToken($user, $validated);
            $token = $user->createToken($validated['platform'] ?? 'mobile')->plainTextToken;

            return ['user' => $user->fresh('role'), 'token' => $token];
        });

        /** @var User $user */
        $user = $result['user'];
        $profileComplete = ! empty($user->nim) && ! empty($user->faculty) && ! empty($user->department);

        return $this->successResponse(
            data: [
                'token' => $result['token'],
                'profile_complete' => $profileComplete,
                'user' => new UserResource($user),
            ],
            message: 'Pendaftaran akun pelajar berhasil.',
            status: 201
        );
    }

    public function login(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'email' => ['required', 'email', 'max:255'],
            'password' => ['required', 'string', 'max:128'],
            'fcm_token' => ['nullable', 'string', 'max:255'],
            'platform' => ['nullable', 'string', 'in:android,ios,web'],
            'device_name' => ['nullable', 'string', 'max:120'],
        ]);

        $email = strtolower(trim($validated['email']));
        $user = User::query()->with('role')->where('email', $email)->first();

        if (! $user || empty($user->password) || ! Hash::check($validated['password'], (string) $user->password)) {
            return $this->errorResponse('Email atau kata sandi salah, atau akun terdaftar melalui Google/Firebase.', 401);
        }

        if (! $user->is_active) {
            return $this->errorResponse('Akun Anda tidak aktif. Silakan hubungi administrator.', 403);
        }

        $this->upsertFcmToken($user, $validated);
        $token = $user->createToken($validated['platform'] ?? 'mobile')->plainTextToken;
        $profileComplete = ! empty($user->nim) && ! empty($user->faculty) && ! empty($user->department);

        return $this->successResponse(
            data: [
                'token' => $token,
                'profile_complete' => $profileComplete,
                'user' => new UserResource($user),
            ],
            message: 'Login akun pelajar berhasil.'
        );
    }

    public function changePassword(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'current_password' => ['required', 'string', 'max:128'],
            'new_password' => ['required', 'string', 'min:6', 'max:128'],
        ]);

        $user = $request->user();
        if (empty($user->password) || ! Hash::check($validated['current_password'], (string) $user->password)) {
            return $this->errorResponse('Kata sandi lama tidak sesuai.', 422);
        }

        $user->update([
            'password' => Hash::make($validated['new_password']),
        ]);

        return $this->successResponse(
            data: null,
            message: 'Kata sandi berhasil diperbarui.'
        );
    }

    private function upsertFcmToken(User $user, array $validated): void
    {
        if (empty($validated['fcm_token'])) {
            return;
        }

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
