<?php

namespace Tests\Feature;

use App\Models\Course;
use App\Models\CourseCategory;
use App\Models\Enrollment;
use App\Models\Role;
use App\Models\User;
use Database\Seeders\CategorySeeder;
use Database\Seeders\RoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class CourseAndScheduleApiTest extends TestCase
{
    use RefreshDatabase;

    protected User $admin;

    protected User $instructor;

    protected User $otherInstructor;

    protected User $student;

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
            'password' => bcrypt('secret123'),
        ]);

        $this->instructor = User::query()->create([
            'role_id' => $instructorRoleId,
            'name' => 'Bu Ananda',
            'email' => 'ananda.test@eduvia.id',
            'password' => bcrypt('secret123'),
        ]);

        $this->otherInstructor = User::query()->create([
            'role_id' => $instructorRoleId,
            'name' => 'Pak Budi',
            'email' => 'budi.test@eduvia.id',
            'password' => bcrypt('secret123'),
        ]);

        $this->student = User::query()->create([
            'role_id' => $studentRoleId,
            'name' => 'Rizky Mahasiswa',
            'email' => 'rizky.test@eduvia.id',
            'password' => bcrypt('secret123'),
        ]);
    }

    public function test_unauthenticated_requests_to_core_endpoints_return_401(): void
    {
        $this->getJson('/api/dashboard')->assertStatus(401);
        $this->getJson('/api/categories')->assertStatus(401);
        $this->getJson('/api/courses')->assertStatus(401);
        $this->getJson('/api/schedules')->assertStatus(401);
    }

    public function test_categories_list_and_admin_only_crud(): void
    {
        $this->actingAs($this->instructor, 'sanctum')
            ->getJson('/api/categories')
            ->assertOk()
            ->assertJson(['success' => true]);

        $this->actingAs($this->instructor, 'sanctum')
            ->postJson('/api/categories', ['name' => 'Cybersecurity'])
            ->assertStatus(403);

        $createRes = $this->actingAs($this->admin, 'sanctum')
            ->postJson('/api/categories', [
                'name' => 'Cloud Computing',
                'icon' => 'cloud',
            ]);

        $createRes->assertStatus(201)
            ->assertJsonPath('data.slug', 'cloud-computing');

        $categoryId = $createRes->json('data.id');

        $this->actingAs($this->admin, 'sanctum')
            ->putJson("/api/categories/{$categoryId}", ['name' => 'Cloud Architecture'])
            ->assertOk()
            ->assertJsonPath('data.name', 'Cloud Architecture');

        $this->actingAs($this->admin, 'sanctum')
            ->deleteJson("/api/categories/{$categoryId}")
            ->assertOk();
    }

    public function test_course_crud_validation_and_ownership_authorization(): void
    {
        $categoryId = CourseCategory::query()->value('id');

        // Student tidak boleh membuat kursus
        $this->actingAs($this->student, 'sanctum')
            ->postJson('/api/courses', ['title' => 'Ilegal', 'price' => 100000])
            ->assertStatus(403);

        // Validasi input 422
        $this->actingAs($this->instructor, 'sanctum')
            ->postJson('/api/courses', ['title' => ''])
            ->assertStatus(422);

        $createRes = $this->actingAs($this->instructor, 'sanctum')
            ->postJson('/api/courses', [
                'category_id' => $categoryId,
                'code' => 'FLUT-101',
                'title' => 'Flutter Full-Stack UAS',
                'description' => 'Integrasi Laravel 13 dan Firebase.',
                'price' => 250000,
                'status' => 'draft',
                'latitude' => -6.2001,
                'longitude' => 106.8167,
            ]);

        $createRes->assertStatus(201)
            ->assertJsonPath('data.title', 'Flutter Full-Stack UAS')
            ->assertJsonPath('data.status', 'draft');

        $courseId = $createRes->json('data.id');

        // Pengajar lain tidak boleh melihat/mengubah/menghapus kelas draft milik pengajar A
        $this->actingAs($this->otherInstructor, 'sanctum')
            ->getJson("/api/courses/{$courseId}")
            ->assertStatus(403);

        $this->actingAs($this->otherInstructor, 'sanctum')
            ->putJson("/api/courses/{$courseId}", ['title' => 'Bajakan'])
            ->assertStatus(403);

        $this->actingAs($this->otherInstructor, 'sanctum')
            ->deleteJson("/api/courses/{$courseId}")
            ->assertStatus(403);

        // Pemilik memperbarui status ke active
        $this->actingAs($this->instructor, 'sanctum')
            ->putJson("/api/courses/{$courseId}", [
                'status' => 'active',
                'title' => 'Flutter Full-Stack Terupdate',
            ])
            ->assertOk()
            ->assertJsonPath('data.status', 'active')
            ->assertJsonPath('data.title', 'Flutter Full-Stack Terupdate');

        // List milik pengajar
        $this->actingAs($this->instructor, 'sanctum')
            ->getJson('/api/courses?search=Terupdate')
            ->assertOk()
            ->assertJsonCount(1, 'data');

        // Pemilik menghapus kelas
        $this->actingAs($this->instructor, 'sanctum')
            ->deleteJson("/api/courses/{$courseId}")
            ->assertOk();

        $this->assertDatabaseMissing('courses', ['id' => $courseId]);
    }

    public function test_course_module_crud_and_cross_course_protection(): void
    {
        $courseA = Course::query()->create([
            'instructor_id' => $this->instructor->id,
            'title' => 'Kelas A',
            'price' => 100000,
            'status' => 'active',
        ]);

        $courseB = Course::query()->create([
            'instructor_id' => $this->otherInstructor->id,
            'title' => 'Kelas B',
            'price' => 100000,
            'status' => 'active',
        ]);

        $modRes = $this->actingAs($this->instructor, 'sanctum')
            ->postJson("/api/courses/{$courseA->id}/modules", [
                'title' => 'Modul 1 Video Intro',
                'type' => 'video',
                'duration_label' => '15 menit',
            ]);

        $modRes->assertStatus(201)
            ->assertJsonPath('data.sort_order', 1);

        $moduleId = $modRes->json('data.id');

        // Pengajar lain tidak boleh ubah modul
        $this->actingAs($this->otherInstructor, 'sanctum')
            ->putJson("/api/courses/{$courseA->id}/modules/{$moduleId}", ['title' => 'Hack'])
            ->assertStatus(403);

        // Tidak bisa akses modul lewat courseId yang tidak cocok
        $this->actingAs($this->otherInstructor, 'sanctum')
            ->putJson("/api/courses/{$courseB->id}/modules/{$moduleId}", ['title' => 'Mismatch'])
            ->assertStatus(404);

        $this->actingAs($this->instructor, 'sanctum')
            ->putJson("/api/courses/{$courseA->id}/modules/{$moduleId}", ['title' => 'Modul 1 Revisi'])
            ->assertOk()
            ->assertJsonPath('data.title', 'Modul 1 Revisi');

        $this->actingAs($this->instructor, 'sanctum')
            ->getJson("/api/courses/{$courseA->id}/modules")
            ->assertOk()
            ->assertJsonCount(1, 'data');

        $this->actingAs($this->instructor, 'sanctum')
            ->deleteJson("/api/courses/{$courseA->id}/modules/{$moduleId}")
            ->assertOk();
    }

    public function test_schedule_crud_time_validation_and_student_notification(): void
    {
        $course = Course::query()->create([
            'instructor_id' => $this->instructor->id,
            'title' => 'Rekayasa Perangkat Lunak',
            'price' => 150000,
            'status' => 'active',
        ]);

        Enrollment::query()->create([
            'course_id' => $course->id,
            'student_id' => $this->student->id,
            'status' => 'active',
            'enrolled_at' => now(),
        ]);

        // Jam selesai <= jam mulai -> 422
        $this->actingAs($this->instructor, 'sanctum')
            ->postJson('/api/schedules', [
                'course_id' => $course->id,
                'title' => 'Sesi RPL',
                'day_of_week' => 'Senin',
                'start_time' => '10:00',
                'end_time' => '09:00',
            ])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['end_time']);

        // Pengajar lain tidak boleh membuat jadwal untuk kelas orang lain
        $this->actingAs($this->otherInstructor, 'sanctum')
            ->postJson('/api/schedules', [
                'course_id' => $course->id,
                'title' => 'Sesi RPL Ilegal',
                'day_of_week' => 'Senin',
                'start_time' => '08:00',
                'end_time' => '10:00',
            ])
            ->assertStatus(403);

        $createRes = $this->actingAs($this->instructor, 'sanctum')
            ->postJson('/api/schedules', [
                'course_id' => $course->id,
                'title' => 'Praktikum RPL Lab 1',
                'day_of_week' => 'Rabu',
                'start_time' => '08:00',
                'end_time' => '10:30',
                'room' => 'Lab 1',
                'is_offline' => true,
            ]);

        $createRes->assertStatus(201)
            ->assertJsonPath('data.day_of_week', 'Rabu')
            ->assertJsonPath('data.is_offline', true);

        $generatedMeetingUrl = (string) $createRes->json('data.meeting_url');
        $this->assertMatchesRegularExpression(
            '/^https:\/\/meet\.jit\.si\/EduVia-' . $course->id . '-[A-Za-z0-9]{10}$/',
            $generatedMeetingUrl
        );

        $scheduleId = $createRes->json('data.id');

        // Notifikasi otomatis masuk ke DB student
        $this->assertDatabaseHas('notifications', [
            'user_id' => $this->student->id,
            'category' => 'schedule',
        ]);

        // Student terdaftar bisa melihat jadwal (index & show) beserta meeting_url
        $this->actingAs($this->student, 'sanctum')
            ->getJson('/api/schedules?day_of_week=Rabu')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.meeting_url', $generatedMeetingUrl);

        $this->actingAs($this->student, 'sanctum')
            ->getJson("/api/schedules/{$scheduleId}")
            ->assertOk()
            ->assertJsonPath('data.meeting_url', $generatedMeetingUrl);

        // Update room tanpa menyentuh meeting_url mempertahankan link lama
        $this->actingAs($this->instructor, 'sanctum')
            ->putJson("/api/schedules/{$scheduleId}", ['room' => 'Lab 3'])
            ->assertOk()
            ->assertJsonPath('data.room', 'Lab 3')
            ->assertJsonPath('data.meeting_url', $generatedMeetingUrl);

        // Update dengan meeting_url tidak valid -> 422
        $this->actingAs($this->instructor, 'sanctum')
            ->putJson("/api/schedules/{$scheduleId}", ['meeting_url' => 'bukan-url'])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['meeting_url']);

        // Update dengan meeting_url custom valid -> tersimpan & dikembalikan
        $customUrl = 'https://meet.jit.si/EduVia-Custom-RPL-01';
        $this->actingAs($this->instructor, 'sanctum')
            ->putJson("/api/schedules/{$scheduleId}", ['meeting_url' => $customUrl])
            ->assertOk()
            ->assertJsonPath('data.meeting_url', $customUrl);

        // Dashboard juga mengembalikan meeting_url di upcoming_schedules
        $this->actingAs($this->instructor, 'sanctum')
            ->getJson('/api/dashboard')
            ->assertOk()
            ->assertJsonPath('data.upcoming_schedules.0.meeting_url', $customUrl);

        $this->actingAs($this->instructor, 'sanctum')
            ->deleteJson("/api/schedules/{$scheduleId}")
            ->assertOk();
    }
}
