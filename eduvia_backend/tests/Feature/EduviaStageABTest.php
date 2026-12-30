<?php

namespace Tests\Feature;

use App\Models\Cart;
use App\Models\CartItem;
use App\Models\Course;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Shipment;
use App\Models\User;
use Database\Seeders\AdminSeeder;
use Database\Seeders\EduviaSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class EduviaStageABTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed([EduviaSeeder::class, AdminSeeder::class]);
    }

    public function test_firebase_sync_returns_sanctum_token_and_profile_complete_flag(): void
    {
        // 1. Google login pertama kali tanpa NIM/Fakultas/Jurusan -> profile_complete = false
        $googleRes = $this->postJson('/api/v1/auth/firebase-sync', [
            'firebase_uid' => 'google-uid-123',
            'name' => 'Siti Aisyah',
            'email' => 'siti@gmail.com',
            'auth_provider' => 'google',
            'fcm_token' => 'fcm-token-siti-01',
            'platform' => 'android',
        ]);

        $googleRes->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.profile_complete', false)
            ->assertJsonPath('data.user.email', 'siti@gmail.com');

        $token = $googleRes->json('data.token');
        $this->assertNotEmpty($token);
        $this->assertDatabaseHas('device_tokens', [
            'fcm_token' => 'fcm-token-siti-01',
            'is_active' => 1,
        ]);

        // 2. Lengkapi profil via PUT /api/v1/profile -> profile_complete = true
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

        // 3. Registrasi Email/Password lengkap langsung -> profile_complete = true
        $emailRes = $this->postJson('/api/v1/auth/firebase-sync', [
            'firebase_uid' => 'email-uid-456',
            'name' => 'Budi Santoso',
            'email' => 'budi@eduvia.test',
            'nim' => '23010200',
            'faculty' => 'Teknik',
            'major' => 'Informatika',
            'auth_provider' => 'firebase_email',
        ]);

        $emailRes->assertOk()
            ->assertJsonPath('data.profile_complete', true);
    }

    public function test_check_ongkir_midtrans_create_and_callback_fulfill_order(): void
    {
        $user = User::create([
            'firebase_uid' => 'uid-buyer-1',
            'name' => 'Pembeli Uji',
            'nim' => '23010300',
            'fakultas' => 'Ilmu Komputer',
            'jurusan' => 'Sistem Informasi',
            'email' => 'buyer@eduvia.test',
            'role' => 'student',
            'is_active' => true,
        ]);

        $course = Course::where('slug', 'pemrograman-mobile')->firstOrFail();
        $cart = Cart::create(['user_id' => $user->id]);
        CartItem::create(['cart_id' => $cart->id, 'course_id' => $course->id]);

        Sanctum::actingAs($user);

        // 1. Check ongkir fallback
        $ongkirRes = $this->postJson('/api/v1/shipping/check-ongkir', [
            'destination_city_name' => 'Bandung',
            'weight' => 500,
            'courier' => 'jne',
        ]);

        $ongkirRes->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.is_sandbox_mock', true)
            ->assertJsonPath('data.courier', 'JNE');

        $shippingCost = $ongkirRes->json('data.services.1.cost'); // REG
        $serviceName = $ongkirRes->json('data.services.1.service');

        // 2. Buat order
        $orderRes = $this->postJson('/api/v1/orders', [
            'course_ids' => [$course->id],
        ]);
        $orderRes->assertCreated();
        $orderId = $orderRes->json('data.id');
        $orderCode = $orderRes->json('data.order_code');

        // 3. Create Midtrans Snap dengan modul fisik (shipment)
        $snapRes = $this->postJson('/api/v1/payments/midtrans/create', [
            'order_id' => $orderId,
            'send_physical_module' => true,
            'shipment' => [
                'recipient_name' => 'Pembeli Uji',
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
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.order.status', 'pending')
            ->assertJsonPath('data.order.total_amount', 199000 + $shippingCost);

        $this->assertDatabaseHas('shipments', [
            'order_id' => $orderId,
            'courier' => 'JNE',
            'status' => 'MENUNGGU',
        ]);

        // 4. Midtrans callback settlement -> order PAID, enrollment created, notification added
        $cbRes = $this->postJson('/api/v1/payments/midtrans/callback', [
            'order_id' => $orderCode,
            'transaction_status' => 'settlement',
            'status_code' => '200',
            'gross_amount' => (string) (199000 + $shippingCost),
        ]);

        $cbRes->assertOk()
            ->assertJsonPath('data.status', 'PAID')
            ->assertJsonPath('data.payments.0.status', 'PAID');

        $this->assertDatabaseHas('enrollments', [
            'user_id' => $user->id,
            'course_id' => $course->id,
            'status' => 'active',
        ]);

        $this->assertDatabaseHas('notifications', [
            'user_id' => $user->id,
            'type' => 'payment',
        ]);
    }

    public function test_admin_dashboard_auth_and_management_workflows(): void
    {
        $student = User::create([
            'name' => 'Pelajar Demo',
            'nim' => '23010999',
            'fakultas' => 'Ilmu Komputer',
            'jurusan' => 'Sistem Informasi',
            'email' => 'pelajar.demo@eduvia.test',
            'password' => 'secret123',
            'role' => 'student',
            'is_active' => true,
        ]);

        // Pelajar ditolak masuk admin
        $this->post('/admin/login', [
            'email' => 'pelajar.demo@eduvia.test',
            'password' => 'secret123',
        ])->assertSessionHasErrors('email');

        // Admin login sukses
        $this->post('/admin/login', [
            'email' => 'admin@eduvia.test',
            'password' => 'admin12345',
        ])->assertRedirect('/admin');

        $this->get('/admin')->assertOk()->assertSee('Ringkasan Dashboard');
        $this->get('/admin/users')->assertOk()->assertSee('Pelajar Demo');
        $this->get('/admin/courses')->assertOk()->assertSee('Pemrograman Mobile');

        // Order manual verification & shipment update & notification
        $course = Course::where('slug', 'pemrograman-mobile')->firstOrFail();
        $order = Order::create([
            'user_id' => $student->id,
            'order_code' => 'EDV-ADMIN-001',
            'total_amount' => 199000,
            'status' => 'pending',
        ]);
        OrderItem::create([
            'order_id' => $order->id,
            'course_id' => $course->id,
            'course_title' => $course->title,
            'price' => 199000,
        ]);
        $shipment = Shipment::create([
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

        $this->post("/admin/orders/{$order->id}/verify")->assertRedirect();
        $this->assertDatabaseHas('orders', ['id' => $order->id, 'status' => 'PAID']);
        $this->assertDatabaseHas('enrollments', ['user_id' => $student->id, 'course_id' => $course->id]);

        $this->put("/admin/shipments/{$shipment->id}", [
            'tracking_number' => 'JNE123456789',
            'status' => 'DIKIRIM',
        ])->assertRedirect();
        $this->assertDatabaseHas('shipments', [
            'id' => $shipment->id,
            'tracking_number' => 'JNE123456789',
            'status' => 'DIKIRIM',
        ]);

        $this->post('/admin/notifications', [
            'target' => (string) $student->id,
            'type' => 'general',
            'title' => 'Info Penting',
            'body' => 'Selamat belajar!',
        ])->assertRedirect();
        $this->assertDatabaseHas('notifications', [
            'user_id' => $student->id,
            'title' => 'Info Penting',
        ]);
    }
}
