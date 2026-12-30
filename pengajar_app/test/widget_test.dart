import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/features/auth/screens/splash_screen.dart';
import 'package:flutter_app/features/auth/screens/role_selection_screen.dart';
import 'package:flutter_app/features/auth/screens/onboarding_screen.dart';
import 'package:flutter_app/features/auth/screens/login_screen.dart';
import 'package:flutter_app/features/auth/screens/forgot_password_screen.dart';
import 'package:flutter_app/features/auth/screens/verify_otp_screen.dart';
import 'package:flutter_app/features/auth/screens/new_password_screen.dart';
import 'package:flutter_app/features/auth/screens/register_screen.dart';
import 'package:flutter_app/features/auth/screens/register_success_screen.dart';
import 'package:flutter_app/features/home/screens/main_navigation_screen.dart';
import 'package:flutter_app/features/home/screens/dashboard_screen.dart';
import 'package:flutter_app/features/notification/screens/notification_screen.dart';
import 'package:flutter_app/features/course/screens/my_courses_screen.dart';
import 'package:flutter_app/features/course/screens/search_course_screen.dart';
import 'package:flutter_app/features/course/screens/empty_course_screen.dart';
import 'package:flutter_app/features/course/screens/create_course_step1_screen.dart';
import 'package:flutter_app/features/course/screens/create_course_step2_screen.dart';
import 'package:flutter_app/features/course/screens/course_publish_success_screen.dart';
import 'package:flutter_app/features/course/screens/course_detail_screen.dart';
import 'package:flutter_app/features/course/screens/edit_course_screen.dart';
import 'package:flutter_app/features/course/screens/add_video_material_screen.dart';
import 'package:flutter_app/features/course/screens/add_pdf_material_screen.dart';
import 'package:flutter_app/features/course/screens/video_player_preview_screen.dart';
import 'package:flutter_app/features/course/screens/quiz_management_screen.dart';
import 'package:flutter_app/features/course/screens/create_quiz_screen.dart';
import 'package:flutter_app/features/course/screens/quiz_statistics_screen.dart';
import 'package:flutter_app/features/course/screens/student_quiz_scores_screen.dart';
import 'package:flutter_app/features/course/screens/course_discussions_screen.dart';
import 'package:flutter_app/features/course/screens/discussion_detail_screen.dart';
import 'package:flutter_app/features/course/screens/reply_discussion_screen.dart';
import 'package:flutter_app/features/course/screens/discussion_solved_screen.dart';
import 'package:flutter_app/features/course/screens/enrolled_students_screen.dart';
import 'package:flutter_app/features/course/screens/student_detail_screen.dart';
import 'package:flutter_app/features/course/screens/grade_assignment_screen.dart';
import 'package:flutter_app/features/course/screens/student_certificate_screen.dart';
import 'package:flutter_app/features/wallet/screens/income_statistics_screen.dart';
import 'package:flutter_app/features/wallet/screens/income_history_screen.dart';
import 'package:flutter_app/features/wallet/screens/withdrawal_history_screen.dart';
import 'package:flutter_app/features/wallet/screens/withdraw_balance_screen.dart';
import 'package:flutter_app/features/wallet/screens/payout_confirmation_screen.dart';
import 'package:flutter_app/features/wallet/screens/payout_success_screen.dart';
import 'package:flutter_app/features/profile/screens/instructor_profile_screen.dart';
import 'package:flutter_app/features/profile/screens/edit_profile_screen.dart';
import 'package:flutter_app/features/profile/screens/bank_wallet_list_screen.dart';
import 'package:flutter_app/features/profile/screens/add_bank_account_screen.dart';
import 'package:flutter_app/features/profile/screens/account_verified_success_screen.dart';
import 'package:flutter_app/features/profile/screens/change_password_screen.dart';
import 'package:flutter_app/features/profile/screens/help_center_screen.dart';
import 'package:flutter_app/features/profile/screens/help_withdrawal_screen.dart';
import 'package:flutter_app/features/profile/screens/help_video_format_screen.dart';
import 'package:flutter_app/features/profile/screens/help_certificate_screen.dart';
import 'package:flutter_app/features/profile/widgets/in_dev_modal.dart';
import 'package:flutter_app/features/course/widgets/delete_course_modal.dart';
import 'package:flutter_app/features/course/widgets/course_modals.dart';
import 'package:flutter_app/features/wallet/screens/wallet_screen.dart';
import 'package:flutter_app/core/state/app_state.dart';
import 'package:flutter_app/features/course/models/course_model.dart';
import 'package:flutter_app/features/home/screens/schedule_screen.dart';
import 'package:flutter_app/models/lecturer_model.dart';
import 'package:flutter_app/utils/youtube_url_helper.dart';

void main() {
  testWidgets('SplashScreen renders EduVia elements', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SplashScreen(),
      ),
    );
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('EduVia'), findsOneWidget);
    expect(find.text('Portal Pengajar Online Terdepan'), findsOneWidget);
  });

  testWidgets('RoleSelectionScreen renders role selection elements', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RoleSelectionScreen(),
      ),
    );

    expect(find.text('Selamat Datang!'), findsOneWidget);
    expect(find.text('Silakan tentukan mode akses akun Anda'), findsOneWidget);
    expect(find.text('Masuk sebagai Pengajar'), findsOneWidget);
    expect(find.text('Masuk sebagai Pelajar'), findsOneWidget);
  });

  testWidgets('OnboardingScreen renders header, slides, and next button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: OnboardingScreen(),
      ),
    );

    expect(find.text('SKIP'), findsOneWidget);
    expect(find.text('Mengajar Lebih Mudah'), findsOneWidget);
    expect(find.text('NEXT'), findsOneWidget);
  });

  testWidgets('LoginScreen renders header, fields, forgot link, and button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(),
      ),
    );

    expect(find.text('Masuk'), findsOneWidget);
    expect(find.text('Belum punya akun? '), findsOneWidget);
    expect(find.text('Daftar'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Masuk ke Dashboard'), findsOneWidget);
  });

  testWidgets('ForgotPasswordScreen renders key illustration, email field, and button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ForgotPasswordScreen(),
      ),
    );

    expect(find.text('Lupa Password?'), findsOneWidget);
    expect(find.text('Email Terdaftar'), findsOneWidget);
    expect(find.text('Kirim Kode OTP'), findsOneWidget);
  });

  testWidgets('VerifyOtpScreen renders envelope, OTP boxes, and verify button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: VerifyOtpScreen(),
      ),
    );

    expect(find.text('Verifikasi Email'), findsOneWidget);
    expect(find.text('Verifikasi Sekarang'), findsOneWidget);
  });

  testWidgets('NewPasswordScreen renders fields and save button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: NewPasswordScreen(),
      ),
    );

    expect(find.text('Buat Password Baru'), findsOneWidget);
    expect(find.text('Password Baru'), findsOneWidget);
    expect(find.text('Konfirmasi Password Baru:'), findsOneWidget);
    expect(find.text('Simpan & Masuk Kembali'), findsOneWidget);
  });

  testWidgets('RegisterScreen and RegisterSuccessScreen render properly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RegisterScreen(),
      ),
    );

    expect(find.text('Daftar'), findsOneWidget);
    expect(find.text('Sudah punya akun? '), findsOneWidget);
    expect(find.text('Daftar Akun Pengajar'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: RegisterSuccessScreen(lecturerName: 'Bu Ananda'),
      ),
    );

    expect(find.text('Pendaftaran Sukses!'), findsOneWidget);
    expect(find.text('Buka Dashboard Pengajar'), findsOneWidget);
  });

  testWidgets('Dashboard Dosen renders header, stat cards, courses, and button', (WidgetTester tester) async {
    final customLecturer = Lecturer(
      name: 'Prof. Dr. Eng. Budi Rahardjo, M.Sc',
      nip: '19760815 200312 1 002',
      title: 'Guru Besar Rekayasa Perangkat Lunak',
      department: 'Program Studi S1 Teknik Informatika',
      faculty: 'Fakultas Ilmu Komputer',
      university: 'Universitas Eduvia Indonesia',
      email: 'budi.rahardjo@eduvia.ac.id',
      phone: '+62 813-7890-1234',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: DashboardScreen(currentLecturer: customLecturer),
      ),
    );

    expect(find.text(customLecturer.name), findsOneWidget);
    expect(find.text('Kursus Aktif'), findsOneWidget);
    expect(find.text('Pemrograman Web'), findsOneWidget);
    expect(find.text('+ Buat Kursus Baru'), findsOneWidget);
  });

  testWidgets('MainNavigationScreen renders 4 bottom navigation items', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MainNavigationScreen(),
      ),
    );

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Kelas'), findsWidgets);
    expect(find.text('Siswa'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
  });

  testWidgets('NotificationScreen renders tabs and notification items', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: NotificationScreen(),
      ),
    );

    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.text('Semua'), findsOneWidget);
    expect(find.text('Transaksi (Cuan)'), findsOneWidget);
    expect(find.text('Diskusi Siswa'), findsOneWidget);
    expect(find.text('Pelajar Baru'), findsOneWidget);
  });

  testWidgets('MyCoursesScreen renders filter tabs, courses, and create button', (WidgetTester tester) async {
    AppState.instance.reset();
    await tester.pumpWidget(
      const MaterialApp(
        home: MyCoursesScreen(),
      ),
    );

    expect(find.text('Kelas Saya'), findsOneWidget);
    expect(find.text('SkillSpace / Area Pengajar'), findsOneWidget);
    expect(find.text('Kelola semua kelas'), findsOneWidget);
    expect(find.text('Semua'), findsOneWidget);
    expect(find.text('Aktif'), findsWidgets);
    expect(find.text('Draft'), findsWidgets);
    expect(find.text('Pemrograman Web'), findsOneWidget);
    expect(find.text('120 siswa • Rp199.000'), findsOneWidget);
    expect(find.text('Pemrograman Mobile'), findsOneWidget);
    expect(find.text('85 siswa • Rp199.000'), findsOneWidget);
    expect(find.text('+ Buat Kelas Baru'), findsOneWidget);
  });

  testWidgets('EmptyCourseScreen renders empty state box and button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: EmptyCourseScreen(),
      ),
    );

    expect(find.text('Belum Ada Kursus Dibuat'), findsOneWidget);
    expect(find.text('+ Buat Kursus Pertama'), findsOneWidget);
  });

  testWidgets('CreateCourseStep1Screen and Step2Screen render forms and buttons', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CreateCourseStep1Screen(),
      ),
    );

    expect(find.text('Buat Kursus (1/2)'), findsOneWidget);
    expect(find.text('Judul Kursus'), findsOneWidget);
    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Deskripsi Lengkap'), findsOneWidget);
    expect(find.text('Simpan Draft'), findsOneWidget);
    expect(find.text('Lanjut Step 2 ➔'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: CreateCourseStep2Screen(title: 'Flutter Master'),
      ),
    );

    expect(find.text('Atur Harga & Cover'), findsOneWidget);
    expect(find.text('Harga Tiket Kursus (Rp)'), findsOneWidget);
    expect(find.text('Unggah Gambar Cover'), findsOneWidget);
    expect(find.text('Tes Validasi'), findsOneWidget);
    expect(find.text('Publikasikan!'), findsOneWidget);
  });

  testWidgets('CoursePublishSuccessScreen renders celebratory illustration and buttons', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CoursePublishSuccessScreen(),
      ),
    );

    expect(find.text('Kursus Berhasil Tayang!'), findsOneWidget);
    expect(find.text('+ Tambah Materi Video'), findsOneWidget);
    expect(find.text('Kembali ke Kursus Saya'), findsOneWidget);
  });

  testWidgets('CourseModals validation and draft dialogs open without error', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => CourseModals.showValidationModal(context),
            child: const Text('Buka Modal'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Modal'));
    await tester.pumpAndSettle();

    expect(find.text('Data Belum Lengkap!'), findsOneWidget);
    expect(find.text('Lengkapi Sekarang'), findsOneWidget);
  });

  testWidgets('SearchCourseScreen renders search field, indicator, and python course', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SearchCourseScreen(),
      ),
    );

    expect(find.text('Batal'), findsOneWidget);
    expect(find.text('Ditemukan 1 hasil untuk "Python":'), findsOneWidget);
    expect(find.text('Pemrograman Python'), findsOneWidget);
  });

  testWidgets('WalletScreen renders balance and withdrawal button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: WalletScreen(),
      ),
    );

    expect(find.text('Dompet & Insentif Pengajar'), findsOneWidget);
    expect(find.text('Saldo Honor Tersedia'), findsOneWidget);
    expect(find.text('Tarik Dana'), findsOneWidget);
  });

  testWidgets('CourseDetailScreen renders banner, meta, stats, video module and action buttons', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CourseDetailScreen(),
      ),
    );

    expect(find.text('Detail Kursus'), findsOneWidget);
    expect(find.text('Pemrograman Web'), findsOneWidget);
    expect(find.text('⭐ 4.8'), findsOneWidget);
    expect(find.text('👥 120 Pelajar'), findsOneWidget);
    expect(find.text('Aktif'), findsOneWidget);

    expect(find.text('1'), findsNWidgets(2)); // Stat count and Module index 1
    expect(find.text('Materi'), findsOneWidget);
    expect(find.text('2 Kuis'), findsOneWidget);
    expect(find.text('Ujian'), findsOneWidget);
    expect(find.text('5 Diskusi'), findsOneWidget);
    expect(find.text('Tanya Jawab'), findsOneWidget);

    expect(find.text('Daftar Modul Video'), findsOneWidget);
    expect(find.text('+ Tambah'), findsOneWidget);
    expect(find.text('Pengenalan HTML Dasar'), findsOneWidget);
    expect(find.text('15 menit • Video HD'), findsOneWidget);

    expect(find.text('+ Modul'), findsOneWidget);
    expect(find.text('🗑️ Hapus Kursus'), findsOneWidget);
  });

  testWidgets('EditCourseScreen renders title, price inputs, and action buttons', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: EditCourseScreen(),
      ),
    );

    expect(find.text('Edit Kursus'), findsOneWidget);
    expect(find.text('Judul Kursus'), findsOneWidget);
    expect(find.text('Pemrograman Web'), findsOneWidget);
    expect(find.text('Harga (Rp)'), findsOneWidget);
    expect(find.text('199000'), findsOneWidget);
    expect(find.text('Batal'), findsOneWidget);
    expect(find.text('Simpan Perubahan'), findsOneWidget);
  });

  testWidgets('DeleteCourseModal renders warning, title, message and confirmation button', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showDeleteCourseConfirmation(
              context,
              courseTitle: 'Pemrograman Web',
            ),
            child: const Text('Buka Dialog Hapus'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Dialog Hapus'));
    await tester.pumpAndSettle();

    expect(find.text('Hapus Kursus Ini?'), findsOneWidget);
    expect(find.textContaining('Pemrograman Web akan terhapus'), findsOneWidget);
    expect(find.text('Batal'), findsOneWidget);
    expect(find.text('Ya, Hapus'), findsOneWidget);
  });

  testWidgets('MyCoursesScreen displays emerald deleted notification banner', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MyCoursesScreen(
          showBackButton: true,
          initialDeletedNotification: '✓ Kursus Pemrograman Web berhasil dihapus dari katalog',
        ),
      ),
    );

    expect(find.text('✓ Kursus Pemrograman Web berhasil dihapus dari katalog'), findsOneWidget);
    expect(find.text('Kelas Saya'), findsOneWidget);
  });

  testWidgets('AddVideoMaterialScreen renders form labels, dashed box and save button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AddVideoMaterialScreen(),
      ),
    );

    expect(find.text('Tambah Video Materi'), findsOneWidget);
    expect(find.text('Judul Modul'), findsOneWidget);
    expect(find.text('File Video Pelajaran'), findsOneWidget);
    expect(find.text('Unggah Video MP4'), findsOneWidget);
    expect(find.text('1080p disarankan, maks 500MB'), findsOneWidget);
    expect(find.text('Durasi Video'), findsOneWidget);
    expect(find.text('Simpan Video'), findsOneWidget);
  });

  testWidgets('AddPdfMaterialScreen renders form labels, dashed box and save button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AddPdfMaterialScreen(),
      ),
    );

    expect(find.text('Tambah File PDF/PPT'), findsOneWidget);
    expect(find.text('Judul Ringkasan Dokumen'), findsOneWidget);
    expect(find.text('Unggah Dokumen Pendukung'), findsOneWidget);
    expect(find.text('Upload File PDF'), findsOneWidget);
    expect(find.text('Format PDF atau PPT, maks 50MB'), findsOneWidget);
    expect(find.text('Simpan Dokumen'), findsOneWidget);
  });

  testWidgets('VideoPlayerPreviewScreen renders player, play button, and material description', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: VideoPlayerPreviewScreen(),
      ),
    );

    expect(find.text('Pengenalan HTML'), findsOneWidget);
    expect(find.text('Pengenalan HTML Dasar'), findsOneWidget);
    expect(find.text('Modul 1 • 15 menit • 120 Siswa Sudah Nonton'), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow_rounded), findsWidgets);
    expect(find.textContaining('Pelajari anatomi tag HTML5'), findsOneWidget);
  });

  testWidgets('QuizManagementScreen renders quiz item, statistics link and create button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: QuizManagementScreen(),
      ),
    );

    expect(find.text('Tugas & Kuis'), findsOneWidget);
    expect(find.text('Kuis 1: HTML Dasar'), findsOneWidget);
    expect(find.text('10 Soal • 95 Siswa Selesai'), findsOneWidget);
    expect(find.text('Statistik ➔'), findsOneWidget);
    expect(find.text('+ Buat Kuis Baru'), findsOneWidget);
  });

  testWidgets('CreateQuizScreen renders question form and save button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CreateQuizScreen(),
      ),
    );

    expect(find.text('Buat Kuis Baru'), findsOneWidget);
    expect(find.text('Judul Kuis'), findsOneWidget);
    expect(find.text('Pertanyaan Soal'), findsOneWidget);
    expect(find.text('Kunci Jawaban Benar'), findsOneWidget);
    expect(find.text('Simpan Kuis'), findsOneWidget);
  });

  testWidgets('QuizStatisticsScreen renders score metrics and student score list button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: QuizStatisticsScreen(),
      ),
    );

    expect(find.text('Statistik Kuis 1'), findsOneWidget);
    expect(find.text('95'), findsOneWidget);
    expect(find.text('Siswa Ikut'), findsOneWidget);
    expect(find.text('88.5'), findsOneWidget);
    expect(find.text('Rata Nilai'), findsOneWidget);
    expect(find.text('92%'), findsOneWidget);
    expect(find.text('Lulus'), findsOneWidget);
    expect(find.text('Lihat Daftar Nilai Siswa'), findsOneWidget);
  });

  testWidgets('StudentQuizScoresScreen renders title, student cards, durations, and score pills', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StudentQuizScoresScreen(),
      ),
    );

    expect(find.text('Nilai Kuis Siswa'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('Waktu: 8 menit'), findsOneWidget);
    expect(find.text('Skor 95'), findsOneWidget);
    expect(find.text('Ani Lestari'), findsOneWidget);
    expect(find.text('Waktu: 6 menit'), findsOneWidget);
    expect(find.text('Skor 100'), findsOneWidget);
  });

  testWidgets('CourseDiscussionsScreen renders discussion cards and unanswered status badge', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: CourseDiscussionsScreen(),
      ),
    );

    expect(find.text('Diskusi Siswa'), findsOneWidget);
    expect(find.text('Rian Pratama'), findsOneWidget);
    expect(find.text('Modul 3 • 1 jam lalu'), findsOneWidget);
    expect(find.text('Bagaimana cara menaruh elemen di tengah?'), findsOneWidget);
    expect(find.textContaining('Belum Dijawab Pengajar'), findsAtLeastNWidgets(1));
    expect(find.textContaining('Dijawab oleh Instruktur'), findsAtLeastNWidgets(1));
  });

  testWidgets('DiscussionDetailScreen renders question title, body and reply action button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DiscussionDetailScreen(),
      ),
    );

    expect(find.text('Pertanyaan Siswa'), findsOneWidget);
    expect(find.text('Elemen tidak mau ke tengah dengan flexbox'), findsOneWidget);
    expect(find.textContaining('justify-content center tapi elemennya tetap di kiri'), findsOneWidget);
    expect(find.text('Jawab Pertanyaan Siswa'), findsOneWidget);
  });

  testWidgets('ReplyDiscussionScreen renders reply form and submit button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ReplyDiscussionScreen(),
      ),
    );

    expect(find.text('Beri Jawaban'), findsOneWidget);
    expect(find.text('Jawaban Penjelasan Anda'), findsOneWidget);
    expect(find.textContaining('Pastikan container pembungkusnya sudah diberi properti display: flex'), findsOneWidget);
    expect(find.text('Kirim Jawaban Resmi'), findsOneWidget);
  });

  testWidgets('DiscussionSolvedScreen renders green top banner, forum back link and solved badge', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: DiscussionSolvedScreen(),
      ),
    );

    expect(find.text('✓ Jawaban Anda berhasil dikirimkan ke Rian'), findsOneWidget);
    expect(find.text('Forum Diskusi'), findsOneWidget);
    expect(find.text('Elemen tidak mau ke tengah dengan flexbox'), findsOneWidget);
    expect(find.textContaining('Dijawab oleh Instruktur'), findsOneWidget);
  });

  testWidgets('EnrolledStudentsScreen renders student list, progress, and percentage badges', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: EnrolledStudentsScreen(),
      ),
    );

    expect(find.text('Siswa Terdaftar (120)'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('10/12 Modul Selesai'), findsOneWidget);
    expect(find.text('85%'), findsOneWidget);
    expect(find.text('Ani Lestari'), findsOneWidget);
    expect(find.text('12/12 Modul Selesai'), findsOneWidget);
    expect(find.text('100% Selesai'), findsOneWidget);
  });

  testWidgets('StudentDetailScreen renders student profile and action buttons', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StudentDetailScreen(),
      ),
    );

    expect(find.text('Detail Siswa'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('budi.santoso@gmail.com'), findsOneWidget);
    expect(find.text('Beri Nilai Tugas Praktik'), findsOneWidget);
    expect(find.text('Lihat Sertifikat Siswa'), findsOneWidget);
  });

  testWidgets('GradeAssignmentScreen renders grading form and submit button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: GradeAssignmentScreen(),
      ),
    );

    expect(find.text('Evaluasi Tugas'), findsOneWidget);
    expect(find.text('Skor Nilai (0 - 100)'), findsOneWidget);
    expect(find.text('95'), findsOneWidget);
    expect(find.text('Umpan Balik Pengajar'), findsOneWidget);
    expect(find.textContaining('Karya landing page sangat responsif'), findsOneWidget);
    expect(find.text('Kirim Nilai'), findsOneWidget);
  });

  testWidgets('StudentCertificateScreen renders certificate card, recipient and verification badge', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StudentCertificateScreen(),
      ),
    );

    expect(find.text('Sertifikat Kelulusan'), findsOneWidget);
    expect(find.text('CERTIFICATE OF COMPLETION'), findsOneWidget);
    expect(find.text('Diberikan secara resmi kepada:'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.textContaining('Pemrograman Web Dasar'), findsOneWidget);
    expect(find.textContaining('Verified by EduVia Partner'), findsOneWidget);
  });

  testWidgets('IncomeStatisticsScreen renders balance, growth indicator, chart and withdraw button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: IncomeStatisticsScreen(),
      ),
    );

    expect(find.text('Statistik Penjualan'), findsOneWidget);
    expect(find.textContaining('Tarik'), findsWidgets);
    expect(find.text('Saldo Aktif Tersedia'), findsOneWidget);
    expect(find.text('Rp 2.450.000'), findsOneWidget);
    expect(find.textContaining('12%'), findsOneWidget);
    expect(find.text('Grafik Minggu Ini'), findsOneWidget);
    expect(find.text('Sen'), findsOneWidget);
    expect(find.text('Sel'), findsOneWidget);
    expect(find.text('Kam'), findsOneWidget);
    expect(find.text('Sab'), findsOneWidget);
    expect(find.text('Tarik Saldo ke Rekening'), findsOneWidget);
  });

  testWidgets('IncomeHistoryScreen renders incoming transactions and amounts', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: IncomeHistoryScreen(),
      ),
    );

    expect(find.text('Transaksi Masuk'), findsOneWidget);
    expect(find.text('Budi — Web'), findsOneWidget);
    expect(find.text('03 Nov, 09:15'), findsOneWidget);
    expect(find.text('+Rp 199.000'), findsWidgets);
    expect(find.text('Ani — Python'), findsOneWidget);
  });

  testWidgets('WithdrawalHistoryScreen renders bank transfer record', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: WithdrawalHistoryScreen(),
      ),
    );

    expect(find.text('Riwayat Penarikan'), findsOneWidget);
    expect(find.text('Transfer ke Bank BCA'), findsOneWidget);
    expect(find.text('28 Okt 2026 • Berhasil'), findsOneWidget);
    expect(find.text('Rp 1.500.000'), findsOneWidget);
  });

  testWidgets('WithdrawBalanceScreen renders balance, amount input, bank selector, and submit button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: WithdrawBalanceScreen(),
      ),
    );

    expect(find.text('Setor Tunai'), findsOneWidget);
    expect(find.text('Saldo Tersedia'), findsOneWidget);
    expect(find.text('Rp 2.450.000'), findsOneWidget);
    expect(find.text('Nominal Penarikan (Rp)'), findsOneWidget);
    expect(find.text('1000000'), findsOneWidget);
    expect(find.text('Pilih Rekening Tujuan'), findsOneWidget);
    expect(find.text('Bank BCA — 1234****3456'), findsOneWidget);
    expect(find.text('+ Pilih Rekening Lain'), findsOneWidget);
    expect(find.text('Lanjut Konfirmasi'), findsOneWidget);
  });

  testWidgets('PayoutConfirmationScreen renders transfer amount, account details, admin fee, and submit button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PayoutConfirmationScreen(),
      ),
    );

    expect(find.text('Konfirmasi Penarikan'), findsOneWidget);
    expect(find.text('Jumlah Transfer:'), findsOneWidget);
    expect(find.text('Rp 1.000.000'), findsOneWidget);
    expect(find.text('Rekening:'), findsOneWidget);
    expect(find.text('BCA - 1234567890'), findsOneWidget);
    expect(find.text('Biaya Admin:'), findsOneWidget);
    expect(find.text('Gratis (Rp 0)'), findsOneWidget);
    expect(find.text('Tarik Dana Sekarang'), findsOneWidget);
  });

  testWidgets('PayoutSuccessScreen renders money illustration, success title, description, and return button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PayoutSuccessScreen(),
      ),
    );

    expect(find.text('Permintaan Terkirim!'), findsOneWidget);
    expect(find.textContaining('Dana Rp 1.000.000 sedang dikirimkan ke rekening BCA Bu Ananda'), findsOneWidget);
    expect(find.text('Kembali ke Statistik'), findsOneWidget);
  });

  testWidgets('InstructorProfileScreen renders header, initial, verified badge, and menu items', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: InstructorProfileScreen(),
      ),
    );

    expect(find.text('Profil Instruktur'), findsOneWidget);
    expect(find.text('PA'), findsOneWidget);
    expect(find.text('Bu Ananda'), findsOneWidget);
    expect(find.text('ananda.pengajar@eduvia.id'), findsOneWidget);
    expect(find.text('⭐ Pengajar Terverifikasi'), findsOneWidget);
    expect(find.text('Edit Profil'), findsOneWidget);
    expect(find.text('Daftar Rekening & E-Wallet'), findsOneWidget);
    expect(find.text('Ganti Password'), findsOneWidget);
    expect(find.text('Pusat Bantuan & FAQ'), findsOneWidget);
    expect(find.text('Fitur Tambahan (Dev)'), findsOneWidget);
    expect(find.text('Keluar Akun'), findsOneWidget);
  });

  testWidgets('EditProfileScreen renders avatar, change photo button, form fields and save button', (WidgetTester tester) async {
    AppState.instance.reset();
    AppState.instance.updateUserData('Bu Ananda, S.Kom.', 'ananda.pengajar@eduvia.id');

    await tester.pumpWidget(
      const MaterialApp(
        home: EditProfileScreen(),
      ),
    );

    expect(find.text('Edit Profil'), findsOneWidget);
    expect(find.text('PA'), findsOneWidget);
    expect(find.text('Ganti Foto Profil'), findsOneWidget);
    expect(find.text('Nama Tampilan'), findsOneWidget);
    expect(find.text('Bu Ananda, S.Kom.'), findsOneWidget);
    expect(find.text('Bio Singkat'), findsOneWidget);
    expect(find.textContaining('Senior Full-Stack Developer'), findsOneWidget);
    expect(find.text('Simpan Profil'), findsOneWidget);
  });

  testWidgets('BankWalletListScreen renders account cards (BCA, MANDIRI, GOPAY) and add button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: BankWalletListScreen(),
      ),
    );

    expect(find.text('Rekening Pencairan'), findsOneWidget);
    expect(find.text('BCA'), findsOneWidget);
    expect(find.text('1234 5678 9012'), findsOneWidget);
    expect(find.text('Utama • Bu Ananda'), findsOneWidget);
    expect(find.text('MANDIRI'), findsOneWidget);
    expect(find.text('9876 5432 1098'), findsOneWidget);
    expect(find.text('Sekunder • Bu Ananda'), findsOneWidget);
    expect(find.text('GOPAY'), findsOneWidget);
    expect(find.text('0812-3456-7890'), findsOneWidget);
    expect(find.text('E-Wallet • Bu Ananda'), findsOneWidget);
    expect(find.text('+ Tambah Rekening / E-Wallet'), findsOneWidget);
  });

  testWidgets('AddBankAccountScreen renders payment type, account number and owner fields with save button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AddBankAccountScreen(),
      ),
    );

    expect(find.text('Tambah Rekening Baru'), findsOneWidget);
    expect(find.text('Jenis Pembayaran'), findsOneWidget);
    expect(find.text('Bank Mandiri'), findsOneWidget);
    expect(find.text('Nomor Rekening / No HP'), findsOneWidget);
    expect(find.text('Nama Pemilik Akun'), findsOneWidget);
    expect(find.text('Simpan Rekening Baru'), findsOneWidget);
  });

  testWidgets('AccountVerifiedSuccessScreen renders credit card illustration, success title, and back button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AccountVerifiedSuccessScreen(),
      ),
    );

    expect(find.text('Rekening Terverifikasi!'), findsOneWidget);
    expect(find.textContaining('Rekening baru berhasil ditautkan'), findsOneWidget);
    expect(find.text('Kembali ke Daftar Rekening'), findsOneWidget);
  });

  testWidgets('ChangePasswordScreen renders old and new password fields and submit button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ChangePasswordScreen(),
      ),
    );

    expect(find.text('Ganti Password'), findsOneWidget);
    expect(find.text('Password Lama'), findsOneWidget);
    expect(find.text('Password Baru'), findsOneWidget);
    expect(find.text('Perbarui Password'), findsOneWidget);
  });

  testWidgets('HelpCenterScreen renders popular help topics and navigation items', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HelpCenterScreen(),
      ),
    );

    expect(find.text('Pusat Bantuan'), findsOneWidget);
    expect(find.text('Topik Bantuan Populer'), findsOneWidget);
    expect(find.text('Bagaimana cara mencairkan pendapatan?'), findsOneWidget);
    expect(find.text('Ketentuan format video & materi'), findsOneWidget);
    expect(find.text('Sistem penerbitan sertifikat siswa'), findsOneWidget);
  });

  testWidgets('HelpWithdrawalScreen renders withdrawal guide article and try button', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HelpWithdrawalScreen(),
      ),
    );

    expect(find.text('Bantuan: Tarik Saldo'), findsOneWidget);
    expect(find.text('Bagaimana Cara Mencairkan Saldo Pendapatan?'), findsOneWidget);
    expect(find.textContaining('Langkah 1:'), findsOneWidget);
    expect(find.textContaining('Langkah 2:'), findsOneWidget);
    expect(find.textContaining('Langkah 3:'), findsOneWidget);
    expect(find.text('Coba Tarik Saldo Sekarang'), findsOneWidget);
  });

  testWidgets('HelpVideoFormatScreen renders video specs article', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HelpVideoFormatScreen(),
      ),
    );

    expect(find.text('Bantuan: Video Modul'), findsOneWidget);
    expect(find.text('Ketentuan Format Video & Modul'), findsOneWidget);
    expect(find.textContaining('Format Video:'), findsOneWidget);
    expect(find.textContaining('Ukuran Maksimal:'), findsOneWidget);
    expect(find.textContaining('Dokumen Materi:'), findsOneWidget);
  });

  testWidgets('HelpCertificateScreen renders certificate policy article', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HelpCertificateScreen(),
      ),
    );

    expect(find.text('Bantuan: Sertifikat'), findsOneWidget);
    expect(find.text('Sistem Penerbitan Sertifikat Siswa'), findsOneWidget);
    expect(find.textContaining('100% video materi'), findsOneWidget);
    expect(find.textContaining('skor kuis minimal 75'), findsOneWidget);
  });

  testWidgets('showInDevModal renders development modal dialog', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () => showInDevModal(context),
              child: const Text('Open Modal'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Modal'));
    await tester.pumpAndSettle();

    expect(find.text('Tahap Pengembangan'), findsOneWidget);
    expect(find.textContaining('Fitur sedang dalam Tahap Pengembangan'), findsOneWidget);
    expect(find.text('Oke, Mengerti'), findsOneWidget);

    await tester.tap(find.text('Oke, Mengerti'));
    await tester.pumpAndSettle();
    expect(find.text('Tahap Pengembangan'), findsNothing);
  });

  testWidgets('AppState centralized reactive tests (user data & dynamic course management)', (WidgetTester tester) async {
    final state = AppState.instance;
    state.reset();

    expect(state.currentUserName, 'Bu Ananda');
    expect(state.currentUserEmail, 'ananda.pengajar@eduvia.id');
    expect(state.activeCourseCount, 2);

    state.updateUserData('Pak Hendra', 'hendra@eduvia.id');
    expect(state.currentUserName, 'Pak Hendra');
    expect(state.currentUserEmail, 'hendra@eduvia.id');

    final newCourse = Course(
      id: 'course-new',
      title: 'Full-Stack Flutter & Go',
      category: 'Mobile',
      status: 'Aktif',
      rating: 5.0,
      studentCount: 10,
      price: 'Rp299.000',
      thumbnailColor: const Color(0xFF6C52F0),
    );

    state.addCourse(newCourse);
    expect(state.activeCourseCount, 3);
    expect(state.courses.first.title, 'Full-Stack Flutter & Go');

    state.deleteCourse('course-new');
    expect(state.activeCourseCount, 2);
    expect(state.courses.any((c) => c.title == 'Full-Stack Flutter & Go'), isFalse);
  });

  testWidgets('LoginScreen updates AppState dynamically based on email', (WidgetTester tester) async {
    AppState.instance.reset();

    await tester.pumpWidget(
      MaterialApp(
        routes: {
          '/main': (context) => const SizedBox(),
        },
        home: const LoginScreen(
          initialEmail: 'hendra.dosen@gmail.com',
          initialPassword: 'password123',
        ),
      ),
    );

    await tester.tap(find.text('Masuk ke Dashboard'));
    await tester.pumpAndSettle();

    expect(AppState.instance.currentUserName, 'Pak Hendra');
    expect(AppState.instance.currentUserEmail, 'hendra.dosen@gmail.com');
  });

  testWidgets('DashboardScreen renders dynamic course count and courses from AppState', (WidgetTester tester) async {
    AppState.instance.reset();
    AppState.instance.updateUserData('Pak Budi', 'budi@eduvia.id');

    await tester.pumpWidget(
      const MaterialApp(
        home: DashboardScreen(),
      ),
    );

    expect(find.text('Selamat datang,'), findsOneWidget);
    expect(find.text('Pak Budi'), findsOneWidget);
    expect(find.text('2'), findsOneWidget); // Total kursus dinamis = 2
    expect(find.text('Pemrograman Web'), findsOneWidget);
    expect(find.text('Pemrograman Mobile'), findsOneWidget);
  });

  testWidgets('CourseDetailScreen updates dynamically when new modules are added via AppState', (WidgetTester tester) async {
    AppState.instance.reset();

    await tester.pumpWidget(
      MaterialApp(
        initialRoute: '/course_detail',
        routes: {
          '/course_detail': (context) => const CourseDetailScreen(),
        },
      ),
    );

    expect(find.text('Pemrograman Web'), findsOneWidget);
    expect(find.text('1'), findsNWidgets(2)); // 1 module initial
    expect(find.text('2 Kuis'), findsOneWidget);
    expect(find.text('5 Diskusi'), findsOneWidget);
    expect(find.text('Pengenalan HTML Dasar'), findsOneWidget);

    // Add module dynamically
    AppState.instance.addModuleToCourse(
      'course-1',
      const CourseModule(
        id: 'mod-2',
        title: 'CSS Flexbox & Grid',
        duration: '20 menit • Video HD',
        type: 'video',
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('2'), findsNWidgets(2)); // Stat count 2 & Module index 2
    expect(find.text('CSS Flexbox & Grid'), findsOneWidget);
  });

  testWidgets('AddVideoMaterialScreen adds module to AppState and returns', (WidgetTester tester) async {
    AppState.instance.reset();
    final initialCount = AppState.instance.courses.first.modules.length;

    await tester.pumpWidget(
      const MaterialApp(
        home: AddVideoMaterialScreen(courseTitle: 'Pemrograman Web'),
      ),
    );

    await tester.enterText(find.byType(TextFormField).first, 'CSS Grid Mastery');
    await tester.enterText(find.byType(TextFormField).last, '25 menit');
    await tester.tap(find.text('Simpan Video'));
    await tester.pumpAndSettle();

    expect(AppState.instance.courses.first.modules.length, initialCount + 1);
    expect(AppState.instance.courses.first.modules.last.title, 'CSS Grid Mastery');
  });

  testWidgets('AddPdfMaterialScreen adds pdf module to AppState and returns', (WidgetTester tester) async {
    AppState.instance.reset();
    final initialCount = AppState.instance.courses.first.modules.length;

    await tester.pumpWidget(
      const MaterialApp(
        home: AddPdfMaterialScreen(courseTitle: 'Pemrograman Web'),
      ),
    );

    await tester.enterText(find.byType(TextFormField).first, 'HTML5 Tags Cheat Sheet');
    await tester.tap(find.text('Simpan Dokumen'));
    await tester.pumpAndSettle();

    expect(AppState.instance.courses.first.modules.length, initialCount + 1);
    expect(AppState.instance.courses.first.modules.last.title, 'HTML5 Tags Cheat Sheet');
    expect(AppState.instance.courses.first.modules.last.type, 'pdf');
  });

  testWidgets('Delete course removes from AppState and notifies listeners', (WidgetTester tester) async {
    AppState.instance.reset();
    expect(AppState.instance.activeCourseCount, 2);

    AppState.instance.deleteCourse('course-1');
    expect(AppState.instance.activeCourseCount, 1);
    expect(AppState.instance.courses.first.title, 'Pemrograman Mobile');
  });

  testWidgets('AppState financial logic and withdraw mutation tests', (WidgetTester tester) async {
    final state = AppState.instance;
    state.reset();

    expect(state.currentBalance, 2450000.0);
    expect(AppState.formatRupiah(state.currentBalance), 'Rp 2.450.000');
    expect(state.withdrawalHistory.length, 1);
    expect(state.withdrawalHistory.first.title, 'Transfer ke Bank BCA');
    expect(state.withdrawalHistory.first.amount, 1500000.0);

    // Withdraw valid amount
    final success = state.withdraw(1000000.0, 'Bank BCA — 1234****3456');
    expect(success, true);
    expect(state.currentBalance, 1450000.0);
    expect(AppState.formatRupiah(state.currentBalance), 'Rp 1.450.000');
    expect(state.withdrawalHistory.length, 2);
    expect(state.withdrawalHistory.first.title, 'Transfer ke Bank BCA — 1234****3456');
    expect(state.withdrawalHistory.first.amount, 1000000.0);

    // Withdraw exceeding amount
    final overFail = state.withdraw(5000000.0, 'Bank BCA');
    expect(overFail, false);
    expect(state.currentBalance, 1450000.0);

    // Withdraw invalid zero or negative
    final zeroFail = state.withdraw(0.0, 'Bank BCA');
    expect(zeroFail, false);
  });

  testWidgets('Full withdrawal flow deducts balance and adds mutation to history screen', (WidgetTester tester) async {
    AppState.instance.reset();

    await tester.pumpWidget(
      const MaterialApp(
        home: WithdrawBalanceScreen(),
      ),
    );

    expect(find.text('Rp 2.450.000'), findsOneWidget);

    // Enter 1000000 and proceed
    await tester.enterText(find.byType(TextFormField), '1000000');
    await tester.tap(find.text('Lanjut Konfirmasi'));
    await tester.pumpAndSettle();

    // On PayoutConfirmationScreen
    expect(find.text('Konfirmasi Penarikan'), findsOneWidget);
    expect(find.text('Rp 1.000.000'), findsOneWidget);
    expect(find.text('BCA - 1234567890'), findsOneWidget);

    // Tap Tarik Dana Sekarang
    await tester.tap(find.text('Tarik Dana Sekarang'));
    await tester.pumpAndSettle();

    // Verify balance is deducted to 1.450.000
    expect(AppState.instance.currentBalance, 1450000.0);

    // Verify PayoutSuccessScreen
    expect(find.text('Permintaan Terkirim!'), findsOneWidget);

    // Pump WithdrawalHistoryScreen and verify the new transaction is top
    await tester.pumpWidget(
      const MaterialApp(
        key: ValueKey('withdrawal_history_test_app'),
        home: WithdrawalHistoryScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Transfer ke Bank BCA — 1234****3456'), findsOneWidget);
    expect(find.text('Rp 1.000.000'), findsOneWidget);
    expect(find.text('Transfer ke Bank BCA'), findsOneWidget);
    expect(find.text('Rp 1.500.000'), findsOneWidget);

    // Pump IncomeStatisticsScreen and verify it displays the updated balance Rp 1.450.000
    await tester.pumpWidget(
      const MaterialApp(
        key: ValueKey('income_stats_test_app'),
        home: IncomeStatisticsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Rp 1.450.000'), findsOneWidget);
  });

  testWidgets('YouTubeUrlHelper extracts IDs and AddVideoMaterialScreen supports paste and edit YouTube link', (WidgetTester tester) async {
    expect(YouTubeUrlHelper.extractVideoId('https://youtu.be/dQw4w9WgXcQ?t=5'), 'dQw4w9WgXcQ');
    expect(YouTubeUrlHelper.extractVideoId('https://www.youtube.com/watch?v=UB1O30fR-EE'), 'UB1O30fR-EE');
    expect(YouTubeUrlHelper.extractVideoId('https://www.youtube.com/shorts/1ukSR1GRtMU'), '1ukSR1GRtMU');
    expect(YouTubeUrlHelper.embedUrl('https://youtu.be/dQw4w9WgXcQ'), 'https://www.youtube.com/embed/dQw4w9WgXcQ?playsinline=1&rel=0');

    AppState.instance.reset();
    final initialLen = AppState.instance.courses.first.modules.length;

    await tester.pumpWidget(
      const MaterialApp(
        home: AddVideoMaterialScreen(courseTitle: 'Pemrograman Web'),
      ),
    );

    await tester.enterText(find.byType(TextFormField).first, 'Integrasi YouTube Materi');
    await tester.enterText(
      find.widgetWithText(TextField, 'Tempel link: https://youtu.be/...'),
      'https://youtu.be/dQw4w9WgXcQ',
    );
    await tester.pumpAndSettle();

    expect(find.text('ID YouTube: dQw4w9WgXcQ'), findsOneWidget);
    expect(find.text('▶ Cek Preview Video'), findsOneWidget);

    await tester.tap(find.text('Simpan Video'));
    await tester.pumpAndSettle();

    expect(AppState.instance.courses.first.modules.length, initialLen + 1);
    final created = AppState.instance.courses.first.modules.last;
    expect(created.title, 'Integrasi YouTube Materi');
    expect(created.fileUrl, 'https://www.youtube.com/watch?v=dQw4w9WgXcQ');

    // Edit existing module
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('edit_video_test_app'),
        home: AddVideoMaterialScreen(
          courseTitle: 'Pemrograman Web',
          initialModule: created,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Edit Video Materi'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Integrasi YouTube Revisi');
    await tester.enterText(
      find.widgetWithText(TextField, 'Tempel link: https://youtu.be/...'),
      'https://www.youtube.com/watch?v=UB1O30fR-EE',
    );
    await tester.tap(find.text('Simpan Video'));
    await tester.pumpAndSettle();

    expect(AppState.instance.courses.first.modules.last.title, 'Integrasi YouTube Revisi');
    expect(
      AppState.instance.courses.first.modules.last.fileUrl,
      'https://www.youtube.com/watch?v=UB1O30fR-EE',
    );
  });

  testWidgets('VideoPlayerPreviewScreen renders YouTube launch button safely and ScheduleScreen builds', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: VideoPlayerPreviewScreen(
          title: 'HTML Dasar',
          moduleTitle: 'Belajar HTML5',
          duration: '15 menit',
          videoUrl: 'https://youtu.be/dQw4w9WgXcQ',
        ),
      ),
    );

    expect(find.text('Buka Video di YouTube (dQw4w9WgXcQ)'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: ScheduleScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jadwal Mengajar Dosen'), findsOneWidget);
    expect(find.text('Mulai Kelas Live'), findsWidgets);
  });
}
