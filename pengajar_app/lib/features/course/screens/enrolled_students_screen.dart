import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import 'student_detail_screen.dart';

class EnrolledStudent {
  final String id;
  final int? enrollmentId;
  final String name;
  final String email;
  final String initial;
  final int completedModules;
  final int totalModules;
  final String progressLabel;
  final String? certificateCode;

  const EnrolledStudent({
    required this.id,
    required this.name,
    required this.email,
    required this.initial,
    required this.completedModules,
    required this.totalModules,
    required this.progressLabel,
    this.enrollmentId,
    this.certificateCode,
  });
}

class EnrolledStudentsScreen extends StatefulWidget {
  final String courseTitle;
  final int studentCount;
  final int? courseId;

  const EnrolledStudentsScreen({
    super.key,
    this.courseTitle = 'Pemrograman Web',
    this.studentCount = 120,
    this.courseId,
  });

  static const List<EnrolledStudent> defaultStudents = [
    EnrolledStudent(
      id: 'student-1',
      name: 'Budi Santoso',
      email: 'budi.santoso@gmail.com',
      initial: 'B',
      completedModules: 10,
      totalModules: 12,
      progressLabel: '85%',
    ),
    EnrolledStudent(
      id: 'student-2',
      name: 'Ani Lestari',
      email: 'ani.lestari@gmail.com',
      initial: 'A',
      completedModules: 12,
      totalModules: 12,
      progressLabel: '100% Selesai',
    ),
    EnrolledStudent(
      id: 'student-3',
      name: 'Siti Rahma',
      email: 'siti.rahma@gmail.com',
      initial: 'S',
      completedModules: 8,
      totalModules: 12,
      progressLabel: '65%',
    ),
    EnrolledStudent(
      id: 'student-4',
      name: 'Rian Pratama',
      email: 'rian.pratama@gmail.com',
      initial: 'R',
      completedModules: 6,
      totalModules: 12,
      progressLabel: '50%',
    ),
  ];

  @override
  State<EnrolledStudentsScreen> createState() => _EnrolledStudentsScreenState();
}

class _EnrolledStudentsScreenState extends State<EnrolledStudentsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AppState.instance.isAuthenticated) {
        _refreshEnrollments();
      }
    });
  }

  Future<void> _refreshEnrollments() async {
    try {
      await AppState.instance.refreshEnrollments(courseId: widget.courseId);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat daftar siswa: $e'),
            backgroundColor: AppColors.redAlert,
          ),
        );
      }
    }
  }

  List<EnrolledStudent> get _resolvedStudents {
    if (!AppState.instance.isAuthenticated) {
      return EnrolledStudentsScreen.defaultStudents;
    }

    final course = AppState.instance.getCourse(
      widget.courseId?.toString() ?? widget.courseTitle,
    );
    final targetCourseId = widget.courseId ?? course?.backendId;
    final totalModules =
        (course?.modules.isNotEmpty ?? false) ? course!.modules.length : 12;

    final filtered = AppState.instance.enrollments.where((e) {
      if (targetCourseId == null) return true;
      return e['course_id'] == targetCourseId;
    }).toList();

    return filtered.map((e) {
      final st = e['student'] as Map?;
      final name = st?['name']?.toString() ?? 'Mahasiswa';
      final email = st?['email']?.toString() ?? '-';
      final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'M';
      final progress = (e['progress_percent'] as num?)?.toInt() ?? 0;
      final completed = (e['completed_modules'] as num?)?.toInt() ?? 0;
      return EnrolledStudent(
        id: e['id']?.toString() ?? '',
        enrollmentId: (e['id'] as num?)?.toInt(),
        name: name,
        email: email,
        initial: initial,
        completedModules: completed,
        totalModules: totalModules,
        progressLabel: progress >= 100 ? '100% Selesai' : '$progress%',
        certificateCode: e['certificate_code']?.toString(),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final students = _resolvedStudents;
        final headerCount = AppState.instance.isAuthenticated
            ? students.length
            : widget.studentCount;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded,
                  color: AppColors.textHeading),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Siswa Terdaftar ($headerCount)',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textHeading,
              ),
            ),
            centerTitle: false,
          ),
          body: SafeArea(
            child: Column(
              children: [
                if (AppState.instance.isLoadingStudents)
                  const LinearProgressIndicator(
                    minHeight: 2.5,
                    color: AppColors.buttonPurple,
                    backgroundColor: Color(0xFFF0EDFD),
                  ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshEnrollments,
                    color: AppColors.buttonPurple,
                    child: students.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(height: 80),
                              Center(
                                child: Text(
                                  'Belum ada siswa terdaftar di kelas ini.',
                                  style: TextStyle(
                                    color: Color(0xFF6E7191),
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            itemCount: students.length,
                            itemBuilder: (context, index) {
                              final student = students[index];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                      color: const Color(0xFFEFEAFD),
                                      width: 1.2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.02),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            StudentDetailScreen(
                                          studentName: student.name,
                                          email: student.email,
                                          initial: student.initial,
                                          courseTitle: widget.courseTitle,
                                          enrollmentId: student.enrollmentId,
                                          courseId: widget.courseId,
                                          certificateCode:
                                              student.certificateCode,
                                        ),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(14),
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Row(
                                      children: [
                                        // Leading: CircleAvatar ungu solid #5B43EA
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: const BoxDecoration(
                                            color: AppColors.buttonPurple,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Text(
                                              student.initial,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),

                                        // Info Siswa (Title & Subtitle)
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                student.name,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.textHeading,
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                '${student.completedModules}/${student.totalModules} Modul Selesai',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Color(0xFF6E7191),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        // Trailing: Pill badge lavender #F3F2FD border #DCD8FC
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF3F2FD),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                            border: Border.all(
                                                color: const Color(0xFFDCD8FC),
                                                width: 1),
                                          ),
                                          child: Text(
                                            student.progressLabel,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.buttonPurple,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

