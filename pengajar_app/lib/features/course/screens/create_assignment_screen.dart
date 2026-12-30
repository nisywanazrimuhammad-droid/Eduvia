import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../data/dummy_repository.dart';
import '../../../models/class_model.dart';

class CreateAssignmentScreen extends StatefulWidget {
  final String classId;
  final String className;

  const CreateAssignmentScreen({
    super.key,
    required this.classId,
    required this.className,
  });

  @override
  State<CreateAssignmentScreen> createState() => _CreateAssignmentScreenState();
}

class _CreateAssignmentScreenState extends State<CreateAssignmentScreen> {
  final _repository = ClassroomRepository.instance;

  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  final TextEditingController _pointsCtrl = TextEditingController(text: '100');

  String _selectedType = 'Tugas';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 7));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 23, minute: 59);

  final List<QuestionItem> _questions = [];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _pointsCtrl.dispose();
    super.dispose();
  }

  String get _formattedDeadline {
    final months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    final d = _selectedDate.day;
    final m = months[_selectedDate.month - 1];
    final y = _selectedDate.year;
    final h = _selectedTime.hour.toString().padLeft(2, '0');
    final min = _selectedTime.minute.toString().padLeft(2, '0');
    return '$d $m $y, $h:$min WIB';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.textDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _openAddQuestionDialog() {
    String qType = 'multiple_choice';
    final qTextCtrl = TextEditingController();
    final optACtrl = TextEditingController();
    final optBCtrl = TextEditingController();
    final optCCtrl = TextEditingController();
    final optDCtrl = TextEditingController();
    final ptsCtrl = TextEditingController(text: '25');
    int correctIdx = 0;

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
                    const Text(
                      'Tambah Butir Soal',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 14),

                    const Text(
                      'Tipe Pertanyaan',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Pilihan Ganda')),
                            selected: qType == 'multiple_choice',
                            onSelected: (val) {
                              if (val) setModalState(() => qType = 'multiple_choice');
                            },
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              color: qType == 'multiple_choice' ? Colors.white : AppColors.textDark,
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ChoiceChip(
                            label: const Center(child: Text('Pertanyaan Essay')),
                            selected: qType == 'essay',
                            onSelected: (val) {
                              if (val) setModalState(() => qType = 'essay');
                            },
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              color: qType == 'essay' ? Colors.white : AppColors.textDark,
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    CustomTextField(
                      label: 'Kalimat Pertanyaan / Soal',
                      hint: 'Tuliskan pertanyaan untuk mahasiswa...',
                      controller: qTextCtrl,
                      maxLines: 3,
                    ),

                    if (qType == 'multiple_choice') ...[
                      const SizedBox(height: 14),
                      const Text(
                        'Opsi Jawaban & Kunci Jawaban Benar (Pilih Radio)',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textDark),
                      ),
                      const SizedBox(height: 8),
                      _buildOptionRow('A', optACtrl, 0, correctIdx, (idx) {
                        setModalState(() => correctIdx = idx);
                      }),
                      _buildOptionRow('B', optBCtrl, 1, correctIdx, (idx) {
                        setModalState(() => correctIdx = idx);
                      }),
                      _buildOptionRow('C', optCCtrl, 2, correctIdx, (idx) {
                        setModalState(() => correctIdx = idx);
                      }),
                      _buildOptionRow('D', optDCtrl, 3, correctIdx, (idx) {
                        setModalState(() => correctIdx = idx);
                      }),
                    ],

                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Text(
                          'Bobot Poin Soal:',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textDark),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 80,
                          child: TextField(
                            controller: ptsCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              filled: true,
                              fillColor: AppColors.background,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: AppColors.border),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    CustomButton(
                      text: 'Simpan Soal',
                      onPressed: () {
                        final text = qTextCtrl.text.trim();
                        if (text.isEmpty) return;

                        List<String> options = [];
                        if (qType == 'multiple_choice') {
                          options = [
                            optACtrl.text.trim().isNotEmpty ? optACtrl.text.trim() : 'Pilihan A',
                            optBCtrl.text.trim().isNotEmpty ? optBCtrl.text.trim() : 'Pilihan B',
                            optCCtrl.text.trim().isNotEmpty ? optCCtrl.text.trim() : 'Pilihan C',
                            optDCtrl.text.trim().isNotEmpty ? optDCtrl.text.trim() : 'Pilihan D',
                          ];
                        }

                        final newQuestion = QuestionItem(
                          id: 'q-${DateTime.now().millisecondsSinceEpoch}',
                          questionText: text,
                          type: qType,
                          options: options,
                          correctAnswerIndex: correctIdx,
                          points: int.tryParse(ptsCtrl.text.trim()) ?? 25,
                        );

                        setState(() {
                          _questions.add(newQuestion);
                        });

                        Navigator.pop(ctx);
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

  Widget _buildOptionRow(String label, TextEditingController ctrl, int idx, int correctIdx, Function(int) onSelect) {
    final isCorrect = correctIdx == idx;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          InkWell(
            onTap: () => onSelect(idx),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isCorrect ? AppColors.primary : AppColors.textLightGrey,
                    width: 2,
                  ),
                ),
                child: isCorrect
                    ? Center(
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.primary,
                          ),
                        ),
                      )
                    : null,
              ),
            ),
          ),
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isCorrect ? AppColors.primaryLight : AppColors.background,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: isCorrect ? AppColors.primary : AppColors.border),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: isCorrect ? AppColors.primaryDark : AppColors.textDark,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: ctrl,
              decoration: InputDecoration(
                hintText: 'Pilihan jawaban $label',
                hintStyle: const TextStyle(fontSize: 12, color: AppColors.textLightGrey),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _submitAssignment() {
    final title = _titleCtrl.text.trim();
    final desc = _descCtrl.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Judul tugas/kuis tidak boleh kosong!'),
          backgroundColor: AppColors.redAlert,
        ),
      );
      return;
    }

    final newAssignment = Assignment(
      id: 'asg-${DateTime.now().millisecondsSinceEpoch}',
      classId: widget.classId,
      className: widget.className,
      title: title,
      description: desc.isNotEmpty ? desc : 'Silakan kerjakan tugas dengan teliti sesuai instruksi pengajar.',
      type: _selectedType,
      deadline: _formattedDeadline,
      maxPoints: int.tryParse(_pointsCtrl.text.trim()) ?? 100,
      questions: _questions,
      submissions: [
        Submission(
          id: 'sub-${DateTime.now().millisecondsSinceEpoch}-1',
          studentId: 's1',
          studentName: 'Rizky Ramadhan',
          studentNim: '2201082001',
          studentEmail: 'rizky.ramadhan@mhs.eduvia.ac.id',
          isSubmitted: true,
          submittedAt: 'Baru saja',
          fileName: 'tugas_${title.replaceAll(' ', '_').toLowerCase()}.zip',
          answerText: 'Selamat siang Bapak/Ibu Dosen, saya telah menyelesaikan pengerjaan $title ini tepat waktu.',
          grade: null,
          feedback: null,
          isGraded: false,
        ),
        Submission(
          id: 'sub-${DateTime.now().millisecondsSinceEpoch}-2',
          studentId: 's2',
          studentName: 'Siti Nur Aisyah',
          studentNim: '2201082002',
          studentEmail: 'siti.aisyah@mhs.eduvia.ac.id',
          isSubmitted: false,
          submittedAt: null,
          fileName: null,
          answerText: null,
          grade: null,
          feedback: null,
          isGraded: false,
        ),
      ],
    );

    _repository.addAssignment(widget.classId, newAssignment);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text('$_selectedType "$title" berhasil diterbitkan!'),
          ],
        ),
        backgroundColor: AppColors.primaryDark,
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Buat $_selectedType Baru',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: ['Tugas', 'Kuis'].map((type) {
                  final isSelected = _selectedType == type;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedType = type;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              type == 'Tugas' ? Icons.assignment_outlined : Icons.quiz_outlined,
                              color: isSelected ? Colors.white : AppColors.textGrey,
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              type,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isSelected ? Colors.white : AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 18),

            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextField(
                    label: 'Judul $_selectedType',
                    hint: _selectedType == 'Tugas'
                        ? 'Contoh: Tugas 2: Pembuatan API & State Management'
                        : 'Contoh: Kuis 1: Konsep Dasar Widget & Dart',
                    controller: _titleCtrl,
                    isRequired: true,
                  ),
                  const SizedBox(height: 14),

                  CustomTextField(
                    label: 'Deskripsi & Petunjuk Pengerjaan',
                    hint: 'Tuliskan instruksi jelas, kriteria penilaian, dan format pengumpulan...',
                    controller: _descCtrl,
                    maxLines: 4,
                  ),
                  const SizedBox(height: 14),

                  const Text(
                    'Tenggat Waktu Pengumpulan (Deadline) *',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today_rounded, size: 16, color: AppColors.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textDark),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: _pickTime,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.access_time_rounded, size: 16, color: AppColors.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')} WIB',
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textDark),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  CustomTextField(
                    label: 'Nilai Maksimal (Poin)',
                    hint: '100',
                    controller: _pointsCtrl,
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.quiz_rounded, color: AppColors.primary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Daftar Soal (${_questions.length})',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                      TextButton.icon(
                        onPressed: _openAddQuestionDialog,
                        icon: const Icon(Icons.add_circle_outline_rounded, size: 16, color: AppColors.primary),
                        label: const Text(
                          'Tambah Soal',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  if (_questions.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.post_add_rounded, size: 36, color: AppColors.textLightGrey),
                          SizedBox(height: 8),
                          Text(
                            'Belum ada butir soal ditambahkan.',
                            style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Klik "Tambah Soal" untuk membuat butir soal pilihan ganda atau essay.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 11.5, color: AppColors.textLightGrey),
                          ),
                        ],
                      ),
                    )
                  else
                    ..._questions.asMap().entries.map((entry) {
                      final i = entry.key;
                      final q = entry.value;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryLight,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          q.type == 'multiple_choice' ? 'Pilihan Ganda' : 'Essay',
                                          style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${q.points} Poin',
                                        style: const TextStyle(fontSize: 10, color: AppColors.textGrey),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    q.questionText,
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.textDark),
                                  ),
                                  if (q.type == 'multiple_choice' && q.options.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Kunci: ${['A', 'B', 'C', 'D'][q.correctAnswerIndex]} - ${q.options[q.correctAnswerIndex]}',
                                      style: const TextStyle(fontSize: 11, color: AppColors.greenActive, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.redAlert),
                              onPressed: () {
                                setState(() {
                                  _questions.removeAt(i);
                                });
                              },
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),

            const SizedBox(height: 24),

            CustomButton(
              text: 'Terbitkan $_selectedType',
              icon: Icons.send_rounded,
              onPressed: _submitAssignment,
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
