import 'package:flutter/material.dart';
import '../features/course/models/course_model.dart' as course_models;
import '../models/class_model.dart';
import '../models/lecturer_model.dart';
import '../models/wallet_model.dart';

class ClassroomRepository extends ChangeNotifier {
  static final ClassroomRepository instance = ClassroomRepository._internal();
  factory ClassroomRepository() => instance;
  ClassroomRepository._internal() {
    _initData();
  }

  late Lecturer lecturer;
  List<Classroom> classrooms = [];
  late WalletData wallet;
  List<WalletTransaction> transactions = [];

  void _initData() {
    lecturer = Lecturer.demoLecturers.first;

    wallet = WalletData(
      currentBalance: 2450000.0,
      monthlyIncome: 6200000.0,
      bankName: 'Bank Central Asia (BCA)',
      accountNumber: '8830192831',
      accountHolder: 'Dr. Ir. Ananda Putri',
    );

    transactions = [
      WalletTransaction(
        id: 'tx-01',
        title: 'Penarikan Dana ke BCA',
        type: 'tarik',
        amount: 1500000.0,
        date: '05 Nov 2026, 10:30 WIB',
        bankName: 'BCA',
        accountNumber: '8830192831',
        status: 'Berhasil',
      ),
      WalletTransaction(
        id: 'tx-02',
        title: 'Honor Kelas Pemrograman Mobile',
        type: 'masuk',
        amount: 1200000.0,
        date: '01 Nov 2026, 09:00 WIB',
        bankName: 'Sistem EduVia',
        accountNumber: 'INS-0921',
        status: 'Berhasil',
      ),
      WalletTransaction(
        id: 'tx-03',
        title: 'Insentif Koreksi Tugas Mandiri',
        type: 'masuk',
        amount: 750000.0,
        date: '28 Okt 2026, 16:45 WIB',
        bankName: 'Sistem EduVia',
        accountNumber: 'INS-0842',
        status: 'Berhasil',
      ),
      WalletTransaction(
        id: 'tx-04',
        title: 'Penarikan Dana ke Bank Mandiri',
        type: 'tarik',
        amount: 2000000.0,
        date: '25 Okt 2026, 13:15 WIB',
        bankName: 'Bank Mandiri',
        accountNumber: '1370019283741',
        status: 'Berhasil',
      ),
    ];

    final studentList1 = [
      Student(id: 's1', name: 'Rizky Ramadhan', nim: '2201082001', email: 'rizky.ramadhan@mhs.eduvia.ac.id', avatarText: 'RR', major: 'Teknik Informatika'),
      Student(id: 's2', name: 'Siti Nur Aisyah', nim: '2201082002', email: 'siti.aisyah@mhs.eduvia.ac.id', avatarText: 'SA', major: 'Teknik Informatika'),
      Student(id: 's3', name: 'Ahmad Fadhilah', nim: '2201082003', email: 'ahmad.fadhil@mhs.eduvia.ac.id', avatarText: 'AF', major: 'Teknik Informatika'),
      Student(id: 's4', name: 'Dewi Lestari', nim: '2201082004', email: 'dewi.lestari@mhs.eduvia.ac.id', avatarText: 'DL', major: 'Teknik Informatika'),
      Student(id: 's5', name: 'Budi Santoso', nim: '2201082005', email: 'budi.santoso@mhs.eduvia.ac.id', avatarText: 'BS', major: 'Teknik Informatika'),
      Student(id: 's6', name: 'Putri Maharani', nim: '2201082006', email: 'putri.m@mhs.eduvia.ac.id', avatarText: 'PM', major: 'Teknik Informatika'),
      Student(id: 's7', name: 'Fikri Haikal', nim: '2201082007', email: 'fikri.haikal@mhs.eduvia.ac.id', avatarText: 'FH', major: 'Teknik Informatika'),
      Student(id: 's8', name: 'Nadia Safitri', nim: '2201082008', email: 'nadia.safitri@mhs.eduvia.ac.id', avatarText: 'NS', major: 'Teknik Informatika'),
      Student(id: 's9', name: 'Kevin Pratama', nim: '2201082009', email: 'kevin.pratama@mhs.eduvia.ac.id', avatarText: 'KP', major: 'Teknik Informatika'),
      Student(id: 's10', name: 'Zahra Amelia', nim: '2201082010', email: 'zahra.amelia@mhs.eduvia.ac.id', avatarText: 'ZA', major: 'Teknik Informatika'),
    ];

    final tugasMobile1 = Assignment(
      id: 'asg-pm-1',
      classId: 'cls-1',
      className: 'Pemrograman Mobile (Flutter)',
      title: 'Tugas 1: Slicing UI Figma & Navigasi Mobile',
      description: 'Implementasikan antarmuka mobile Flutter sesuai desain Figma EduVia dengan palet ungu violet (#6C5CE7). Pastikan tampilan murni mobile view (portrait), responsif, dan terintegrasi dengan controller aktif.',
      type: 'Tugas',
      deadline: '10 November 2026, 23:59 WIB',
      maxPoints: 100,
      questions: [
        QuestionItem(
          id: 'q1',
          questionText: 'Jelaskan perbedaan mendasar antara StatelessWidget dan StatefulWidget dalam Flutter beserta contoh implementasinya!',
          type: 'essay',
          points: 50,
        ),
        QuestionItem(
          id: 'q2',
          questionText: 'Widget apa yang digunakan untuk mengatur tata letak bertumpuk dalam Flutter?',
          type: 'multiple_choice',
          options: ['Column', 'Row', 'Stack', 'ListView'],
          correctAnswerIndex: 2,
          points: 50,
        ),
      ],
      submissions: [
        Submission(
          id: 'sub-1',
          studentId: 's1',
          studentName: 'Rizky Ramadhan',
          studentNim: '2201082001',
          studentEmail: 'rizky.ramadhan@mhs.eduvia.ac.id',
          isSubmitted: true,
          submittedAt: '05 Nov 2026, 14:20 WIB',
          isLate: false,
          fileName: 'tugas1_flutter_rizky_2201082001.zip',
          answerText: 'Selamat siang Bapak/Ibu Dosen, berikut saya lampirkan source code project Flutter slicing EduVia. Kode telah diatur portrait-only dengan BottomNavigationBar dan StatefulWidget modular.',
          grade: 95,
          feedback: 'Sangat rapi, warna ungu violet sesuai desain Figma dan layout responsif di portrait smartphone.',
          isGraded: true,
        ),
        Submission(
          id: 'sub-2',
          studentId: 's2',
          studentName: 'Siti Nur Aisyah',
          studentNim: '2201082002',
          studentEmail: 'siti.aisyah@mhs.eduvia.ac.id',
          isSubmitted: true,
          submittedAt: '05 Nov 2026, 16:45 WIB',
          isLate: false,
          fileName: 'flutter_slicing_aisyah.zip',
          answerText: 'Tugas telah selesai dikerjakan sesuai petunjuk. Link repository GitHub: https://github.com/aisyah/eduvia_flutter',
          grade: 90,
          feedback: 'Bagus sekali, border radius kartu dan font sudah serasi.',
          isGraded: true,
        ),
        Submission(
          id: 'sub-3',
          studentId: 's3',
          studentName: 'Ahmad Fadhilah',
          studentNim: '2201082003',
          studentEmail: 'ahmad.fadhil@mhs.eduvia.ac.id',
          isSubmitted: true,
          submittedAt: '06 Nov 2026, 21:10 WIB',
          isLate: false,
          fileName: 'projek_tugas1_fadhil.zip',
          answerText: 'Jawaban Soal 1: StatelessWidget digunakan ketika widget bersifat immutable. Sedangkan StatefulWidget digunakan ketika widget memiliki state dinamis.',
          grade: null,
          feedback: null,
          isGraded: false,
        ),
        Submission(
          id: 'sub-4',
          studentId: 's4',
          studentName: 'Dewi Lestari',
          studentNim: '2201082004',
          studentEmail: 'dewi.lestari@mhs.eduvia.ac.id',
          isSubmitted: true,
          submittedAt: '07 Nov 2026, 08:15 WIB',
          isLate: false,
          fileName: 'tugas1_dewilestari.zip',
          answerText: 'Saya telah menyelesaikan implementasi UI EduVia Dosen lengkap dengan dialog tambah tugas dan grading modal.',
          grade: null,
          feedback: null,
          isGraded: false,
        ),
        Submission(
          id: 'sub-5',
          studentId: 's5',
          studentName: 'Budi Santoso',
          studentNim: '2201082005',
          studentEmail: 'budi.santoso@mhs.eduvia.ac.id',
          isSubmitted: false,
          submittedAt: null,
          grade: null,
          feedback: null,
          isGraded: false,
        ),
        Submission(
          id: 'sub-6',
          studentId: 's6',
          studentName: 'Putri Maharani',
          studentNim: '2201082006',
          studentEmail: 'putri.m@mhs.eduvia.ac.id',
          isSubmitted: false,
          submittedAt: null,
          grade: null,
          feedback: null,
          isGraded: false,
        ),
      ],
    );

    final kuisMobile1 = Assignment(
      id: 'asg-pm-2',
      classId: 'cls-1',
      className: 'Pemrograman Mobile (Flutter)',
      title: 'Kuis 1: Konsep Dasar Dart & Async Await',
      description: 'Kuis pemahaman dasar seputar synchronous vs asynchronous, Future, Stream, dan state management sederhana.',
      type: 'Kuis',
      deadline: '12 November 2026, 12:00 WIB',
      maxPoints: 100,
      questions: [
        QuestionItem(
          id: 'qk1',
          questionText: 'Tipe data apa yang digunakan untuk menangani nilai masa depan pada Dart?',
          type: 'multiple_choice',
          options: ['Dynamic', 'Future', 'Stream', 'Promise'],
          correctAnswerIndex: 1,
          points: 50,
        ),
      ],
      submissions: [
        Submission(
          id: 'sub-k1',
          studentId: 's1',
          studentName: 'Rizky Ramadhan',
          studentNim: '2201082001',
          studentEmail: 'rizky.ramadhan@mhs.eduvia.ac.id',
          isSubmitted: true,
          submittedAt: '06 Nov 2026, 10:15 WIB',
          answerText: 'Jawaban: Future.',
          grade: 95,
          feedback: 'Tepat sekali.',
          isGraded: true,
        ),
      ],
    );

    final materiMobile = [
      MaterialItem(
        id: 'mat-1',
        title: 'Modul 01: Pengantar Flutter & Ekosistem Dart',
        description: 'Membahas instalasi Flutter SDK, arsitektur engine, dan struktur direktori project.',
        type: 'PDF',
        dateAdded: '25 Okt 2026',
        fileUrl: 'modul_01_pengantar_flutter.pdf',
      ),
      MaterialItem(
        id: 'mat-2',
        title: 'Video Kuliah: Layouting & UI Design System',
        description: 'Rekaman sesi kelas sinkronus perancangan komponen UI Mobile portrait.',
        type: 'Video',
        dateAdded: '29 Okt 2026',
        fileUrl: 'https://youtube.com/watch?v=eduvia_lecture2',
      ),
      MaterialItem(
        id: 'mat-3',
        title: 'Slide Presentasi: State Management dengan setState',
        description: 'Paparan konsep reaktivitas widget dan lifecycle stateful widget.',
        type: 'Slide',
        dateAdded: '03 Nov 2026',
        fileUrl: 'slide_pertemuan_3_state.pptx',
      ),
    ];

    final forumMobile = [
      ForumPost(
        id: 'fp-1',
        authorName: 'Dr. Ir. Ananda Putri, M.Kom',
        authorRole: 'Dosen Pengampu',
        timeAgo: 'Kemarin, 09:15 WIB',
        content: 'Selamat pagi rekan-rekan mahasiswa. Mohon dipastikan pengerjaan Tugas 1 mengikuti spesifikasi Figma EduVia Mitra Pengajar ya. Bila ada kendala silakan tanyakan di forum ini.',
        likes: 12,
        isLiked: true,
        comments: [
          ForumComment(
            id: 'fc-1',
            authorName: 'Rizky Ramadhan',
            authorRole: 'Mahasiswa',
            timeAgo: 'Kemarin, 10:00 WIB',
            content: 'Izin bertanya Bu, untuk palet warna apakah diizinkan memakai ungu #6C5CE7 dengan aksen ungu muda?',
          ),
          ForumComment(
            id: 'fc-2',
            authorName: 'Dr. Ir. Ananda Putri, M.Kom',
            authorRole: 'Dosen Pengampu',
            timeAgo: 'Kemarin, 10:15 WIB',
            content: 'Tepat sekali Rizky, gunakan palet ungu #6C5CE7 agar selaras dengan desain Figma EduVia Mitra Pengajar.',
          ),
        ],
      ),
    ];

    classrooms = [
      Classroom(
        id: 'cls-1',
        name: 'Pemrograman Mobile (Flutter)',
        code: 'TI-MOB-4A',
        room: 'Lab Multimedia 2',
        schedule: 'Senin, 08:00 - 10:30 WIB',
        meetingUrl: 'https://meet.jit.si/EduVia-1-FlutterDemo01',
        semester: 'Semester Ganjil 2026/2027',
        studentCount: 38,
        description: 'Mata kuliah praktikum pengembangan aplikasi perangkat lunak bergerak berbasis framework Flutter dan bahasa Dart.',
        bannerColor: const Color(0xFF6C5CE7),
        bannerColorEnd: const Color(0xFF8C7AE6),
        icon: Icons.phone_android_rounded,
        assignments: [tugasMobile1, kuisMobile1],
        materials: materiMobile,
        forumPosts: forumMobile,
        students: studentList1,
      ),
      Classroom(
        id: 'cls-2',
        name: 'Basis Data & SQL Lanjutan',
        code: 'TI-BD-3B',
        room: 'Lab Komputasi 1',
        schedule: 'Selasa, 13:00 - 15:30 WIB',
        meetingUrl: 'https://meet.jit.si/EduVia-2-SqlDemo02',
        semester: 'Semester Ganjil 2026/2027',
        studentCount: 42,
        description: 'Perancangan basis data relasional tingkat lanjut, optimasi query, normalisasi hingga 3NF/BCNF, dan indexing.',
        bannerColor: const Color(0xFF5644D8),
        bannerColorEnd: const Color(0xFF7048E8),
        icon: Icons.storage_rounded,
        assignments: [
          Assignment(
            id: 'asg-bd-1',
            classId: 'cls-2',
            className: 'Basis Data & SQL Lanjutan',
            title: 'Tugas 1: ERD & Perancangan Skema Database',
            description: 'Buat diagram ERD untuk sistem rental mobil lengkap dengan kardinalitas relasi dan tabel normalisasi.',
            type: 'Tugas',
            deadline: '14 November 2026, 23:59 WIB',
            maxPoints: 100,
            submissions: [],
          ),
        ],
        materials: [],
        forumPosts: [],
        students: studentList1,
      ),
      Classroom(
        id: 'cls-3',
        name: 'Desain Antarmuka UI/UX Mobile',
        code: 'TI-UIX-5C',
        room: 'Ruang R.304 Teori',
        schedule: 'Rabu, 10:00 - 12:30 WIB',
        meetingUrl: 'https://meet.jit.si/EduVia-3-UiUxDemo03',
        semester: 'Semester Ganjil 2026/2027',
        studentCount: 35,
        description: 'Prinsip desain interaksi, pembuatan wireframe, moodboard, design system Figma, dan usability testing.',
        bannerColor: const Color(0xFF7048E8),
        bannerColorEnd: const Color(0xFF9B59B6),
        icon: Icons.palette_rounded,
        assignments: [
          Assignment(
            id: 'asg-ui-1',
            classId: 'cls-3',
            className: 'Desain Antarmuka UI/UX Mobile',
            title: 'Proyek Slicing Figma ke Flutter Prototype',
            description: 'Terapkan visual hierarki, spasi 8-point grid, serta interaksi mikro pada form input.',
            type: 'Tugas',
            deadline: '18 November 2026, 23:59 WIB',
            maxPoints: 100,
            submissions: [],
          ),
        ],
        materials: [],
        forumPosts: [],
        students: studentList1,
      ),
      Classroom(
        id: 'cls-4',
        name: 'Rekayasa Perangkat Lunak',
        code: 'TI-RPL-4D',
        room: 'Ruang R.201 Teori',
        schedule: 'Kamis, 08:00 - 10:30 WIB',
        meetingUrl: 'https://meet.jit.si/EduVia-4-RplDemo04',
        semester: 'Semester Ganjil 2026/2027',
        studentCount: 33,
        description: 'Metodologi Agile Scrum, pemodelan UML (Use Case, Sequence, Activity), dan arsitektur Clean Code.',
        bannerColor: const Color(0xFF4834D4),
        bannerColorEnd: const Color(0xFF686DE0),
        icon: Icons.architecture_rounded,
        assignments: [],
        materials: [],
        forumPosts: [],
        students: studentList1,
      ),
    ];
  }

  void setLecturer(Lecturer newLecturer) {
    lecturer = newLecturer;
    notifyListeners();
  }

  void reset() {
    _initData();
    notifyListeners();
  }

  /// Sinkronisasi seluruh state ClassroomRepository dari respons API Laravel 13.
  void syncFromBackend({
    required List<course_models.Course> apiCourses,
    required List<Map<String, dynamic>> apiSchedules,
    required List<Map<String, dynamic>> apiEnrollments,
    required List<Map<String, dynamic>> apiDiscussions,
    required double balance,
    required double monthlyIncome,
    required List<Map<String, dynamic>> apiBankAccounts,
    required List<Map<String, dynamic>> apiTransactions,
  }) {
    final primaryBank = apiBankAccounts.cast<Map<String, dynamic>?>().firstWhere(
          (b) => b?['is_primary'] == true,
          orElse: () => apiBankAccounts.isNotEmpty ? apiBankAccounts.first : null,
        );

    wallet = WalletData(
      currentBalance: balance,
      monthlyIncome: monthlyIncome,
      bankName: primaryBank?['bank_name']?.toString() ?? 'Belum ada rekening',
      accountNumber: primaryBank?['account_number']?.toString() ?? '-',
      accountHolder:
          primaryBank?['account_holder']?.toString() ?? lecturer.name,
    );

    transactions = apiTransactions.map((tx) {
      final rawType = tx['type']?.toString() ?? 'instructor_income';
      final isWithdraw = rawType == 'withdrawal';
      final rawStatus = (tx['status']?.toString() ?? 'pending').toLowerCase();
      final uiStatus = (rawStatus == 'paid' || rawStatus == 'success')
          ? 'Berhasil'
          : 'Diproses';
      final bankObj = tx['bank_account'] as Map?;
      return WalletTransaction(
        id: tx['id']?.toString() ?? tx['order_code']?.toString() ?? '',
        title: tx['description']?.toString() ??
            (isWithdraw ? 'Penarikan Dana' : 'Pendapatan Kelas'),
        type: isWithdraw ? 'tarik' : 'masuk',
        amount: (tx['amount'] as num?)?.toDouble() ?? 0.0,
        date: _formatDateLabel(tx['created_at']?.toString()),
        bankName: bankObj?['bank_name']?.toString() ?? 'Sistem EduVia',
        accountNumber: bankObj?['account_number']?.toString() ??
            (tx['order_code']?.toString() ?? '-'),
        status: uiStatus,
      );
    }).toList();

    final mappedClassrooms = apiCourses.map((course) {
      final cid = course.backendId;
      final courseSchedules = apiSchedules
          .where((s) => s['course_id'] == cid)
          .toList();
      final scheduleText = courseSchedules.isNotEmpty
          ? '${courseSchedules.first['day_of_week']}, ${courseSchedules.first['start_time']} - ${courseSchedules.first['end_time']}'
          : (course.scheduleSummary ?? 'Jadwal Fleksibel');

      final enrolledStudents = apiEnrollments
          .where((e) => e['course_id'] == cid)
          .map((e) {
            final st = e['student'] as Map?;
            final name = st?['name']?.toString() ?? 'Mahasiswa';
            final parts = name.trim().split(RegExp(r'\s+'));
            final initials = parts.length >= 2
                ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
                : (name.isNotEmpty ? name[0].toUpperCase() : 'M');
            return Student(
              id: st?['id']?.toString() ?? e['student_id']?.toString() ?? '',
              name: name,
              nim: st?['nip']?.toString() ?? '-',
              email: st?['email']?.toString() ?? '-',
              avatarText: initials,
              major: st?['department']?.toString() ?? 'Teknik Informatika',
            );
          })
          .toList();

      final posts = apiDiscussions
          .where((d) => d['course_id'] == cid)
          .map((d) {
            final usr = d['user'] as Map?;
            final rawComments = d['comments'];
            final comments = rawComments is List
                ? rawComments.whereType<Map>().map((c) {
                    final cu = c['user'] as Map?;
                    return ForumComment(
                      id: c['id']?.toString() ?? '',
                      authorName: cu?['name']?.toString() ?? 'Pengguna',
                      authorRole: cu?['role']?.toString() ?? 'Peserta',
                      timeAgo: _formatDateLabel(c['created_at']?.toString()),
                      content: c['body']?.toString() ?? '',
                    );
                  }).toList()
                : <ForumComment>[];
            return ForumPost(
              id: d['id']?.toString() ?? '',
              authorName: usr?['name']?.toString() ?? 'Mahasiswa',
              authorRole: usr?['role']?.toString() ?? 'Pelajar',
              timeAgo: d['module_info']?.toString() ??
                  _formatDateLabel(d['created_at']?.toString()),
              content: d['question_body']?.toString() ??
                  d['question_title']?.toString() ??
                  '',
              attachmentName: d['attachment_name']?.toString(),
              likes: (d['likes_count'] as num?)?.toInt() ?? 0,
              comments: comments,
            );
          })
          .toList();

      final materials = course.modules
          .map(
            (m) => MaterialItem(
              id: m.id,
              title: m.title,
              description: m.description ?? m.duration,
              type: m.type.toUpperCase() == 'PDF' ? 'PDF' : 'Video',
              dateAdded: 'Terbaru',
              fileUrl: m.fileUrl ?? '',
            ),
          )
          .toList();

      return Classroom(
        id: course.id,
        name: course.title,
        code: course.code ?? 'EDV-${course.id}',
        room: course.room ??
            (courseSchedules.isNotEmpty
                ? (courseSchedules.first['room']?.toString() ?? 'Online')
                : 'Online / Hybrid'),
        schedule: scheduleText,
        meetingUrl: courseSchedules.isNotEmpty
            ? courseSchedules.first['meeting_url']?.toString()
            : null,
        semester: course.semester ?? 'Semester Aktif',
        studentCount: course.studentCount > 0
            ? course.studentCount
            : enrolledStudents.length,
        description: course.description ?? '',
        bannerColor: course.thumbnailColor,
        bannerColorEnd: course.thumbnailColorEnd ?? course.thumbnailColor,
        icon: course.icon,
        forumPosts: posts,
        materials: materials,
        students: enrolledStudents,
      );
    }).toList();

    classrooms = mappedClassrooms;
    notifyListeners();
  }

  static String _formatDateLabel(String? iso) {
    if (iso == null || iso.isEmpty) return 'Terbaru';
    final parsed = DateTime.tryParse(iso)?.toLocal();
    if (parsed == null) return iso;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final h = parsed.hour.toString().padLeft(2, '0');
    final m = parsed.minute.toString().padLeft(2, '0');
    return '${parsed.day.toString().padLeft(2, '0')} ${months[parsed.month - 1]} ${parsed.year}, $h:$m';
  }

  void addClassroom(Classroom classroom) {
    classrooms.insert(0, classroom);
  }

  void addAssignment(String classId, Assignment assignment) {
    final idx = classrooms.indexWhere((c) => c.id == classId);
    if (idx != -1) {
      classrooms[idx].assignments.insert(0, assignment);
    }
  }

  void addMaterial(String classId, MaterialItem material) {
    final idx = classrooms.indexWhere((c) => c.id == classId);
    if (idx != -1) {
      classrooms[idx].materials.insert(0, material);
    }
  }

  void addForumPost(String classId, ForumPost post) {
    final idx = classrooms.indexWhere((c) => c.id == classId);
    if (idx != -1) {
      classrooms[idx].forumPosts.insert(0, post);
    }
  }

  void addForumComment(String classId, String postId, ForumComment comment) {
    final cls = classrooms.firstWhere((c) => c.id == classId);
    final post = cls.forumPosts.firstWhere((p) => p.id == postId);
    post.comments.add(comment);
  }

  void gradeSubmission(String classId, String assignmentId, String submissionId, int grade, String feedback) {
    final cls = classrooms.firstWhere((c) => c.id == classId);
    final asg = cls.assignments.firstWhere((a) => a.id == assignmentId);
    final sub = asg.submissions.firstWhere((s) => s.id == submissionId);
    sub.grade = grade;
    sub.feedback = feedback;
    sub.isGraded = true;
  }

  bool withdrawWallet(double amount, String bankName, String accountNumber) {
    if (amount <= 0 || amount > wallet.currentBalance) {
      return false;
    }
    wallet.currentBalance -= amount;
    final newTx = WalletTransaction(
      id: 'tx-${DateTime.now().millisecondsSinceEpoch}',
      title: 'Penarikan Dana ke $bankName',
      type: 'tarik',
      amount: amount,
      date: 'Hari ini, ${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')} WIB',
      bankName: bankName,
      accountNumber: accountNumber,
      status: 'Berhasil',
    );
    transactions.insert(0, newTx);
    return true;
  }

  List<Assignment> getAllAssignments() {
    final List<Assignment> list = [];
    for (var cls in classrooms) {
      list.addAll(cls.assignments);
    }
    return list;
  }
}

