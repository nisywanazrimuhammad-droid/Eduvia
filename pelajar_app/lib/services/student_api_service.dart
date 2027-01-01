import '../models/course_model.dart';
import '../models/student_interactive_models.dart';
import 'api_client.dart';

class StudentCartData {
  final int itemsCount;
  final double totalAmount;
  final List<Course> items;

  const StudentCartData({
    required this.itemsCount,
    required this.totalAmount,
    required this.items,
  });
}

class StudentOrderResult {
  final int id;
  final String orderCode;
  final double totalAmount;
  final String status;

  const StudentOrderResult({
    required this.id,
    required this.orderCode,
    required this.totalAmount,
    required this.status,
  });

  factory StudentOrderResult.fromJson(Map<String, dynamic> json) {
    return StudentOrderResult(
      id: (json['id'] as num?)?.toInt() ?? 0,
      orderCode: (json['order_code'] as String?) ?? '',
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0,
      status: (json['status'] as String?) ?? 'pending',
    );
  }
}

class MidtransSnapResult {
  final bool isSandboxMock;
  final String snapToken;
  final String redirectUrl;
  final StudentOrderResult order;

  const MidtransSnapResult({
    required this.isSandboxMock,
    required this.snapToken,
    required this.redirectUrl,
    required this.order,
  });

  factory MidtransSnapResult.fromJson(Map<String, dynamic> json) {
    final orderJson = json['order'] as Map<String, dynamic>? ?? {};
    return MidtransSnapResult(
      isSandboxMock: (json['is_sandbox_mock'] as bool?) ?? true,
      snapToken: (json['snap_token'] as String?) ?? '',
      redirectUrl: (json['redirect_url'] as String?) ?? '',
      order: StudentOrderResult.fromJson(orderJson),
    );
  }
}

/// Service komunikasi REST API `/api/v1/*` untuk katalog, keranjang,
/// ongkir, checkout Midtrans, kursus saya, progres materi, dan notifikasi.
class StudentApiService {
  static final StudentApiService instance = StudentApiService._internal();
  factory StudentApiService() => instance;
  StudentApiService._internal();

  // ==========================================
  // KATALOG PUBLIK
  // ==========================================

  Future<List<StudentCategoryItem>> fetchCategories() async {
    final res = await ApiClient.instance.get(
      '/v1/categories',
      authenticated: false,
    );
    final raw = res['data'] as List<dynamic>? ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(StudentCategoryItem.fromJson)
        .toList();
  }

  Future<List<Course>> fetchCourses({
    String? category,
    String? search,
    bool? isPopular,
    int perPage = 30,
  }) async {
    final queryParams = <String, String>{
      'per_page': perPage.toString(),
    };
    if (category != null &&
        category.trim().isNotEmpty &&
        category.toLowerCase() != 'semua') {
      queryParams['category'] = category.trim();
    }
    if (search != null && search.trim().isNotEmpty) {
      queryParams['q'] = search.trim();
    }
    if (isPopular != null) {
      queryParams['is_popular'] = isPopular ? '1' : '0';
    }

    final endpoint = (search != null && search.trim().isNotEmpty)
        ? '/v1/courses/search'
        : '/v1/courses';

    final res = await ApiClient.instance.get(
      endpoint,
      queryParams: queryParams,
      authenticated: false,
    );
    final raw = res['data'] as List<dynamic>? ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(Course.fromApiJson)
        .toList();
  }

  Future<Course> fetchCourseDetail(int courseId) async {
    final res = await ApiClient.instance.get(
      '/v1/courses/$courseId',
      authenticated: false,
    );
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return Course.fromApiJson(data);
  }

  // ==========================================
  // KERANJANG BELANJA
  // ==========================================

  Future<StudentCartData> fetchCart() async {
    final res = await ApiClient.instance.get('/v1/cart');
    final data = res['data'] as Map<String, dynamic>? ?? {};
    final rawItems = data['items'] as List<dynamic>? ?? const [];

    final parsedItems = <Course>[];
    for (final raw in rawItems.whereType<Map<String, dynamic>>()) {
      final cartItemId = (raw['id'] as num?)?.toInt();
      final courseJson = raw['course'] as Map<String, dynamic>?;
      if (courseJson != null) {
        parsedItems.add(
          Course.fromApiJson(courseJson, cartItemId: cartItemId),
        );
      }
    }

    return StudentCartData(
      itemsCount: (data['items_count'] as num?)?.toInt() ?? parsedItems.length,
      totalAmount: (data['total_amount'] as num?)?.toDouble() ?? 0,
      items: parsedItems,
    );
  }

  Future<int?> addCartItem(int courseId) async {
    final res = await ApiClient.instance.post(
      '/v1/cart/items',
      body: {'course_id': courseId},
    );
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return (data['id'] as num?)?.toInt();
  }

  Future<void> removeCartItem(int cartItemId) async {
    await ApiClient.instance.delete('/v1/cart/items/$cartItemId');
  }

  // ==========================================
  // ONGKIR & CHECKOUT MIDTRANS
  // ==========================================

  Future<List<ShippingServiceOption>> checkOngkir({
    required String destinationCityName,
    required String courier,
    int weight = 500,
  }) async {
    final res = await ApiClient.instance.post(
      '/v1/shipping/check-ongkir',
      body: {
        'destination_city_name': destinationCityName.trim(),
        'courier': courier.trim().toLowerCase(),
        'weight': weight,
      },
    );
    final data = res['data'] as Map<String, dynamic>? ?? {};
    final services = data['services'] as List<dynamic>? ?? const [];
    return services
        .whereType<Map<String, dynamic>>()
        .map(ShippingServiceOption.fromJson)
        .toList();
  }

  Future<StudentOrderResult> createOrder({
    required List<int> courseIds,
    bool fromCart = false,
    String? paymentMethod,
    String? notes,
  }) async {
    final res = await ApiClient.instance.post(
      '/v1/orders',
      body: {
        'from_cart': fromCart,
        if (!fromCart) 'course_ids': courseIds,
        'payment_method': ?paymentMethod,
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      },
    );
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return StudentOrderResult.fromJson(data);
  }

  Future<MidtransSnapResult> createMidtransTransaction({
    required int orderId,
    String? paymentMethod,
    bool sendPhysicalModule = false,
    Map<String, dynamic>? shipment,
  }) async {
    final res = await ApiClient.instance.post(
      '/v1/payments/midtrans/create',
      body: {
        'order_id': orderId,
        'payment_method': ?paymentMethod,
        'send_physical_module': sendPhysicalModule,
        if (sendPhysicalModule && shipment != null) 'shipment': shipment,
      },
    );
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return MidtransSnapResult.fromJson(data);
  }

  Future<StudentOrderResult> fetchOrderDetail(int orderId) async {
    final res = await ApiClient.instance.get('/v1/orders/$orderId');
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return StudentOrderResult.fromJson(data);
  }

  /// Menyelesaikan transaksi sandbox mock ketika `MIDTRANS_SERVER_KEY` belum diisi di server.
  Future<StudentOrderResult> confirmSandboxMockSettlement({
    required String orderCode,
    required num grossAmount,
  }) async {
    final res = await ApiClient.instance.post(
      '/v1/payments/midtrans/callback',
      authenticated: false,
      body: {
        'order_id': orderCode,
        'transaction_status': 'settlement',
        'status_code': '200',
        'gross_amount': grossAmount.toString(),
      },
    );
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return StudentOrderResult.fromJson(data);
  }

  // ==========================================
  // KURSUS SAYA, MATERI & PROGRES
  // ==========================================

  Future<List<Course>> fetchMyCourses({int perPage = 30}) async {
    final res = await ApiClient.instance.get(
      '/v1/my-courses',
      queryParams: {'per_page': perPage.toString()},
    );
    final raw = res['data'] as List<dynamic>? ?? const [];
    final courses = <Course>[];
    for (final row in raw.whereType<Map<String, dynamic>>()) {
      final enrollmentId = (row['id'] as num?)?.toInt();
      final progressPercent = (row['progress_percent'] as num?)?.toDouble() ?? 0;
      final certificateCode = row['certificate_code'] as String?;
      final courseJson = row['course'] as Map<String, dynamic>?;
      if (courseJson != null) {
        courses.add(
          Course.fromApiJson(
            courseJson,
            enrollmentId: enrollmentId,
            progressPercent: progressPercent,
            certificateCode: certificateCode,
          ),
        );
      }
    }
    return courses;
  }

  Future<Map<int, bool>> fetchEnrollmentCompletedLessons(int enrollmentId) async {
    final res = await ApiClient.instance.get('/v1/my-courses/$enrollmentId');
    final data = res['data'] as Map<String, dynamic>? ?? {};
    final progresses =
        data['learning_progress'] as List<dynamic>? ?? const [];
    final map = <int, bool>{};
    for (final item in progresses.whereType<Map<String, dynamic>>()) {
      final lessonId = (item['lesson_id'] as num?)?.toInt();
      final isCompleted = (item['is_completed'] as bool?) ?? false;
      if (lessonId != null) {
        map[lessonId] = isCompleted;
      }
    }
    return map;
  }

  Future<List<StudentLessonItem>> fetchCourseLessons(
    int courseId, {
    int? enrollmentId,
  }) async {
    final res = await ApiClient.instance.get('/v1/courses/$courseId/lessons');
    final raw = res['data'] as List<dynamic>? ?? const [];
    var lessons = raw
        .whereType<Map<String, dynamic>>()
        .map(StudentLessonItem.fromJson)
        .toList();

    if (enrollmentId != null && lessons.isNotEmpty) {
      try {
        final completedMap =
            await fetchEnrollmentCompletedLessons(enrollmentId);
        lessons = lessons
            .map(
              (l) => l.copyWith(isCompleted: completedMap[l.id] ?? false),
            )
            .toList();
      } catch (_) {
        // Tetap kembalikan daftar materi walau detail progres gagal dimuat.
      }
    }

    return lessons;
  }

  Future<double?> updateLessonProgress({
    required int lessonId,
    required bool isCompleted,
    int lastWatchedSecond = 0,
  }) async {
    final res = await ApiClient.instance.post(
      '/v1/lessons/$lessonId/progress',
      body: {
        'is_completed': isCompleted,
        'last_watched_second': lastWatchedSecond,
      },
    );
    final data = res['data'] as Map<String, dynamic>? ?? {};
    final enrollment = data['enrollment'] as Map<String, dynamic>?;
    return (enrollment?['progress_percent'] as num?)?.toDouble();
  }

  // ==========================================
  // NOTIFIKASI
  // ==========================================

  Future<List<StudentNotificationItem>> fetchNotifications({
    int perPage = 20,
  }) async {
    final res = await ApiClient.instance.get(
      '/v1/notifications',
      queryParams: {'per_page': perPage.toString()},
    );
    final raw = res['data'] as List<dynamic>? ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(StudentNotificationItem.fromJson)
        .toList();
  }

  Future<StudentNotificationItem> markNotificationRead(int id) async {
    final res = await ApiClient.instance.put('/v1/notifications/$id/read');
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return StudentNotificationItem.fromJson(data);
  }

  // ==========================================
  // TUGAS & KUIS, DISKUSI, CHAT & SERTIFIKAT
  // ==========================================

  Future<List<StudentAssignmentItem>> fetchCourseAssignments(
    int courseId,
  ) async {
    final res = await ApiClient.instance.get('/v1/courses/$courseId/assignments');
    final raw = res['data'] as List<dynamic>? ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(StudentAssignmentItem.fromJson)
        .toList();
  }

  Future<StudentAssignmentItem> fetchAssignmentDetail(int assignmentId) async {
    final res = await ApiClient.instance.get('/v1/assignments/$assignmentId');
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return StudentAssignmentItem.fromJson(data);
  }

  Future<StudentSubmissionItem> submitAssignment({
    required int assignmentId,
    required String answerText,
    String? fileUrl,
    String? fileName,
  }) async {
    final res = await ApiClient.instance.post(
      '/v1/assignments/$assignmentId/submissions',
      body: {
        'answer_text': answerText,
        'file_url': ?fileUrl,
        'file_name': ?fileName,
      },
    );
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return StudentSubmissionItem.fromJson(data);
  }

  Future<List<StudentDiscussionItem>> fetchCourseDiscussions(
    int courseId,
  ) async {
    final res =
        await ApiClient.instance.get('/v1/courses/$courseId/discussions');
    final raw = res['data'] as List<dynamic>? ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(StudentDiscussionItem.fromJson)
        .toList();
  }

  Future<StudentDiscussionItem> createCourseDiscussion({
    required int courseId,
    required String moduleInfo,
    required String questionTitle,
    required String questionBody,
  }) async {
    final res = await ApiClient.instance.post(
      '/v1/courses/$courseId/discussions',
      body: {
        'module_info': moduleInfo,
        'question_title': questionTitle,
        'question_body': questionBody,
      },
    );
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return StudentDiscussionItem.fromJson(data);
  }

  Future<StudentDiscussionItem> fetchDiscussionDetail(int discussionId) async {
    final res = await ApiClient.instance.get('/v1/discussions/$discussionId');
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return StudentDiscussionItem.fromJson(data);
  }

  Future<StudentDiscussionCommentItem> postDiscussionComment({
    required int discussionId,
    required String body,
  }) async {
    final res = await ApiClient.instance.post(
      '/v1/discussions/$discussionId/comments',
      body: {'body': body},
    );
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return StudentDiscussionCommentItem.fromJson(data);
  }

  Future<void> likeDiscussion(int discussionId) async {
    await ApiClient.instance.post('/v1/discussions/$discussionId/like');
  }

  Future<List<StudentChatMessageItem>> fetchMessages({
    required int peerId,
    int? courseId,
  }) async {
    final res = await ApiClient.instance.get(
      '/v1/messages',
      queryParams: {
        'peer_id': peerId.toString(),
        if (courseId != null) 'course_id': courseId.toString(),
      },
    );
    final raw = res['data'] as List<dynamic>? ?? const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(StudentChatMessageItem.fromJson)
        .toList();
  }

  Future<StudentChatMessageItem> sendMessage({
    required int receiverId,
    int? courseId,
    required String body,
  }) async {
    final res = await ApiClient.instance.post(
      '/v1/messages',
      body: {
        'receiver_id': receiverId,
        'course_id': ?courseId,
        'body': body,
      },
    );
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return StudentChatMessageItem.fromJson(data);
  }

  Future<void> markConversationRead(int peerId) async {
    await ApiClient.instance.patch(
      '/v1/messages/read-all',
      body: {'peer_id': peerId},
    );
  }

  Future<StudentCertificateData> fetchEnrollmentCertificate(
    int enrollmentId,
  ) async {
    final res =
        await ApiClient.instance.get('/v1/my-courses/$enrollmentId/certificate');
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return StudentCertificateData.fromJson(data);
  }
}
