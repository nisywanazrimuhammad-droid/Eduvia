import 'package:flutter/material.dart';
import '../../models/student_interactive_models.dart';
import '../../services/api_client.dart';
import '../../services/student_api_service.dart';

/// Forum Diskusi Kelas Pelajar (`/api/v1/courses/{id}/discussions`).
class CourseDiscussionScreen extends StatefulWidget {
  final int courseId;
  final String courseTitle;

  const CourseDiscussionScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
  });

  @override
  State<CourseDiscussionScreen> createState() => _CourseDiscussionScreenState();
}

class _CourseDiscussionScreenState extends State<CourseDiscussionScreen> {
  static const Color cyanAppBar = Color(0xFF9CE7E9);

  bool _isLoading = true;
  String? _error;
  List<StudentDiscussionItem> _discussions = [];

  @override
  void initState() {
    super.initState();
    _loadDiscussions();
  }

  Future<void> _loadDiscussions() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final list = await StudentApiService.instance
          .fetchCourseDiscussions(widget.courseId);
      if (!mounted) return;
      setState(() => _discussions = list);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Gagal memuat forum diskusi: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showCreateDiscussionDialog() async {
    final moduleController = TextEditingController(text: 'Forum Umum');
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (sbCtx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          title: const Text(
            'Buat Topik Diskusi',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: moduleController,
                  decoration: const InputDecoration(
                    labelText: 'Bagian / Modul',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Judul Pertanyaan',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: bodyController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Isi Pertanyaan',
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(dialogCtx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      if (titleController.text.trim().isEmpty ||
                          bodyController.text.trim().isEmpty) {
                        return;
                      }
                      setDialogState(() => isSaving = true);
                      try {
                        await StudentApiService.instance.createCourseDiscussion(
                          courseId: widget.courseId,
                          moduleInfo: moduleController.text.trim(),
                          questionTitle: titleController.text.trim(),
                          questionBody: bodyController.text.trim(),
                        );
                        if (!dialogCtx.mounted) return;
                        Navigator.pop(dialogCtx);
                        await _loadDiscussions();
                      } on ApiException catch (e) {
                        if (sbCtx.mounted) {
                          setDialogState(() => isSaving = false);
                          ScaffoldMessenger.of(sbCtx).showSnackBar(
                            SnackBar(content: Text(e.message)),
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: cyanAppBar,
                foregroundColor: Colors.black,
              ),
              child: const Text('Kirim'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openThreadDetail(StudentDiscussionItem item) async {
    StudentDiscussionItem detail = item;
    try {
      detail =
          await StudentApiService.instance.fetchDiscussionDetail(item.id);
    } catch (_) {}
    if (!mounted) return;

    final commentController = TextEditingController();
    bool isPosting = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sbCtx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            18,
            18,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 18,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  detail.questionTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${detail.authorName} • ${detail.moduleInfo}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 8),
                Text(detail.questionBody, style: const TextStyle(fontSize: 12.5)),
                if (detail.isAnswered && detail.officialAnswer != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF86EFAC)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Jawaban Resmi (${detail.answererName ?? 'Pengajar'})',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF166534),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          detail.officialAnswer!,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                const Text(
                  'Komentar',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                ...detail.comments.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.userName,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(c.body, style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: commentController,
                        decoration: const InputDecoration(
                          hintText: 'Tulis balasan diskusi...',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: isPosting
                          ? null
                          : () async {
                              final text = commentController.text.trim();
                              if (text.isEmpty) return;
                              setSheetState(() => isPosting = true);
                              try {
                                await StudentApiService.instance
                                    .postDiscussionComment(
                                  discussionId: detail.id,
                                  body: text,
                                );
                                commentController.clear();
                                detail = await StudentApiService.instance
                                    .fetchDiscussionDetail(detail.id);
                                if (sbCtx.mounted) {
                                  setSheetState(() => isPosting = false);
                                }
                                await _loadDiscussions();
                              } catch (e) {
                                if (sbCtx.mounted) {
                                  setSheetState(() => isPosting = false);
                                  ScaffoldMessenger.of(sbCtx).showSnackBar(
                                    SnackBar(content: Text('Gagal membalas: $e')),
                                  );
                                }
                              }
                            },
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: cyanAppBar,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Forum Diskusi',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateDiscussionDialog,
        backgroundColor: cyanAppBar,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add_comment_outlined),
        label: const Text('Tanya'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: _loadDiscussions,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                )
              : _discussions.isEmpty
                  ? Center(
                      child: Text(
                        'Belum ada diskusi di ${widget.courseTitle}.\nMulai pertanyaan pertama!',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFF64748B)),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadDiscussions,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _discussions.length,
                        separatorBuilder: (context, idx) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final d = _discussions[index];
                          return InkWell(
                            onTap: () => _openThreadDetail(d),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.black12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          d.questionTitle,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      if (d.isAnswered)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFE8F5E9),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: const Text(
                                            'Terjawab',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF1B5E20),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    d.questionBody,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      InkWell(
                                        onTap: () async {
                                          try {
                                            await StudentApiService.instance
                                                .likeDiscussion(d.id);
                                            await _loadDiscussions();
                                          } catch (_) {}
                                        },
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.thumb_up_alt_outlined,
                                              size: 16,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${d.likesCount}',
                                              style:
                                                  const TextStyle(fontSize: 11),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      const Icon(
                                        Icons.chat_bubble_outline,
                                        size: 15,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${d.commentsCount} balasan',
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
