<?php

namespace Tests\Feature;

use App\Models\AppNotification;
use App\Models\Cart;
use App\Models\CartItem;
use App\Models\Category;
use App\Models\Course;
use App\Models\DeviceToken;
use App\Models\Enrollment;
use App\Models\LearningProgress;
use App\Models\Lesson;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\Payment;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class EduviaDatabaseSchemaTest extends TestCase
{
    use RefreshDatabase;

    public function test_all_expected_eduvia_tables_and_columns_exist(): void
    {
        $this->assertSame('sqlite', DB::connection()->getDriverName());

        $expectedTables = [
            'users',
            'personal_access_tokens',
            'categories',
            'courses',
            'lessons',
            'carts',
            'cart_items',
            'orders',
            'order_items',
            'payments',
            'enrollments',
            'learning_progress',
            'notifications',
            'device_tokens',
        ];

        foreach ($expectedTables as $table) {
            $this->assertTrue(Schema::hasTable($table), "Table {$table} should exist.");
        }

        $this->assertTrue(Schema::hasColumns('users', [
            'id', 'firebase_uid', 'name', 'nim', 'fakultas', 'jurusan',
            'email', 'password', 'role', 'notification_enabled', 'is_active',
        ]));

        $this->assertTrue(Schema::hasColumns('courses', [
            'id', 'category_id', 'title', 'slug', 'instructor', 'price',
            'original_price', 'rating', 'review_count', 'student_count',
            'is_popular', 'is_available', 'deleted_at',
        ]));

        $this->assertTrue(Schema::hasColumns('payments', [
            'id', 'order_id', 'user_id', 'payment_reference',
            'payment_method', 'amount', 'status', 'paid_at', 'payload',
        ]));
    }

    public function test_eloquent_models_and_relationships_work_in_isolated_database(): void
    {
        $user = User::create([
            'firebase_uid' => 'fb-uid-test-001',
            'name' => 'Rizky Pratama',
            'nim' => '21010123',
            'fakultas' => 'Ilmu Komputer',
            'jurusan' => 'Sistem Informasi',
            'email' => 'rizky.test@eduvia.test',
            'password' => 'secret123',
            'role' => 'student',
            'notification_enabled' => true,
            'is_active' => true,
        ]);

        $category = Category::create([
            'name' => 'Programming Test',
            'slug' => 'programming-test',
            'icon' => 'code_rounded',
            'is_active' => true,
        ]);

        $course = Course::create([
            'category_id' => $category->id,
            'title' => 'Pemrograman Mobile Test',
            'slug' => 'pemrograman-mobile-test',
            'instructor' => 'Oleh Buk Ananda',
            'summary' => 'Ringkasan kursus.',
            'description' => 'Deskripsi lengkap kursus.',
            'price' => 199000.00,
            'original_price' => 219000.00,
            'rating' => 4.50,
            'review_count' => 1100,
            'student_count' => 200,
            'is_popular' => true,
            'is_available' => true,
        ]);

        $lesson = Lesson::create([
            'course_id' => $course->id,
            'title' => 'Pengenalan Flutter',
            'description' => 'Materi 1',
            'video_url' => 'https://example.test/video1.mp4',
            'duration_seconds' => 600,
            'order_index' => 1,
            'is_preview' => true,
            'is_published' => true,
        ]);

        $cart = Cart::create(['user_id' => $user->id]);
        $cartItem = CartItem::create([
            'cart_id' => $cart->id,
            'course_id' => $course->id,
        ]);

        $order = Order::create([
            'user_id' => $user->id,
            'order_code' => 'EDV-TEST-0001',
            'total_amount' => 199000.00,
            'status' => 'paid',
        ]);

        $orderItem = OrderItem::create([
            'order_id' => $order->id,
            'course_id' => $course->id,
            'course_title' => $course->title,
            'price' => 199000.00,
        ]);

        $payment = Payment::create([
            'order_id' => $order->id,
            'user_id' => $user->id,
            'payment_reference' => 'PAY-TEST-0001',
            'payment_method' => 'qris',
            'amount' => 199000.00,
            'status' => 'paid',
            'paid_at' => now(),
            'payload' => ['channel' => 'qris'],
        ]);

        $enrollment = Enrollment::create([
            'user_id' => $user->id,
            'course_id' => $course->id,
            'order_id' => $order->id,
            'status' => 'active',
            'progress_percent' => 50.00,
        ]);

        $progress = LearningProgress::create([
            'user_id' => $user->id,
            'enrollment_id' => $enrollment->id,
            'lesson_id' => $lesson->id,
            'is_completed' => true,
            'last_watched_second' => 600,
            'completed_at' => now(),
        ]);

        $notification = AppNotification::create([
            'user_id' => $user->id,
            'title' => 'Pembayaran Berhasil',
            'body' => 'Kursus Pemrograman Mobile aktif.',
            'type' => 'payment',
            'data' => ['order_code' => 'EDV-TEST-0001'],
            'is_read' => false,
            'sent_at' => now(),
        ]);

        $deviceToken = DeviceToken::create([
            'user_id' => $user->id,
            'fcm_token' => 'test-fcm-token-001',
            'platform' => 'android',
            'device_name' => 'Android Emulator',
            'is_active' => true,
            'last_used_at' => now(),
        ]);

        $this->assertSame($category->id, $course->category->id);
        $this->assertCount(1, $category->courses);
        $this->assertCount(1, $course->lessons);
        $this->assertSame($cartItem->course_id, $user->cart->items->first()->course_id);
        $this->assertSame($orderItem->id, $order->items->first()->id);
        $this->assertSame($payment->id, $order->payments->first()->id);
        $this->assertSame($enrollment->id, $user->enrollments->first()->id);
        $this->assertSame($progress->id, $enrollment->learningProgress->first()->id);
        $this->assertSame($notification->id, $user->appNotifications->first()->id);
        $this->assertSame($deviceToken->id, $user->deviceTokens->first()->id);
    }
}
