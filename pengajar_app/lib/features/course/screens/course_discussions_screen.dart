import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/learning_api_service.dart';
import '../models/course_model.dart';
import 'discussion_detail_screen.dart';

typedef DiscussionItem = DiscussionModel;

class CourseDiscussionsScreen extends StatefulWidget {
  final String courseTitle;
  final List<DiscussionModel>? initialDiscussions;
  final int? courseId;

  const CourseDiscussionsScreen({
    super.key,
    this.courseTitle = 'Pemrograman Web',
    this.initialDiscussions,
    this.courseId,
  });

  @override
  State<CourseDiscussionsScreen> createState() => _CourseDiscussionsScreenState();
}

class _CourseDiscussionsScreenState extends State<CourseDiscussionsScreen> {
  late List<DiscussionModel> _discussions;
  bool _isLoading = false;

  int? get _resolvedCourseId =>
      widget.courseId ?? AppState.instance.getCourse(widget.courseTitle)?.backendId;

  @override
  void initState() {
    super.initState();
    if (widget.initialDiscussions != null && widget.initialDiscussions!.isNotEmpty) {
      _discussions = List.from(widget.initialDiscussions!);
    } else if (AppState.instance.isAuthenticated) {
      _discussions = [];
    } else {
      _discussions = Course.defaultWebDiscussions;
    }

    if (AppState.instance.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _refreshDiscussions());
    }
  }

  Future<void> _refreshDiscussions() async {
    if (!AppState.instance.isAuthenticated) return;
    if (mounted) setState(() => _isLoading = true);
    try {
      final cid = _resolvedCourseId;
      final raw = cid != null
          ? await LearningApiService.instance.fetchCourseDiscussions(cid)
          : await LearningApiService.instance.fetchDiscussions();
      if (mounted) {
        setState(() {
          _discussions = raw.map(DiscussionModel.fromApiJson).toList();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat forum diskusi: $e'),
            backgroundColor: AppColors.redAlert,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
          'Diskusi Siswa',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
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
                onRefresh: _refreshDiscussions,
                color: AppColors.buttonPurple,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: _discussions.length,
                  itemBuilder: (context, index) {
                    final disc = _discussions[index];
                    return InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DiscussionDetailScreen(
                              studentName: disc.studentName,
                              questionTitle: disc.questionTitle,
                              questionBody: disc.questionBody,
                              discussionId: disc.backendId,
                              officialAnswer: disc.officialAnswer,
                            ),
                          ),
                        ).then((_) {
                          if (AppState.instance.isAuthenticated) {
                            _refreshDiscussions();
                          }
                        });
                      },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row: Avatar, Nama Siswa, Modul
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.buttonPurple,
                          child: Text(
                            disc.studentInitial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              disc.studentName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textHeading,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              disc.moduleInfo,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6E7191),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Judul Pertanyaan
                    Text(
                      disc.questionTitle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textHeading,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Badge Status Diskusi (Terjawab atau Belum Dijawab)
                    disc.isAnswered
                        ? Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE6F8EE),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFF86EFAC), width: 1),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Text('✓ ', style: TextStyle(fontSize: 11, color: Color(0xFF10B981), fontWeight: FontWeight.bold)),
                                Text(
                                  'Dijawab oleh Instruktur',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF10B981),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF8E1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFFDE68A), width: 1),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Text('💬 ', style: TextStyle(fontSize: 11)),
                                Text(
                                  'Belum Dijawab Pengajar',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFD97706),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ],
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
  }
}

