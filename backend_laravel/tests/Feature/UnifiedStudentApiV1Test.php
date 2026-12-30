<?php

namespace Tests\Feature;

use App\Models\Cart;
use App\Models\CartItem;
use App\Models\Course;
use App\Models\CourseModule;
use App\Models\Enrollment;
use App\Models\Notification;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Role;
use App\Models\Schedule;
use App\Models\Shipment;
use App\Models\User;
use App\Models\Wallet;
use Database\Seeders\RoleSeeder;
use Database\Seeders\StudentCatalogSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class UnifiedStudentApiV1Test extends TestCase
{
    use RefreshDatabase;

    protected User $admin;

    protected User $instructor;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed([RoleSeeder::class, StudentCatalogSeeder::class]);

        $adminRoleId = Role::query()->where('name', 'admin')->value('id');
        $instructorRoleId = Role::query()->where('name', 'instructor')->value('id');

        $this->admin = User::query()->create([
            'role_id' => $adminRoleId,
            'name' => 'Admin EduVia',
            'email' => 'admin.unified@eduvia.id',
            'password' => bcrypt('AdminSecret123!'),
            'is_verified' => true,
            'is_active' => true,
        ]);

        $this->instructor = User::query()->where('email', 'katalog.pengajar@eduvia.id')->firstOrFail();
        $this->instructor->update(['role_id' => $instructorRoleId]);
    }

    private function createStudent(string $email = 'mahasiswa@eduvia.test', string $nim = '21010001'): User
    {
        $studentRoleId = Role::query()->where('name', 'student')->value('id');

        return User::query()->create([
            'role_id' => $studentRoleId,
            'name' => 'Mahasiswa Uji',
            'nim' => $nim,
            'faculty' => 'Ilmu Komputer',
            'department' => 'Sistem Informasi',
            'email' => $email,
            'password' => bcrypt('password123'),
            'is_verified' => true,
            'notification_enabled' => true,
            'is_active' => true,
        ]);
    }

    public function test_v1_public_categories_courses_search_pagination_and_detail(): void
    {
        $this->getJson('/api/v1/categories')
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(5, 'data');

        $this->getJson('/api/v1/courses?per_page=4')
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(4, 'data')
            ->assertJsonPath('meta.total', 11)
            ->assertJsonPath('meta.per_page', 4)
            ->assertJsonPath('meta.last_page', 3);

        $this->getJson('/api/v1/courses/search?q=Python&category=programming')
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.title', 'Pemrograman Python');

        $course = Course::query()->where('slug', 'pemrograman-mobile')->firstOrFail();
        $this->getJson("/api/v1/courses/{$course->id}")
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.title', 'Pemrograman Mobile')
            ->assertJsonPath('data.price', 199000);

        $this->getJson('/api/v1/courses/99999')
            ->assertNotFound()
            ->assertJsonPath('success', false);
    }

    public function test_v1_firebase_sync_active_guard_and_profile_update(): void
    {
        $googleRes = $this->postJson('/api/v1/auth/firebase-sync', [
            'firebase_uid' => 'google-uid-123',
            'name' => 'Siti Aisyah',
            'email' => 'siti@gmail.com',
            'auth_provider' => 'google',
            'fcm_token' => 'fcm-token-siti-01',
            'platform' => 'android',
            'device_name' => 'Pixel 7',
        ]);

        $googleRes->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.profile_complete', false)
            ->assertJsonPath('data.user.email', 'siti@gmail.com')
            ->assertJsonPath('data.user.role', 'student');

        $token = (string) $googleRes->json('data.token');
        $this->assertNotEmpty($token);

        $this->assertDatabaseHas('fcm_tokens', [
            'token_hash' => hash('sha256', 'fcm-token-siti-01'),
            'device_name' => 'Pixel 7',
            'is_active' => 1,
        ]);

        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->putJson('/api/v1/profile', [
                'nim' => '23010199',
                'faculty' => 'Ilmu Komputer',
                'major' => 'Sistem Informasi',
                'notification_enabled' => false,
            ])
            ->assertOk()
            ->assertJsonPath('data.profile_complete', true)
            ->assertJsonPath('data.nim', '23010199')
            ->assertJsonPath('data.notification_enabled', false);

        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->getJson('/api/v1/auth/me')
            ->assertOk()
            ->assertJsonPath('data.email', 'siti@gmail.com');

        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/auth/logout')
            ->assertOk();

        $this->assertDatabaseCount('personal_access_tokens', 0);

        $inactiveUser = User::query()->create([
            'role_id' => Role::query()->where('name', 'student')->value('id'),
            'name' => 'Nonaktif',
            'nim' => '21019999',
            'email' => 'nonaktif@eduvia.test',
            'is_active' => false,
        ]);

        Sanctum::actingAs($inactiveUser);
        $this->getJson('/api/v1/auth/me')
            ->assertForbidden()
            ->assertJsonPath('success', false);
    }

    public function test_v1_cart_crud_and_ownership_enforcement(): void
    {
        $userA = $this->createStudent('a@eduvia.test', '21010002');
        $userB = $this->createStudent('b@eduvia.test', '21010003');

        $mobileCourse = Course::query()->where('slug', 'pemrograman-mobile')->firstOrFail();
        $webCourse = Course::query()->where('slug', 'pemrograman-web')->firstOrFail();
        $unavailableCourse = Course::query()->where('slug', 'belajar-canva')->firstOrFail();

        Sanctum::actingAs($userA);

        $this->postJson('/api/v1/cart/items', ['course_id' => $unavailableCourse->id])
            ->assertStatus(422)
            ->assertJsonPath('success', false);

        $addRes = $this->postJson('/api/v1/cart/items', ['course_id' => $mobileCourse->id]);
        $addRes->assertCreated()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.course_id', $mobileCourse->id);
        $cartItemId = $addRes->json('data.id');

        $this->postJson('/api/v1/cart/items', ['course_id' => $mobileCourse->id])
            ->assertStatus(409);

        $this->getJson('/api/v1/cart')
            ->assertOk()
            ->assertJsonPath('data.items_count', 1)
            ->assertJsonPath('data.total_amount', 199000);

        Sanctum::actingAs($userB);
        $this->putJson("/api/v1/cart/items/{$cartItemId}", ['course_id' => $webCourse->id])->assertForbidden();
        $this->deleteJson("/api/v1/cart/items/{$cartItemId}")->assertForbidden();

        Sanctum::actingAs($userA);
        $this->putJson("/api/v1/cart/items/{$cartItemId}", ['course_id' => $webCourse->id])
            ->assertOk()
            ->assertJsonPath('data.course_id', $webCourse->id);

        $this->deleteJson("/api/v1/cart/items/{$cartItemId}")->assertOk();
        $this->getJson('/api/v1/cart')->assertOk()->assertJsonPath('data.items_count', 0);
    }

    public function test_v1_checkout_midtrans_credits_instructor_wallet_idempotently_and_enables_schedules(): void
    {
        $student = $this->createStudent('buyer@eduvia.test', '23010300');
        $course = Course::query()->where('slug', 'pemrograman-mobile')->firstOrFail();

        // Schedule with Jitsi Meet created by instructor
        $schedule = Schedule::query()->create([
            'course_id' => $course->id,
            'instructor_id' => $this->instructor->id,
            'title' => 'Kelas Live Onboarding Mobile',
            'day_of_week' => 'Senin',
            'start_time' => '08:00',
            'end_time' => '10:00',
            'is_offline' => false,
        ]);

        $cart = Cart::query()->create(['user_id' => $student->id]);
        CartItem::query()->create(['cart_id' => $cart->id, 'course_id' => $course->id]);

        Sanctum::actingAs($student);

        // 1. Check ongkir sandbox
        $ongkirRes = $this->postJson('/api/v1/shipping/check-ongkir', [
            'destination_city_name' => 'Bandung',
            'weight' => 500,
            'courier' => 'jne',
        ]);
        $ongkirRes->assertOk()
            ->assertJsonPath('data.is_sandbox_mock', true)
            ->assertJsonPath('data.courier', 'JNE');
        $shippingCost = $ongkirRes->json('data.services.1.cost');
        $serviceName = $ongkirRes->json('data.services.1.service');

        // 2. Order creation calculates price strictly from DB & clears cart
        $orderRes = $this->postJson('/api/v1/orders', [
            'course_ids' => [$course->id],
            'total_amount' => 1,
            'status' => 'PAID',
        ]);
        $orderRes->assertCreated()
            ->assertJsonPath('data.total_amount', 199000)
            ->assertJsonPath('data.status', 'pending');

        $orderId = $orderRes->json('data.id');
        $orderCode = $orderRes->json('data.order_code');
        $this->assertDatabaseCount('cart_items', 0);

        // 3. Create Midtrans Snap with shipment
        $snapRes = $this->postJson('/api/v1/payments/midtrans/create', [
            'order_id' => $orderId,
            'send_physical_module' => true,
            'shipment' => [
                'recipient_name' => $student->name,
                'address' => 'Jl. Merdeka No. 10',
                'city_name' => 'Bandung',
                'latitude' => -6.9174640,
                'longitude' => 107.6191230,
                'courier' => 'jne',
                'service' => $serviceName,
                'shipping_cost' => $shippingCost,
            ],
        ]);
        $snapRes->assertOk()
            ->assertJsonPath('data.order.total_amount', 199000 + $shippingCost);

        // 4. Midtrans settlement callback -> order PAID, student enrolled, instructor wallet credited
        $cbPayload = [
            'order_id' => $orderCode,
            'transaction_status' => 'settlement',
            'status_code' => '200',
            'gross_amount' => (string) (199000 + $shippingCost),
        ];

        $this->postJson('/api/v1/payments/midtrans/callback', $cbPayload)
            ->assertOk()
            ->assertJsonPath('data.status', 'PAID')
            ->assertJsonPath('data.payments.0.status', 'PAID');

        $this->assertDatabaseHas('enrollments', [
            'student_id' => $student->id,
            'course_id' => $course->id,
            'order_id' => $orderId,
            'status' => 'active',
        ]);

        $instructorWallet = Wallet::query()->where('user_id', $this->instructor->id)->firstOrFail();
        $this->assertEquals(199000.0, (float) $instructorWallet->balance);
        $this->assertEquals(199000.0, (float) $instructorWallet->monthly_income);

        $this->assertDatabaseHas('transactions', [
            'user_id' => $this->instructor->id,
            'course_id' => $course->id,
            'type' => 'instructor_income',
            'amount' => 199000.0,
            'status' => 'paid',
        ]);

        // Duplicate callback must be idempotent (no double wallet credit!)
        $this->postJson('/api/v1/payments/midtrans/callback', $cbPayload)->assertOk();
        $this->assertEquals(199000.0, (float) $instructorWallet->fresh()->balance);

        // Student can view their enrolled course's Jitsi Meet schedule via /api/schedules & /api/v1/my-courses
        $this->getJson('/api/schedules')
            ->assertOk()
            ->assertJsonPath('data.0.meeting_url', $schedule->meeting_url);

        $this->getJson('/api/v1/my-courses')
            ->assertOk()
            ->assertJsonPath('data.0.course.schedules.0.meeting_url', $schedule->meeting_url);

        $enrollmentId = Enrollment::query()
            ->where('student_id', $student->id)
            ->where('course_id', $course->id)
            ->value('id');

        $this->getJson("/api/v1/my-courses/{$enrollmentId}")
            ->assertOk()
            ->assertJsonPath('data.course.schedules.0.meeting_url', $schedule->meeting_url);

        // Instructor sees new student and income via existing /api/* endpoints
        Sanctum::actingAs($this->instructor);
        $this->getJson('/api/wallet')
            ->assertOk()
            ->assertJsonPath('data.wallet.balance', 199000);
        $this->getJson("/api/courses/{$course->id}/enrollments")
            ->assertOk()
            ->assertJsonPath('data.0.student.id', $student->id);
    }

    public function test_v1_lessons_and_learning_progress_share_course_modules_and_enrollments(): void
    {
        $student = $this->createStudent('learn@eduvia.test', '21010006');
        $course = Course::query()->where('slug', 'pemrograman-mobile')->firstOrFail();

        $previewModule = CourseModule::query()->create([
            'course_id' => $course->id,
            'title' => 'Pengenalan Flutter (Preview)',
            'type' => 'video',
            'file_url' => 'https://example.test/preview.mp4',
            'duration_seconds' => 180,
            'sort_order' => 1,
            'is_preview' => true,
            'is_published' => true,
        ]);

        $paidModule = CourseModule::query()->create([
            'course_id' => $course->id,
            'title' => 'State Management Lanjutan',
            'type' => 'video',
            'file_url' => 'https://example.test/paid.mp4',
            'duration_seconds' => 900,
            'sort_order' => 2,
            'is_preview' => false,
            'is_published' => true,
        ]);

        Sanctum::actingAs($student);

        $this->getJson("/api/v1/courses/{$course->id}/lessons")->assertForbidden();
        $this->getJson("/api/v1/lessons/{$paidModule->id}")->assertForbidden();
        $this->getJson("/api/v1/lessons/{$previewModule->id}")->assertOk();

        $enrollment = Enrollment::query()->create([
            'student_id' => $student->id,
            'course_id' => $course->id,
            'status' => 'active',
            'progress_percent' => 0,
            'completed_modules' => 0,
            'enrolled_at' => now(),
        ]);

        $this->getJson('/api/v1/my-courses')->assertOk()->assertJsonCount(1, 'data');
        $this->getJson("/api/v1/my-courses/{$enrollment->id}")->assertOk();
        $this->getJson("/api/v1/courses/{$course->id}/lessons")->assertOk()->assertJsonCount(2, 'data');

        // Complete 1 of 2 lessons => 50%
        $this->postJson("/api/v1/lessons/{$previewModule->id}/progress", [
            'is_completed' => true,
            'last_watched_second' => 180,
        ])->assertOk()
            ->assertJsonPath('data.progress.is_completed', true)
            ->assertJsonPath('data.enrollment.progress_percent', 50)
            ->assertJsonPath('data.enrollment.status', 'active');

        // Complete 2 of 2 lessons => 100% completed
        $this->postJson("/api/v1/lessons/{$paidModule->id}/progress", [
            'is_completed' => true,
            'last_watched_second' => 900,
        ])->assertOk()
            ->assertJsonPath('data.enrollment.progress_percent', 100)
            ->assertJsonPath('data.enrollment.status', 'completed');

        $this->assertSame(2, $enrollment->fresh()->completed_modules);
    }

    public function test_instructor_created_course_and_pdf_module_sync_to_v1_catalog_and_lessons(): void
    {
        $student = $this->createStudent('sync-catalog@eduvia.test', '23010444');

        Sanctum::actingAs($this->instructor);

        $courseRes = $this->postJson('/api/courses', [
            'title' => 'Arsitektur API Modern',
            'description' => '<p>Membangun API terpadu Laravel dan Flutter dengan standar industri.</p>',
            'price' => 175000,
            'status' => 'active',
        ]);

        $courseRes->assertCreated();
        $courseId = $courseRes->json('data.id');

        $this->assertDatabaseHas('courses', [
            'id' => $courseId,
            'instructor_name' => $this->instructor->name,
            'is_available' => 1,
        ]);

        $courseModel = Course::query()->findOrFail($courseId);
        $this->assertNotEmpty($courseModel->slug);
        $this->assertNotEmpty($courseModel->summary);

        $this->postJson("/api/courses/{$courseId}/modules", [
            'title' => 'Modul PDF Panduan REST',
            'type' => 'pdf',
            'file_url' => 'https://example.test/modul-rest.pdf',
            'duration_label' => '12 halaman PDF',
        ])->assertCreated();

        Sanctum::actingAs($student);

        $this->getJson('/api/v1/courses/search?per_page=20&q=' . urlencode($this->instructor->name))
            ->assertOk()
            ->assertJsonFragment(['id' => $courseId, 'title' => 'Arsitektur API Modern', 'instructor' => $this->instructor->name]);

        $this->getJson('/api/v1/courses/search?q=Arsitektur')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $courseId);

        $this->getJson("/api/v1/courses/{$courseId}")
            ->assertOk()
            ->assertJsonPath('data.slug', $courseModel->slug)
            ->assertJsonPath('data.summary', $courseModel->summary)
            ->assertJsonPath('data.is_available', true);

        Enrollment::query()->create([
            'student_id' => $student->id,
            'course_id' => $courseId,
            'status' => 'active',
            'progress_percent' => 0,
            'completed_modules' => 0,
            'enrolled_at' => now(),
        ]);

        $this->getJson("/api/v1/courses/{$courseId}/lessons")
            ->assertOk()
            ->assertJsonPath('data.0.title', 'Modul PDF Panduan REST')
            ->assertJsonPath('data.0.type', 'pdf')
            ->assertJsonPath('data.0.file_url', 'https://example.test/modul-rest.pdf')
            ->assertJsonPath('data.0.duration_label', '12 halaman PDF');
    }

    public function test_v1_notifications_and_adminlte_orders_shipments_workflows(): void
    {
        $student = $this->createStudent('admin-flow@eduvia.test', '23010999');
        $course = Course::query()->where('slug', 'pemrograman-mobile')->firstOrFail();

        $notif = Notification::query()->create([
            'user_id' => $student->id,
            'title' => 'Selamat Datang',
            'body' => 'Akun siap digunakan.',
            'category' => 'general',
            'is_read' => false,
            'sent_at' => now(),
        ]);

        Sanctum::actingAs($student);
        $this->getJson('/api/v1/notifications')->assertOk()->assertJsonCount(1, 'data');
        $this->putJson("/api/v1/notifications/{$notif->id}/read")
            ->assertOk()
            ->assertJsonPath('data.is_read', true);

        $order = Order::query()->create([
            'user_id' => $student->id,
            'order_code' => 'EDV-ADMIN-001',
            'total_amount' => 199000,
            'status' => 'pending',
        ]);
        OrderItem::query()->create([
            'order_id' => $order->id,
            'course_id' => $course->id,
            'course_title' => $course->title,
            'price' => 199000,
        ]);
        $shipment = Shipment::query()->create([
            'order_id' => $order->id,
            'recipient_name' => $student->name,
            'address' => 'Jl. Sudirman 1',
            'city_name' => 'Jakarta',
            'latitude' => -6.2088,
            'longitude' => 106.8456,
            'courier' => 'JNE',
            'service' => 'REG',
            'shipping_cost' => 17000,
            'status' => 'MENUNGGU',
        ]);

        $this->actingAs($this->admin)
            ->get(route('admin.orders.index'))
            ->assertOk()
            ->assertSee('EDV-ADMIN-001');

        $this->actingAs($this->admin)
            ->post(route('admin.orders.verify', $order))
            ->assertRedirect()
            ->assertSessionHas('success');

        $this->assertDatabaseHas('orders', ['id' => $order->id, 'status' => 'PAID']);
        $this->assertDatabaseHas('enrollments', ['student_id' => $student->id, 'course_id' => $course->id]);
        $this->assertEquals(199000.0, (float) Wallet::query()->where('user_id', $this->instructor->id)->value('balance'));

        $this->actingAs($this->admin)
            ->get(route('admin.shipments.index'))
            ->assertOk()
            ->assertSee('EDV-ADMIN-001');

        $this->actingAs($this->admin)
            ->put(route('admin.shipments.update', $shipment), [
                'tracking_number' => 'JNE123456789',
                'status' => 'DIKIRIM',
            ])
            ->assertRedirect()
            ->assertSessionHas('success');

        $this->assertDatabaseHas('shipments', [
            'id' => $shipment->id,
            'tracking_number' => 'JNE123456789',
            'status' => 'DIKIRIM',
        ]);
    }
}
