import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/custom_badge.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../data/dummy_repository.dart';
import '../../../models/class_model.dart';

class AssignmentGradingScreen extends StatefulWidget {
  final String classId;
  final String assignmentId;

  const AssignmentGradingScreen({
    super.key,
    required this.classId,
    required this.assignmentId,
  });

  @override
  State<AssignmentGradingScreen> createState() => _AssignmentGradingScreenState();
}

class _AssignmentGradingScreenState extends State<AssignmentGradingScreen> {
  final ClassroomRepository _repository = ClassroomRepository.instance;
  String _selectedFilter = 'Semua';

  Assignment? get _assignment {
    try {
      final cls = _repository.classrooms.firstWhere((c) => c.id == widget.classId);
      return cls.assignments.firstWhere((a) => a.id == widget.assignmentId);
    } catch (_) {
      return null;
    }
  }

  void _showGradingModal(Submission sub) {
    final gradeCtrl = TextEditingController(text: sub.grade != null ? sub.grade.toString() : '');
    final feedbackCtrl = TextEditingController(text: sub.feedback ?? '');
    String? errorMessage;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.grading_rounded, color: AppColors.primary, size: 22),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Lembar Review & Penilaian',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            Text(
                              'Evaluasi jawaban tugas mahasiswa',
                              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: AppColors.primary,
                            child: Text(
                              sub.studentName.split(' ').map((e) => e[0]).take(2).join(),
                              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sub.studentName,
                                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'NIM: ${sub.studentNim} • ${sub.studentEmail}',
                                  style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey),
                                ),
                                if (sub.submittedAt != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    'Dikirim pada: ${sub.submittedAt}',
                                    style: const TextStyle(fontSize: 11, color: AppColors.greenActive, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Jawaban & Lampiran Mahasiswa:',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (sub.fileName != null) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.attach_file_rounded, color: AppColors.primary, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      sub.fileName!,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryDark,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const Icon(Icons.download_rounded, color: AppColors.primary, size: 18),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          Text(
                            sub.answerText != null && sub.answerText!.isNotEmpty
                                ? sub.answerText!
                                : 'Mahasiswa melampirkan berkas proyek tugas.',
                            style: const TextStyle(fontSize: 12.5, color: AppColors.textDark, height: 1.4),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Nilai (0 - 100) *',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.textDark),
                        ),
                        Row(
                          children: [80, 85, 90, 95, 100].map((score) {
                            return Padding(
                              padding: const EdgeInsets.only(left: 4),
                              child: InkWell(
                                onTap: () {
                                  setModalState(() {
                                    gradeCtrl.text = score.toString();
                                    errorMessage = null;
                                  });
                                },
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '$score',
                                    style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: AppColors.primary),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: gradeCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) {
                        if (errorMessage != null) {
                          setModalState(() => errorMessage = null);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Masukkan angka nilai 0-100',
                        hintStyle: const TextStyle(fontSize: 12.5, color: AppColors.textLightGrey),
                        filled: true,
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        errorText: errorMessage,
                      ),
                    ),

                    const SizedBox(height: 14),

                    CustomTextField(
                      label: 'Catatan / Feedback Dosen',
                      hint: 'Tuliskan catatan apresiasi atau evaluasi untuk mahasiswa...',
                      controller: feedbackCtrl,
                      maxLines: 3,
                    ),

                    const SizedBox(height: 22),

                    CustomButton(
                      text: 'Simpan Nilai & Berikan Feedback',
                      onPressed: () {
                        final gradeText = gradeCtrl.text.trim();
                        final gradeVal = int.tryParse(gradeText);

                        if (gradeVal == null || gradeVal < 0 || gradeVal > 100) {
                          setModalState(() {
                            errorMessage = 'Nilai harus berupa angka antara 0 hingga 100.';
                          });
                          return;
                        }

                        _repository.gradeSubmission(
                          widget.classId,
                          widget.assignmentId,
                          sub.id,
                          gradeVal,
                          feedbackCtrl.text.trim(),
                        );

                        setState(() {});
                        Navigator.pop(ctx);

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                const SizedBox(width: 8),
                                Text('Nilai $gradeVal untuk ${sub.studentName} tersimpan!'),
                              ],
                            ),
                            backgroundColor: AppColors.primaryDark,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final asg = _assignment;
    if (asg == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Tugas')),
        body: const Center(child: Text('Tugas tidak ditemukan.')),
      );
    }

    final submissions = asg.submissions.where((s) {
      if (_selectedFilter == 'Semua') return true;
      if (_selectedFilter == 'Sudah Mengumpulkan') return s.isSubmitted && !s.isGraded;
      if (_selectedFilter == 'Sudah Dinilai') return s.isGraded;
      if (_selectedFilter == 'Belum Mengumpulkan') return !s.isSubmitted;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Penilaian Mahasiswa',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppColors.bannerGradient,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppColors.purpleShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomBadge(
                    label: asg.type.toUpperCase(),
                    textColor: Colors.white,
                    backgroundColor: Colors.white.withValues(alpha: 0.22),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    asg.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined, color: Colors.white70, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        'Deadline: ${asg.deadline}',
                        style: const TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSummaryItem('Total Mahasiswa', '${asg.submissions.length}'),
                        Container(width: 1, height: 24, color: Colors.white24),
                        _buildSummaryItem('Sudah Kumpul', '${asg.submittedCount}'),
                        Container(width: 1, height: 24, color: Colors.white24),
                        _buildSummaryItem('Sudah Dinilai', '${asg.gradedCount}'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['Semua', 'Sudah Mengumpulkan', 'Sudah Dinilai', 'Belum Mengumpulkan'].map((filter) {
                  final isSelected = _selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: isSelected,
                      onSelected: (val) {
                        if (val) setState(() => _selectedFilter = filter);
                      },
                      selectedColor: AppColors.primary,
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: isSelected ? AppColors.primary : AppColors.border,
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? Colors.white : AppColors.textDark,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 14),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Daftar Mahasiswa (${submissions.length})',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
                const Text(
                  'Klik untuk Menilai',
                  style: TextStyle(fontSize: 11.5, color: AppColors.textGrey),
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (submissions.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Icon(Icons.people_outline_rounded, size: 40, color: Colors.grey[400]),
                    const SizedBox(height: 10),
                    Text(
                      'Tidak ada mahasiswa dalam filter "$_selectedFilter"',
                      style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
                    ),
                  ],
                ),
              )
            else
              ...submissions.map((sub) => _buildStudentCard(sub)),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildStudentCard(Submission sub) {
    Color badgeBg;
    Color badgeText;
    String badgeLabel;

    if (!sub.isSubmitted) {
      badgeBg = AppColors.redLight;
      badgeText = AppColors.redAlert;
      badgeLabel = 'Belum Mengumpulkan';
    } else if (sub.isGraded) {
      badgeBg = AppColors.primaryLight;
      badgeText = AppColors.primary;
      badgeLabel = 'Sudah Dinilai (${sub.grade}/100)';
    } else {
      badgeBg = AppColors.greenLight;
      badgeText = AppColors.greenActive;
      badgeLabel = 'Sudah Mengumpulkan';
    }

    return CustomCard(
      onTap: sub.isSubmitted
          ? () => _showGradingModal(sub)
          : () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Mahasiswa belum mengumpulkan tugas ini.'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: sub.isSubmitted ? AppColors.primary : Colors.grey[300],
            child: Text(
              sub.studentName.split(' ').map((e) => e[0]).take(2).join(),
              style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sub.studentName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'NIM: ${sub.studentNim}',
                  style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    CustomBadge(
                      label: badgeLabel,
                      textColor: badgeText,
                      backgroundColor: badgeBg,
                    ),
                    if (sub.isSubmitted && sub.submittedAt != null) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          sub.submittedAt!,
                          style: const TextStyle(fontSize: 10.5, color: AppColors.textLightGrey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
                if (sub.feedback != null && sub.feedback!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Feedback: "${sub.feedback}"',
                    style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppColors.textGrey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          Icon(
            sub.isSubmitted ? Icons.edit_note_rounded : Icons.lock_clock_rounded,
            color: sub.isSubmitted ? AppColors.primary : Colors.grey[400],
            size: 24,
          ),
        ],
      ),
    );
  }
}

