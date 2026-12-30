import 'package:flutter/material.dart';

class CourseModule {
  final String id;
  final int? backendId;
  final String title;
  final String duration;
  final String type; // 'video' | 'pdf' | 'article' | 'quiz'
  final String? description;
  final String? fileUrl;
  final String? thumbnail;
  final int sortOrder;

  const CourseModule({
    required this.id,
    required this.title,
    required this.duration,
    this.type = 'video',
    this.backendId,
    this.description,
    this.fileUrl,
    this.thumbnail,
    this.sortOrder = 1,
  });

  CourseModule copyWith({
    String? id,
    int? backendId,
    String? title,
    String? duration,
    String? type,
    String? description,
    String? fileUrl,
    String? thumbnail,
    int? sortOrder,
  }) {
    return CourseModule(
      id: id ?? this.id,
      backendId: backendId ?? this.backendId,
      title: title ?? this.title,
      duration: duration ?? this.duration,
      type: type ?? this.type,
      description: description ?? this.description,
      fileUrl: fileUrl ?? this.fileUrl,
      thumbnail: thumbnail ?? this.thumbnail,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  factory CourseModule.fromApiJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final int? parsedId = rawId is int ? rawId : int.tryParse('$rawId');
    final type = (json['type']?.toString() ?? 'video').toLowerCase();
    final defaultDuration =
        type == 'pdf' ? 'Dokumen PDF • Siap Unduh' : 'Video HD';
    return CourseModule(
      id: parsedId != null ? 'mod-$parsedId' : (json['title']?.toString() ?? ''),
      backendId: parsedId,
      title: json['title']?.toString() ?? 'Modul Tanpa Judul',
      duration: (json['duration_label']?.toString().isNotEmpty ?? false)
          ? json['duration_label'].toString()
          : defaultDuration,
      type: type,
      description: json['description']?.toString(),
      fileUrl: json['file_url']?.toString(),
      thumbnail: json['thumbnail']?.toString(),
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 1,
    );
  }
}

class QuizModel {
  final String id;
  final int? backendId;
  final int? courseId;
  final String title;
  final String? description;
  final String type; // 'quiz' | 'assignment' | 'exam'
  final int maxPoints;
  final String? deadline;
  final int totalQuestions;
  final int completedStudents;
  final bool isCompleted;
  final List<Map<String, dynamic>> questions;

  const QuizModel({
    required this.id,
    required this.title,
    required this.totalQuestions,
    required this.completedStudents,
    this.isCompleted = true,
    this.backendId,
    this.courseId,
    this.description,
    this.type = 'quiz',
    this.maxPoints = 100,
    this.deadline,
    this.questions = const [],
  });

  factory QuizModel.fromApiJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final int? parsedId = rawId is int ? rawId : int.tryParse('$rawId');
    final rawQuestions = json['questions'];
    final parsedQuestions = rawQuestions is List
        ? rawQuestions
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList()
        : const <Map<String, dynamic>>[];

    final qCount =
        (json['questions_count'] as num?)?.toInt() ?? parsedQuestions.length;
    final subCount = (json['submissions_count'] as num?)?.toInt() ?? 0;

    return QuizModel(
      id: parsedId != null ? 'asg-$parsedId' : (json['title']?.toString() ?? ''),
      backendId: parsedId,
      courseId: (json['course_id'] as num?)?.toInt(),
      title: json['title']?.toString() ?? 'Kuis',
      description: json['description']?.toString(),
      type: json['type']?.toString() ?? 'quiz',
      maxPoints: (json['max_points'] as num?)?.toInt() ?? 100,
      deadline: json['deadline']?.toString(),
      totalQuestions: qCount,
      completedStudents: subCount,
      isCompleted: subCount > 0,
      questions: parsedQuestions,
    );
  }
}

class DiscussionModel {
  final String id;
  final int? backendId;
  final int? courseId;
  final String studentName;
  final String studentInitial;
  final String moduleInfo;
  final String questionTitle;
  final String questionBody;
  final bool isAnswered;
  final String? officialAnswer;
  final int likesCount;
  final List<Map<String, dynamic>> comments;

  const DiscussionModel({
    required this.id,
    required this.studentName,
    required this.studentInitial,
    required this.moduleInfo,
    required this.questionTitle,
    required this.questionBody,
    this.isAnswered = false,
    this.officialAnswer,
    this.backendId,
    this.courseId,
    this.likesCount = 0,
    this.comments = const [],
  });

  factory DiscussionModel.fromApiJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final int? parsedId = rawId is int ? rawId : int.tryParse('$rawId');
    final userObj = json['user'] as Map?;
    final name = userObj?['name']?.toString() ?? 'Mahasiswa';
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'M';
    final rawComments = json['comments'];
    final parsedComments = rawComments is List
        ? rawComments
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList()
        : const <Map<String, dynamic>>[];

    return DiscussionModel(
      id: parsedId != null ? 'disc-$parsedId' : (json['question_title']?.toString() ?? ''),
      backendId: parsedId,
      courseId: (json['course_id'] as num?)?.toInt(),
      studentName: name,
      studentInitial: initial,
      moduleInfo: json['module_info']?.toString() ?? 'Forum Kelas',
      questionTitle: json['question_title']?.toString() ?? 'Pertanyaan Forum',
      questionBody: json['question_body']?.toString() ?? '',
      isAnswered: json['is_answered'] == true,
      officialAnswer: json['official_answer']?.toString(),
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
      comments: parsedComments,
    );
  }
}

class Course {
  final String id;
  final int? backendId;
  final int? categoryId;
  final String? code;
  final String? description;
  final String title;
  final String category; // 'Web', 'Mobile', 'UI/UX', 'Python'
  final String status; // 'Aktif', 'Draft', 'Arsip'
  final double rating;
  final int studentCount;
  final Color thumbnailColor;
  final Color? thumbnailColorEnd;
  final IconData icon;
  final String? note; // e.g. "Perlu upload video"
  final String? price;
  final double? rawPrice;
  final bool hasPlayIcon;
  final String? semester;
  final String? room;
  final String? scheduleSummary;
  final String? locationName;
  final double? latitude;
  final double? longitude;
  final int? modulesCount;
  final int? assignmentsCount;
  final int? discussionsCount;
  final List<CourseModule> modules;
  final List<QuizModel> quizzes;
  final List<DiscussionModel> discussions;

  Course({
    required this.id,
    required this.title,
    required this.category,
    required this.status,
    required this.rating,
    required this.studentCount,
    required this.thumbnailColor,
    this.thumbnailColorEnd,
    this.icon = Icons.code_rounded,
    this.note,
    this.price = 'Rp199.000',
    this.rawPrice,
    this.hasPlayIcon = true,
    this.backendId,
    this.categoryId,
    this.code,
    this.description,
    this.semester,
    this.room,
    this.scheduleSummary,
    this.locationName,
    this.latitude,
    this.longitude,
    this.modulesCount,
    this.assignmentsCount,
    this.discussionsCount,
    List<CourseModule>? modules,
    List<QuizModel>? quizzes,
    List<DiscussionModel>? discussions,
  })  : modules = modules != null ? List.from(modules) : [],
        quizzes = quizzes != null ? List.from(quizzes) : [],
        discussions = discussions != null ? List.from(discussions) : [];

  bool get isDraft => status == 'Draft';
  bool get isActive => status == 'Aktif';

  factory Course.fromApiJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final int? parsedId = rawId is int ? rawId : int.tryParse('$rawId');
    final categoryObj = json['category'] as Map?;
    final categoryName = categoryObj?['name']?.toString() ?? 'Pemrograman';
    final rawStatus = (json['status']?.toString() ?? 'active').toLowerCase();
    final uiStatus = switch (rawStatus) {
      'draft' => 'Draft',
      'archived' => 'Arsip',
      _ => 'Aktif',
    };
    final numPrice = (json['price'] as num?)?.toDouble() ?? 0;
    final formattedPrice = _formatCompactRupiah(numPrice);

    final rawModules = json['modules'];
    final parsedModules = rawModules is List
        ? rawModules
            .whereType<Map>()
            .map((m) => CourseModule.fromApiJson(Map<String, dynamic>.from(m)))
            .toList()
        : <CourseModule>[];

    final colorStart = _parseHexColor(
      json['thumbnail_color']?.toString(),
      const Color(0xFF6C52F0),
    );
    final colorEnd = _parseHexColor(
      json['thumbnail_color_end']?.toString(),
      const Color(0xFF8C76FF),
    );

    return Course(
      id: parsedId != null ? '$parsedId' : (json['code']?.toString() ?? 'course'),
      backendId: parsedId,
      categoryId: (json['category_id'] as num?)?.toInt() ??
          (categoryObj?['id'] as num?)?.toInt(),
      code: json['code']?.toString(),
      description: json['description']?.toString(),
      title: json['title']?.toString() ?? 'Kelas Tanpa Judul',
      category: categoryName,
      status: uiStatus,
      rating: (json['rating_avg'] as num?)?.toDouble() ?? 0.0,
      studentCount: (json['enrollments_count'] as num?)?.toInt() ?? 0,
      thumbnailColor: colorStart,
      thumbnailColorEnd: colorEnd,
      icon: _iconForCategory(categoryName),
      note: uiStatus == 'Draft' ? 'Perlu dilengkapi & publikasi' : null,
      price: formattedPrice,
      rawPrice: numPrice,
      hasPlayIcon: uiStatus == 'Aktif',
      semester: json['semester']?.toString(),
      room: json['room']?.toString(),
      scheduleSummary: json['schedule_summary']?.toString(),
      locationName: json['location_name']?.toString(),
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      modulesCount: (json['modules_count'] as num?)?.toInt() ?? parsedModules.length,
      assignmentsCount: (json['assignments_count'] as num?)?.toInt(),
      discussionsCount: (json['discussions_count'] as num?)?.toInt(),
      modules: parsedModules,
    );
  }

  static String _formatCompactRupiah(num amount) {
    final int val = amount.round();
    final str = val.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return 'Rp$str';
  }

  static Color _parseHexColor(String? hex, Color fallback) {
    if (hex == null || hex.trim().isEmpty) return fallback;
    final clean = hex.trim().replaceFirst('#', '');
    if (clean.length == 6) {
      final parsed = int.tryParse('FF$clean', radix: 16);
      if (parsed != null) return Color(parsed);
    } else if (clean.length == 8) {
      final parsed = int.tryParse(clean, radix: 16);
      if (parsed != null) return Color(parsed);
    }
    return fallback;
  }

  static IconData _iconForCategory(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('web')) return Icons.language_rounded;
    if (lower.contains('mobile') || lower.contains('flutter')) {
      return Icons.phone_android_rounded;
    }
    if (lower.contains('ui') || lower.contains('desain')) {
      return Icons.palette_outlined;
    }
    if (lower.contains('python')) return Icons.terminal_rounded;
    if (lower.contains('data') || lower.contains('basis')) {
      return Icons.storage_rounded;
    }
    return Icons.code_rounded;
  }

  Course copyWith({
    String? id,
    int? backendId,
    int? categoryId,
    String? code,
    String? description,
    String? title,
    String? category,
    String? status,
    double? rating,
    int? studentCount,
    Color? thumbnailColor,
    Color? thumbnailColorEnd,
    IconData? icon,
    String? note,
    String? price,
    double? rawPrice,
    bool? hasPlayIcon,
    String? semester,
    String? room,
    String? scheduleSummary,
    String? locationName,
    double? latitude,
    double? longitude,
    int? modulesCount,
    int? assignmentsCount,
    int? discussionsCount,
    List<CourseModule>? modules,
    List<QuizModel>? quizzes,
    List<DiscussionModel>? discussions,
  }) {
    return Course(
      id: id ?? this.id,
      backendId: backendId ?? this.backendId,
      categoryId: categoryId ?? this.categoryId,
      code: code ?? this.code,
      description: description ?? this.description,
      title: title ?? this.title,
      category: category ?? this.category,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      studentCount: studentCount ?? this.studentCount,
      thumbnailColor: thumbnailColor ?? this.thumbnailColor,
      thumbnailColorEnd: thumbnailColorEnd ?? this.thumbnailColorEnd,
      icon: icon ?? this.icon,
      note: note ?? this.note,
      price: price ?? this.price,
      rawPrice: rawPrice ?? this.rawPrice,
      hasPlayIcon: hasPlayIcon ?? this.hasPlayIcon,
      semester: semester ?? this.semester,
      room: room ?? this.room,
      scheduleSummary: scheduleSummary ?? this.scheduleSummary,
      locationName: locationName ?? this.locationName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      modulesCount: modulesCount ?? this.modulesCount,
      assignmentsCount: assignmentsCount ?? this.assignmentsCount,
      discussionsCount: discussionsCount ?? this.discussionsCount,
      modules: modules != null ? List.from(modules) : List.from(this.modules),
      quizzes: quizzes != null ? List.from(quizzes) : List.from(this.quizzes),
      discussions: discussions != null ? List.from(discussions) : List.from(this.discussions),
    );
  }

  static List<CourseModule> get defaultWebModules => [
        const CourseModule(
          id: 'mod-1',
          title: 'Pengenalan HTML Dasar',
          duration: '15 menit • Video HD',
          type: 'video',
        ),
      ];

  static List<QuizModel> get defaultWebQuizzes => [
        const QuizModel(
          id: 'quiz-1',
          title: 'Kuis 1: HTML Dasar',
          totalQuestions: 10,
          completedStudents: 95,
          isCompleted: true,
        ),
        const QuizModel(
          id: 'quiz-2',
          title: 'Kuis 2: CSS Layout & Flexbox',
          totalQuestions: 10,
          completedStudents: 80,
          isCompleted: true,
        ),
      ];

  static List<DiscussionModel> get defaultWebDiscussions => [
        const DiscussionModel(
          id: 'disc-1',
          studentName: 'Rian Pratama',
          studentInitial: 'R',
          moduleInfo: 'Modul 3 • 1 jam lalu',
          questionTitle: 'Bagaimana cara menaruh elemen di tengah?',
          questionBody:
              'Pak, saya coba justify-content center tapi elemennya tetap di kiri. Kenapa ya?',
          isAnswered: false,
        ),
        const DiscussionModel(
          id: 'disc-2',
          studentName: 'Siti Rahma',
          studentInitial: 'S',
          moduleInfo: 'Modul 2 • 3 jam lalu',
          questionTitle: 'Perbedaan padding dan margin',
          questionBody:
              'Bisa tolong jelaskan perbedaan konsep box model padding vs margin secara visual?',
          isAnswered: true,
          officialAnswer:
              'Padding adalah jarak di dalam border elemen, sedangkan margin adalah jarak di luar border antar elemen.',
        ),
        const DiscussionModel(
          id: 'disc-3',
          studentName: 'Budi Santoso',
          studentInitial: 'B',
          moduleInfo: 'Modul 1 • 5 jam lalu',
          questionTitle: 'Tag semantik HTML5 vs div biasa',
          questionBody:
              'Apakah semua tag div sebaiknya diganti menjadi tag semantic seperti section atau article?',
          isAnswered: true,
          officialAnswer:
              'Gunakan semantic tag jika memiliki makna konten spesifik, dan tetap gunakan div untuk pembungkus murni/styling.',
        ),
        const DiscussionModel(
          id: 'disc-4',
          studentName: 'Dina Wulandari',
          studentInitial: 'D',
          moduleInfo: 'Modul 4 • 1 hari lalu',
          questionTitle: 'Responsive design dengan viewport meta tag',
          questionBody:
              'Kenapa tampilan mobile saya jadi mengecil dan tidak responsif saat dibuka di layar hp?',
          isAnswered: false,
        ),
        const DiscussionModel(
          id: 'disc-5',
          studentName: 'Eko Prasetyo',
          studentInitial: 'E',
          moduleInfo: 'Modul 5 • 2 hari lalu',
          questionTitle: 'CSS Grid vs CSS Flexbox kapan digunakan?',
          questionBody:
              'Kapan sebaiknya pakai Grid daripada Flexbox dalam pembuatan layout web kompleks?',
          isAnswered: true,
          officialAnswer:
              'Gunakan Flexbox untuk tata letak satu dimensi (baris atau kolom), dan Grid untuk tata letak dua dimensi (baris dan kolom).',
        ),
      ];

  static List<Course> get initialDummyCourses => [
        Course(
          id: 'course-1',
          title: 'Pemrograman Web',
          category: 'Web',
          status: 'Aktif',
          rating: 4.8,
          studentCount: 120,
          price: 'Rp199.000',
          thumbnailColor: const Color(0xFF6C52F0),
          thumbnailColorEnd: const Color(0xFF8C76FF),
          icon: Icons.language_rounded,
          modules: defaultWebModules,
          quizzes: defaultWebQuizzes,
          discussions: defaultWebDiscussions,
        ),
        Course(
          id: 'course-2',
          title: 'Pemrograman Mobile',
          category: 'Mobile',
          status: 'Aktif',
          rating: 4.7,
          studentCount: 85,
          price: 'Rp199.000',
          thumbnailColor: const Color(0xFF6C52F0),
          thumbnailColorEnd: const Color(0xFF8C76FF),
          icon: Icons.phone_android_rounded,
          modules: [
            const CourseModule(
              id: 'mod-m1',
              title: 'Pengenalan Flutter & Dart',
              duration: '20 menit • Video HD',
              type: 'video',
            ),
          ],
          quizzes: [
            const QuizModel(
              id: 'quiz-m1',
              title: 'Kuis 1: Dart Dasar',
              totalQuestions: 10,
              completedStudents: 70,
              isCompleted: true,
            ),
          ],
          discussions: [
            const DiscussionModel(
              id: 'disc-m1',
              studentName: 'Ahmad Faiz',
              studentInitial: 'A',
              moduleInfo: 'Modul 1 • 2 jam lalu',
              questionTitle: 'Stateless vs Stateful Widget',
              questionBody: 'Kapan harus menggunakan StatefulWidget dibanding StatelessWidget?',
              isAnswered: true,
              officialAnswer:
                  'Gunakan StatefulWidget saat widget perlu mempertahankan dan mengubah statusnya secara dinamis.',
            ),
          ],
        ),
        Course(
          id: 'course-3',
          title: 'Desain UI/UX Dasar',
          category: 'UI/UX',
          status: 'Draft',
          rating: 0.0,
          studentCount: 0,
          price: 'Rp149.000',
          thumbnailColor: const Color(0xFF56CC9D),
          thumbnailColorEnd: const Color(0xFF6EDCBA),
          icon: Icons.palette_outlined,
          note: 'Perlu upload video',
        ),
        Course(
          id: 'course-4',
          title: 'Pemrograman Python',
          category: 'Python',
          status: 'Aktif',
          rating: 4.9,
          studentCount: 200,
          price: 'Rp199.000',
          thumbnailColor: const Color(0xFFFF9F43),
          thumbnailColorEnd: const Color(0xFFFFB976),
          icon: Icons.terminal_rounded,
        ),
      ];
}
