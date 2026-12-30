<?php

namespace Tests\Feature;

use App\Models\Course;
use App\Models\Role;
use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class DatabaseAndHealthTest extends TestCase
{
    use RefreshDatabase;

    public function test_api_health_endpoint_returns_laravel_13_and_db_status(): void
    {
        $response = $this->getJson('/api/health');

        $response->assertStatus(200)
            ->assertJson([
                'success' => true,
            ])
            ->assertJsonStructure([
                'success',
                'message',
                'data' => [
                    'laravel_version',
                    'php_version',
                    'db_connection',
                    'database',
                    'services' => [
                        'public_storage_linked',
                        'firebase_configured',
                        'midtrans_mode',
                        'rajaongkir_mode',
                    ],
                ],
            ]);

        $this->assertStringStartsWith('13.', $response->json('data.laravel_version'));
    }

    public function test_seeders_and_eloquent_relationships_work(): void
    {
        $this->seed(DatabaseSeeder::class);

        $this->assertSame(3, Role::query()->count());
        $this->assertDatabaseHas('users', ['email' => 'admin@eduvia.id']);
        $this->assertDatabaseHas('users', ['email' => 'ananda.pengajar@eduvia.id']);

        $instructor = User::query()
            ->with(['role', 'wallet', 'bankAccounts', 'courses.modules', 'courses.schedules', 'courses.enrollments', 'courses.assignments.questions', 'courses.assignments.submissions', 'courses.discussions.comments'])
            ->where('email', 'ananda.pengajar@eduvia.id')
            ->firstOrFail();

        $this->assertSame('instructor', $instructor->role?->name);
        $this->assertNotNull($instructor->wallet);
        $this->assertEquals(2450000.00, $instructor->wallet->balance);
        $this->assertCount(3, $instructor->bankAccounts);
        $this->assertCount(3, $instructor->courses);

        $mobileCourse = Course::query()->where('code', 'TI-MOB-4A')->firstOrFail();
        $this->assertGreaterThanOrEqual(2, $mobileCourse->modules()->count());
        $this->assertGreaterThanOrEqual(1, $mobileCourse->schedules()->count());
        $this->assertGreaterThanOrEqual(1, $mobileCourse->assignments()->count());

        $seededSchedules = \App\Models\Schedule::query()->get();
        $this->assertGreaterThanOrEqual(2, $seededSchedules->count());
        foreach ($seededSchedules as $seededSchedule) {
            $this->assertNotEmpty($seededSchedule->meeting_url);
            $this->assertStringStartsWith(
                'https://meet.jit.si/EduVia-' . $seededSchedule->course_id . '-',
                (string) $seededSchedule->meeting_url
            );
        }
    }

    public function test_sanctum_user_endpoint_requires_authentication(): void
    {
        $this->getJson('/api/user')
            ->assertStatus(401)
            ->assertJson([
                'success' => false,
            ]);
    }
}
