import 'package:flutter/material.dart';
import '../../models/student_interactive_models.dart';
import '../../services/api_client.dart';
import '../../services/student_api_service.dart';

/// Halaman Tugas & Kuis Kelas Pelajar (`/api/v1/courses/{id}/assignments`).
class CourseAssignmentsScreen extends StatefulWidget {
  final int courseId;
  final String courseTitle;

  const CourseAssignmentsScreen({
    super.key,
    required this.courseId,
    required this.courseTitle,
  });

  @override
  State<CourseAssignmentsScreen> createState() =>
      _CourseAssignmentsScreenState();
}

class _CourseAssignmentsScreenState extends State<CourseAssignmentsScreen> {
  static const Color cyanAppBar = Color(0xFF9CE7E9);
  static const Color priceColor = Color(0xFF520BE1);

  bool _isLoading = true;
  String? _error;
  List<StudentAssignmentItem> _assignments = [];

  @override
  void initState() {
    super.initState();
    _loadAssignments();
  }

  Future<void> _loadAssignments() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final list = await StudentApiService.instance
          .fetchCourseAssignments(widget.courseId);
      if (!mounted) return;
      setState(() => _assignments = list);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Gagal memuat tugas & kuis: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openSubmissionModal(StudentAssignmentItem item) async {
    StudentAssignmentItem detail = item;
    if (item.questions.isEmpty && item.isQuiz) {
      try {
        detail =
            await StudentApiService.instance.fetchAssignmentDetail(item.id);
      } catch (_) {}
    }

    if (!mounted) return;
    final answerController = TextEditingController(
      text: detail.mySubmission?.answerText ?? '',
    );
    final selectedChoices = <int, int>{};
    bool isSubmitting = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sbCtx, setSheetState) {
          return Padding(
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
                    detail.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (detail.description != null &&
                      detail.description!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      detail.description!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (detail.questions.isNotEmpty) ...[
                    const Text(
                      'Daftar Pertanyaan',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...detail.questions.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final q = entry.value;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.black12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${idx + 1}. ${q.questionText} (${q.points} poin)',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (q.isMultipleChoice) ...[
                              const SizedBox(height: 6),
                              ...q.options.asMap().entries.map((optEntry) {
                                final optIdx = optEntry.key;
                                final isSelected =
                                    selectedChoices[q.id] == optIdx;
                                return InkWell(
                                  onTap: () {
                                    setSheetState(() {
                                      selectedChoices[q.id] = optIdx;
                                    });
                                  },
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      children: [
                                        Icon(
                                          isSelected
                                              ? Icons.radio_button_checked
                                              : Icons.radio_button_unchecked,
                                          size: 18,
                                          color: isSelected
                                              ? priceColor
                                              : Colors.grey,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            optEntry.value,
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ],
                        ),
                      );
                    }),
                  ],
                  TextField(
                    controller: answerController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Jawaban / Penjelasan Tambahan',
                      hintText: 'Tulis jawaban tugas atau catatan kuis Anda...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: ElevatedButton(
                      onPressed: isSubmitting
                          ? null
                          : () async {
                              final buffer = StringBuffer();
                              if (selectedChoices.isNotEmpty) {
                                for (final q in detail.questions) {
                                  final picked = selectedChoices[q.id];
                                  if (picked != null &&
                                      picked < q.options.length) {
                                    buffer.writeln(
                                      '${q.questionText}: ${q.options[picked]}',
                                    );
                                  }
                                }
                              }
                              final freeText = answerController.text.trim();
                              if (freeText.isNotEmpty) {
                                buffer.writeln(freeText);
                              }
                              final finalAnswer = buffer.toString().trim();
                              if (finalAnswer.isEmpty) {
                                ScaffoldMessenger.of(sbCtx).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Harap isi jawaban terlebih dahulu.',
                                    ),
                                  ),
                                );
                                return;
                              }

                              setSheetState(() => isSubmitting = true);
                              try {
                                await StudentApiService.instance
                                    .submitAssignment(
                                  assignmentId: detail.id,
                                  answerText: finalAnswer,
                                );
                                if (!sheetCtx.mounted) return;
                                Navigator.pop(sheetCtx);
                                await _loadAssignments();
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Tugas berhasil dikumpulkan.'),
                                  ),
                                );
                              } on ApiException catch (e) {
                                if (sbCtx.mounted) {
                                  setSheetState(() => isSubmitting = false);
                                  ScaffoldMessenger.of(sbCtx).showSnackBar(
                                    SnackBar(content: Text(e.message)),
                                  );
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: cyanAppBar,
                        foregroundColor: Colors.black,
                        elevation: 0,
                      ),
                      child: isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'Kirim Jawaban',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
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
          'Tugas & Kuis',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: _loadAssignments,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : _assignments.isEmpty
                  ? Center(
                      child: Text(
                        'Belum ada tugas atau kuis untuk ${widget.courseTitle}.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFF64748B)),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadAssignments,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _assignments.length,
                        separatorBuilder: (context, idx) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = _assignments[index];
                          final sub = item.mySubmission;
                          String statusText = 'Belum Dikerjakan';
                          Color statusBg = const Color(0xFFF1F5F9);
                          Color statusFg = const Color(0xFF475569);
                          if (sub != null && sub.isGraded) {
                            statusText =
                                'Nilai: ${sub.grade ?? 0}/${item.maxPoints}';
                            statusBg = const Color(0xFFE8F5E9);
                            statusFg = const Color(0xFF1B5E20);
                          } else if (sub != null && sub.isSubmitted) {
                            statusText = 'Menunggu Penilaian';
                            statusBg = const Color(0xFFE0F7FA);
                            statusFg = const Color(0xFF006064);
                          }

                          return Container(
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
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEDE7F6),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        item.type.toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: priceColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusBg,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        statusText,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: statusFg,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (item.description != null &&
                                    item.description!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    item.description!,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                ],
                                if (sub?.feedback != null &&
                                    sub!.feedback!.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF0FDF4),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Catatan Pengajar: ${sub.feedback}',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: Color(0xFF166534),
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 10),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: ElevatedButton(
                                    onPressed: () => _openSubmissionModal(item),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: cyanAppBar,
                                      foregroundColor: Colors.black,
                                      elevation: 0,
                                    ),
                                    child: Text(
                                      sub?.isSubmitted == true
                                          ? 'Perbarui Jawaban'
                                          : 'Kerjakan Sekarang',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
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
    );
  }
}
