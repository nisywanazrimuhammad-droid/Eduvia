<?php

namespace Database\Seeders;

use App\Models\Assignment;
use App\Models\BankAccount;
use App\Models\Course;
use App\Models\CourseCategory;
use App\Models\CourseModule;
use App\Models\Discussion;
use App\Models\DiscussionComment;
use App\Models\Enrollment;
use App\Models\Message;
use App\Models\Notification;
use App\Models\Question;
use App\Models\Role;
use App\Models\Schedule;
use App\Models\Submission;
use App\Models\Transaction;
use App\Models\User;
use App\Models\Wallet;
use App\Services\JitsiMeetService;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class DemoDataSeeder extends Seeder
{
    /**
     * Seed initial EduVia demo data matching existing Flutter domain models.
     */
    public function run(): void
    {
        $adminRole = Role::query()->where('name', 'admin')->firstOrFail();
        $instructorRole = Role::query()->where('name', 'instructor')->firstOrFail();
        $studentRole = Role::query()->where('name', 'student')->firstOrFail();

        $randomFallback = fn () => Hash::make(Str::random(32));

        User::query()->updateOrCreate(
            ['email' => 'admin@eduvia.id'],
            [
                'role_id' => $adminRole->id,
                'name' => 'Admin EduVia',
                'password' => config('app.admin_seed_password')
                    ? Hash::make((string) config('app.admin_seed_password'))
                    : $randomFallback(),
                'title' => 'Administrator Sistem',
                'university' => 'Universitas Eduvia Indonesia',
                'is_verified' => true,
                'email_verified_at' => now(),
            ]
        );

        $instructor = User::query()->updateOrCreate(
            ['email' => 'ananda.pengajar@eduvia.id'],
            [
                'role_id' => $instructorRole->id,
                'name' => 'Dr. Ir. Ananda Putri, M.Kom',
                'password' => $randomFallback(),
                'nip' => '19850412 201012 2 001',
                'title' => 'Dosen Tetap Teknik Informatika',
                'department' => 'Program Studi S1 Teknik Informatika',
                'faculty' => 'Fakultas Ilmu Komputer',
                'university' => 'Universitas Eduvia Indonesia',
                'phone' => '+62 812-3456-7890',
                'bio' => 'Senior Full-Stack & Mobile Instructor dengan 10+ tahun pengalaman pengembangan perangkat lunak.',
                'address' => 'Jl. Pendidikan No. 10, Kampus Terpadu EduVia',
                'latitude' => -6.2000000,
                'longitude' => 106.8166667,
                'is_verified' => true,
                'email_verified_at' => now(),
            ]
        );

        Wallet::query()->updateOrCreate(
            ['user_id' => $instructor->id],
            [
                'balance' => 2450000.00,
                'monthly_income' => 6200000.00,
            ]
        );

        $bcaAccount = BankAccount::query()->updateOrCreate(
            [
                'user_id' => $instructor->id,
                'account_number' => '8830192831',
            ],
            [
                'bank_name' => 'Bank Central Asia (BCA)',
                'account_holder' => 'Dr. Ir. Ananda Putri',
                'account_type' => 'bank',
                'is_primary' => true,
                'is_verified' => true,
            ]
        );

        BankAccount::query()->updateOrCreate(
            [
                'user_id' => $instructor->id,
                'account_number' => '1370019283741',
            ],
            [
                'bank_name' => 'Bank Mandiri',
                'account_holder' => 'Dr. Ir. Ananda Putri',
                'account_type' => 'bank',
                'is_primary' => false,
                'is_verified' => true,
            ]
        );

        BankAccount::query()->updateOrCreate(
            [
                'user_id' => $instructor->id,
                'account_number' => '081234567890',
            ],
            [
                'bank_name' => 'GOPAY',
                'account_holder' => 'Ananda Putri',
                'account_type' => 'ewallet',
                'is_primary' => false,
                'is_verified' => true,
            ]
        );

        $studentsData = [
            ['name' => 'Rizky Ramadhan', 'email' => 'rizky.ramadhan@mhs.eduvia.ac.id', 'nip' => '2201082001'],
            ['name' => 'Siti Nur Aisyah', 'email' => 'siti.aisyah@mhs.eduvia.ac.id', 'nip' => '2201082002'],
            ['name' => 'Ahmad Fadhilah', 'email' => 'ahmad.fadhil@mhs.eduvia.ac.id', 'nip' => '2201082003'],
            ['name' => 'Budi Santoso', 'email' => 'budi.santoso@mhs.eduvia.ac.id', 'nip' => '2201082005'],
        ];

        $students = [];
        foreach ($studentsData as $s) {
            $students[] = User::query()->updateOrCreate(
                ['email' => $s['email']],
                [
                    'role_id' => $studentRole->id,
                    'name' => $s['name'],
                    'nip' => $s['nip'],
                    'department' => 'Teknik Informatika',
                    'university' => 'Universitas Eduvia Indonesia',
                    'password' => $randomFallback(),
                    'is_verified' => true,
                    'email_verified_at' => now(),
                ]
            );
        }

        $webCategory = CourseCategory::query()->where('slug', 'web')->first();
        $mobileCategory = CourseCategory::query()->where('slug', 'mobile')->first();
        $uiuxCategory = CourseCategory::query()->where('slug', 'ui-ux')->first();

        $webCourse = Course::query()->updateOrCreate(
            ['code' => 'TI-WEB-1A'],
            [
                'instructor_id' => $instructor->id,
                'category_id' => $webCategory?->id,
                'title' => 'Pemrograman Web',
                'description' => 'Pelajari HTML5, CSS Flexbox, Grid, dan pengembangan web modern secara terstruktur.',
                'price' => 199000,
                'thumbnail_color' => '#6C52F0',
                'thumbnail_color_end' => '#8C76FF',
                'status' => 'active',
                'semester' => 'Semester Ganjil 2026/2027',
                'room' => 'Lab Komputasi 1',
                'schedule_summary' => 'Selasa, 13:00 - 15:30 WIB',
                'location_name' => 'Gedung Fakultas Ilmu Komputer Lt. 2',
                'latitude' => -6.2000000,
                'longitude' => 106.8166667,
                'rating_avg' => 4.80,
            ]
        );

        $mobileCourse = Course::query()->updateOrCreate(
            ['code' => 'TI-MOB-4A'],
            [
                'instructor_id' => $instructor->id,
                'category_id' => $mobileCategory?->id,
                'title' => 'Pemrograman Mobile (Flutter)',
                'description' => 'Mata kuliah praktikum pengembangan aplikasi perangkat lunak bergerak berbasis framework Flutter dan bahasa Dart.',
                'price' => 199000,
                'thumbnail_color' => '#6C5CE7',
                'thumbnail_color_end' => '#8C7AE6',
                'status' => 'active',
                'semester' => 'Semester Ganjil 2026/2027',
                'room' => 'Lab Multimedia 2',
                'schedule_summary' => 'Senin, 08:00 - 10:30 WIB',
                'location_name' => 'Lab Multimedia 2 Kampus EduVia',
                'latitude' => -6.2015000,
                'longitude' => 106.8180000,
                'rating_avg' => 4.70,
            ]
        );

        Course::query()->updateOrCreate(
            ['code' => 'TI-UIX-5C'],
            [
                'instructor_id' => $instructor->id,
                'category_id' => $uiuxCategory?->id,
                'title' => 'Desain Antarmuka UI/UX Mobile',
                'description' => 'Prinsip desain interaksi, wireframe, design system Figma, dan usability testing.',
                'price' => 149000,
                'thumbnail_color' => '#56CC9D',
                'thumbnail_color_end' => '#6EDCBA',
                'status' => 'draft',
                'semester' => 'Semester Ganjil 2026/2027',
                'room' => 'Ruang R.304 Teori',
                'schedule_summary' => 'Rabu, 10:00 - 12:30 WIB',
                'location_name' => 'Gedung Teori R.304',
                'latitude' => -6.2020000,
                'longitude' => 106.8190000,
                'rating_avg' => 0.00,
            ]
        );

        CourseModule::query()->updateOrCreate(
            ['course_id' => $webCourse->id, 'title' => 'Pengenalan HTML Dasar'],
            [
                'description' => 'Membahas struktur dokumen HTML5, semantik tag, dan praktik terbaik.',
                'type' => 'video',
                'file_url' => 'https://www.youtube.com/watch?v=UB1O30fR-EE',
                'thumbnail' => 'https://img.youtube.com/vi/UB1O30fR-EE/hqdefault.jpg',
                'duration_label' => '15 menit • YouTube HD',
                'duration_seconds' => 900,
                'sort_order' => 1,
            ]
        );

        CourseModule::query()->updateOrCreate(
            ['course_id' => $mobileCourse->id, 'title' => 'Pengenalan Flutter & Dart'],
            [
                'description' => 'Membahas instalasi Flutter SDK, arsitektur engine, dan struktur direktori project.',
                'type' => 'video',
                'file_url' => 'https://www.youtube.com/watch?v=1ukSR1GRtMU',
                'thumbnail' => 'https://img.youtube.com/vi/1ukSR1GRtMU/hqdefault.jpg',
                'duration_label' => '20 menit • YouTube HD',
                'duration_seconds' => 1200,
                'sort_order' => 1,
            ]
        );

        CourseModule::query()->updateOrCreate(
            ['course_id' => $mobileCourse->id, 'title' => 'Modul 01: Pengantar Flutter & Ekosistem Dart'],
            [
                'description' => 'Panduan PDF lengkap instalasi dan dasar bahasa Dart.',
                'type' => 'pdf',
                'file_url' => 'modul_01_pengantar_flutter.pdf',
                'duration_label' => 'Dokumen PDF • Siap Unduh',
                'sort_order' => 2,
            ]
        );

        $jitsiMeetService = app(JitsiMeetService::class);

        $mobileMondaySchedule = Schedule::query()
            ->where('course_id', $mobileCourse->id)
            ->where('day_of_week', 'Senin')
            ->first();

        Schedule::query()->updateOrCreate(
            ['course_id' => $mobileCourse->id, 'day_of_week' => 'Senin'],
            [
                'instructor_id' => $instructor->id,
                'title' => 'Kuliah Pemrograman Mobile (Flutter)',
                'start_time' => '08:00:00',
                'end_time' => '10:30:00',
                'room' => 'Lab Multimedia 2',
                'location_name' => 'Lab Multimedia 2 Kampus EduVia',
                'address' => 'Gedung B Lantai 2, Kampus Terpadu EduVia',
                'latitude' => -6.2015000,
                'longitude' => 106.8180000,
                'is_offline' => true,
                'meeting_url' => $jitsiMeetService->normalizeOrGenerate(
                    $mobileMondaySchedule?->meeting_url,
                    $mobileCourse->id
                ),
            ]
        );

        $webTuesdaySchedule = Schedule::query()
            ->where('course_id', $webCourse->id)
            ->where('day_of_week', 'Selasa')
            ->first();

        Schedule::query()->updateOrCreate(
            ['course_id' => $webCourse->id, 'day_of_week' => 'Selasa'],
            [
                'instructor_id' => $instructor->id,
                'title' => 'Kuliah Pemrograman Web',
                'start_time' => '13:00:00',
                'end_time' => '15:30:00',
                'room' => 'Lab Komputasi 1',
                'location_name' => 'Gedung Fakultas Ilmu Komputer Lt. 2',
                'address' => 'Gedung A Lantai 2, Kampus Terpadu EduVia',
                'latitude' => -6.2000000,
                'longitude' => 106.8166667,
                'is_offline' => true,
                'meeting_url' => $jitsiMeetService->normalizeOrGenerate(
                    $webTuesdaySchedule?->meeting_url,
                    $webCourse->id
                ),
            ]
        );

        $mobileLiveSchedule = Schedule::query()
            ->where('course_id', $mobileCourse->id)
            ->where('day_of_week', 'Jumat')
            ->first();

        Schedule::query()->updateOrCreate(
            ['course_id' => $mobileCourse->id, 'day_of_week' => 'Jumat'],
            [
                'instructor_id' => $instructor->id,
                'title' => 'Kelas Live Mentoring & Tanya Jawab Flutter',
                'start_time' => '19:00:00',
                'end_time' => '20:30:00',
                'room' => 'Ruang Kelas Live Jitsi Meet',
                'location_name' => 'Online via Jitsi Meet',
                'address' => null,
                'latitude' => null,
                'longitude' => null,
                'is_offline' => false,
                'meeting_url' => $jitsiMeetService->normalizeOrGenerate(
                    $mobileLiveSchedule?->meeting_url,
                    $mobileCourse->id
                ),
            ]
        );

        foreach ($students as $idx => $student) {
            Enrollment::query()->updateOrCreate(
                ['course_id' => $mobileCourse->id, 'student_id' => $student->id],
                [
                    'progress_percent' => $idx === 0 ? 100 : 75,
                    'completed_modules' => $idx === 0 ? 2 : 1,
                    'status' => $idx === 0 ? 'completed' : 'active',
                    'certificate_code' => $idx === 0 ? 'EDUVIA-CERT-2026-0001' : null,
                    'enrolled_at' => now()->subDays(14),
                    'completed_at' => $idx === 0 ? now()->subDays(2) : null,
                ]
            );
        }

        $assignment = Assignment::query()->updateOrCreate(
            ['course_id' => $mobileCourse->id, 'title' => 'Tugas 1: Slicing UI Figma & Navigasi Mobile'],
            [
                'description' => 'Implementasikan antarmuka mobile Flutter sesuai desain Figma EduVia.',
                'type' => 'assignment',
                'deadline' => now()->addDays(7),
                'max_points' => 100,
            ]
        );

        Question::query()->updateOrCreate(
            ['assignment_id' => $assignment->id, 'question_text' => 'Widget apa yang digunakan untuk tata letak bertumpuk di Flutter?'],
            [
                'type' => 'multiple_choice',
                'options_json' => ['Column', 'Row', 'Stack', 'ListView'],
                'correct_answer_index' => 2,
                'points' => 50,
            ]
        );

        Submission::query()->updateOrCreate(
            ['assignment_id' => $assignment->id, 'student_id' => $students[0]->id],
            [
                'answer_text' => 'Berikut saya lampirkan source code slicing UI EduVia portrait-only.',
                'file_name' => 'tugas1_flutter_rizky_2201082001.zip',
                'grade' => 95,
                'feedback' => 'Sangat rapi dan sesuai desain Figma EduVia.',
                'is_submitted' => true,
                'is_graded' => true,
                'is_late' => false,
                'submitted_at' => now()->subDays(1),
                'graded_at' => now(),
            ]
        );

        $discussion = Discussion::query()->updateOrCreate(
            ['course_id' => $webCourse->id, 'question_title' => 'Bagaimana cara menaruh elemen di tengah?'],
            [
                'user_id' => $students[0]->id,
                'module_info' => 'Modul 3 • 1 jam lalu',
                'question_body' => 'Bu, saya coba justify-content center tapi elemennya tetap di kiri. Kenapa ya?',
                'is_answered' => false,
                'likes_count' => 3,
            ]
        );

        DiscussionComment::query()->updateOrCreate(
            ['discussion_id' => $discussion->id, 'user_id' => $students[1]->id, 'body' => 'Pastikan parent element sudah memakai display: flex ya.'],
            []
        );

        Message::query()->updateOrCreate(
            [
                'sender_id' => $students[0]->id,
                'receiver_id' => $instructor->id,
                'course_id' => $mobileCourse->id,
                'body' => 'Selamat siang Bu, saya sudah mengunggah revisi Tugas 1.',
            ],
            ['is_read' => false]
        );

        Notification::query()->updateOrCreate(
            ['user_id' => $instructor->id, 'title' => 'Pendapatan Masuk'],
            [
                'body' => 'Rp 199.000 dari pendaftaran kursus Pemrograman Mobile',
                'category' => 'transaction',
                'is_read' => false,
                'sent_at' => now()->subHours(2),
            ]
        );

        Transaction::query()->updateOrCreate(
            ['order_code' => 'EDV-WD-20261028-001'],
            [
                'user_id' => $instructor->id,
                'bank_account_id' => $bcaAccount->id,
                'type' => 'withdrawal',
                'amount' => 1500000.00,
                'status' => 'success',
                'description' => 'Penarikan Dana ke Bank Central Asia (BCA)',
            ]
        );

        Transaction::query()->updateOrCreate(
            ['order_code' => 'EDV-INC-20261101-002'],
            [
                'user_id' => $instructor->id,
                'course_id' => $mobileCourse->id,
                'type' => 'instructor_income',
                'amount' => 1200000.00,
                'status' => 'paid',
                'description' => 'Honor Kelas Pemrograman Mobile',
            ]
        );

        // Lengkapi kursus unggulan katalog pelajar (jika sudah di-seed) dengan video YouTube & jadwal Jitsi Meet.
        $catalogDefaults = [
            'pemrograman-mobile' => [
                'module_title' => 'Pengenalan Widget & Layout Flutter',
                'module_desc' => 'Panduan langkah demi langkah membangun antarmuka mobile dengan Flutter.',
                'youtube_url' => 'https://www.youtube.com/watch?v=VPvVD8t02U8',
                'thumbnail' => 'https://img.youtube.com/vi/VPvVD8t02U8/hqdefault.jpg',
                'duration_label' => '18 menit • YouTube HD',
                'duration_seconds' => 1080,
                'schedule_title' => 'Kelas Live Onboarding Pemrograman Mobile',
                'day_of_week' => 'Rabu',
            ],
            'pemrograman-python' => [
                'module_title' => 'Dasar Python & Struktur Data Modern',
                'module_desc' => 'Belajar sintaks dasar Python, list, dictionary, dan fungsi praktis.',
                'youtube_url' => 'https://www.youtube.com/watch?v=kqtD5dpn9C8',
                'thumbnail' => 'https://img.youtube.com/vi/kqtD5dpn9C8/hqdefault.jpg',
                'duration_label' => '22 menit • YouTube HD',
                'duration_seconds' => 1320,
                'schedule_title' => 'Kelas Live Fundamental Python',
                'day_of_week' => 'Kamis',
            ],
        ];

        foreach ($catalogDefaults as $slug => $meta) {
            $catalogCourse = Course::query()->where('slug', $slug)->first();
            if (! $catalogCourse) {
                continue;
            }

            CourseModule::query()->updateOrCreate(
                ['course_id' => $catalogCourse->id, 'title' => $meta['module_title']],
                [
                    'description' => $meta['module_desc'],
                    'type' => 'video',
                    'file_url' => $meta['youtube_url'],
                    'thumbnail' => $meta['thumbnail'],
                    'duration_label' => $meta['duration_label'],
                    'duration_seconds' => $meta['duration_seconds'],
                    'sort_order' => 1,
                    'is_published' => true,
                ]
            );

            $existingSchedule = Schedule::query()
                ->where('course_id', $catalogCourse->id)
                ->where('day_of_week', $meta['day_of_week'])
                ->first();

            Schedule::query()->updateOrCreate(
                ['course_id' => $catalogCourse->id, 'day_of_week' => $meta['day_of_week']],
                [
                    'instructor_id' => $catalogCourse->instructor_id ?? $instructor->id,
                    'title' => $meta['schedule_title'],
                    'start_time' => '19:00:00',
                    'end_time' => '20:30:00',
                    'room' => 'Ruang Kelas Live Jitsi Meet',
                    'location_name' => 'Online via Jitsi Meet',
                    'is_offline' => false,
                    'meeting_url' => $jitsiMeetService->normalizeOrGenerate(
                        $existingSchedule?->meeting_url,
                        $catalogCourse->id
                    ),
                ]
            );
        }
    }
}
