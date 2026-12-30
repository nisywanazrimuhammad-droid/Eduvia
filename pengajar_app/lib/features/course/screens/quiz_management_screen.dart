import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/learning_api_service.dart';
import '../models/course_model.dart';
import 'create_quiz_screen.dart';
import 'quiz_statistics_screen.dart';

typedef QuizItem = QuizModel;

class QuizManagementScreen extends StatefulWidget {
  final String courseTitle;
  final List<QuizModel>? initialQuizzes;
  final int? courseId;

  const QuizManagementScreen({
    super.key,
    this.courseTitle = 'Pemrograman Web',
    this.initialQuizzes,
    this.courseId,
  });

  @override
  State<QuizManagementScreen> createState() => _QuizManagementScreenState();
}

class _QuizManagementScreenState extends State<QuizManagementScreen> {
  late List<QuizItem> _quizzes;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialQuizzes != null && widget.initialQuizzes!.isNotEmpty) {
      _quizzes = List.from(widget.initialQuizzes!);
    } else if (AppState.instance.isAuthenticated) {
      _quizzes = [];
    } else {
      _quizzes = [
        const QuizItem(
          id: 'quiz-1',
          title: 'Kuis 1: HTML Dasar',
          totalQuestions: 10,
          completedStudents: 95,
          isCompleted: true,
        ),
      ];
    }

    if (AppState.instance.isAuthenticated && _resolvedCourseId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _refreshAssignments());
    }
  }

  int? get _resolvedCourseId =>
      widget.courseId ?? AppState.instance.getCourse(widget.courseTitle)?.backendId;

  Future<void> _refreshAssignments() async {
    final cid = _resolvedCourseId;
    if (!AppState.instance.isAuthenticated || cid == null) return;
    if (mounted) setState(() => _isLoading = true);
    try {
      final raw = await LearningApiService.instance.fetchCourseAssignments(cid);
      if (mounted) {
        setState(() {
          _quizzes = raw.map(QuizModel.fromApiJson).toList();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat daftar kuis: $e'),
            backgroundColor: AppColors.redAlert,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _openCreateQuiz() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => CreateQuizScreen(
          courseTitle: widget.courseTitle,
          courseId: _resolvedCourseId,
        ),
      ),
    );

    if (result != null && mounted) {
      final created = result['quiz'];
      if (created is QuizItem) {
        setState(() => _quizzes.insert(0, created));
      } else {
        final title = result['title'] as String? ?? 'Kuis Baru';
        setState(() {
          _quizzes.add(
            QuizItem(
              id: 'quiz-${_quizzes.length + 1}',
              title: title,
              totalQuestions: 5,
              completedStudents: 0,
              isCompleted: false,
            ),
          );
        });
      }
    }
  }

  void _openQuizStatistics(QuizItem quiz) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuizStatisticsScreen(
          quizTitle: quiz.title,
          studentCount: quiz.completedStudents > 0 ? quiz.completedStudents : 95,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textHeading),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Tugas & Kuis',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, color: AppColors.buttonPurple, size: 26),
            tooltip: 'Buat Kuis Baru',
            onPressed: _openCreateQuiz,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_isLoading)
              const LinearProgressIndicator(
                minHeight: 2.5,
                color: AppColors.buttonPurple,
                backgroundColor: Color(0xFFF0EDFD),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshAssignments,
                color: AppColors.buttonPurple,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: _quizzes.length,
                itemBuilder: (context, index) {
                  final quiz = _quizzes[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFEFEAFD), width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Leading: Ikon Centang Hijau Ukuran 28px
                        const Icon(
                          Icons.check_circle_rounded,
                          color: Color(0xFF22C55E),
                          size: 28,
                        ),
                        const SizedBox(width: 12),

                        // Center: Judul & Subtitle
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                quiz.title,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textHeading,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${quiz.totalQuestions} Soal • ${quiz.completedStudents} Siswa Selesai',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF6E7191),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Trailing: TextButton "Statistik ➔"
                        InkWell(
                          onTap: () => _openQuizStatistics(quiz),
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            child: Text(
                              'Statistik ➔',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.buttonPurple,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              ),
            ),

            // Tombol Bawah: "+ Buat Kuis Baru"
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _openCreateQuiz,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    '+ Buat Kuis Baru',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

