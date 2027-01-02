<?php

namespace Tests\Feature;

use App\Models\Course;
use App\Models\CourseCategory;
use App\Models\Role;
use App\Models\Transaction;
use App\Models\User;
use App\Models\Wallet;
use Database\Seeders\RoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class MidtransPaymentTest extends TestCase
{
    use RefreshDatabase;

    protected User $instructor;

    protected User $student;

    protected User $otherStudent;

    protected Course $course;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(RoleSeeder::class);

        $instructorRoleId = Role::query()->where('name', 'instructor')->value('id');
        $studentRoleId = Role::query()->where('name', 'student')->value('id');

        $this->instructor = User::query()->create([
            'role_id' => $instructorRoleId,
            'name' => 'Dr. Midtrans Pengajar',
            'email' => 'pengajar.midtrans@eduvia.id',
            'password' => bcrypt('secret123'),
        ]);

        Wallet::query()->create([
            'user_id' => $this->instructor->id,
            'balance' => 500000,
            'monthly_income' => 500000,
        ]);

        $this->student = User::query()->create([
            'role_id' => $studentRoleId,
            'name' => 'Mahasiswa Pembeli',
            'email' => 'siswa.midtrans@eduvia.id',
            'password' => bcrypt('secret123'),
        ]);

        $this->otherStudent = User::query()->create([
            'role_id' => $studentRoleId,
            'name' => 'Mahasiswa Lain',
            'email' => 'lain.midtrans@eduvia.id',
            'password' => bcrypt('secret123'),
        ]);

        $category = CourseCategory::query()->create([
            'name' => 'Pemrograman Mobile',
            'slug' => 'pemrograman-mobile',
        ]);

        $this->course = Course::query()->create([
            'instructor_id' => $this->instructor->id,
            'category_id' => $category->id,
            'code' => 'FLUT-101',
            'title' => 'Flutter Full-Stack & Laravel',
            'description' => 'Belajar Flutter dan Laravel end-to-end.',
            'price' => 150000,
            'status' => 'published',
        ]);
    }

    public function test_create_midtrans_snap_uses_real_api_when_server_key_configured(): void
    {
        config([
            'services.midtrans.server_key' => 'SB-Mid-server-test-key',
            'services.midtrans.client_key' => 'SB-Mid-client-test-key',
            'services.midtrans.is_production' => false,
        ]);

        Http::fake([
            'https://app.sandbox.midtrans.com/snap/v1/transactions' => Http::response([
                'token' => 'snap-token-12345',
                'redirect_url' => 'https://app.sandbox.midtrans.com/snap/v2/vtweb/snap-token-12345',
            ], 201),
        ]);

        Sanctum::actingAs($this->student);

        $response = $this->postJson('/api/payments/midtrans/create', [
            'course_id' => $this->course->id,
        ]);

        $response->assertCreated()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.snap_token', 'snap-token-12345')
            ->assertJsonPath('data.payment_url', 'https://app.sandbox.midtrans.com/snap/v2/vtweb/snap-token-12345')
            ->assertJsonPath('data.client_key', 'SB-Mid-client-test-key')
            ->assertJsonPath('data.is_sandbox_mock', false);

        $this->assertDatabaseHas('transactions', [
            'user_id' => $this->student->id,
            'course_id' => $this->course->id,
            'type' => 'course_purchase',
            'status' => 'pending',
            'amount' => 150000,
        ]);

        $this->assertDatabaseHas('payments', [
            'gateway' => 'midtrans',
            'snap_token' => 'snap-token-12345',
            'gateway_status' => 'pending',
        ]);

        $this->assertDatabaseHas('payment_logs', [
            'event_type' => 'snap_created',
            'status_code' => '201',
        ]);
    }

    public function test_create_midtrans_snap_falls_back_to_sandbox_mock_without_server_key(): void
    {
        config([
            'services.midtrans.server_key' => '',
            'services.midtrans.client_key' => '',
        ]);

        Sanctum::actingAs($this->student);

        $response = $this->postJson('/api/payments/midtrans/create', [
            'course_id' => $this->course->id,
        ]);

        $response->assertCreated()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.is_sandbox_mock', true);

        $this->assertStringStartsWith('MOCK-SNAP-', (string) $response->json('data.snap_token'));
        $this->assertDatabaseHas('payment_logs', [
            'event_type' => 'snap_mock_created',
        ]);
    }

    public function test_callback_rejects_invalid_signature_when_server_key_configured(): void
    {
        config(['services.midtrans.server_key' => 'SB-Mid-server-secret']);

        $transaction = Transaction::query()->create([
            'user_id' => $this->student->id,
            'course_id' => $this->course->id,
            'order_code' => 'EDV-PAY-TEST-INVALID',
            'type' => 'course_purchase',
            'amount' => 150000,
            'status' => 'pending',
        ]);

        $response = $this->postJson('/api/payments/midtrans/callback', [
            'order_id' => $transaction->order_code,
            'status_code' => '200',
            'gross_amount' => '150000.00',
            'signature_key' => 'invalid-signature',
            'transaction_status' => 'settlement',
        ]);

        $response->assertForbidden()
            ->assertJsonPath('success', false);
    }

    public function test_settlement_callback_is_idempotent_enrolls_student_and_credits_wallet_once(): void
    {
        $serverKey = 'SB-Mid-server-secret';
        config(['services.midtrans.server_key' => $serverKey]);

        $transaction = Transaction::query()->create([
            'user_id' => $this->student->id,
            'course_id' => $this->course->id,
            'order_code' => 'EDV-PAY-TEST-SETTLE',
            'type' => 'course_purchase',
            'amount' => 150000,
            'status' => 'pending',
        ]);

        $signature = hash('sha512', $transaction->order_code.'200'.'150000.00'.$serverKey);

        $payload = [
            'order_id' => $transaction->order_code,
            'status_code' => '200',
            'gross_amount' => '150000.00',
            'signature_key' => $signature,
            'transaction_status' => 'settlement',
            'fraud_status' => 'accept',
            'payment_type' => 'qris',
        ];

        $this->postJson('/api/payments/midtrans/callback', $payload)
            ->assertOk()
            ->assertJsonPath('data.transaction_status', 'success')
            ->assertJsonPath('data.fulfilled', true);

        // Send duplicate webhook to verify idempotency.
        $this->postJson('/api/payments/midtrans/callback', $payload)
            ->assertOk()
            ->assertJsonPath('data.transaction_status', 'success')
            ->assertJsonPath('data.fulfilled', false);

        $this->assertDatabaseHas('enrollments', [
            'course_id' => $this->course->id,
            'student_id' => $this->student->id,
            'status' => 'active',
        ]);

        $wallet = Wallet::query()->where('user_id', $this->instructor->id)->firstOrFail();
        $this->assertSame(650000.0, (float) $wallet->balance);
        $this->assertSame(650000.0, (float) $wallet->monthly_income);
    }

    public function test_payment_detail_enforces_ownership(): void
    {
        $transaction = Transaction::query()->create([
            'user_id' => $this->student->id,
            'course_id' => $this->course->id,
            'order_code' => 'EDV-PAY-TEST-OWNER',
            'type' => 'course_purchase',
            'amount' => 150000,
            'status' => 'pending',
        ]);

        Sanctum::actingAs($this->otherStudent);
        $this->getJson("/api/payments/{$transaction->id}")
            ->assertForbidden();

        Sanctum::actingAs($this->student);
        $this->getJson("/api/payments/{$transaction->id}")
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.order_code', 'EDV-PAY-TEST-OWNER');
    }
}
