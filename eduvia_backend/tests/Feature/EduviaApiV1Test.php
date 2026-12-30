<?php

namespace Tests\Feature;

use App\Models\AppNotification;
use App\Models\Cart;
use App\Models\CartItem;
use App\Models\Course;
use App\Models\Enrollment;
use App\Models\Lesson;
use App\Models\Order;
use App\Models\User;
use Database\Seeders\EduviaSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class EduviaApiV1Test extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->assertSame('sqlite', DB::connection()->getDriverName());
        $this->seed(EduviaSeeder::class);
    }

    private function createStudent(string $email = 'mahasiswa@eduvia.test', string $nim = '21010001'): User
    {
        return User::create([
            'name' => 'Mahasiswa Uji',
            'nim' => $nim,
            'fakultas' => 'Ilmu Komputer',
            'jurusan' => 'Sistem Informasi',
            'email' => $email,
            'password' => 'password123',
            'role' => 'student',
            'notification_enabled' => true,
            'is_active' => true,
        ]);
    }

    public function test_public_categories_courses_search_pagination_and_detail(): void
    {
        // 1. Categories
        $catResponse = $this->getJson('/api/v1/categories');
        $catResponse->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(5, 'data');

        // 2. Paginated courses
        $coursesResponse = $this->getJson('/api/v1/courses?per_page=4');
        $coursesResponse->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(4, 'data')
            ->assertJsonPath('meta.total', 11)
            ->assertJsonPath('meta.per_page', 4)
            ->assertJsonPath('meta.last_page', 3);

        // 3. Search & filter
        $searchResponse = $this->getJson('/api/v1/courses/search?q=Python&category=programming');
        $searchResponse->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.title', 'Pemrograman Python');

        // 4. Course detail & 404 handling
        $course = Course::where('slug', 'pemrograman-mobile')->firstOrFail();
        $detailResponse = $this->getJson("/api/v1/courses/{$course->id}");
        $detailResponse->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.title', 'Pemrograman Mobile')
            ->assertJsonPath('data.price', 199000);

        $this->getJson('/api/v1/courses/99999')
            ->assertNotFound()
            ->assertJsonPath('success', false);
    }

    public function test_protected_endpoints_require_sanctum_token_and_active_user(): void
    {
        $this->getJson('/api/v1/cart')
            ->assertUnauthorized()
            ->assertJsonPath('success', false);

        $inactiveUser = User::create([
            'name' => 'Nonaktif',
            'nim' => '21019999',
            'fakultas' => 'Teknik',
            'jurusan' => 'Informatika',
            'email' => 'nonaktif@eduvia.test',
            'password' => 'password123',
            'role' => 'student',
            'is_active' => false,
        ]);

        Sanctum::actingAs($inactiveUser);
        $this->getJson('/api/v1/auth/me')
            ->assertForbidden()
            ->assertJsonPath('success', false);
    }

    public function test_sanctum_token_auth_me_and_logout_flow(): void
    {
        $user = $this->createStudent();
        $token = $user->createToken('test-device')->plainTextToken;

        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->getJson('/api/v1/auth/me')
            ->assertOk()
            ->assertJsonPath('data.email', $user->email);

        $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/auth/logout')
            ->assertOk()
            ->assertJsonPath('success', true);

        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_cart_crud_and_ownership_enforcement(): void
    {
        $userA = $this->createStudent('a@eduvia.test', '21010002');
        $userB = $this->createStudent('b@eduvia.test', '21010003');

        $mobileCourse = Course::where('slug', 'pemrograman-mobile')->firstOrFail();
        $webCourse = Course::where('slug', 'pemrograman-web')->firstOrFail();
        $unavailableCourse = Course::where('slug', 'belajar-canva')->firstOrFail();

        Sanctum::actingAs($userA);

        // Reject unavailable course
        $this->postJson('/api/v1/cart/items', ['course_id' => $unavailableCourse->id])
            ->assertStatus(422)
            ->assertJsonPath('success', false);

        // Add item
        $addResponse = $this->postJson('/api/v1/cart/items', ['course_id' => $mobileCourse->id]);
        $addResponse->assertCreated()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.course_id', $mobileCourse->id);
        $cartItemId = $addResponse->json('data.id');

        // Reject duplicate in cart
        $this->postJson('/api/v1/cart/items', ['course_id' => $mobileCourse->id])
            ->assertStatus(409);

        // Read cart
        $this->getJson('/api/v1/cart')
            ->assertOk()
            ->assertJsonPath('data.items_count', 1)
            ->assertJsonPath('data.total_amount', 199000);

        // User B cannot update or delete User A's cart item
        Sanctum::actingAs($userB);
        $this->putJson("/api/v1/cart/items/{$cartItemId}", ['course_id' => $webCourse->id])
            ->assertForbidden();
        $this->deleteJson("/api/v1/cart/items/{$cartItemId}")
            ->assertForbidden();

        // User A updates item to Web course then deletes
        Sanctum::actingAs($userA);
        $this->putJson("/api/v1/cart/items/{$cartItemId}", ['course_id' => $webCourse->id])
            ->assertOk()
            ->assertJsonPath('data.course_id', $webCourse->id);

        $this->deleteJson("/api/v1/cart/items/{$cartItemId}")
            ->assertOk();

        $this->getJson('/api/v1/cart')
            ->assertOk()
            ->assertJsonPath('data.items_count', 0);
    }

    public function test_order_creation_uses_database_price_prevents_duplicates_and_enforces_ownership(): void
    {
        $userA = $this->createStudent('order-a@eduvia.test', '21010004');
        $userB = $this->createStudent('order-b@eduvia.test', '21010005');

        $mobileCourse = Course::where('slug', 'pemrograman-mobile')->firstOrFail();

        $cart = Cart::create(['user_id' => $userA->id]);
        CartItem::create(['cart_id' => $cart->id, 'course_id' => $mobileCourse->id]);

        Sanctum::actingAs($userA);

        // Client attempts to tamper price & status; backend ignores them and calculates from DB
        $createResponse = $this->postJson('/api/v1/orders', [
            'course_ids' => [$mobileCourse->id],
            'payment_method' => 'qris',
            'total_amount' => 1,
            'status' => 'paid',
        ]);

        $createResponse->assertCreated()
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.total_amount', 199000)
            ->assertJsonPath('data.status', 'pending')
            ->assertJsonPath('data.payments.0.status', 'pending');

        $orderId = $createResponse->json('data.id');

        // Cart item removed after order created
        $this->assertDatabaseCount('cart_items', 0);

        // Repeated identical request blocked with 409 Conflict
        $this->postJson('/api/v1/orders', [
            'course_ids' => [$mobileCourse->id],
            'payment_method' => 'qris',
        ])->assertStatus(409);

        // Order history for User A
        $this->getJson('/api/v1/orders')
            ->assertOk()
            ->assertJsonCount(1, 'data');

        $this->getJson("/api/v1/orders/{$orderId}")
            ->assertOk()
            ->assertJsonPath('data.id', $orderId);

        // User B cannot view User A's order
        Sanctum::actingAs($userB);
        $this->getJson("/api/v1/orders/{$orderId}")->assertForbidden();
        $this->getJson('/api/v1/orders')->assertOk()->assertJsonCount(0, 'data');
    }

    public function test_lessons_access_my_courses_and_learning_progress_enforcement(): void
    {
        $userA = $this->createStudent('learn-a@eduvia.test', '21010006');
        $userB = $this->createStudent('learn-b@eduvia.test', '21010007');
        $course = Course::where('slug', 'pemrograman-mobile')->firstOrFail();

        // Isolated test lessons in SQLite :memory: only (eduvia_db remains untouched)
        $previewLesson = Lesson::create([
            'course_id' => $course->id,
            'title' => 'Pengenalan Flutter (Preview)',
            'video_url' => 'https://example.test/preview.mp4',
            'duration_seconds' => 180,
            'order_index' => 1,
            'is_preview' => true,
            'is_published' => true,
        ]);

        $paidLesson = Lesson::create([
            'course_id' => $course->id,
            'title' => 'State Management Lanjutan',
            'video_url' => 'https://example.test/paid.mp4',
            'duration_seconds' => 900,
            'order_index' => 2,
            'is_preview' => false,
            'is_published' => true,
        ]);

        // User A not enrolled yet
        Sanctum::actingAs($userA);
        $this->getJson("/api/v1/courses/{$course->id}/lessons")->assertForbidden();
        $this->getJson("/api/v1/lessons/{$paidLesson->id}")->assertForbidden();
        $this->getJson("/api/v1/lessons/{$previewLesson->id}")->assertOk();
        $this->postJson("/api/v1/lessons/{$paidLesson->id}/progress", [
            'is_completed' => true,
            'last_watched_second' => 100,
        ])->assertForbidden();

        // Enroll User A
        $enrollment = Enrollment::create([
            'user_id' => $userA->id,
            'course_id' => $course->id,
            'status' => 'active',
            'progress_percent' => 0.00,
        ]);

        // User A can list my-courses, read lessons, and update progress
        $this->getJson('/api/v1/my-courses')
            ->assertOk()
            ->assertJsonCount(1, 'data');

        $this->getJson("/api/v1/my-courses/{$enrollment->id}")
            ->assertOk()
            ->assertJsonPath('data.id', $enrollment->id);

        $this->getJson("/api/v1/courses/{$course->id}/lessons")
            ->assertOk()
            ->assertJsonCount(2, 'data');

        $this->getJson("/api/v1/lessons/{$paidLesson->id}")
            ->assertOk();

        // Complete 1 of 2 lessons => 50%
        $this->postJson("/api/v1/lessons/{$previewLesson->id}/progress", [
            'is_completed' => true,
            'last_watched_second' => 180,
        ])->assertOk()
            ->assertJsonPath('data.progress.is_completed', true)
            ->assertJsonPath('data.enrollment.progress_percent', 50)
            ->assertJsonPath('data.enrollment.status', 'active');

        $this->getJson("/api/v1/lessons/{$previewLesson->id}/progress")
            ->assertOk()
            ->assertJsonPath('data.is_completed', true);

        // Complete 2 of 2 lessons => 100% completed
        $this->postJson("/api/v1/lessons/{$paidLesson->id}/progress", [
            'is_completed' => true,
            'last_watched_second' => 900,
        ])->assertOk()
            ->assertJsonPath('data.enrollment.progress_percent', 100)
            ->assertJsonPath('data.enrollment.status', 'completed');

        // User B cannot access User A's enrollment or update progress
        Sanctum::actingAs($userB);
        $this->getJson("/api/v1/my-courses/{$enrollment->id}")->assertForbidden();
        $this->postJson("/api/v1/lessons/{$paidLesson->id}/progress", [
            'is_completed' => true,
        ])->assertForbidden();
    }

    public function test_notifications_list_mark_as_read_and_ownership(): void
    {
        $userA = $this->createStudent('notif-a@eduvia.test', '21010008');
        $userB = $this->createStudent('notif-b@eduvia.test', '21010009');

        $notifA = AppNotification::create([
            'user_id' => $userA->id,
            'title' => 'Selamat Datang',
            'body' => 'Akun siap digunakan.',
            'type' => 'general',
            'is_read' => false,
        ]);

        Sanctum::actingAs($userB);
        $this->getJson('/api/v1/notifications')->assertOk()->assertJsonCount(0, 'data');
        $this->putJson("/api/v1/notifications/{$notifA->id}/read")->assertForbidden();

        Sanctum::actingAs($userA);
        $this->getJson('/api/v1/notifications')->assertOk()->assertJsonCount(1, 'data');
        $this->putJson("/api/v1/notifications/{$notifA->id}/read")
            ->assertOk()
            ->assertJsonPath('data.is_read', true);
    }
}
