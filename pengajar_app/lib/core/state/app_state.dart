import 'package:flutter/material.dart';
import '../../data/dummy_repository.dart';
import '../../features/course/models/course_model.dart';
import '../../models/lecturer_model.dart';
import '../../models/schedule_model.dart';
import '../../services/course_api_service.dart';
import '../../services/learning_api_service.dart';
import '../../services/profile_api_service.dart';
import '../../services/wallet_api_service.dart';

class WithdrawalItem {
  final int? id;
  final String title;
  final String date;
  final double amount;
  final String status;
  final String? orderCode;

  const WithdrawalItem({
    this.id,
    required this.title,
    required this.date,
    required this.amount,
    this.status = 'Berhasil',
    this.orderCode,
  });
}

/// State Management Terpusat EduVia Mitra Pengajar (Terhubung Laravel 13 REST API)
class AppState extends ChangeNotifier {
  static final AppState _instance = AppState._internal();
  static AppState get instance => _instance;
  factory AppState() => _instance;

  AppState._internal() {
    _initDefaultCourses();
    _initDefaultFinances();
  }

  // ==========================================
  // Properti User & Sesi Autentikasi
  // ==========================================
  int? currentUserId;
  String selectedRole = 'instructor';
  String currentUserRole = 'instructor';
  String currentUserName = 'Bu Ananda';
  String currentUserEmail = 'ananda.pengajar@eduvia.id';
  String? currentUserAvatarUrl;
  String currentUserBio =
      'Senior Full-Stack Developer dengan 10+ tahun pengalaman.';
  String currentUserPhone = '+62 812-3456-7890';
  String currentUserUniversity = 'Universitas Eduvia Indonesia';
  String currentUserDepartment = 'Program Studi S1 Teknik Informatika';
  bool isAuthenticated = false;

  // Loading & Error Flags
  bool isLoadingDashboard = false;
  bool isLoadingCourses = false;
  bool isLoadingSchedules = false;
  bool isLoadingWallet = false;
  bool isLoadingNotifications = false;
  bool isLoadingMessages = false;
  bool isLoadingStudents = false;
  bool isLoadingDiscussions = false;
  String? lastApiError;

  // Data Terhidrasi dari Backend
  Map<String, dynamic> dashboardSummary = {};
  List<Map<String, dynamic>> categories = [];
  List<Map<String, dynamic>> schedules = [];
  List<ScheduleModel> get scheduleModels =>
      schedules.map(ScheduleModel.fromApiJson).toList();
  List<Map<String, dynamic>> bankAccounts = [];
  List<Map<String, dynamic>> incomeTransactions = [];
  List<Map<String, dynamic>> allTransactions = [];
  List<Map<String, dynamic>> notificationItems = [];
  int unreadNotificationCount = 0;
  List<Map<String, dynamic>> chatConversations = [];
  List<Map<String, dynamic>> enrollments = [];
  List<Map<String, dynamic>> discussions = [];

  void setSelectedRole(String role) {
    selectedRole = role;
    notifyListeners();
  }

  void updateUserData(String name, String email, {String? bio}) {
    currentUserName = name;
    currentUserEmail = email;
    if (bio != null) {
      currentUserBio = bio;
    }
    notifyListeners();
  }

  void syncAuthenticatedUser(
    Map<String, dynamic> userData, {
    Map<String, dynamic>? walletData,
  }) {
    currentUserId = userData['id'] as int?;
    currentUserName = (userData['name'] as String?)?.isNotEmpty == true
        ? userData['name'] as String
        : currentUserName;
    currentUserEmail = (userData['email'] as String?)?.isNotEmpty == true
        ? userData['email'] as String
        : currentUserEmail;
    currentUserAvatarUrl = userData['avatar_url'] as String?;
    if (userData['bio'] is String && (userData['bio'] as String).isNotEmpty) {
      currentUserBio = userData['bio'] as String;
    }
    if (userData['phone'] is String &&
        (userData['phone'] as String).isNotEmpty) {
      currentUserPhone = userData['phone'] as String;
    }
    if (userData['university'] is String &&
        (userData['university'] as String).isNotEmpty) {
      currentUserUniversity = userData['university'] as String;
    }
    if (userData['department'] is String &&
        (userData['department'] as String).isNotEmpty) {
      currentUserDepartment = userData['department'] as String;
    }
    final roleObj = userData['role'];
    if (roleObj is Map<String, dynamic> && roleObj['name'] is String) {
      currentUserRole = roleObj['name'] as String;
      selectedRole = currentUserRole;
    } else if (roleObj is String && roleObj.isNotEmpty) {
      currentUserRole = roleObj;
      selectedRole = currentUserRole;
    }
    if (walletData != null && walletData['balance'] != null) {
      final parsedBalance = double.tryParse(walletData['balance'].toString());
      if (parsedBalance != null) {
        currentBalance = parsedBalance;
      }
      final parsedMonthly =
          double.tryParse('${walletData['monthly_income'] ?? 0}');
      if (parsedMonthly != null) {
        monthlyIncome = parsedMonthly;
      }
    }
    isAuthenticated = true;
    notifyListeners();
  }

  void clearAuthSession() {
    currentUserId = null;
    isAuthenticated = false;
    reset();
  }

  String get userInitials {
    if (currentUserName == 'Bu Ananda' ||
        currentUserName == 'Bu Ananda, S.Kom.') {
      return 'PA';
    }
    final parts = currentUserName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'PA';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  // ==========================================
  // Properti Keuangan & Penarikan Dana
  // ==========================================
  double currentBalance = 2450000.0;
  double monthlyIncome = 6200000.0;
  late List<WithdrawalItem> withdrawalHistory;

  void _initDefaultFinances() {
    currentBalance = 2450000.0;
    monthlyIncome = 6200000.0;
    withdrawalHistory = [
      const WithdrawalItem(
        title: 'Transfer ke Bank BCA',
        date: '28 Okt 2026 • Berhasil',
        amount: 1500000.0,
      ),
    ];
    bankAccounts = [];
    incomeTransactions = [];
    allTransactions = [];
  }

  /// Format Rupiah Indonesia (contoh: 2450000 -> "Rp 2.450.000")
  static String formatRupiah(num amount) {
    final int val = amount.round();
    final str = val.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return 'Rp $str';
  }

  static String formatDateLabel(String? iso) {
    if (iso == null || iso.isEmpty) return 'Terbaru';
    final parsed = DateTime.tryParse(iso)?.toLocal();
    if (parsed == null) return iso;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final h = parsed.hour.toString().padLeft(2, '0');
    final m = parsed.minute.toString().padLeft(2, '0');
    return '${parsed.day.toString().padLeft(2, '0')} ${months[parsed.month - 1]} ${parsed.year}, $h:$m';
  }

  /// Eksekusi penarikan dana lokal (digunakan pada mode offline/widget test).
  bool withdraw(double amount, String destinationAccount) {
    if (amount > 0 && amount <= currentBalance) {
      currentBalance -= amount;
      withdrawalHistory.insert(
        0,
        WithdrawalItem(
          title: 'Transfer ke $destinationAccount',
          date: 'Hari ini • Berhasil',
          amount: amount,
        ),
      );
      notifyListeners();
      return true;
    }
    return false;
  }

  // ==========================================
  // Properti List Kursus
  // ==========================================
  late List<Course> courses;

  void _initDefaultCourses() {
    courses = [
      Course(
        id: 'course-1',
        title: 'Pemrograman Web',
        category: 'Web',
        status: 'Aktif',
        rating: 4.8,
        studentCount: 120,
        price: 'Rp199.000',
        rawPrice: 199000,
        thumbnailColor: const Color(0xFF6C52F0),
        thumbnailColorEnd: const Color(0xFF8C76FF),
        icon: Icons.language_rounded,
        hasPlayIcon: true,
        modules: Course.defaultWebModules,
        quizzes: Course.defaultWebQuizzes,
        discussions: Course.defaultWebDiscussions,
      ),
      Course(
        id: 'course-2',
        title: 'Pemrograman Mobile',
        category: 'Mobile',
        status: 'Aktif',
        rating: 4.7,
        studentCount: 85,
        price: 'Rp199.000',
        rawPrice: 199000,
        thumbnailColor: const Color(0xFF6C52F0),
        thumbnailColorEnd: const Color(0xFF8C76FF),
        icon: Icons.phone_android_rounded,
        hasPlayIcon: true,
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
            questionBody:
                'Kapan harus menggunakan StatefulWidget dibanding StatelessWidget?',
            isAnswered: true,
            officialAnswer:
                'Gunakan StatefulWidget saat widget perlu mempertahankan dan mengubah statusnya secara dinamis.',
          ),
        ],
      ),
    ];
  }

  /// Tambah kursus baru ke urutan paling atas
  void addCourse(Course newCourse) {
    courses.insert(0, newCourse);
    notifyListeners();
  }

  /// Tambah modul baru ke kursus tertentu berdasarkan ID atau Judul Kursus
  void addModuleToCourse(String courseIdOrTitle, CourseModule module) {
    final index = courses.indexWhere(
      (c) =>
          c.id == courseIdOrTitle ||
          c.title.toLowerCase() == courseIdOrTitle.toLowerCase(),
    );
    if (index != -1) {
      courses[index].modules.add(module);
      notifyListeners();
    } else if (courses.isNotEmpty) {
      courses.first.modules.add(module);
      notifyListeners();
    }
  }

  /// Perbarui modul lokal pada kursus
  void updateModuleInCourse(String courseIdOrTitle, CourseModule updatedModule) {
    final cIdx = courses.indexWhere(
      (c) =>
          c.id == courseIdOrTitle ||
          '${c.backendId}' == courseIdOrTitle ||
          c.title.toLowerCase() == courseIdOrTitle.toLowerCase(),
    );
    if (cIdx == -1) return;
    final mIdx = courses[cIdx].modules.indexWhere(
          (m) =>
              m.id == updatedModule.id ||
              (updatedModule.backendId != null &&
                  m.backendId == updatedModule.backendId),
        );
    if (mIdx != -1) {
      courses[cIdx].modules[mIdx] = updatedModule;
      notifyListeners();
    }
  }

  /// Hapus modul lokal dari kursus
  void removeModuleFromCourse(String courseIdOrTitle, CourseModule module) {
    final cIdx = courses.indexWhere(
      (c) =>
          c.id == courseIdOrTitle ||
          '${c.backendId}' == courseIdOrTitle ||
          c.title.toLowerCase() == courseIdOrTitle.toLowerCase(),
    );
    if (cIdx == -1) return;
    courses[cIdx].modules.removeWhere(
          (m) =>
              m.id == module.id ||
              (module.backendId != null && m.backendId == module.backendId),
        );
    notifyListeners();
  }

  /// Cari kursus berdasarkan ID atau Judul
  Course? getCourse(String idOrTitle) {
    try {
      return courses.firstWhere(
        (c) =>
            c.id == idOrTitle ||
            '${c.backendId}' == idOrTitle ||
            c.title.toLowerCase() == idOrTitle.toLowerCase(),
      );
    } catch (_) {
      return courses.isNotEmpty ? courses.first : null;
    }
  }

  /// Update data kursus (judul atau harga)
  void updateCourse(String courseId, {String? title, String? price}) {
    final idx =
        courses.indexWhere((c) => c.id == courseId || c.title == courseId);
    if (idx != -1) {
      final existing = courses[idx];
      courses[idx] = existing.copyWith(
        title: (title != null && title.trim().isNotEmpty)
            ? title.trim()
            : existing.title,
        price: (price != null && price.trim().isNotEmpty)
            ? price.trim()
            : existing.price,
      );
      notifyListeners();
    }
  }

  /// Hapus kursus berdasarkan ID atau Judul
  void deleteCourse(String idOrTitle) {
    courses.removeWhere((c) =>
        c.id == idOrTitle ||
        '${c.backendId}' == idOrTitle ||
        c.title == idOrTitle);
    notifyListeners();
  }

  /// Total kursus yang aktif secara dinamis
  int get activeCourseCount => courses.length;

  /// Reset state ke data awal bawaan (mode non-autentikasi)
  void reset() {
    currentUserName = 'Bu Ananda';
    currentUserEmail = 'ananda.pengajar@eduvia.id';
    currentUserBio =
        'Senior Full-Stack Developer dengan 10+ tahun pengalaman.';
    dashboardSummary = {};
    categories = [];
    schedules = [];
    notificationItems = [];
    unreadNotificationCount = 0;
    chatConversations = [];
    enrollments = [];
    discussions = [];
    lastApiError = null;
    _initDefaultCourses();
    _initDefaultFinances();
    ClassroomRepository.instance.reset();
    notifyListeners();
  }

  // ==========================================
  // Sinkronisasi Penuh dengan REST API Laravel 13
  // ==========================================

  /// Mengambil seluruh data awal dashboard, kelas, dompet, jadwal, dan notifikasi setelah login.
  Future<void> bootstrapAuthenticatedData() async {
    if (!isAuthenticated) return;

    await Future.wait([
      refreshDashboard(),
      refreshCategories(),
      refreshCourses(),
      refreshSchedules(),
      refreshWalletAndTransactions(),
      refreshNotifications(),
      refreshConversations(),
      refreshEnrollments(),
      refreshDiscussions(),
    ]);

    _syncClassroomRepository();
  }

  Future<void> refreshCategories() async {
    if (!isAuthenticated) return;
    try {
      categories = await CourseApiService.instance.fetchCategories();
      notifyListeners();
    } catch (e) {
      lastApiError = e.toString();
    }
  }

  Future<void> refreshDashboard() async {
    if (!isAuthenticated) return;
    isLoadingDashboard = true;
    notifyListeners();
    try {
      final data = await CourseApiService.instance.fetchDashboard();
      final summary = data['summary'];
      if (summary is Map<String, dynamic>) {
        dashboardSummary = summary;
      }

      final walletData = data['wallet'];
      if (walletData is Map<String, dynamic>) {
        currentBalance =
            (walletData['balance'] as num?)?.toDouble() ?? currentBalance;
        monthlyIncome =
            (walletData['monthly_income'] as num?)?.toDouble() ?? monthlyIncome;
      }

      final rawRecent = data['recent_courses'];
      if (rawRecent is List && courses.isEmpty) {
        courses = rawRecent
            .whereType<Map>()
            .map((e) => Course.fromApiJson(Map<String, dynamic>.from(e)))
            .toList();
      }
      final rawUpcoming = data['upcoming_schedules'];
      if (rawUpcoming is List && schedules.isEmpty) {
        schedules = rawUpcoming
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
      lastApiError = null;
    } catch (e) {
      lastApiError = e.toString();
    } finally {
      isLoadingDashboard = false;
      notifyListeners();
    }
  }

  Future<void> refreshCourses({
    String? status,
    String? search,
    String? scope,
  }) async {
    if (!isAuthenticated) return;
    isLoadingCourses = true;
    notifyListeners();
    try {
      final rawList = await CourseApiService.instance.fetchCourses(
        status: status,
        search: search,
        scope: scope,
      );
      courses = rawList.map(Course.fromApiJson).toList();
      _syncClassroomRepository();
      lastApiError = null;
    } catch (e) {
      lastApiError = e.toString();
      rethrow;
    } finally {
      isLoadingCourses = false;
      notifyListeners();
    }
  }

  Future<Course?> fetchCourseDetailFromApi(int courseId) async {
    if (!isAuthenticated) return null;
    final detailJson = await CourseApiService.instance.fetchCourseDetail(courseId);
    final assignmentsRaw = await LearningApiService.instance
        .fetchCourseAssignments(courseId);
    final discussionsRaw = await LearningApiService.instance
        .fetchCourseDiscussions(courseId);

    final updated = Course.fromApiJson(detailJson).copyWith(
      quizzes: assignmentsRaw.map(QuizModel.fromApiJson).toList(),
      discussions: discussionsRaw.map(DiscussionModel.fromApiJson).toList(),
    );

    final idx = courses.indexWhere((c) => c.backendId == courseId);
    if (idx != -1) {
      courses[idx] = updated;
    } else {
      courses.insert(0, updated);
    }
    _syncClassroomRepository();
    notifyListeners();
    return updated;
  }

  int? _resolveCategoryId(String categoryLabel) {
    if (categories.isEmpty) return null;
    final clean = categoryLabel.toLowerCase().trim();
    for (final cat in categories) {
      final name = cat['name']?.toString().toLowerCase() ?? '';
      final slug = cat['slug']?.toString().toLowerCase() ?? '';
      if (name == clean || slug == clean || clean.contains(name) || name.contains(clean)) {
        return (cat['id'] as num?)?.toInt();
      }
    }
    if (clean.contains('pemrograman')) {
      for (final cat in categories) {
        if ((cat['slug']?.toString() ?? '') == 'web') {
          return (cat['id'] as num?)?.toInt();
        }
      }
    }
    return (categories.first['id'] as num?)?.toInt();
  }

  Future<Course> createCourseOnApi({
    required String title,
    required String categoryLabel,
    required String description,
    required double price,
    String status = 'active',
    String? semester,
    String? room,
    String? scheduleSummary,
  }) async {
    if (!isAuthenticated) {
      final local = Course(
        id: 'course-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        category: categoryLabel,
        status: status == 'draft' ? 'Draft' : 'Aktif',
        rating: 5.0,
        studentCount: 0,
        price: formatRupiah(price).replaceFirst('Rp ', 'Rp'),
        rawPrice: price,
        description: description,
        thumbnailColor: const Color(0xFF6C52F0),
        thumbnailColorEnd: const Color(0xFF8C76FF),
      );
      addCourse(local);
      return local;
    }

    if (categories.isEmpty) {
      await refreshCategories();
    }

    final payload = <String, dynamic>{
      'title': title,
      'category_id': _resolveCategoryId(categoryLabel),
      'description': description,
      'price': price,
      'status': status,
      if (semester != null && semester.isNotEmpty) 'semester': semester,
      if (room != null && room.isNotEmpty) 'room': room,
      if (scheduleSummary != null && scheduleSummary.isNotEmpty)
        'schedule_summary': scheduleSummary,
    };

    final createdJson = await CourseApiService.instance.createCourse(payload);
    final created = Course.fromApiJson(createdJson);
    courses.insert(0, created);
    _syncClassroomRepository();
    notifyListeners();
    return created;
  }

  Future<Course?> updateCourseOnApi(
    Course course, {
    required String title,
    required double price,
  }) async {
    final targetId = course.backendId;
    if (!isAuthenticated || targetId == null) {
      updateCourse(
        course.id,
        title: title,
        price: 'Rp${price.round()}',
      );
      return getCourse(course.id);
    }

    final updatedJson = await CourseApiService.instance.updateCourse(
      targetId,
      {
        'title': title,
        'price': price,
      },
    );
    final updated = Course.fromApiJson(updatedJson).copyWith(
      modules: course.modules,
      quizzes: course.quizzes,
      discussions: course.discussions,
    );
    final idx = courses.indexWhere((c) => c.backendId == targetId || c.id == course.id);
    if (idx != -1) {
      courses[idx] = updated;
    }
    _syncClassroomRepository();
    notifyListeners();
    return updated;
  }

  Future<void> deleteCourseOnApi(Course course) async {
    final targetId = course.backendId;
    if (isAuthenticated && targetId != null) {
      await CourseApiService.instance.deleteCourse(targetId);
    }
    deleteCourse(course.id);
    _syncClassroomRepository();
  }

  Future<CourseModule> addModuleOnApi({
    required String courseIdOrTitle,
    required String title,
    required String type,
    String? durationLabel,
    String? description,
    String? fileUrl,
  }) async {
    final target = getCourse(courseIdOrTitle);
    final courseBackendId = target?.backendId;

    if (!isAuthenticated || courseBackendId == null) {
      final localMod = CourseModule(
        id: 'mod-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        duration: durationLabel ??
            (type == 'pdf' ? 'Dokumen PDF • Siap Unduh' : '20 menit • Video HD'),
        type: type,
        description: description,
        fileUrl: fileUrl,
      );
      addModuleToCourse(courseIdOrTitle, localMod);
      return localMod;
    }

    final moduleJson = await CourseApiService.instance.addModule(
      courseBackendId,
      {
        'title': title,
        'type': type,
        if (durationLabel != null && durationLabel.isNotEmpty)
          'duration_label': durationLabel,
        if (description != null && description.isNotEmpty)
          'description': description,
        if (fileUrl != null && fileUrl.isNotEmpty) 'file_url': fileUrl,
      },
    );
    final createdModule = CourseModule.fromApiJson(moduleJson);
    addModuleToCourse(target!.id, createdModule);
    _syncClassroomRepository();
    return createdModule;
  }

  Future<CourseModule> updateModuleOnApi({
    required String courseIdOrTitle,
    required CourseModule existingModule,
    required String title,
    String? durationLabel,
    String? description,
    String? fileUrl,
  }) async {
    final target = getCourse(courseIdOrTitle);
    final courseBackendId = target?.backendId;
    final moduleBackendId = existingModule.backendId;

    if (!isAuthenticated || courseBackendId == null || moduleBackendId == null) {
      final updatedLocal = existingModule.copyWith(
        title: title,
        duration: (durationLabel != null && durationLabel.trim().isNotEmpty)
            ? durationLabel.trim()
            : existingModule.duration,
        description: description ?? existingModule.description,
        fileUrl: fileUrl,
      );
      updateModuleInCourse(courseIdOrTitle, updatedLocal);
      _syncClassroomRepository();
      return updatedLocal;
    }

    final payload = <String, dynamic>{
      'title': title,
      'type': existingModule.type,
      if (durationLabel != null && durationLabel.trim().isNotEmpty)
        'duration_label': durationLabel.trim(),
      'description': ?description,
      'file_url': (fileUrl != null && fileUrl.trim().isNotEmpty)
          ? fileUrl.trim()
          : null,
    };

    final moduleJson = await CourseApiService.instance.updateModule(
      courseBackendId,
      moduleBackendId,
      payload,
    );
    final updatedModule = CourseModule.fromApiJson(moduleJson);
    updateModuleInCourse(target!.id, updatedModule);
    _syncClassroomRepository();
    return updatedModule;
  }

  Future<void> deleteModuleOnApi({
    required String courseIdOrTitle,
    required CourseModule module,
  }) async {
    final target = getCourse(courseIdOrTitle);
    final courseBackendId = target?.backendId;
    final moduleBackendId = module.backendId;

    if (isAuthenticated && courseBackendId != null && moduleBackendId != null) {
      await CourseApiService.instance.deleteModule(courseBackendId, moduleBackendId);
    }
    removeModuleFromCourse(courseIdOrTitle, module);
    _syncClassroomRepository();
  }

  Future<void> refreshSchedules({String? dayOfWeek}) async {
    if (!isAuthenticated) return;
    isLoadingSchedules = true;
    notifyListeners();
    try {
      schedules = await CourseApiService.instance.fetchSchedules(
        dayOfWeek: dayOfWeek,
      );
      _syncClassroomRepository();
      lastApiError = null;
    } catch (e) {
      lastApiError = e.toString();
      rethrow;
    } finally {
      isLoadingSchedules = false;
      notifyListeners();
    }
  }

  Future<ScheduleModel> createScheduleOnApi({
    required int courseId,
    required String title,
    required String dayOfWeek,
    required String startTime,
    required String endTime,
    String? room,
    String? locationName,
    bool isOffline = false,
    String? meetingUrl,
  }) async {
    final trimmedMeeting = meetingUrl?.trim();
    final payload = <String, dynamic>{
      'course_id': courseId,
      'title': title,
      'day_of_week': dayOfWeek,
      'start_time': startTime,
      'end_time': endTime,
      if (room != null && room.trim().isNotEmpty) 'room': room.trim(),
      if (locationName != null && locationName.trim().isNotEmpty)
        'location_name': locationName.trim(),
      'is_offline': isOffline,
      if (trimmedMeeting != null && trimmedMeeting.isNotEmpty)
        'meeting_url': trimmedMeeting,
    };

    if (!isAuthenticated) {
      final generatedUrl = (trimmedMeeting != null && trimmedMeeting.isNotEmpty)
          ? trimmedMeeting
          : 'https://meet.jit.si/EduVia-$courseId-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
      final localJson = {
        ...payload,
        'id': DateTime.now().millisecondsSinceEpoch,
        'meeting_url': generatedUrl,
      };
      schedules.insert(0, localJson);
      notifyListeners();
      return ScheduleModel.fromApiJson(localJson);
    }

    final createdJson = await CourseApiService.instance.createSchedule(payload);
    schedules.insert(0, createdJson);
    _syncClassroomRepository();
    notifyListeners();
    return ScheduleModel.fromApiJson(createdJson);
  }

  Future<ScheduleModel> updateScheduleOnApi({
    required int scheduleId,
    required int courseId,
    required String title,
    required String dayOfWeek,
    required String startTime,
    required String endTime,
    String? room,
    String? locationName,
    bool isOffline = false,
    String? meetingUrl,
  }) async {
    final trimmedMeeting = meetingUrl?.trim();
    final payload = <String, dynamic>{
      'course_id': courseId,
      'title': title,
      'day_of_week': dayOfWeek,
      'start_time': startTime,
      'end_time': endTime,
      'room': (room != null && room.trim().isNotEmpty) ? room.trim() : null,
      'location_name':
          (locationName != null && locationName.trim().isNotEmpty)
              ? locationName.trim()
              : null,
      'is_offline': isOffline,
      if (trimmedMeeting != null && trimmedMeeting.isNotEmpty)
        'meeting_url': trimmedMeeting,
    };

    if (!isAuthenticated) {
      final generatedUrl = (trimmedMeeting != null && trimmedMeeting.isNotEmpty)
          ? trimmedMeeting
          : 'https://meet.jit.si/EduVia-$courseId-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
      final localJson = {
        ...payload,
        'id': scheduleId,
        'meeting_url': generatedUrl,
      };
      final idx = schedules.indexWhere((s) => s['id'] == scheduleId);
      if (idx != -1) {
        schedules[idx] = localJson;
      }
      _syncClassroomRepository();
      notifyListeners();
      return ScheduleModel.fromApiJson(localJson);
    }

    final updatedJson =
        await CourseApiService.instance.updateSchedule(scheduleId, payload);
    final idx = schedules.indexWhere((s) => s['id'] == scheduleId);
    if (idx != -1) {
      schedules[idx] = updatedJson;
    } else {
      schedules.insert(0, updatedJson);
    }
    _syncClassroomRepository();
    notifyListeners();
    return ScheduleModel.fromApiJson(updatedJson);
  }

  Future<void> deleteScheduleOnApi(int scheduleId) async {
    if (isAuthenticated) {
      await CourseApiService.instance.deleteSchedule(scheduleId);
    }
    schedules.removeWhere((s) => s['id'] == scheduleId);
    _syncClassroomRepository();
    notifyListeners();
  }

  Future<void> refreshEnrollments({int? courseId}) async {
    if (!isAuthenticated) return;
    isLoadingStudents = true;
    notifyListeners();
    try {
      enrollments = courseId != null
          ? await LearningApiService.instance.fetchCourseEnrollments(courseId)
          : await LearningApiService.instance.fetchEnrollments();
      _syncClassroomRepository();
      lastApiError = null;
    } catch (e) {
      lastApiError = e.toString();
      rethrow;
    } finally {
      isLoadingStudents = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> issueCertificateOnApi(int enrollmentId) async {
    final result = await LearningApiService.instance.issueCertificate(enrollmentId);
    final idx = enrollments.indexWhere((e) => e['id'] == enrollmentId);
    if (idx != -1) {
      enrollments[idx] = result;
      notifyListeners();
    }
    return result;
  }

  Future<QuizModel> createAssignmentOnApi({
    required int courseId,
    required String title,
    required String type,
    int maxPoints = 100,
    String? description,
    String? deadlineIso,
    List<Map<String, dynamic>>? questions,
  }) async {
    final createdJson = await LearningApiService.instance.createAssignment(
      courseId,
      {
        'title': title,
        'type': type,
        'max_points': maxPoints,
        if (description != null && description.isNotEmpty)
          'description': description,
        if (deadlineIso != null && deadlineIso.isNotEmpty)
          'deadline': deadlineIso,
        if (questions != null && questions.isNotEmpty) 'questions': questions,
      },
    );
    final quiz = QuizModel.fromApiJson(createdJson);
    final idx = courses.indexWhere((c) => c.backendId == courseId);
    if (idx != -1) {
      courses[idx].quizzes.insert(0, quiz);
      notifyListeners();
    }
    return quiz;
  }

  Future<List<Map<String, dynamic>>> fetchSubmissionsOnApi(int assignmentId) {
    return LearningApiService.instance.fetchAssignmentSubmissions(assignmentId);
  }

  Future<Map<String, dynamic>> gradeSubmissionOnApi({
    required int submissionId,
    required int grade,
    String? feedback,
  }) {
    return LearningApiService.instance.gradeSubmission(
      submissionId,
      grade: grade,
      feedback: feedback,
    );
  }

  Future<void> refreshDiscussions({int? courseId}) async {
    if (!isAuthenticated) return;
    isLoadingDiscussions = true;
    notifyListeners();
    try {
      discussions = courseId != null
          ? await LearningApiService.instance.fetchCourseDiscussions(courseId)
          : await LearningApiService.instance.fetchDiscussions();
      _syncClassroomRepository();
      lastApiError = null;
    } catch (e) {
      lastApiError = e.toString();
      rethrow;
    } finally {
      isLoadingDiscussions = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> solveDiscussionOnApi(
    int discussionId,
    String officialAnswer,
  ) async {
    final updated = await LearningApiService.instance.solveDiscussion(
      discussionId,
      officialAnswer,
    );
    final idx = discussions.indexWhere((d) => d['id'] == discussionId);
    if (idx != -1) {
      discussions[idx] = updated;
    }
    _syncClassroomRepository();
    notifyListeners();
    return updated;
  }

  Future<void> refreshNotifications({String? category}) async {
    if (!isAuthenticated) return;
    isLoadingNotifications = true;
    notifyListeners();
    try {
      final res = await LearningApiService.instance.fetchNotifications(
        category: category,
      );
      final rawItems = res['notifications'];
      notificationItems = rawItems is List
          ? rawItems
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList()
          : const <Map<String, dynamic>>[];
      unreadNotificationCount =
          (res['unread_count'] as num?)?.toInt() ?? 0;
      lastApiError = null;
    } catch (e) {
      lastApiError = e.toString();
      rethrow;
    } finally {
      isLoadingNotifications = false;
      notifyListeners();
    }
  }

  Future<void> markNotificationReadOnApi(int notificationId) async {
    await LearningApiService.instance.markNotificationRead(notificationId);
    for (var i = 0; i < notificationItems.length; i++) {
      if (notificationItems[i]['id'] == notificationId &&
          notificationItems[i]['is_read'] != true) {
        notificationItems[i] = {
          ...notificationItems[i],
          'is_read': true,
        };
        if (unreadNotificationCount > 0) {
          unreadNotificationCount--;
        }
      }
    }
    notifyListeners();
  }

  Future<void> markAllNotificationsReadOnApi() async {
    await LearningApiService.instance.markAllNotificationsRead();
    notificationItems = notificationItems
        .map((item) => {...item, 'is_read': true})
        .toList();
    unreadNotificationCount = 0;
    notifyListeners();
  }

  Future<void> refreshConversations() async {
    if (!isAuthenticated) return;
    isLoadingMessages = true;
    notifyListeners();
    try {
      chatConversations = await LearningApiService.instance.fetchConversations();
      lastApiError = null;
    } catch (e) {
      lastApiError = e.toString();
      rethrow;
    } finally {
      isLoadingMessages = false;
      notifyListeners();
    }
  }

  Future<void> refreshWalletAndTransactions() async {
    if (!isAuthenticated) return;
    isLoadingWallet = true;
    notifyListeners();
    try {
      final walletRes = await WalletApiService.instance.fetchWalletOverview();
      final walletObj = walletRes['wallet'];
      if (walletObj is Map<String, dynamic>) {
        currentBalance =
            (walletObj['balance'] as num?)?.toDouble() ?? currentBalance;
        monthlyIncome =
            (walletObj['monthly_income'] as num?)?.toDouble() ?? monthlyIncome;
      }

      final rawAccounts = walletRes['bank_accounts'];
      if (rawAccounts is List) {
        bankAccounts = rawAccounts
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }

      final txList = await WalletApiService.instance.fetchTransactions();
      allTransactions = txList;
      incomeTransactions = txList
          .where((tx) => tx['type']?.toString() != 'withdrawal')
          .toList();

      withdrawalHistory = txList
          .where((tx) => tx['type']?.toString() == 'withdrawal')
          .map((tx) {
        final rawStatus = (tx['status']?.toString() ?? 'pending').toLowerCase();
        final uiStatus = (rawStatus == 'paid' || rawStatus == 'success')
            ? 'Berhasil'
            : 'Diproses';
        final dateStr = formatDateLabel(tx['created_at']?.toString());
        return WithdrawalItem(
          id: (tx['id'] as num?)?.toInt(),
          title: tx['description']?.toString() ?? 'Penarikan Dana',
          date: '$dateStr • $uiStatus',
          amount: (tx['amount'] as num?)?.toDouble() ?? 0.0,
          status: uiStatus,
          orderCode: tx['order_code']?.toString(),
        );
      }).toList();

      _syncClassroomRepository();
      lastApiError = null;
    } catch (e) {
      lastApiError = e.toString();
      rethrow;
    } finally {
      isLoadingWallet = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> createBankAccountOnApi({
    required String bankName,
    required String accountNumber,
    required String accountHolder,
    String accountType = 'bank',
    bool isPrimary = false,
  }) async {
    final created = await WalletApiService.instance.createBankAccount(
      bankName: bankName,
      accountNumber: accountNumber,
      accountHolder: accountHolder,
      accountType: accountType,
      isPrimary: isPrimary,
    );
    await refreshWalletAndTransactions();
    return created;
  }

  Future<void> setPrimaryBankAccountOnApi(int accountId) async {
    await WalletApiService.instance.setPrimaryBankAccount(accountId);
    await refreshWalletAndTransactions();
  }

  Future<void> deleteBankAccountOnApi(int accountId) async {
    await WalletApiService.instance.deleteBankAccount(accountId);
    await refreshWalletAndTransactions();
  }

  Future<Map<String, dynamic>> withdrawOnApi({
    required int bankAccountId,
    required double amount,
    String? description,
  }) async {
    final res = await WalletApiService.instance.withdraw(
      bankAccountId: bankAccountId,
      amount: amount,
      description: description,
    );
    await refreshWalletAndTransactions();
    return res;
  }

  Future<Map<String, dynamic>> updateProfileOnApi(
    Map<String, dynamic> fields,
  ) async {
    final updatedUser = await ProfileApiService.instance.updateProfile(fields);
    final walletObj = updatedUser['wallet'] as Map<String, dynamic>?;
    syncAuthenticatedUser(updatedUser, walletData: walletObj);
    ClassroomRepository.instance.setLecturer(
      Lecturer(
        name: updatedUser['name']?.toString() ?? currentUserName,
        nip: updatedUser['nip']?.toString() ??
            ClassroomRepository.instance.lecturer.nip,
        title: updatedUser['title']?.toString() ??
            ClassroomRepository.instance.lecturer.title,
        department: updatedUser['department']?.toString() ??
            currentUserDepartment,
        faculty: updatedUser['faculty']?.toString() ??
            ClassroomRepository.instance.lecturer.faculty,
        university: updatedUser['university']?.toString() ??
            currentUserUniversity,
        email: updatedUser['email']?.toString() ?? currentUserEmail,
        phone: updatedUser['phone']?.toString() ?? currentUserPhone,
        notifyNewSubmission:
            updatedUser['notify_new_submission'] == true,
        notifyForumDiscussion:
            updatedUser['notify_forum_discussion'] == true,
        notifyDeadlineReminder:
            updatedUser['notify_deadline_reminder'] == true,
      ),
    );
    return updatedUser;
  }

  void _syncClassroomRepository() {
    if (!isAuthenticated) return;
    ClassroomRepository.instance.syncFromBackend(
      apiCourses: courses,
      apiSchedules: schedules,
      apiEnrollments: enrollments,
      apiDiscussions: discussions,
      balance: currentBalance,
      monthlyIncome: monthlyIncome,
      apiBankAccounts: bankAccounts,
      apiTransactions: allTransactions,
    );
  }
}
