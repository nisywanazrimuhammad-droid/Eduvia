<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\Course;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Payment;
use App\Models\User;
use App\Models\Wallet;
use App\Services\PaymentFulfillmentService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class InstructorConsolidationTest extends TestCase
{
    use RefreshDatabase;

    private User $admin;

    private User $instructor;

    private User $student;

    private Category $category;

    protected function setUp(): void
    {
        parent::setUp();

        $this->admin = User::create([
            'name' => 'Admin EduVia',
            'email' => 'admin.test@eduvia.id',
            'password' => bcrypt('secret123'),
            'role' => 'admin',
            'is_active' => true,
        ]);

        $this->instructor = User::create([
            'name' => 'Dosen Pengajar',
            'email' => 'dosen.test@eduvia.id',
            'password' => bcrypt('secret123'),
            'role' => 'instructor',
            'is_active' => true,
        ]);

        $this->student = User::create([
            'name' => 'Mahasiswa Uji',
            'email' => 'mhs.test@eduvia.id',
            'password' => bcrypt('secret123'),
            'role' => 'student',
            'is_active' => true,
        ]);

        $this->category = Category::create([
            'name' => 'Pemrograman',
            'slug' => 'pemrograman',
        ]);
    }

    public function test_student_cannot_access_instructor_endpoints(): void
    {
        Sanctum::actingAs($this->student);

        $this->getJson('/api/v1/instructor/dashboard')
            ->assertForbidden();
    }

    public function test_instructor_can_crud_course_lesson_and_schedule(): void
    {
        Sanctum::actingAs($this->instructor);

        $courseRes = $this->postJson('/api/v1/instructor/courses', [
            'category_id' => $this->category->id,
            'title' => 'Kelas Live Laravel & Flutter',
            'description' => 'Kelas pemrograman live mingguan.',
            'price' => 200000,
        ])->assertCreated();

        $courseId = $courseRes->json('data.id');
        $this->assertSame($this->instructor->id, $courseRes->json('data.instructor_id'));

        $lessonRes = $this->postJson("/api/v1/instructor/courses/{$courseId}/lessons", [
            'title' => 'Video Pengantar',
            'video_url' => 'https://youtube.com/watch?v=dQw4w9WgXcQ',
            'duration_seconds' => 600,
        ])->assertCreated();

        $lessonId = $lessonRes->json('data.id');

        $scheduleRes = $this->postJson('/api/v1/instructor/schedules', [
            'course_id' => $courseId,
            'title' => 'Sesi Live Minggu 1',
            'scheduled_at' => now()->addDays(2)->toIso8601String(),
            'mode' => 'online',
        ])->assertCreated();

        $this->assertStringStartsWith('https://meet.jit.si/EduVia-', (string) $scheduleRes->json('data.meeting_url'));

        $this->getJson('/api/v1/instructor/dashboard')
            ->assertOk()
            ->assertJsonPath('data.total_courses', 1)
            ->assertJsonPath('data.total_lessons', 1)
            ->assertJsonPath('data.upcoming_schedules', 1);

        $this->putJson("/api/v1/instructor/lessons/{$lessonId}", ['title' => 'Video Updated'])
            ->assertOk()
            ->assertJsonPath('data.title', 'Video Updated');

        $this->deleteJson("/api/v1/instructor/lessons/{$lessonId}")->assertOk();
        $this->deleteJson("/api/v1/instructor/courses/{$courseId}")->assertOk();
    }

    public function test_paid_order_credits_instructor_wallet_once_and_logs_payment(): void
    {
        $course = Course::create([
            'category_id' => $this->category->id,
            'instructor_id' => $this->instructor->id,
            'instructor' => $this->instructor->name,
            'title' => 'Kelas Full-Stack',
            'slug' => 'kelas-full-stack',
            'description' => 'Deskripsi kelas full-stack.',
            'price' => 150000,
            'is_available' => true,
        ]);

        $order = Order::create([
            'user_id' => $this->student->id,
            'order_code' => 'EDV-TEST-001',
            'total_amount' => 150000,
            'status' => 'PENDING',
        ]);

        OrderItem::create([
            'order_id' => $order->id,
            'course_id' => $course->id,
            'course_title' => $course->title,
            'price' => 150000,
        ]);

        Payment::create([
            'order_id' => $order->id,
            'user_id' => $this->student->id,
            'payment_reference' => 'PAY-TEST-001',
            'payment_method' => 'midtrans_snap',
            'amount' => 150000,
            'status' => 'PENDING',
        ]);

        $service = app(PaymentFulfillmentService::class);
        $service->fulfillPaidOrder($order, ['status_code' => '200', 'transaction_status' => 'settlement']);
        // Duplicate webhook must NOT double-credit instructor wallet.
        $service->fulfillPaidOrder($order, ['status_code' => '200', 'transaction_status' => 'settlement']);

        $wallet = Wallet::where('user_id', $this->instructor->id)->firstOrFail();
        $this->assertSame(150000.0, (float) $wallet->balance);
        $this->assertSame(150000.0, (float) $wallet->monthly_income);

        $this->assertDatabaseHas('payment_logs', ['order_id' => $order->id, 'event_type' => 'order_paid']);
        $this->assertDatabaseHas('payment_logs', ['order_id' => $order->id, 'event_type' => 'order_paid_duplicate']);
    }

    public function test_withdrawal_request_and_admin_reject_refunds_balance(): void
    {
        Wallet::create([
            'user_id' => $this->instructor->id,
            'balance' => 300000,
            'monthly_income' => 300000,
        ]);

        Sanctum::actingAs($this->instructor);

        $bankRes = $this->postJson('/api/v1/instructor/bank-accounts', [
            'bank_name' => 'BCA',
            'account_number' => '1234567890',
            'account_holder' => 'Dosen Pengajar',
        ])->assertCreated();

        $wdRes = $this->postJson('/api/v1/instructor/withdrawals', [
            'bank_account_id' => $bankRes->json('data.id'),
            'amount' => 100000,
        ])->assertCreated();

        $this->assertSame(200000.0, (float) Wallet::where('user_id', $this->instructor->id)->value('balance'));

        $this->actingAs($this->admin)
            ->post(route('admin.withdrawals.reject', $wdRes->json('data.id')), [
                'admin_notes' => 'Nomor rekening perlu verifikasi.',
            ])
            ->assertRedirect();

        $this->assertSame(300000.0, (float) Wallet::where('user_id', $this->instructor->id)->value('balance'));
        $this->assertDatabaseHas('withdrawals', [
            'id' => $wdRes->json('data.id'),
            'status' => 'rejected',
        ]);

        $this->actingAs($this->admin)->get(route('admin.withdrawals.index'))->assertOk();
        $this->actingAs($this->admin)->get(route('admin.payment-logs.index'))->assertOk();
    }
}
