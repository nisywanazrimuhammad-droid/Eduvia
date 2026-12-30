import 'api_client.dart';

/// Service REST API untuk Enrollments, Tugas/Kuis, Penilaian, Diskusi, Pesan, Notifikasi, dan Users.
class LearningApiService {
  LearningApiService._();

  static final LearningApiService instance = LearningApiService._();

  // ==========================================
  // Enrollments & Sertifikat
  // ==========================================
  Future<List<Map<String, dynamic>>> fetchEnrollments({
    int? courseId,
    String? status,
    String? search,
    int perPage = 50,
  }) async {
    final query = <String, String>{'per_page': '$perPage'};
    if (courseId != null) query['course_id'] = '$courseId';
    if (status != null && status.isNotEmpty && status != 'all') {
      query['status'] = status;
    }
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }

    final response = await ApiClient.instance.get(
      '/enrollments',
      queryParams: query,
    );
    return _extractList(response['data']);
  }

  Future<List<Map<String, dynamic>>> fetchCourseEnrollments(
    int courseId, {
    int perPage = 50,
  }) async {
    final response = await ApiClient.instance.get(
      '/courses/$courseId/enrollments',
      queryParams: {'per_page': '$perPage'},
    );
    return _extractList(response['data']);
  }

  Future<Map<String, dynamic>> updateEnrollment(
    int enrollmentId,
    Map<String, dynamic> payload,
  ) async {
    final response = await ApiClient.instance.patch(
      '/enrollments/$enrollmentId',
      body: payload,
    );
    return _extractMap(response['data']);
  }

  Future<Map<String, dynamic>> issueCertificate(int enrollmentId) async {
    final response = await ApiClient.instance.post(
      '/enrollments/$enrollmentId/certificate',
    );
    return _extractMap(response['data']);
  }

  // ==========================================
  // Assignments, Questions & Submissions
  // ==========================================
  Future<List<Map<String, dynamic>>> fetchCourseAssignments(
    int courseId, {
    String? type,
  }) async {
    final query = <String, String>{};
    if (type != null && type.isNotEmpty && type != 'all') {
      query['type'] = type;
    }
    final response = await ApiClient.instance.get(
      '/courses/$courseId/assignments',
      queryParams: query.isEmpty ? null : query,
    );
    return _extractList(response['data']);
  }

  Future<Map<String, dynamic>> fetchAssignmentDetail(int assignmentId) async {
    final response = await ApiClient.instance.get('/assignments/$assignmentId');
    return _extractMap(response['data']);
  }

  Future<Map<String, dynamic>> createAssignment(
    int courseId,
    Map<String, dynamic> payload,
  ) async {
    final response = await ApiClient.instance.post(
      '/courses/$courseId/assignments',
      body: payload,
    );
    return _extractMap(response['data']);
  }

  Future<Map<String, dynamic>> updateAssignment(
    int assignmentId,
    Map<String, dynamic> payload,
  ) async {
    final response = await ApiClient.instance.put(
      '/assignments/$assignmentId',
      body: payload,
    );
    return _extractMap(response['data']);
  }

  Future<void> deleteAssignment(int assignmentId) async {
    await ApiClient.instance.delete('/assignments/$assignmentId');
  }

  Future<Map<String, dynamic>> createQuestion(
    int assignmentId,
    Map<String, dynamic> payload,
  ) async {
    final response = await ApiClient.instance.post(
      '/assignments/$assignmentId/questions',
      body: payload,
    );
    return _extractMap(response['data']);
  }

  Future<List<Map<String, dynamic>>> fetchAssignmentSubmissions(
    int assignmentId, {
    bool? isGraded,
    int perPage = 50,
  }) async {
    final query = <String, String>{'per_page': '$perPage'};
    if (isGraded != null) {
      query['is_graded'] = isGraded ? '1' : '0';
    }
    final response = await ApiClient.instance.get(
      '/assignments/$assignmentId/submissions',
      queryParams: query,
    );
    return _extractList(response['data']);
  }

  Future<Map<String, dynamic>> gradeSubmission(
    int submissionId, {
    required int grade,
    String? feedback,
  }) async {
    final response = await ApiClient.instance.post(
      '/submissions/$submissionId/grade',
      body: {
        'grade': grade,
        'feedback': ?feedback,
      },
    );
    return _extractMap(response['data']);
  }

  // ==========================================
  // Forum Diskusi & Komentar
  // ==========================================
  Future<List<Map<String, dynamic>>> fetchDiscussions({
    int? courseId,
    bool? isAnswered,
    String? search,
    int perPage = 50,
  }) async {
    final query = <String, String>{'per_page': '$perPage'};
    if (courseId != null) query['course_id'] = '$courseId';
    if (isAnswered != null) query['is_answered'] = isAnswered ? '1' : '0';
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }

    final response = await ApiClient.instance.get(
      '/discussions',
      queryParams: query,
    );
    return _extractList(response['data']);
  }

  Future<List<Map<String, dynamic>>> fetchCourseDiscussions(
    int courseId, {
    int perPage = 50,
  }) async {
    final response = await ApiClient.instance.get(
      '/courses/$courseId/discussions',
      queryParams: {'per_page': '$perPage'},
    );
    return _extractList(response['data']);
  }

  Future<Map<String, dynamic>> fetchDiscussionDetail(int discussionId) async {
    final response = await ApiClient.instance.get('/discussions/$discussionId');
    return _extractMap(response['data']);
  }

  Future<Map<String, dynamic>> createDiscussion(
    int courseId,
    Map<String, dynamic> payload,
  ) async {
    final response = await ApiClient.instance.post(
      '/courses/$courseId/discussions',
      body: payload,
    );
    return _extractMap(response['data']);
  }

  Future<Map<String, dynamic>> addDiscussionComment(
    int discussionId,
    String body,
  ) async {
    final response = await ApiClient.instance.post(
      '/discussions/$discussionId/comments',
      body: {'body': body},
    );
    return _extractMap(response['data']);
  }

  Future<Map<String, dynamic>> likeDiscussion(int discussionId) async {
    final response = await ApiClient.instance.post(
      '/discussions/$discussionId/like',
    );
    return _extractMap(response['data']);
  }

  Future<Map<String, dynamic>> solveDiscussion(
    int discussionId,
    String officialAnswer,
  ) async {
    final response = await ApiClient.instance.patch(
      '/discussions/$discussionId/solve',
      body: {'official_answer': officialAnswer},
    );
    return _extractMap(response['data']);
  }

  // ==========================================
  // Pesan / Chat & Pengguna
  // ==========================================
  Future<List<Map<String, dynamic>>> fetchConversations() async {
    final response = await ApiClient.instance.get('/messages/conversations');
    return _extractList(response['data']);
  }

  Future<List<Map<String, dynamic>>> fetchMessages({
    int? peerId,
    int? courseId,
    int perPage = 50,
  }) async {
    final query = <String, String>{'per_page': '$perPage'};
    if (peerId != null) query['peer_id'] = '$peerId';
    if (courseId != null) query['course_id'] = '$courseId';

    final response = await ApiClient.instance.get(
      '/messages',
      queryParams: query,
    );
    return _extractList(response['data']);
  }

  Future<Map<String, dynamic>> sendMessage({
    required int receiverId,
    int? courseId,
    required String body,
  }) async {
    final response = await ApiClient.instance.post(
      '/messages',
      body: {
        'receiver_id': receiverId,
        'course_id': ?courseId,
        'body': body,
      },
    );
    return _extractMap(response['data']);
  }

  Future<void> markMessageRead(int messageId) async {
    await ApiClient.instance.patch('/messages/$messageId/read');
  }

  Future<void> markConversationRead(int peerId) async {
    await ApiClient.instance.patch(
      '/messages/read-all',
      body: {'peer_id': peerId},
    );
  }

  Future<List<Map<String, dynamic>>> fetchUsers({
    String? role,
    String? search,
  }) async {
    final query = <String, String>{'per_page': '50'};
    if (role != null && role.isNotEmpty) query['role'] = role;
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    final response = await ApiClient.instance.get('/users', queryParams: query);
    return _extractList(response['data']);
  }

  // ==========================================
  // Notifikasi
  // ==========================================
  Future<Map<String, dynamic>> fetchNotifications({
    String? category,
    bool unreadOnly = false,
    int perPage = 30,
  }) async {
    final query = <String, String>{'per_page': '$perPage'};
    if (category != null && category.isNotEmpty && category != 'all') {
      query['category'] = category;
    }
    if (unreadOnly) {
      query['unread_only'] = '1';
    }
    final response = await ApiClient.instance.get(
      '/notifications',
      queryParams: query,
    );
    return _extractMap(response['data']);
  }

  Future<void> markNotificationRead(int notificationId) async {
    await ApiClient.instance.patch('/notifications/$notificationId/read');
  }

  Future<void> markAllNotificationsRead() async {
    await ApiClient.instance.patch('/notifications/read-all');
  }

  List<Map<String, dynamic>> _extractList(dynamic raw) {
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }
    return const <Map<String, dynamic>>[];
  }

  Map<String, dynamic> _extractMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return <String, dynamic>{};
  }
}
