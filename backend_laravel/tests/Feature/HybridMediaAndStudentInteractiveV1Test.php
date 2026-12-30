<?php

namespace Tests\Feature;

use App\Models\Course;
use App\Models\CourseModule;
use App\Models\Enrollment;
use App\Models\Role;
use App\Models\User;
use Database\Seeders\CategorySeeder;
use Database\Seeders\RoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class HybridMediaAndStudentInteractiveV1Test extends TestCase
{
    use RefreshDatabase;

    protected User $instructor;

    protected User $student;

    protected User $outsiderStudent;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed([RoleSeeder::class, CategorySeeder::class]);

        $instructorRoleId = Role::query()->where('name', 'instructor')->value('id');
        $studentRoleId = Role::query()->where('name', 'student')->value('id');

        $this->instructor = User::query()->create([
            'role_id' => $instructorRoleId,
            'name' => 'Bu Ananda',
            'email' => 'ananda.fase3@eduvia.id',
            'password' => bcrypt('secret123'),
            'is_active' => true,
        ]);

        $this->student = User::query()->create([
            'role_id' => $studentRoleId,
            'name' => 'Nadia Mahasiswa',
            'nim' => '23010777',
            'faculty' => 'Ilmu Komputer',
            'department' => 'Teknik Informatika',
            'email' => 'nadia.fase3@eduvia.id',
            'password' => bcrypt('secret123'),
            'is_active' => true,
        ]);

        $this->outsiderStudent = User::query()->create([
            'role_id' => $studentRoleId,
            'name' => 'Non Enrolled Student',
            'nim' => '23010888',
            'email' => 'outsider.fase3@eduvia.id',
            'password' => bcrypt('secret123'),
            'is_active' => true,
        ]);
    }

    public function test_hybrid_storage_uploads_thumbnail_and_pdf_while_keeping_video_as_url(): void
    {
        Storage::fake('public');
        Sanctum::actingAs($this->instructor);

        $thumbFile = UploadedFile::fake()->image('banner.png', 640, 360);
        $pdfFile = UploadedFile::fake()->create('silabus.pdf', 256, 'application/pdf');

        // Dedicated upload endpoint
        $uploadRes = $this->post('/api/uploads/course-media', [
            'type' => 'thumbnail',
            'file' => $thumbFile,
        ], ['Accept' => 'application/json']);

        $uploadRes->assertCreated();
        $thumbPath = (string) $uploadRes->json('data.path');
        Storage::disk('public')->assertExists($thumbPath);

        // Video type rejects server upload
        $this->post('/api/uploads/course-media', [
            'type' => 'video',
            'file' => $pdfFile,
        ], ['Accept' => 'application/json'])->assertStatus(422);

        // Inline thumbnail_file on course creation
        $courseThumb = UploadedFile::fake()->image('course_cover.jpg', 800, 450);
        $courseRes = $this->post('/api/courses', [
            'title' => 'Flutter Hybrid Media',
            'price' => 150000,
            'status' => 'active',
            'thumbnail_file' => $courseThumb,
        ], ['Accept' => 'application/json']);

        $courseRes->assertCreated();
        $courseId = (int) $courseRes->json('data.id');
        $courseThumbUrl = (string) $courseRes->json('data.thumbnail_url');
        $this->assertStringContainsString('/storage/courses/thumbnails/', $courseThumbUrl);

        // Video module uses URL/YouTube cleanly; pdf_file on video is rejected
        $this->post("/api/courses/{$courseId}/modules", [
            'title' => 'Video YouTube',
            'type' => 'video',
            'pdf_file' => UploadedFile::fake()->create('wrong.pdf', 100, 'application/pdf'),
        ], ['Accept' => 'application/json'])->assertStatus(422);

        $this->postJson("/api/courses/{$courseId}/modules", [
            'title' => 'Video Materi 1 (YouTube)',
            'type' => 'video',
            'file_url' => 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
            'duration_label' => '12 menit',
        ])->assertCreated();

        // PDF module inline upload
        $pdfRes = $this->post("/api/courses/{$courseId}/modules", [
            'title' => 'Modul PDF Pertemuan 1',
            'type' => 'pdf',
            'pdf_file' => UploadedFile::fake()->create('pertemuan1.pdf', 320, 'application/pdf'),
            'duration_label' => '15 halaman PDF',
        ], ['Accept' => 'application/json']);

        $pdfRes->assertCreated();
        $this->assertStringContainsString('/storage/courses/modules/pdfs/', (string) $pdfRes->json('data.file_url'));

        // Public V1 course detail exposes instructor_id + thumbnail
        $this->getJson("/api/v1/courses/{$courseId}")
            ->assertOk()
            ->assertJsonPath('data.instructor_id', $this->instructor->id)
            ->assertJsonPath('data.thumbnail', $courseThumbUrl);
    }

    public function test_v1_student_assignments_discussions_chat_and_auto_certificate_flow(): void
    {
        Storage::fake('public');

        $course = Course::query()->create([
            'instructor_id' => $this->instructor->id,
            'instructor_name' => $this->instructor->name,
            'code' => 'INT-301',
            'title' => 'Pemrograman Mobile Terpadu',
            'price' => 220000,
            'status' => 'active',
            'is_available' => true,
        ]);

        $lesson = CourseModule::query()->create([
            'course_id' => $course->id,
            'title' => 'Materi Lengkap Flutter',
            'type' => 'video',
            'file_url' => 'https://youtube.com/watch?v=demo',
            'is_published' => true,
            'sort_order' => 1,
        ]);

        // Instructor creates quiz assignment
        Sanctum::actingAs($this->instructor);
        $assignRes = $this->postJson("/api/courses/{$course->id}/assignments", [
            'title' => 'Kuis State Management',
            'description' => 'Jawab pertanyaan konsep state.',
            'type' => 'quiz',
            'max_points' => 100,
            'questions' => [
                [
                    'question_text' => 'Widget stateful memerlukan method apa?',
                    'type' => 'multiple_choice',
                    'options_json' => ['createState()', 'buildOnce()', 'runState()'],
                    'correct_answer_index' => 0,
                    'points' => 100,
                ],
            ],
        ])->assertCreated();
        $assignmentId = (int) $assignRes->json('data.id');

        // Non-enrolled student is blocked from /api/v1 interactive endpoints
        Sanctum::actingAs($this->outsiderStudent);
        $this->getJson("/api/v1/courses/{$course->id}/assignments")->assertForbidden();
        $this->getJson("/api/v1/courses/{$course->id}/discussions")->assertForbidden();

        // Enrolled student workflow
        $enrollment = Enrollment::query()->create([
            'student_id' => $this->student->id,
            'course_id' => $course->id,
            'status' => 'active',
            'progress_percent' => 0,
            'completed_modules' => 0,
            'enrolled_at' => now(),
        ]);

        Sanctum::actingAs($this->student);

        // Certificate blocked before completion
        $this->getJson("/api/v1/my-courses/{$enrollment->id}/certificate")->assertStatus(422);

        // Student views assignments without answer keys
        $v1Assign = $this->getJson("/api/v1/courses/{$course->id}/assignments")->assertOk();
        $this->assertArrayNotHasKey('correct_answer_index', $v1Assign->json('data.0.questions.0'));

        // Student submits assignment with file upload
        $submitRes = $this->post("/api/v1/assignments/{$assignmentId}/submissions", [
            'answer_text' => 'createState() digunakan untuk mengembalikan State.',
            'submission_file' => UploadedFile::fake()->create('jawaban_nadia.pdf', 120, 'application/pdf'),
        ], ['Accept' => 'application/json']);

        $submitRes->assertCreated()
            ->assertJsonPath('data.is_submitted', true);
        $submissionId = (int) $submitRes->json('data.id');
        $this->assertStringContainsString('/storage/submissions/', (string) $submitRes->json('data.file_url'));

        // Instructor grades submission
        Sanctum::actingAs($this->instructor);
        $this->postJson("/api/submissions/{$submissionId}/grade", [
            'grade' => 95,
            'feedback' => 'Sangat bagus dan lengkap.',
        ])->assertOk();

        // Student sees grade & feedback in V1 assignment endpoint
        Sanctum::actingAs($this->student);
        $this->getJson("/api/v1/assignments/{$assignmentId}")
            ->assertOk()
            ->assertJsonPath('data.my_submission.grade', 95)
            ->assertJsonPath('data.my_submission.feedback', 'Sangat bagus dan lengkap.');

        // Two-way discussion on /api/v1
        $discRes = $this->postJson("/api/v1/courses/{$course->id}/discussions", [
            'module_info' => 'Materi 1',
            'question_title' => 'Kapan pakai ChangeNotifier?',
            'question_body' => 'Apakah cukup untuk skala menengah?',
        ])->assertCreated();
        $discussionId = (int) $discRes->json('data.id');

        $this->postJson("/api/v1/discussions/{$discussionId}/like")->assertOk();
        $this->postJson("/api/v1/discussions/{$discussionId}/comments", [
            'body' => 'Mohon pencerahannya Bu.',
        ])->assertCreated();

        // Two-way chat on /api/v1
        $this->postJson('/api/v1/messages', [
            'receiver_id' => $this->instructor->id,
            'course_id' => $course->id,
            'body' => 'Halo Bu, saya sudah kumpulkan kuis.',
        ])->assertCreated();

        Sanctum::actingAs($this->instructor);
        $this->getJson('/api/messages/conversations')
            ->assertOk()
            ->assertJsonPath('data.0.unread_count', 1);

        // Complete 100% lessons -> auto certificate + /api/v1/my-courses/{id}/certificate
        Sanctum::actingAs($this->student);
        $this->postJson("/api/v1/lessons/{$lesson->id}/progress", [
            'is_completed' => true,
            'last_watched_second' => 300,
        ])->assertOk()
            ->assertJsonPath('data.enrollment.progress_percent', 100)
            ->assertJsonPath('data.enrollment.status', 'completed');

        $certRes = $this->getJson("/api/v1/my-courses/{$enrollment->id}/certificate")
            ->assertOk()
            ->assertJsonPath('data.student_name', 'Nadia Mahasiswa')
            ->assertJsonPath('data.student_nim', '23010777')
            ->assertJsonPath('data.course_title', 'Pemrograman Mobile Terpadu')
            ->assertJsonPath('data.instructor_name', 'Bu Ananda');

        $this->assertStringStartsWith('EDUVIA-CERT-', (string) $certRes->json('data.certificate_code'));
    }
}
