<?php

namespace Tests\Feature;

use App\Models\FcmToken;
use App\Models\User;
use App\Services\FirebaseAuthService;
use Database\Seeders\RoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Mockery;
use RuntimeException;
use Tests\TestCase;

class FirebaseAuthTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(RoleSeeder::class);
    }

    public function test_new_instructor_can_register_and_sync_via_verified_firebase_token(): void
    {
        $mock = Mockery::mock(FirebaseAuthService::class);
        $mock->shouldReceive('verifyIdToken')
            ->once()
            ->with('valid-firebase-id-token-string')
            ->andReturn([
                'uid' => 'fb-uid-12345',
                'email' => 'dosen.baru@eduvia.id',
                'name' => 'Pak Hendra Gunawan',
                'picture' => 'https://example.com/avatar.jpg',
                'email_verified' => true,
                'provider' => 'google.com',
            ]);
        $this->app->instance(FirebaseAuthService::class, $mock);

        $response = $this->postJson('/api/auth/firebase', [
            'id_token' => 'valid-firebase-id-token-string',
            'role' => 'instructor',
        ]);

        $response->assertStatus(201)
            ->assertJson([
                'success' => true,
                'data' => [
                    'is_new_user' => true,
                    'token_type' => 'Bearer',
                    'auth_provider' => 'google.com',
                    'user' => [
                        'firebase_uid' => 'fb-uid-12345',
                        'email' => 'dosen.baru@eduvia.id',
                        'name' => 'Pak Hendra Gunawan',
                    ],
                ],
            ]);

        $this->assertDatabaseHas('users', [
            'firebase_uid' => 'fb-uid-12345',
            'email' => 'dosen.baru@eduvia.id',
        ]);

        $user = User::query()->where('firebase_uid', 'fb-uid-12345')->firstOrFail();
        $this->assertSame('instructor', $user->role?->name);
        $this->assertNotNull($user->wallet);
    }

    public function test_invalid_firebase_id_token_returns_401(): void
    {
        $mock = Mockery::mock(FirebaseAuthService::class);
        $mock->shouldReceive('verifyIdToken')
            ->once()
            ->andThrow(new RuntimeException('Token autentikasi Firebase tidak valid atau telah kedaluwarsa.', 401));
        $this->app->instance(FirebaseAuthService::class, $mock);

        $response = $this->postJson('/api/auth/firebase', [
            'id_token' => 'invalid-firebase-id-token-string',
        ]);

        $response->assertStatus(401)
            ->assertJson([
                'success' => false,
            ]);
    }

    public function test_authenticated_user_can_fetch_update_profile_and_logout(): void
    {
        $mock = Mockery::mock(FirebaseAuthService::class);
        $mock->shouldReceive('verifyIdToken')
            ->once()
            ->andReturn([
                'uid' => 'fb-uid-99999',
                'email' => 'ananda.firebase@eduvia.id',
                'name' => 'Bu Ananda',
                'picture' => null,
                'email_verified' => true,
                'provider' => 'password',
            ]);
        $this->app->instance(FirebaseAuthService::class, $mock);

        $loginResponse = $this->postJson('/api/auth/firebase', [
            'id_token' => 'valid-firebase-token-for-profile',
            'role' => 'instructor',
        ]);

        $token = $loginResponse->json('data.token');
        $userId = $loginResponse->json('data.user.id');

        FcmToken::query()->create([
            'user_id' => $userId,
            'token' => 'sample-device-fcm-token',
            'token_hash' => hash('sha256', 'sample-device-fcm-token'),
            'device_type' => 'android',
            'is_active' => true,
        ]);

        $this->withToken($token)
            ->getJson('/api/auth/profile')
            ->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'email' => 'ananda.firebase@eduvia.id',
                ],
            ]);

        $this->withToken($token)
            ->putJson('/api/auth/profile', [
                'name' => 'Dr. Ananda Putri, M.Kom.',
                'bio' => 'Pengajar Pemrograman Mobile',
            ])
            ->assertStatus(200)
            ->assertJson([
                'success' => true,
                'data' => [
                    'name' => 'Dr. Ananda Putri, M.Kom.',
                    'bio' => 'Pengajar Pemrograman Mobile',
                ],
            ]);

        $this->withToken($token)
            ->postJson('/api/auth/logout', [
                'fcm_token' => 'sample-device-fcm-token',
            ])
            ->assertStatus(200)
            ->assertJson(['success' => true]);

        $this->assertDatabaseHas('fcm_tokens', [
            'user_id' => $userId,
            'is_active' => false,
        ]);
        $this->assertSame(0, User::findOrFail($userId)->tokens()->count());
    }
}
