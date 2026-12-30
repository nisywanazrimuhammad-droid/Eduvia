<?php

namespace Tests\Feature;

use App\Models\BankAccount;
use App\Models\Course;
use App\Models\CourseCategory;
use App\Models\Enrollment;
use App\Models\FcmToken;
use App\Models\Notification;
use App\Models\Role;
use App\Models\Schedule;
use App\Models\Transaction;
use App\Models\User;
use App\Models\Wallet;
use Database\Seeders\CategorySeeder;
use Database\Seeders\RoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Kreait\Firebase\Contract\Messaging;
use Kreait\Firebase\Messaging\CloudMessage;
use Kreait\Firebase\Messaging\MessageTarget;
use Kreait\Firebase\Messaging\MulticastSendReport;
use Kreait\Firebase\Messaging\SendReport;
use Mockery;
use Tests\TestCase;

class AdminDashboardTest extends TestCase
{
    use RefreshDatabase;

    protected User $admin;

    protected User $instructor;

    protected User $student;

    protected CourseCategory $category;

    protected Course $course;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed([RoleSeeder::class, CategorySeeder::class]);

        $adminRoleId = Role::query()->where('name', 'admin')->value('id');
        $instructorRoleId = Role::query()->where('name', 'instructor')->value('id');
        $studentRoleId = Role::query()->where('name', 'student')->value('id');

        $this->admin = User::query()->create([
            'role_id' => $adminRoleId,
            'name' => 'Admin EduVia',
            'email' => 'admin.test@eduvia.id',
            'password' => bcrypt('AdminSecret123!'),
            'is_verified' => true,
        ]);

        $this->instructor = User::query()->create([
            'role_id' => $instructorRoleId,
            'name' => 'Ananda Pengajar',
            'email' => 'pengajar.test@eduvia.id',
            'password' => bcrypt('Instructor123!'),
            'is_verified' => true,
        ]);

        Wallet::query()->create([
            'user_id' => $this->instructor->id,
            'balance' => 1000000,
            'monthly_income' => 1500000,
        ]);

        $this->student = User::query()->create([
            'role_id' => $studentRoleId,
            'name' => 'Budi Mahasiswa',
            'email' => 'siswa.test@eduvia.id',
            'password' => bcrypt('Student123!'),
            'is_verified' => true,
        ]);

        $this->category = CourseCategory::query()->firstOrFail();

        $this->course = Course::query()->create([
            'instructor_id' => $this->instructor->id,
            'category_id' => $this->category->id,
            'code' => 'EDV-ADM-01',
            'title' => 'Flutter Fullstack Architecture',
            'description' => 'Kelas uji untuk panel admin.',
            'price' => 250000,
            'status' => 'active',
        ]);
    }

    public function test_guest_is_redirected_to_admin_login_on_protected_routes(): void
    {
        $this->get('/admin/dashboard')->assertRedirect('/admin/login');
        $this->get('/admin/users')->assertRedirect('/admin/login');
        $this->get('/admin/categories')->assertRedirect('/admin/login');
        $this->get('/admin/courses')->assertRedirect('/admin/login');
        $this->get('/admin/schedules')->assertRedirect('/admin/login');
        $this->get('/admin/transactions')->assertRedirect('/admin/login');
        $this->get('/admin/withdrawals')->assertRedirect('/admin/login');
        $this->get('/admin/notifications')->assertRedirect('/admin/login');
    }

    public function test_non_admin_user_cannot_login_or_access_admin_routes(): void
    {
        $this->post('/admin/login', [
            'email' => $this->instructor->email,
            'password' => 'Instructor123!',
        ])
            ->assertRedirect()
            ->assertSessionHasErrors('email');

        $this->assertGuest();

        $this->actingAs($this->instructor)
            ->get('/admin/dashboard')
            ->assertForbidden();

        $this->actingAs($this->student)
            ->get('/admin/withdrawals')
            ->assertForbidden();

        $this->actingAs($this->instructor)
            ->post('/admin/categories', ['name' => 'Ilegal'])
            ->assertForbidden();
    }

    public function test_admin_can_login_view_dashboard_with_live_stats_and_logout(): void
    {
        Enrollment::query()->create([
            'course_id' => $this->course->id,
            'student_id' => $this->student->id,
            'progress_percent' => 50,
            'completed_modules' => 2,
            'status' => 'active',
        ]);

        Transaction::query()->create([
            'user_id' => $this->instructor->id,
            'course_id' => $this->course->id,
            'order_code' => 'EDV-INC-001',
            'type' => 'instructor_income',
            'amount' => 350000,
            'status' => 'success',
            'description' => 'Pembayaran kelas',
        ]);

        $this->get('/admin/login')
            ->assertOk()
            ->assertSee('Masuk ke Panel Administrator');

        $this->post('/admin/login', [
            'email' => $this->admin->email,
            'password' => 'AdminSecret123!',
        ])->assertRedirect(route('admin.dashboard'));

        $this->assertAuthenticatedAs($this->admin);

        $this->get('/admin/dashboard')
            ->assertOk()
            ->assertSee('Dashboard Admin EduVia')
            ->assertSee('Rp 350.000')
            ->assertSee('Flutter Fullstack Architecture')
            ->assertSee('vendor/adminlte/dist/css/adminlte.min.css');

        $this->post('/admin/logout')
            ->assertRedirect(route('admin.login'));

        $this->assertGuest();
    }

    public function test_admin_can_filter_view_and_update_users_with_self_demotion_guard(): void
    {
        $this->actingAs($this->admin)
            ->get('/admin/users?search=Ananda&role=instructor')
            ->assertOk()
            ->assertSee('Ananda Pengajar')
            ->assertDontSee('Budi Mahasiswa');

        $this->actingAs($this->admin)
            ->get(route('admin.users.show', $this->instructor))
            ->assertOk()
            ->assertSee('Rp 1.000.000');

        $adminRoleId = Role::query()->where('name', 'admin')->value('id');
        $studentRoleId = Role::query()->where('name', 'student')->value('id');

        $this->actingAs($this->admin)
            ->put(route('admin.users.update', $this->instructor), [
                'role_id' => $studentRoleId,
                'is_verified' => '0',
            ])
            ->assertRedirect();

        $this->instructor->refresh();
        $this->assertSame((int) $studentRoleId, (int) $this->instructor->role_id);
        $this->assertFalse($this->instructor->is_verified);

        // Guard: admin cannot demote their own currently authenticated account
        $this->actingAs($this->admin)
            ->put(route('admin.users.update', $this->admin), [
                'role_id' => $studentRoleId,
                'is_verified' => '1',
            ])
            ->assertRedirect()
            ->assertSessionHas('error');

        $this->admin->refresh();
        $this->assertSame((int) $adminRoleId, (int) $this->admin->role_id);
    }

    public function test_admin_can_perform_full_category_crud(): void
    {
        $this->actingAs($this->admin)
            ->get('/admin/categories/create')
            ->assertOk();

        $this->actingAs($this->admin)
            ->post('/admin/categories', [
                'name' => 'Kecerdasan Buatan',
                'icon' => 'psychology',
            ])
            ->assertRedirect(route('admin.categories.index'))
            ->assertSessionHas('success');

        $created = CourseCategory::query()->where('name', 'Kecerdasan Buatan')->firstOrFail();
        $this->assertSame('kecerdasan-buatan', $created->slug);

        $this->actingAs($this->admin)
            ->get('/admin/categories/' . $created->id . '/edit')
            ->assertOk()
            ->assertSee('Kecerdasan Buatan');

        $this->actingAs($this->admin)
            ->put('/admin/categories/' . $created->id, [
                'name' => 'Kecerdasan Buatan Lanjut',
                'slug' => 'ai-lanjut',
                'icon' => 'smart_toy',
            ])
            ->assertRedirect(route('admin.categories.index'));

        $this->assertDatabaseHas('course_categories', [
            'id' => $created->id,
            'name' => 'Kecerdasan Buatan Lanjut',
            'slug' => 'ai-lanjut',
            'icon' => 'smart_toy',
        ]);

        $this->actingAs($this->admin)
            ->delete('/admin/categories/' . $created->id)
            ->assertRedirect(route('admin.categories.index'));

        $this->assertDatabaseMissing('course_categories', ['id' => $created->id]);
    }

    public function test_admin_can_manage_courses_and_schedules(): void
    {
        $schedule = Schedule::query()->create([
            'course_id' => $this->course->id,
            'instructor_id' => $this->instructor->id,
            'title' => 'Sesi 1: Arsitektur',
            'day_of_week' => 'Senin',
            'start_time' => '09:00',
            'end_time' => '11:00',
            'room' => 'Lab 301',
            'location_name' => 'Gedung Teknik',
            'is_offline' => true,
        ]);

        $this->actingAs($this->admin)
            ->get('/admin/courses')
            ->assertOk()
            ->assertSee('Flutter Fullstack Architecture');

        $this->actingAs($this->admin)
            ->get(route('admin.courses.show', $this->course))
            ->assertOk()
            ->assertSee('EDV-ADM-01');

        // Draft transition
        $this->actingAs($this->admin)
            ->patch(route('admin.courses.status', $this->course), ['status' => 'draft'])
            ->assertRedirect();
        $this->assertSame('draft', $this->course->fresh()->status);

        // 'published' normalizes cleanly to 'active' to preserve API/Flutter contract
        $this->actingAs($this->admin)
            ->patch(route('admin.courses.status', $this->course), ['status' => 'published'])
            ->assertRedirect();
        $this->assertSame('active', $this->course->fresh()->status);

        $this->actingAs($this->admin)
            ->get('/admin/schedules?day_of_week=Senin&mode=offline')
            ->assertOk()
            ->assertSee('Sesi 1: Arsitektur')
            ->assertSee($schedule->meeting_url)
            ->assertSee('Buka Kelas Live');

        // Admin creates a new live class schedule without manual meeting_url -> auto-generated Jitsi link
        $this->actingAs($this->admin)
            ->post(route('admin.schedules.store'), [
                'course_id' => $this->course->id,
                'title' => 'Kelas Live Jitsi Meet',
                'day_of_week' => 'Kamis',
                'start_time' => '19:00',
                'end_time' => '21:00',
                'is_offline' => '0',
                'meeting_url' => '',
            ])
            ->assertRedirect(route('admin.schedules.index'))
            ->assertSessionHas('success');

        $createdLive = Schedule::query()->where('title', 'Kelas Live Jitsi Meet')->firstOrFail();
        $this->assertMatchesRegularExpression(
            '/^https:\/\/meet\.jit\.si\/EduVia-' . $this->course->id . '-[A-Za-z0-9]{10}$/',
            (string) $createdLive->meeting_url
        );

        $this->actingAs($this->admin)
            ->get('/admin/schedules?mode=online')
            ->assertOk()
            ->assertSee('Kelas Live Jitsi Meet')
            ->assertSee($createdLive->meeting_url)
            ->assertSee('Buka Kelas Live');

        $this->actingAs($this->admin)
            ->delete(route('admin.schedules.destroy', $createdLive))
            ->assertRedirect(route('admin.schedules.index'));

        $this->actingAs($this->admin)
            ->delete(route('admin.schedules.destroy', $schedule))
            ->assertRedirect(route('admin.schedules.index'));
        $this->assertDatabaseMissing('schedules', ['id' => $schedule->id]);

        $this->actingAs($this->admin)
            ->delete(route('admin.courses.destroy', $this->course))
            ->assertRedirect(route('admin.courses.index'));
        $this->assertDatabaseMissing('courses', ['id' => $this->course->id]);
    }

    public function test_admin_can_approve_and_reject_withdrawals_with_atomic_wallet_refund(): void
    {
        $bankAccount = BankAccount::query()->create([
            'user_id' => $this->instructor->id,
            'bank_name' => 'BCA',
            'account_number' => '1234567890',
            'account_holder' => 'Ananda Pengajar',
            'account_type' => 'bank',
            'is_primary' => true,
            'is_verified' => true,
        ]);

        // Simulate 2 pending withdrawals deducted upfront from instructor's wallet (1,000,000 -> 600,000)
        $this->instructor->wallet()->update(['balance' => 600000]);

        $wdApprove = Transaction::query()->create([
            'user_id' => $this->instructor->id,
            'bank_account_id' => $bankAccount->id,
            'order_code' => 'EDV-WD-APP-01',
            'type' => 'withdrawal',
            'amount' => 150000,
            'status' => 'pending',
            'description' => 'Penarikan ke BCA',
        ]);

        $wdReject = Transaction::query()->create([
            'user_id' => $this->instructor->id,
            'bank_account_id' => $bankAccount->id,
            'order_code' => 'EDV-WD-REJ-02',
            'type' => 'withdrawal',
            'amount' => 250000,
            'status' => 'pending',
            'description' => 'Penarikan kedua ke BCA',
        ]);

        $this->actingAs($this->admin)
            ->get('/admin/transactions')
            ->assertOk()
            ->assertSee('EDV-WD-APP-01');

        $this->actingAs($this->admin)
            ->get('/admin/withdrawals?status=pending')
            ->assertOk()
            ->assertSee('EDV-WD-APP-01')
            ->assertSee('EDV-WD-REJ-02');

        // Approve first withdrawal
        $this->actingAs($this->admin)
            ->post(route('admin.withdrawals.approve', $wdApprove))
            ->assertRedirect()
            ->assertSessionHas('success');

        $this->assertSame('success', $wdApprove->fresh()->status);
        $this->assertEquals(600000.0, (float) $this->instructor->wallet->fresh()->balance);
        $this->assertDatabaseHas('notifications', [
            'user_id' => $this->instructor->id,
            'title' => 'Penarikan Dana Disetujui',
            'category' => 'transaction',
        ]);

        // Double approval must fail gracefully without side effects
        $this->actingAs($this->admin)
            ->post(route('admin.withdrawals.approve', $wdApprove))
            ->assertRedirect()
            ->assertSessionHas('error');

        // Reject second withdrawal: refunds 250,000 back to wallet (600,000 -> 850,000)
        $this->actingAs($this->admin)
            ->post(route('admin.withdrawals.reject', $wdReject), [
                'reason' => 'Nama pemilik rekening berbeda',
            ])
            ->assertRedirect()
            ->assertSessionHas('success');

        $wdReject->refresh();
        $this->assertSame('rejected', $wdReject->status);
        $this->assertStringContainsString('Nama pemilik rekening berbeda', (string) $wdReject->description);
        $this->assertEquals(850000.0, (float) $this->instructor->wallet->fresh()->balance);
        $this->assertDatabaseHas('notifications', [
            'user_id' => $this->instructor->id,
            'title' => 'Penarikan Dana Ditolak',
            'category' => 'transaction',
        ]);

        // Double rejection must NOT refund twice
        $this->actingAs($this->admin)
            ->post(route('admin.withdrawals.reject', $wdReject), ['reason' => 'Duplicate'])
            ->assertRedirect()
            ->assertSessionHas('error');
        $this->assertEquals(850000.0, (float) $this->instructor->wallet->fresh()->balance);
    }

    public function test_admin_can_send_push_notification_to_role_with_mocked_fcm(): void
    {
        $deviceToken = 'fcm-admin-broadcast-token-01';

        FcmToken::query()->create([
            'user_id' => $this->instructor->id,
            'token' => $deviceToken,
            'token_hash' => hash('sha256', $deviceToken),
            'device_type' => 'android',
            'is_active' => true,
        ]);

        $report = MulticastSendReport::withItems([
            SendReport::success(
                MessageTarget::with(MessageTarget::TOKEN, $deviceToken),
                ['name' => 'projects/eduvia-pengajar/messages/9001']
            ),
        ]);

        $mockMessaging = Mockery::mock(Messaging::class);
        $mockMessaging->shouldReceive('sendMulticast')
            ->once()
            ->withArgs(function ($message, $tokens) use ($deviceToken) {
                return $message instanceof CloudMessage
                    && in_array($deviceToken, $tokens, true);
            })
            ->andReturn($report);

        $this->app->instance(Messaging::class, $mockMessaging);

        $this->actingAs($this->admin)
            ->get('/admin/notifications')
            ->assertOk()
            ->assertSee('Kirim Notifikasi Baru');

        $this->actingAs($this->admin)
            ->post(route('admin.notifications.send'), [
                'target_type' => 'instructor',
                'category' => 'general',
                'title' => 'Maintenance Terjadwal',
                'body' => 'Sistem akan menjalani pemeliharaan ringan pukul 23:00 WIB.',
            ])
            ->assertRedirect(route('admin.notifications.index'))
            ->assertSessionHas('success');

        $this->assertDatabaseHas('notifications', [
            'user_id' => $this->instructor->id,
            'title' => 'Maintenance Terjadwal',
            'category' => 'general',
        ]);

        // Specific target validation: admin user not included in instructor broadcast
        $this->assertDatabaseMissing('notifications', [
            'user_id' => $this->student->id,
            'title' => 'Maintenance Terjadwal',
        ]);
    }
}
