<?php

namespace Tests\Feature;

use App\Models\Course;
use App\Models\FcmToken;
use App\Models\Role;
use App\Models\User;
use App\Models\Wallet;
use Database\Seeders\RoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Kreait\Firebase\Contract\Messaging;
use Mockery;
use RuntimeException;
use Tests\TestCase;

class LearningFlowApiTest extends TestCase
{
    use RefreshDatabase;

    protected User $instructor;

    protected User $otherInstructor;

    protected User $student;

    protected User $otherStudent;

    protected Course $activeCourse;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(RoleSeeder::class);

        $instructorRoleId = Role::query()->where('name', 'instructor')->value('id');
        $studentRoleId = Role::query()->where('name', 'student')->value('id');

        $this->instructor = User::query()->create([
            'role_id' => $instructorRoleId,
            'name' => 'Dr. Siti Pengajar',
            'email' => 'siti.learn@eduvia.id',
            'password' => bcrypt('secret123'),
        ]);

        Wallet::query()->create([
            'user_id' => $this->instructor->id,
            'balance' => 1500000,
            'monthly_income' => 3000000,
        ]);

        $this->otherInstructor = User::query()->create([
            'role_id' => $instructorRoleId,
            'name' => 'Dosen Luar',
            'email' => 'luar.learn@eduvia.id',
            'password' => bcrypt('secret123'),
        ]);

        $this->student = User::query()->create([
            'role_id' => $studentRoleId,
            'name' => 'Ahmad Fadhil',
            'email' => 'ahmad.learn@eduvia.id',
            'nip' => '2201082099',
            'password' => bcrypt('secret123'),
        ]);

        $this->otherStudent = User::query()->create([
            'role_id' => $studentRoleId,
            'name' => 'Siswa Lain',
            'email' => 'lain.learn@eduvia.id',
            'password' => bcrypt('secret123'),
        ]);

        $this->activeCourse = Course::query()->create([
            'instructor_id' => $this->instructor->id,
            'code' => 'LRN-2026',
            'title' => 'Basis Data Lanjutan',
            'price' => 200000,
            'status' => 'active',
        ]);
    }

    public function test_enrollment_and_certificate_flow(): void
    {
        $draftCourse = Course::query()->create([
            'instructor_id' => $this->instructor->id,
            'title' => 'Draft Course',
            'price' => 100000,
            'status' => 'draft',
        ]);

        // Tidak boleh daftar kelas draft
        $this->actingAs($this->student, 'sanctum')
            ->postJson('/api/enrollments', ['course_id' => $draftCourse->id])
            ->assertStatus(422);

        // Student mendaftar kelas aktif
        $enrollRes = $this->actingAs($this->student, 'sanctum')
            ->postJson('/api/enrollments', ['course_id' => $this->activeCourse->id]);

        $enrollRes->assertStatus(201)
            ->assertJsonPath('data.status', 'active');

        $enrollmentId = $enrollRes->json('data.id');

        // Duplikat ditolak 422
        $this->actingAs($this->student, 'sanctum')
            ->postJson('/api/enrollments', ['course_id' => $this->activeCourse->id])
            ->assertStatus(422);

        // Pengajar lain tidak boleh menerbitkan sertifikat
        $this->actingAs($this->otherInstructor, 'sanctum')
            ->postJson("/api/enrollments/{$enrollmentId}/certificate")
            ->assertStatus(403);

        // Pengajar pemilik menerbitkan sertifikat
        $certRes = $this->actingAs($this->instructor, 'sanctum')
            ->postJson("/api/enrollments/{$enrollmentId}/certificate");

        $certRes->assertOk()
            ->assertJsonPath('data.status', 'completed')
            ->assertJsonPath('data.progress_percent', 100);

        $this->assertNotNull($certRes->json('data.certificate_code'));
        $this->assertDatabaseHas('notifications', [
            'user_id' => $this->student->id,
            'category' => 'course',
        ]);
    }

    public function test_assignment_submission_and_grading_succeeds_even_when_fcm_throws(): void
    {
        $this->actingAs($this->student, 'sanctum')
            ->postJson('/api/enrollments', ['course_id' => $this->activeCourse->id])
            ->assertStatus(201);

        // Pasang token FCM palsu dan simulasikan FCM SDK error agar ketahanan transaksi teruji
        FcmToken::query()->create([
            'user_id' => $this->student->id,
            'token' => 'student-fcm-token-dummy-9999',
            'token_hash' => hash('sha256', 'student-fcm-token-dummy-9999'),
            'device_type' => 'android',
            'is_active' => true,
        ]);

        $mockMessaging = Mockery::mock(Messaging::class);
        $mockMessaging->shouldReceive('sendMulticast')
            ->andThrow(new RuntimeException('Simulated FCM outage'));
        $this->app->instance(Messaging::class, $mockMessaging);

        $assignmentRes = $this->actingAs($this->instructor, 'sanctum')
            ->postJson("/api/courses/{$this->activeCourse->id}/assignments", [
                'title' => 'Kuis Normalisasi Database',
                'type' => 'quiz',
                'max_points' => 100,
                'questions' => [
                    [
                        'question_text' => 'Bentuk normal yang menghilangkan ketergantungan parsial adalah?',
                        'type' => 'multiple_choice',
                        'options_json' => ['1NF', '2NF', '3NF', 'BCNF'],
                        'correct_answer_index' => 1,
                        'points' => 50,
                    ],
                ],
            ]);

        $assignmentRes->assertStatus(201)
            ->assertJsonPath('data.questions.0.correct_answer_index', 1);

        $assignmentId = $assignmentRes->json('data.id');
        $questionId = $assignmentRes->json('data.questions.0.id');

        // Mahasiswa melihat kuis tanpa bocoran kunci jawaban
        $studentView = $this->actingAs($this->student, 'sanctum')
            ->getJson("/api/assignments/{$assignmentId}");
        $studentView->assertOk();
        $this->assertArrayNotHasKey('correct_answer_index', $studentView->json('data.questions.0'));

        // Tambah soal ke-2 oleh pengajar
        $this->actingAs($this->instructor, 'sanctum')
            ->postJson("/api/assignments/{$assignmentId}/questions", [
                'question_text' => 'Jelaskan anomali update!',
                'type' => 'essay',
                'points' => 50,
            ])
            ->assertStatus(201);

        // Update soal pertama
        $this->actingAs($this->instructor, 'sanctum')
            ->putJson("/api/questions/{$questionId}", ['points' => 60])
            ->assertOk()
            ->assertJsonPath('data.points', 60);

        // Mahasiswa yang tidak terdaftar ditolak 403 saat submit
        $this->actingAs($this->otherStudent, 'sanctum')
            ->postJson("/api/assignments/{$assignmentId}/submissions", [
                'answer_text' => 'Saya penyusup',
            ])
            ->assertStatus(403);

        // Mahasiswa terdaftar submit tugas
        $submitRes = $this->actingAs($this->student, 'sanctum')
            ->postJson("/api/assignments/{$assignmentId}/submissions", [
                'answer_text' => 'Jawaban 2NF menghilangkan partial dependency.',
                'file_name' => 'jawaban_ahmad.pdf',
            ]);

        $submitRes->assertStatus(201)
            ->assertJsonPath('data.is_submitted', true);

        $submissionId = $submitRes->json('data.id');

        // Dashboard menampilkan 1 pending submission untuk instructor
        $this->actingAs($this->instructor, 'sanctum')
            ->getJson('/api/dashboard')
            ->assertOk()
            ->assertJsonPath('data.summary.total_courses', 1)
            ->assertJsonPath('data.summary.total_students', 1)
            ->assertJsonPath('data.summary.pending_submissions', 1)
            ->assertJsonPath('data.wallet.balance', 1500000);

        // Nilai melebihi max_points -> 422
        $this->actingAs($this->instructor, 'sanctum')
            ->postJson("/api/submissions/{$submissionId}/grade", [
                'grade' => 120,
            ])
            ->assertStatus(422);

        // Nilai valid tetap berhasil walau FCM gagal
        $this->actingAs($this->instructor, 'sanctum')
            ->postJson("/api/submissions/{$submissionId}/grade", [
                'grade' => 92,
                'feedback' => 'Penjelasan sangat tepat.',
            ])
            ->assertOk()
            ->assertJsonPath('data.grade', 92)
            ->assertJsonPath('data.is_graded', true);
    }

    public function test_discussions_messages_and_users_endpoints(): void
    {
        $this->actingAs($this->student, 'sanctum')
            ->postJson('/api/enrollments', ['course_id' => $this->activeCourse->id])
            ->assertStatus(201);

        // Discussion flow
        $discRes = $this->actingAs($this->student, 'sanctum')
            ->postJson("/api/courses/{$this->activeCourse->id}/discussions", [
                'module_info' => 'Modul 2',
                'question_title' => 'Perbedaan JOIN dan UNION?',
                'question_body' => 'Kapan sebaiknya memakai INNER JOIN vs UNION?',
            ]);

        $discRes->assertStatus(201);
        $discussionId = $discRes->json('data.id');

        $this->actingAs($this->instructor, 'sanctum')
            ->postJson("/api/discussions/{$discussionId}/comments", [
                'body' => 'JOIN menggabungkan kolom antar tabel, UNION menggabungkan baris hasil query.',
            ])
            ->assertStatus(201);

        $this->actingAs($this->student, 'sanctum')
            ->postJson("/api/discussions/{$discussionId}/like")
            ->assertOk()
            ->assertJsonPath('data.likes_count', 1);

        // Student tidak boleh solve
        $this->actingAs($this->student, 'sanctum')
            ->patchJson("/api/discussions/{$discussionId}/solve", ['official_answer' => 'Test'])
            ->assertStatus(403);

        $this->actingAs($this->instructor, 'sanctum')
            ->patchJson("/api/discussions/{$discussionId}/solve", [
                'official_answer' => 'Gunakan JOIN untuk relasi foreign key dan UNION untuk menggabungkan dataset vertikal.',
            ])
            ->assertOk()
            ->assertJsonPath('data.is_answered', true);

        // Users endpoint & ownership
        $this->actingAs($this->instructor, 'sanctum')
            ->getJson('/api/users?role=student&search=Ahmad')
            ->assertOk()
            ->assertJsonCount(1, 'data');

        $this->actingAs($this->student, 'sanctum')
            ->putJson("/api/users/{$this->instructor->id}", ['name' => 'Ganti Nama'])
            ->assertStatus(403);

        // Message / Chat flow
        $this->actingAs($this->student, 'sanctum')
            ->postJson('/api/messages', [
                'receiver_id' => $this->student->id,
                'body' => 'Kirim ke diri sendiri',
            ])
            ->assertStatus(422);

        $msgRes = $this->actingAs($this->student, 'sanctum')
            ->postJson('/api/messages', [
                'receiver_id' => $this->instructor->id,
                'course_id' => $this->activeCourse->id,
                'body' => 'Terima kasih penjelasannya Bu!',
            ]);

        $msgRes->assertStatus(201);
        $messageId = $msgRes->json('data.id');

        // Pengirim tidak bisa mark read milik penerima
        $this->actingAs($this->student, 'sanctum')
            ->patchJson("/api/messages/{$messageId}/read")
            ->assertStatus(403);

        $this->actingAs($this->instructor, 'sanctum')
            ->getJson('/api/messages/conversations')
            ->assertOk()
            ->assertJsonPath('data.0.unread_count', 1);

        $this->actingAs($this->instructor, 'sanctum')
            ->patchJson("/api/messages/{$messageId}/read")
            ->assertOk()
            ->assertJsonPath('data.is_read', true);

        $this->actingAs($this->instructor, 'sanctum')
            ->getJson("/api/messages?peer_id={$this->student->id}")
            ->assertOk()
            ->assertJsonCount(1, 'data');
    }
}
