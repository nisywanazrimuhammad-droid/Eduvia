/// Model soal kuis/tugas pada sisi pelajar (tanpa kunci jawaban).
class StudentQuestionItem {
  final int id;
  final String questionText;
  final String type;
  final List<String> options;
  final int points;

  const StudentQuestionItem({
    required this.id,
    required this.questionText,
    required this.type,
    required this.options,
    required this.points,
  });

  bool get isMultipleChoice =>
      type.toLowerCase() == 'multiple_choice' && options.isNotEmpty;

  factory StudentQuestionItem.fromJson(Map<String, dynamic> json) {
    final rawOpts = json['options_json'] as List<dynamic>? ?? const [];
    return StudentQuestionItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      questionText: (json['question_text'] as String?) ?? '',
      type: (json['type'] as String?) ?? 'essay',
      options: rawOpts.map((e) => e.toString()).toList(),
      points: (json['points'] as num?)?.toInt() ?? 25,
    );
  }
}

/// Model status pengumpulan & nilai tugas/kuis milik pelajar.
class StudentSubmissionItem {
  final int id;
  final String? answerText;
  final String? fileUrl;
  final String? fileName;
  final int? grade;
  final String? feedback;
  final bool isSubmitted;
  final bool isGraded;
  final bool isLate;
  final String? submittedAt;

  const StudentSubmissionItem({
    required this.id,
    this.answerText,
    this.fileUrl,
    this.fileName,
    this.grade,
    this.feedback,
    required this.isSubmitted,
    required this.isGraded,
    required this.isLate,
    this.submittedAt,
  });

  factory StudentSubmissionItem.fromJson(Map<String, dynamic> json) {
    return StudentSubmissionItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      answerText: json['answer_text'] as String?,
      fileUrl: json['file_url'] as String?,
      fileName: json['file_name'] as String?,
      grade: (json['grade'] as num?)?.toInt(),
      feedback: json['feedback'] as String?,
      isSubmitted: (json['is_submitted'] as bool?) ?? false,
      isGraded: (json['is_graded'] as bool?) ?? false,
      isLate: (json['is_late'] as bool?) ?? false,
      submittedAt: json['submitted_at'] as String?,
    );
  }
}

/// Model tugas/kuis kelas dari `/api/v1/courses/{id}/assignments`.
class StudentAssignmentItem {
  final int id;
  final int courseId;
  final String title;
  final String? description;
  final String type;
  final String? deadline;
  final int maxPoints;
  final List<StudentQuestionItem> questions;
  final StudentSubmissionItem? mySubmission;

  const StudentAssignmentItem({
    required this.id,
    required this.courseId,
    required this.title,
    this.description,
    required this.type,
    this.deadline,
    required this.maxPoints,
    this.questions = const [],
    this.mySubmission,
  });

  bool get isQuiz => type.toLowerCase() == 'quiz';

  factory StudentAssignmentItem.fromJson(Map<String, dynamic> json) {
    final rawQuestions = json['questions'] as List<dynamic>? ?? const [];
    final mySubJson = json['my_submission'] as Map<String, dynamic>?;
    return StudentAssignmentItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      courseId: (json['course_id'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? 'Tugas Kelas',
      description: json['description'] as String?,
      type: ((json['type'] as String?) ?? 'assignment').toLowerCase(),
      deadline: json['deadline'] as String?,
      maxPoints: (json['max_points'] as num?)?.toInt() ?? 100,
      questions: rawQuestions
          .whereType<Map<String, dynamic>>()
          .map(StudentQuestionItem.fromJson)
          .toList(),
      mySubmission:
          mySubJson != null ? StudentSubmissionItem.fromJson(mySubJson) : null,
    );
  }
}

class StudentDiscussionCommentItem {
  final int id;
  final String userName;
  final String userRole;
  final String body;
  final String? createdAt;

  const StudentDiscussionCommentItem({
    required this.id,
    required this.userName,
    required this.userRole,
    required this.body,
    this.createdAt,
  });

  factory StudentDiscussionCommentItem.fromJson(Map<String, dynamic> json) {
    final userObj = json['user'] as Map<String, dynamic>?;
    return StudentDiscussionCommentItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userName: (userObj?['name'] as String?) ?? 'Pengguna EduVia',
      userRole: (userObj?['role'] as String?) ?? 'student',
      body: (json['body'] as String?) ?? '',
      createdAt: json['created_at'] as String?,
    );
  }
}

class StudentDiscussionItem {
  final int id;
  final int courseId;
  final String moduleInfo;
  final String questionTitle;
  final String questionBody;
  final bool isAnswered;
  final String? officialAnswer;
  final String? answererName;
  final int likesCount;
  final int commentsCount;
  final String authorName;
  final List<StudentDiscussionCommentItem> comments;

  const StudentDiscussionItem({
    required this.id,
    required this.courseId,
    required this.moduleInfo,
    required this.questionTitle,
    required this.questionBody,
    required this.isAnswered,
    this.officialAnswer,
    this.answererName,
    required this.likesCount,
    required this.commentsCount,
    required this.authorName,
    this.comments = const [],
  });

  factory StudentDiscussionItem.fromJson(Map<String, dynamic> json) {
    final userObj = json['user'] as Map<String, dynamic>?;
    final answererObj = json['answerer'] as Map<String, dynamic>?;
    final rawComments = json['comments'] as List<dynamic>? ?? const [];
    return StudentDiscussionItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      courseId: (json['course_id'] as num?)?.toInt() ?? 0,
      moduleInfo: (json['module_info'] as String?) ?? 'Forum Umum',
      questionTitle: (json['question_title'] as String?) ?? '',
      questionBody: (json['question_body'] as String?) ?? '',
      isAnswered: (json['is_answered'] as bool?) ?? false,
      officialAnswer: json['official_answer'] as String?,
      answererName: answererObj?['name'] as String?,
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
      commentsCount:
          (json['comments_count'] as num?)?.toInt() ?? rawComments.length,
      authorName: (userObj?['name'] as String?) ?? 'Pelajar EduVia',
      comments: rawComments
          .whereType<Map<String, dynamic>>()
          .map(StudentDiscussionCommentItem.fromJson)
          .toList(),
    );
  }
}

class StudentChatMessageItem {
  final int id;
  final int senderId;
  final int receiverId;
  final int? courseId;
  final String body;
  final bool isRead;
  final String senderName;
  final String? createdAt;

  const StudentChatMessageItem({
    required this.id,
    required this.senderId,
    required this.receiverId,
    this.courseId,
    required this.body,
    required this.isRead,
    required this.senderName,
    this.createdAt,
  });

  factory StudentChatMessageItem.fromJson(Map<String, dynamic> json) {
    final senderObj = json['sender'] as Map<String, dynamic>?;
    return StudentChatMessageItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      senderId: (json['sender_id'] as num?)?.toInt() ?? 0,
      receiverId: (json['receiver_id'] as num?)?.toInt() ?? 0,
      courseId: (json['course_id'] as num?)?.toInt(),
      body: (json['body'] as String?) ?? '',
      isRead: (json['is_read'] as bool?) ?? false,
      senderName: (senderObj?['name'] as String?) ?? 'Pengguna EduVia',
      createdAt: json['created_at'] as String?,
    );
  }
}

class StudentCertificateData {
  final int enrollmentId;
  final int courseId;
  final String certificateCode;
  final String studentName;
  final String? studentNim;
  final String courseTitle;
  final String instructorName;
  final double progressPercent;
  final String? completedAt;

  const StudentCertificateData({
    required this.enrollmentId,
    required this.courseId,
    required this.certificateCode,
    required this.studentName,
    this.studentNim,
    required this.courseTitle,
    required this.instructorName,
    required this.progressPercent,
    this.completedAt,
  });

  factory StudentCertificateData.fromJson(Map<String, dynamic> json) {
    return StudentCertificateData(
      enrollmentId: (json['enrollment_id'] as num?)?.toInt() ?? 0,
      courseId: (json['course_id'] as num?)?.toInt() ?? 0,
      certificateCode: (json['certificate_code'] as String?) ?? '-',
      studentName: (json['student_name'] as String?) ?? 'Mahasiswa EduVia',
      studentNim: json['student_nim'] as String?,
      courseTitle: (json['course_title'] as String?) ?? 'Kursus EduVia',
      instructorName:
          (json['instructor_name'] as String?) ?? 'Instruktur EduVia',
      progressPercent: (json['progress_percent'] as num?)?.toDouble() ?? 100,
      completedAt: json['completed_at'] as String?,
    );
  }
}
