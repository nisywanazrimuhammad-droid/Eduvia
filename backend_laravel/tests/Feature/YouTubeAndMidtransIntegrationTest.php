<?php

namespace Tests\Feature;

use App\Models\Course;
use App\Models\Enrollment;
use App\Models\Role;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class YouTubeAndMidtransIntegrationTest extends TestCase
{
    use RefreshDatabase;

    private function createUserWithRole(string $roleName, string $email): User
    {
        $role = Role::query()->firstOrCreate(
            ['name' => $roleName],
            ['display_name' => ucfirst($roleName)]
        );

        return User::query()->create([
            'role_id' => $role->id,
            'name' => ucfirst($roleName) . ' Tester',
            'email' => $email,
            'password' => bcrypt('secret123'),
            'is_active' => true,
            'is_verified' => true,
        ]);
    }

    public function test_instructor_can_inspect_youtube_url_and_sync_embed_metadata_to_student_lessons(): void
    {
        $instructor = $this->createUserWithRole('instructor', 'yt-pengajar@eduvia.test');
        $student = $this->createUserWithRole('student', 'yt-pelajar@eduvia.test');

        config(['services.youtube.api_key' => 'fake-yt-key']);
        Http::fake([
            'https://www.googleapis.com/youtube/v3/videos*' => Http::response([
                'items' => [
                    [
                        'snippet' => [
                            'title' => 'Pengenalan Laravel API',
                            'channelTitle' => 'EduVia Dev',
                            'thumbnails' => [
                                'high' => [
                                    'url' => 'https://img.youtube.com/vi/dQw4w9WgXcQ/hqdefault.jpg',
                                ],
                            ],
                        ],
                        'contentDetails' => [
                            'duration' => 'PT12M00S',
                        ],
                    ],
                ],
            ], 200),
        ]);

        // Siswa tidak boleh inspect via endpoint pengajar
        $this->actingAs($student, 'sanctum')
            ->postJson('/api/youtube/inspect', ['url' => 'https://youtu.be/dQw4w9WgXcQ'])
            ->assertStatus(403);

        // Link non-YouTube ditolak 422
        $this->actingAs($instructor, 'sanctum')
            ->postJson('/api/youtube/inspect', ['url' => 'https://example.com/not-yt'])
            ->assertStatus(422);

        // Pengajar inspect URL YouTube sukses
        $this->actingAs($instructor, 'sanctum')
            ->postJson('/api/youtube/inspect', ['url' => 'https://youtu.be/dQw4w9WgXcQ'])
            ->assertOk()
            ->assertJsonPath('data.video_id', 'dQw4w9WgXcQ')
            ->assertJsonPath('data.embed_url', 'https://www.youtube.com/embed/dQw4w9WgXcQ?playsinline=1&rel=0')
            ->assertJsonPath('data.title', 'Pengenalan Laravel API')
            ->assertJsonPath('data.duration_seconds', 720);

        $course = Course::query()->create([
            'instructor_id' => $instructor->id,
            'title' => 'Kursus YouTube Live',
            'price' => 150000,
            'status' => 'active',
            'is_available' => true,
        ]);

        // Tambah modul video dengan link YouTube
        $createRes = $this->actingAs($instructor, 'sanctum')
            ->postJson("/api/courses/{$course->id}/modules", [
                'title' => 'Materi Video 1',
                'type' => 'video',
                'file_url' => 'https://youtu.be/dQw4w9WgXcQ',
            ]);

        $createRes->assertStatus(201)
            ->assertJsonPath('data.youtube_video_id', 'dQw4w9WgXcQ')
            ->assertJsonPath('data.embed_url', 'https://www.youtube.com/embed/dQw4w9WgXcQ?playsinline=1&rel=0')
            ->assertJsonPath('data.thumbnail', 'https://img.youtube.com/vi/dQw4w9WgXcQ/hqdefault.jpg')
            ->assertJsonPath('data.duration_seconds', 720);

        Enrollment::query()->create([
            'course_id' => $course->id,
            'student_id' => $student->id,
            'status' => 'active',
            'enrolled_at' => now(),
        ]);

        // Pelajar membaca materi lewat /api/v1/courses/{id}/lessons dan mendapat embed_url YouTube
        $this->actingAs($student, 'sanctum')
            ->getJson("/api/v1/courses/{$course->id}/lessons")
            ->assertOk()
            ->assertJsonPath('data.0.youtube_video_id', 'dQw4w9WgXcQ')
            ->assertJsonPath('data.0.embed_url', 'https://www.youtube.com/embed/dQw4w9WgXcQ?playsinline=1&rel=0');
    }

    public function test_ewallet_order_and_midtrans_snap_send_enabled_payments_and_credit_wallet(): void
    {
        $instructor = $this->createUserWithRole('instructor', 'mid-pengajar@eduvia.test');
        $student = $this->createUserWithRole('student', 'mid-pelajar@eduvia.test');

        $course = Course::query()->create([
            'instructor_id' => $instructor->id,
            'title' => 'Kelas E-Wallet Midtrans',
            'price' => 250000,
            'status' => 'active',
            'is_available' => true,
        ]);

        $orderRes = $this->actingAs($student, 'sanctum')
            ->postJson('/api/v1/orders', [
                'course_ids' => [$course->id],
                'payment_method' => 'ewallet',
            ]);

        $orderRes->assertStatus(201);
        $orderId = $orderRes->json('data.id');
        $orderCode = $orderRes->json('data.order_code');

        config([
            'services.midtrans.server_key' => 'SB-Mid-server-TESTKEY',
            'services.midtrans.is_production' => false,
        ]);

        Http::fake([
            'https://app.sandbox.midtrans.com/snap/v1/transactions' => Http::response([
                'token' => 'snap-token-ewallet-123',
                'redirect_url' => 'https://app.sandbox.midtrans.com/snap/v2/vtweb/snap-token-ewallet-123',
            ], 201),
        ]);

        $snapRes = $this->actingAs($student, 'sanctum')
            ->postJson('/api/v1/payments/midtrans/create', [
                'order_id' => $orderId,
            ]);

        $snapRes->assertOk()
            ->assertJsonPath('data.is_sandbox_mock', false)
            ->assertJsonPath('data.snap_token', 'snap-token-ewallet-123')
            ->assertJsonPath('data.redirect_url', 'https://app.sandbox.midtrans.com/snap/v2/vtweb/snap-token-ewallet-123');

        Http::assertSent(function ($request) {
            return $request->url() === 'https://app.sandbox.midtrans.com/snap/v1/transactions'
                && ($request['enabled_payments'] ?? []) === ['gopay', 'shopeepay'];
        });

        // Simulasikan callback settlement Midtrans
        $signature = hash('sha512', $orderCode . '200' . '250000' . 'SB-Mid-server-TESTKEY');
        $this->postJson('/api/v1/payments/midtrans/callback', [
            'order_id' => $orderCode,
            'status_code' => '200',
            'gross_amount' => '250000',
            'transaction_status' => 'settlement',
            'signature_key' => $signature,
        ])->assertOk()
            ->assertJsonPath('data.status', 'PAID');

        // Verifikasi saldo masuk ke Dompet Pengajar
        $this->actingAs($instructor, 'sanctum')
            ->getJson('/api/wallet')
            ->assertOk()
            ->assertJsonPath('data.wallet.balance', 250000);
    }

    public function test_v1_student_direct_email_register_login_and_change_password(): void
    {
        $reg = $this->postJson('/api/v1/auth/register', [
            'name' => 'Siswa Baru',
            'email' => 'siswa.baru@eduvia.test',
            'password' => 'secret123',
            'nim' => '24010099',
            'fakultas' => 'Ilmu Komputer',
            'jurusan' => 'Teknik Informatika',
        ]);

        $reg->assertStatus(201)
            ->assertJsonPath('data.user.email', 'siswa.baru@eduvia.test')
            ->assertJsonPath('data.profile_complete', true);

        // Login gagal jika password salah
        $this->postJson('/api/v1/auth/login', [
            'email' => 'siswa.baru@eduvia.test',
            'password' => 'wrongpass',
        ])->assertStatus(401);

        // Login sukses dengan password benar
        $login = $this->postJson('/api/v1/auth/login', [
            'email' => 'siswa.baru@eduvia.test',
            'password' => 'secret123',
        ]);

        $login->assertOk()
            ->assertJsonPath('data.user.name', 'Siswa Baru');

        $token = $login->json('data.token');

        // Ubah kata sandi
        $this->withToken($token)
            ->postJson('/api/v1/auth/change-password', [
                'current_password' => 'secret123',
                'new_password' => 'newpass123',
            ])
            ->assertOk();

        // Login dengan password baru berhasil
        $this->postJson('/api/v1/auth/login', [
            'email' => 'siswa.baru@eduvia.test',
            'password' => 'newpass123',
        ])->assertOk();
    }

    public function test_v1_order_show_syncs_settlement_from_midtrans_status_api(): void
    {
        $instructor = $this->createUserWithRole('instructor', 'sync-pengajar@eduvia.test');
        $student = $this->createUserWithRole('student', 'sync-pelajar@eduvia.test');

        $course = Course::query()->create([
            'instructor_id' => $instructor->id,
            'title' => 'Kursus Real Snap Status',
            'price' => 199000,
            'status' => 'active',
            'is_available' => true,
        ]);

        config([
            'services.midtrans.server_key' => 'SB-Mid-server-SYNCKEY',
            'services.midtrans.is_production' => false,
        ]);

        $orderRes = $this->actingAs($student, 'sanctum')
            ->postJson('/api/v1/orders', [
                'course_ids' => [$course->id],
                'payment_method' => 'qris',
            ])
            ->assertStatus(201);

        $orderId = $orderRes->json('data.id');
        $orderCode = $orderRes->json('data.order_code');

        Http::fake([
            'https://app.sandbox.midtrans.com/snap/v1/transactions' => Http::response([
                'token' => 'real-snap-token-999',
                'redirect_url' => 'https://app.sandbox.midtrans.com/snap/v2/vtweb/real-snap-token-999',
            ], 201),
            "https://api.sandbox.midtrans.com/v2/{$orderCode}/status" => Http::response([
                'transaction_status' => 'settlement',
                'fraud_status' => 'accept',
                'status_code' => '200',
                'order_id' => $orderCode,
                'gross_amount' => '199000.00',
            ], 200),
        ]);

        $this->actingAs($student, 'sanctum')
            ->postJson('/api/v1/payments/midtrans/create', ['order_id' => $orderId])
            ->assertOk()
            ->assertJsonPath('data.is_sandbox_mock', false);

        // Saat localhost memanggil GET /api/v1/orders/{id}, status otomatis disinkronkan via Midtrans v2 status API
        $this->actingAs($student, 'sanctum')
            ->getJson("/api/v1/orders/{$orderId}")
            ->assertOk()
            ->assertJsonPath('data.status', 'PAID');

        $this->actingAs($instructor, 'sanctum')
            ->getJson('/api/wallet')
            ->assertOk()
            ->assertJsonPath('data.wallet.balance', 199000);
    }

    public function test_retrying_midtrans_snap_rotates_order_code_on_duplicate_order_id(): void
    {
        $instructor = $this->createUserWithRole('instructor', 'retry-pengajar@eduvia.test');
        $student = $this->createUserWithRole('student', 'retry-pelajar@eduvia.test');

        $course = Course::query()->create([
            'instructor_id' => $instructor->id,
            'title' => 'Kursus Retry Midtrans',
            'price' => 150000,
            'status' => 'active',
            'is_available' => true,
        ]);

        config([
            'services.midtrans.server_key' => 'SB-Mid-server-RETRYKEY',
            'services.midtrans.is_production' => false,
        ]);

        $orderRes = $this->actingAs($student, 'sanctum')
            ->postJson('/api/v1/orders', [
                'course_ids' => [$course->id],
                'payment_method' => 'bca',
            ])
            ->assertStatus(201);

        $orderId = $orderRes->json('data.id');
        $originalCode = $orderRes->json('data.order_code');

        Http::fakeSequence()
            ->push(['error_messages' => ['transaction_details.order_id has already been taken']], 400)
            ->push([
                'token' => 'rotated-snap-token-777',
                'redirect_url' => 'https://app.sandbox.midtrans.com/snap/v2/vtweb/rotated-snap-token-777',
            ], 201);

        $snapRes = $this->actingAs($student, 'sanctum')
            ->postJson('/api/v1/payments/midtrans/create', [
                'order_id' => $orderId,
                'payment_method' => 'qris',
            ]);

        $snapRes->assertOk()
            ->assertJsonPath('data.is_sandbox_mock', false)
            ->assertJsonPath('data.snap_token', 'rotated-snap-token-777');

        $this->assertNotSame($originalCode, $snapRes->json('data.order.order_code'));
    }
}
