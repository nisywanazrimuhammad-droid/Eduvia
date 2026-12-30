import 'package:flutter/material.dart';

class Classroom {
  final String id;
  final String name;
  final String code;
  final String room;
  final String schedule;
  final String? meetingUrl;
  final String semester;
  final int studentCount;
  final String description;
  final Color bannerColor;
  final Color bannerColorEnd;
  final IconData icon;
  final List<ForumPost> forumPosts;
  final List<MaterialItem> materials;
  final List<Assignment> assignments;
  final List<Student> students;

  Classroom({
    required this.id,
    required this.name,
    required this.code,
    required this.room,
    required this.schedule,
    this.meetingUrl,
    required this.semester,
    required this.studentCount,
    required this.description,
    required this.bannerColor,
    required this.bannerColorEnd,
    required this.icon,
    List<ForumPost>? forumPosts,
    List<MaterialItem>? materials,
    List<Assignment>? assignments,
    List<Student>? students,
  })  : forumPosts = forumPosts ?? [],
        materials = materials ?? [],
        assignments = assignments ?? [],
        students = students ?? [];

  int get activeAssignmentCount =>
      assignments.where((a) => a.type == 'Tugas').length;
}

class MaterialItem {
  final String id;
  final String title;
  final String description;
  final String type; // 'PDF', 'Video', 'Slide'
  final String dateAdded;
  final String fileUrl;

  MaterialItem({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.dateAdded,
    required this.fileUrl,
  });
}

class ForumPost {
  final String id;
  final String authorName;
  final String authorRole;
  final String timeAgo;
  final String content;
  final String? attachmentName;
  int likes;
  bool isLiked;
  final List<ForumComment> comments;

  ForumPost({
    required this.id,
    required this.authorName,
    required this.authorRole,
    required this.timeAgo,
    required this.content,
    this.attachmentName,
    this.likes = 0,
    this.isLiked = false,
    List<ForumComment>? comments,
  }) : comments = comments ?? [];
}

class ForumComment {
  final String id;
  final String authorName;
  final String authorRole;
  final String timeAgo;
  final String content;

  ForumComment({
    required this.id,
    required this.authorName,
    required this.authorRole,
    required this.timeAgo,
    required this.content,
  });
}

class QuestionItem {
  final String id;
  final String questionText;
  final String type; // 'essay' atau 'multiple_choice'
  final List<String> options; // ['Pilihan A', 'Pilihan B', 'Pilihan C', 'Pilihan D']
  final int correctAnswerIndex; // 0 for A, 1 for B, 2 for C, 3 for D
  final int points;

  QuestionItem({
    required this.id,
    required this.questionText,
    required this.type,
    this.options = const [],
    this.correctAnswerIndex = 0,
    this.points = 25,
  });
}

class Assignment {
  final String id;
  final String classId;
  final String className;
  final String title;
  final String description;
  final String type; // 'Tugas' atau 'Kuis'
  final String deadline;
  final int maxPoints;
  final List<QuestionItem> questions;
  final List<Submission> submissions;

  Assignment({
    required this.id,
    required this.classId,
    required this.className,
    required this.title,
    required this.description,
    required this.type,
    required this.deadline,
    this.maxPoints = 100,
    List<QuestionItem>? questions,
    List<Submission>? submissions,
  })  : questions = questions ?? [],
        submissions = submissions ?? [];

  int get submittedCount => submissions.where((s) => s.isSubmitted).length;
  int get gradedCount => submissions.where((s) => s.isGraded).length;
  int get unsubmittedCount => submissions.where((s) => !s.isSubmitted).length;
}

class Submission {
  final String id;
  final String studentId;
  final String studentName;
  final String studentNim;
  final String studentEmail;
  bool isSubmitted;
  String? submittedAt;
  bool isLate;
  String? fileName;
  String? fileUrl;
  String? answerText;
  int? grade;
  String? feedback;
  bool isGraded;

  Submission({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.studentNim,
    required this.studentEmail,
    this.isSubmitted = false,
    this.submittedAt,
    this.isLate = false,
    this.fileName,
    this.fileUrl,
    this.answerText,
    this.grade,
    this.feedback,
    this.isGraded = false,
  });
}

class Student {
  final String id;
  final String name;
  final String nim;
  final String email;
  final String avatarText;
  final String major;

  Student({
    required this.id,
    required this.name,
    required this.nim,
    required this.email,
    required this.avatarText,
    this.major = 'Teknik Informatika',
  });
}

