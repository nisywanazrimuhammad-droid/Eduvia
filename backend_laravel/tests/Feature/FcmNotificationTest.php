<?php

namespace Tests\Feature;

use App\Models\FcmToken;
use App\Models\Notification;
use App\Models\Role;
use App\Models\User;
use Database\Seeders\RoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Kreait\Firebase\Contract\Messaging;
use Kreait\Firebase\Exception\Messaging\NotFound;
use Kreait\Firebase\Messaging\CloudMessage;
use Kreait\Firebase\Messaging\MessageTarget;
use Kreait\Firebase\Messaging\MulticastSendReport;
use Kreait\Firebase\Messaging\SendReport;
use Mockery;
use Tests\TestCase;

class FcmNotificationTest extends TestCase
{
    use RefreshDatabase;

    protected User $instructor;

    protected User $otherInstructor;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(RoleSeeder::class);

        $instructorRoleId = Role::query()->where('name', 'instructor')->value('id');

        $this->instructor = User::query()->create([
            'role_id' => $instructorRoleId,
            'name' => 'Dr. Sari Wijaya',
            'email' => 'sari.fcm@eduvia.id',
            'password' => bcrypt('password123'),
            'is_active' => true,
        ]);

        $this->otherInstructor = User::query()->create([
            'role_id' => $instructorRoleId,
            'name' => 'Dosen Lain',
            'email' => 'lain.fcm@eduvia.id',
            'password' => bcrypt('password123'),
            'is_active' => true,
        ]);
    }

    public function test_unauthenticated_requests_to_notification_endpoints_are_rejected(): void
    {
        $this->getJson('/api/notifications')->assertStatus(401);
        $this->postJson('/api/notifications/token', ['token' => 'device-token-12345'])->assertStatus(401);
        $this->deleteJson('/api/notifications/token', ['token' => 'device-token-12345'])->assertStatus(401);
        $this->postJson('/api/notifications/test-push')->assertStatus(401);
    }

    public function test_user_can_register_reassign_and_deactivate_fcm_token(): void
    {
        $tokenValue = 'fcm-device-token-valid-0001';

        $this->actingAs($this->instructor, 'sanctum')
            ->postJson('/api/notifications/token', [
                'token' => $tokenValue,
                'device_type' => 'android',
            ])
            ->assertOk()
            ->assertJson([
                'success' => true,
                'data' => [
                    'device_type' => 'android',
                    'is_active' => true,
                ],
            ]);

        $this->assertDatabaseHas('fcm_tokens', [
            'user_id' => $this->instructor->id,
            'token_hash' => hash('sha256', $tokenValue),
            'is_active' => true,
        ]);

        // Device berpindah login ke user lain harus memperbarui pemilik token tanpa error duplikat.
        $this->actingAs($this->otherInstructor, 'sanctum')
            ->postJson('/api/notifications/token', [
                'token' => $tokenValue,
                'device_type' => 'ios',
            ])
            ->assertOk()
            ->assertJson([
                'success' => true,
                'data' => [
                    'device_type' => 'ios',
                    'is_active' => true,
                ],
            ]);

        $this->assertSame(1, FcmToken::query()->where('token_hash', hash('sha256', $tokenValue))->count());
        $this->assertDatabaseHas('fcm_tokens', [
            'user_id' => $this->otherInstructor->id,
            'token_hash' => hash('sha256', $tokenValue),
            'is_active' => true,
        ]);

        $this->actingAs($this->otherInstructor, 'sanctum')
            ->deleteJson('/api/notifications/token', [
                'token' => $tokenValue,
            ])
            ->assertOk()
            ->assertJson([
                'success' => true,
                'data' => [
                    'deactivated_count' => 1,
                ],
            ]);

        $this->assertDatabaseHas('fcm_tokens', [
            'token_hash' => hash('sha256', $tokenValue),
            'is_active' => false,
        ]);
    }

    public function test_test_push_sends_multicast_via_fcm_and_deactivates_invalid_tokens(): void
    {
        $validToken = 'fcm-token-active-valid-1111';
        $staleToken = 'fcm-token-unregistered-2222';

        FcmToken::query()->create([
            'user_id' => $this->instructor->id,
            'token' => $validToken,
            'token_hash' => hash('sha256', $validToken),
            'device_type' => 'android',
            'is_active' => true,
        ]);

        FcmToken::query()->create([
            'user_id' => $this->instructor->id,
            'token' => $staleToken,
            'token_hash' => hash('sha256', $staleToken),
            'device_type' => 'android',
            'is_active' => true,
        ]);

        $report = MulticastSendReport::withItems([
            SendReport::success(
                MessageTarget::with(MessageTarget::TOKEN, $validToken),
                ['name' => 'projects/eduvia-pengajar/messages/1001']
            ),
            SendReport::failure(
                MessageTarget::with(MessageTarget::TOKEN, $staleToken),
                NotFound::becauseTokenNotFound($staleToken)
            ),
        ]);

        $mockMessaging = Mockery::mock(Messaging::class);
        $mockMessaging->shouldReceive('sendMulticast')
            ->once()
            ->withArgs(function ($message, $tokens) use ($validToken, $staleToken) {
                return $message instanceof CloudMessage
                    && in_array($validToken, $tokens, true)
                    && in_array($staleToken, $tokens, true);
            })
            ->andReturn($report);

        $this->app->instance(Messaging::class, $mockMessaging);

        $response = $this->actingAs($this->instructor, 'sanctum')
            ->postJson('/api/notifications/test-push', [
                'title' => 'Jadwal Kelas Dimulai',
                'body' => 'Kelas Flutter Lanjutan dimulai dalam 15 menit.',
                'category' => 'schedule',
                'data' => [
                    'course_id' => 42,
                    'schedule_id' => 9,
                ],
            ]);

        $response->assertOk()
            ->assertJson([
                'success' => true,
                'data' => [
                    'total_tokens' => 2,
                    'sent_count' => 1,
                    'failed_count' => 1,
                    'deactivated_invalid_count' => 1,
                    'fcm_status' => 'partial',
                    'notification' => [
                        'title' => 'Jadwal Kelas Dimulai',
                        'category' => 'schedule',
                        'is_read' => false,
                    ],
                ],
            ]);

        $this->assertDatabaseHas('notifications', [
            'user_id' => $this->instructor->id,
            'title' => 'Jadwal Kelas Dimulai',
            'category' => 'schedule',
        ]);

        $this->assertDatabaseHas('fcm_tokens', [
            'token_hash' => hash('sha256', $validToken),
            'is_active' => true,
        ]);

        $this->assertDatabaseHas('fcm_tokens', [
            'token_hash' => hash('sha256', $staleToken),
            'is_active' => false,
        ]);
    }

    public function test_test_push_without_active_tokens_still_persists_notification(): void
    {
        $response = $this->actingAs($this->instructor, 'sanctum')
            ->postJson('/api/notifications/test-push', [
                'title' => 'Notifikasi In-App',
                'body' => 'Disimpan ke database meskipun belum ada token perangkat.',
                'category' => 'general',
            ]);

        $response->assertOk()
            ->assertJson([
                'success' => true,
                'data' => [
                    'total_tokens' => 0,
                    'sent_count' => 0,
                    'failed_count' => 0,
                    'fcm_status' => 'skipped_no_tokens',
                ],
            ]);

        $this->assertDatabaseHas('notifications', [
            'user_id' => $this->instructor->id,
            'title' => 'Notifikasi In-App',
            'category' => 'general',
        ]);
    }

    public function test_user_can_list_filter_and_mark_notifications_as_read(): void
    {
        $first = Notification::query()->create([
            'user_id' => $this->instructor->id,
            'title' => 'Pembayaran Masuk',
            'body' => 'Saldo Rp250.000 telah ditambahkan.',
            'category' => 'transaction',
            'is_read' => false,
            'sent_at' => now()->subMinutes(10),
        ]);

        $second = Notification::query()->create([
            'user_id' => $this->instructor->id,
            'title' => 'Diskusi Baru',
            'body' => 'Mahasiswa bertanya di modul 2.',
            'category' => 'discussion',
            'is_read' => false,
            'sent_at' => now(),
        ]);

        $otherUserNotification = Notification::query()->create([
            'user_id' => $this->otherInstructor->id,
            'title' => 'Privat',
            'body' => 'Milik user lain.',
            'category' => 'general',
            'is_read' => false,
            'sent_at' => now(),
        ]);

        $this->actingAs($this->instructor, 'sanctum')
            ->getJson('/api/notifications?category=transaction&unread_only=1')
            ->assertOk()
            ->assertJsonPath('data.unread_count', 2)
            ->assertJsonCount(1, 'data.notifications')
            ->assertJsonPath('data.notifications.0.id', $first->id);

        // Tidak boleh membaca/mengubah notifikasi milik user lain
        $this->actingAs($this->instructor, 'sanctum')
            ->patchJson("/api/notifications/{$otherUserNotification->id}/read")
            ->assertStatus(404);

        $this->actingAs($this->instructor, 'sanctum')
            ->patchJson("/api/notifications/{$first->id}/read")
            ->assertOk()
            ->assertJsonPath('data.is_read', true);

        $this->actingAs($this->instructor, 'sanctum')
            ->patchJson('/api/notifications/read-all')
            ->assertOk()
            ->assertJsonPath('data.updated_count', 1);

        $this->assertTrue((bool) $second->fresh()?->is_read);
        $this->assertFalse((bool) $otherUserNotification->fresh()?->is_read);
    }
}
