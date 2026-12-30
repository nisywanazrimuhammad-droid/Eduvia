<?php

namespace Tests\Feature;

use App\Models\Role;
use App\Models\Shipment;
use App\Models\User;
use App\Models\Wallet;
use Database\Seeders\CategorySeeder;
use Database\Seeders\RoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Kreait\Firebase\Contract\Messaging;
use Kreait\Firebase\Messaging\MulticastSendReport;
use Laravel\Sanctum\Sanctum;
use Mockery;
use Tests\TestCase;

class FullEcosystemE2ETest extends TestCase
{
    use RefreshDatabase;

    protected User $admin;

    protected User $instructor;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed([RoleSeeder::class, CategorySeeder::class]);

        $adminRoleId = Role::query()->where('name', 'admin')->value('id');
        $instructorRoleId = Role::query()->where('name', 'instructor')->value('id');

        $this->admin = User::query()->create([
            'role_id' => $adminRoleId,
            'name' => 'Admin EduVia E2E',
            'email' => 'admin.e2e@eduvia.id',
            'password' => bcrypt('SecretAdmin123!'),
            'is_verified' => true,
            'is_active' => true,
        ]);

        $this->instructor = User::query()->create([
            'role_id' => $instructorRoleId,
            'name' => 'Bu Ananda E2E',
            'email' => 'ananda.e2e@eduvia.id',
            'password' => bcrypt('SecretDosen123!'),
            'is_verified' => true,
            'is_active' => true,
        ]);

        Wallet::query()->create([
            'user_id' => $this->instructor->id,
            'balance' => 0,
            'monthly_income' => 0,
        ]);
    }

    public function test_complete_pengajar_admin_pelajar_jitsi_midtrans_and_certificate_lifecycle(): void
    {
        Storage::fake('public');

        $mockMessaging = Mockery::mock(Messaging::class);
        $mockMessaging->shouldReceive('sendMulticast')
            ->andReturn(MulticastSendReport::withItems([]));
        $this->app->instance(Messaging::class, $mockMessaging);

        // 1. Pengajar membuat kursus (thumbnail Storage), 2 modul (YouTube + PDF), jadwal Jitsi, dan kuis
        $instructorHeaders = [
            'Authorization' => 'Bearer ' . $this->instructor->createToken('instructor-e2e')->plainTextToken,
        ];

        $courseRes = $this->post('/api/courses', [
            'title' => 'Fullstack EduVia Mastery',
            'description' => 'Integrasi penuh Laravel 13, Flutter, Midtrans, FCM, dan Jitsi Meet.',
            'price' => 250000,
            'status' => 'active',
            'thumbnail_file' => UploadedFile::fake()->image('cover.png', 800, 450),
        ], array_merge($instructorHeaders, ['Accept' => 'application/json']));

        $courseRes->assertCreated();
        $courseId = (int) $courseRes->json('data.id');

        $videoModuleId = (int) $this->postJson("/api/courses/{$courseId}/modules", [
            'title' => 'Video Arsitektur Sistem',
            'type' => 'video',
            'file_url' => 'https://youtube.com/watch?v=e2eVideo123',
            'duration_label' => '20 menit',
        ], $instructorHeaders)->assertCreated()->json('data.id');

        $pdfModuleId = (int) $this->post("/api/courses/{$courseId}/modules", [
            'title' => 'Panduan Praktek PDF',
            'type' => 'pdf',
            'pdf_file' => UploadedFile::fake()->create('panduan.pdf', 150, 'application/pdf'),
            'duration_label' => '8 halaman PDF',
        ], array_merge($instructorHeaders, ['Accept' => 'application/json']))->assertCreated()->json('data.id');

        $scheduleRes = $this->postJson('/api/schedules', [
            'course_id' => $courseId,
            'title' => 'Live Coding & QnA',
            'day_of_week' => 'Jumat',
            'start_time' => '19:00',
            'end_time' => '21:00',
            'is_offline' => false,
        ], $instructorHeaders)->assertCreated();

        $meetingUrl = (string) $scheduleRes->json('data.meeting_url');
        $this->assertStringStartsWith("https://meet.jit.si/EduVia-{$courseId}-", $meetingUrl);

        $assignmentId = (int) $this->postJson("/api/courses/{$courseId}/assignments", [
            'title' => 'Evaluasi Akhir E2E',
            'type' => 'quiz',
            'max_points' => 100,
            'questions' => [
                [
                    'question_text' => 'Endpoint pembayaran sandbox pelajar berada di prefix?',
                    'type' => 'multiple_choice',
                    'options_json' => ['/api/v1/payments', '/api/legacy'],
                    'correct_answer_index' => 0,
                    'points' => 100,
                ],
            ],
        ], $instructorHeaders)->assertCreated()->json('data.id');

        // 2. Pelajar login via Firebase Sync & menemukan kursus di katalog V1
        $syncRes = $this->postJson('/api/v1/auth/firebase-sync', [
            'firebase_uid' => 'e2e-pelajar-uid',
            'name' => 'Fajar Pelajar',
            'email' => 'fajar.e2e@eduvia.test',
            'nim' => '24010011',
            'fakultas' => 'Ilmu Komputer',
            'jurusan' => 'Teknik Informatika',
            'auth_provider' => 'firebase_email',
            'fcm_token' => 'e2e-student-fcm-token',
            'platform' => 'android',
        ])->assertOk();

        $studentToken = (string) $syncRes->json('data.token');
        $studentHeaders = ['Authorization' => 'Bearer ' . $studentToken];
        $this->app['auth']->forgetGuards();

        $this->getJson('/api/v1/courses/search?q=Fullstack+EduVia', $studentHeaders)
            ->assertOk()
            ->assertJsonFragment(['id' => $courseId, 'instructor_id' => $this->instructor->id]);

        // 3. Pelajar tambah ke keranjang, cek ongkir, buat order, dan bayar via Midtrans mock callback
        $this->postJson('/api/v1/cart/items', ['course_id' => $courseId], $studentHeaders)->assertCreated();

        $ongkirRes = $this->postJson('/api/v1/shipping/check-ongkir', [
            'destination_city_name' => 'Bandung',
            'courier' => 'jne',
        ], $studentHeaders)->assertOk();
        $shippingCost = (int) $ongkirRes->json('data.services.0.cost');
        $shippingService = (string) $ongkirRes->json('data.services.0.service');

        $orderRes = $this->postJson('/api/v1/orders', [
            'from_cart' => true,
            'payment_method' => 'qris',
        ], $studentHeaders)->assertCreated();
        $orderId = (int) $orderRes->json('data.id');
        $orderCode = (string) $orderRes->json('data.order_code');

        $snapRes = $this->postJson('/api/v1/payments/midtrans/create', [
            'order_id' => $orderId,
            'send_physical_module' => true,
            'shipment' => [
                'recipient_name' => 'Fajar Pelajar',
                'address' => 'Jl. Dipatiukur 12',
                'city_name' => 'Bandung',
                'courier' => 'jne',
                'service' => $shippingService,
                'shipping_cost' => $shippingCost,
            ],
        ], $studentHeaders)->assertOk();
        $this->assertTrue((bool) $snapRes->json('data.is_sandbox_mock'));

        $this->postJson('/api/v1/payments/midtrans/callback', [
            'order_id' => $orderCode,
            'transaction_status' => 'settlement',
            'status_code' => '200',
            'gross_amount' => (string) (250000 + $shippingCost),
        ])->assertOk()->assertJsonPath('data.status', 'PAID');

        // 4. Verifikasi saldo dompet pengajar terisi dan siapkan pengiriman
        $this->app['auth']->forgetGuards();
        $this->getJson('/api/wallet', $instructorHeaders)->assertOk()->assertJsonPath('data.wallet.balance', 250000);
        $shipment = Shipment::query()->where('order_id', $orderId)->firstOrFail();

        // 5. Pelajar melihat jadwal Jitsi di /v1/my-courses, menyelesaikan materi 100%, dan dapat sertifikat
        $this->app['auth']->forgetGuards();
        $this->getJson('/api/v1/auth/me', $studentHeaders)
            ->assertOk()
            ->assertJsonPath('data.email', 'fajar.e2e@eduvia.test');

        $myCoursesRes = $this->getJson('/api/v1/my-courses', $studentHeaders)
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.course.schedules.0.meeting_url', $meetingUrl);
        $enrollmentId = (int) $myCoursesRes->json('data.0.id');

        $this->postJson("/api/v1/lessons/{$videoModuleId}/progress", [
            'is_completed' => true,
            'last_watched_second' => 1200,
        ], $studentHeaders)->assertOk()->assertJsonPath('data.enrollment.progress_percent', 50);

        $this->postJson("/api/v1/lessons/{$pdfModuleId}/progress", [
            'is_completed' => true,
            'last_watched_second' => 10,
        ], $studentHeaders)->assertOk()->assertJsonPath('data.enrollment.progress_percent', 100);

        $this->getJson("/api/v1/my-courses/{$enrollmentId}/certificate", $studentHeaders)
            ->assertOk()
            ->assertJsonPath('data.student_name', 'Fajar Pelajar')
            ->assertJsonPath('data.course_title', 'Fullstack EduVia Mastery');

        // 6. Kuis, Chat dua arah & Admin update resi pengiriman di AdminLTE
        $submissionId = (int) $this->postJson("/api/v1/assignments/{$assignmentId}/submissions", [
            'answer_text' => '/api/v1/payments',
        ], $studentHeaders)->assertCreated()->json('data.id');

        $this->app['auth']->forgetGuards();
        $this->postJson("/api/submissions/{$submissionId}/grade", [
            'grade' => 100,
            'feedback' => 'Sempurna!',
        ], $instructorHeaders)->assertOk();

        $this->app['auth']->forgetGuards();
        $this->getJson("/api/v1/assignments/{$assignmentId}", $studentHeaders)
            ->assertOk()
            ->assertJsonPath('data.my_submission.grade', 100);

        $this->postJson('/api/v1/messages', [
            'receiver_id' => $this->instructor->id,
            'course_id' => $courseId,
            'body' => 'Terima kasih atas bimbingan kelas live Jitsi!',
        ], $studentHeaders)->assertCreated();

        $this->app['auth']->forgetGuards();
        $this->getJson('/api/messages/conversations', $instructorHeaders)
            ->assertOk()
            ->assertJsonPath('data.0.unread_count', 1);

        $this->actingAs($this->admin, 'web')
            ->put(route('admin.shipments.update', $shipment), [
                'tracking_number' => 'JNE-E2E-001',
                'status' => 'DIKIRIM',
            ])
            ->assertRedirect();

        $this->assertDatabaseHas('shipments', [
            'id' => $shipment->id,
            'tracking_number' => 'JNE-E2E-001',
            'status' => 'DIKIRIM',
        ]);
    }
}
