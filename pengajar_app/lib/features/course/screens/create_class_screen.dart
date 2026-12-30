import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../data/dummy_repository.dart';
import '../../../models/class_model.dart';
import '../../../services/api_client.dart';

class CreateClassScreen extends StatefulWidget {
  const CreateClassScreen({super.key});

  @override
  State<CreateClassScreen> createState() => _CreateClassScreenState();
}

class _CreateClassScreenState extends State<CreateClassScreen> {
  final _repository = ClassroomRepository.instance;

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _codeCtrl = TextEditingController();
  final TextEditingController _roomCtrl = TextEditingController();
  final TextEditingController _scheduleCtrl = TextEditingController();
  final TextEditingController _semesterCtrl = TextEditingController(text: 'Semester Ganjil 2026/2027');
  final TextEditingController _deptCtrl = TextEditingController(text: 'S1 Teknik Informatika');
  final TextEditingController _descCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _codeCtrl.text = 'TI-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _roomCtrl.dispose();
    _scheduleCtrl.dispose();
    _semesterCtrl.dispose();
    _deptCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitClass() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama mata kuliah tidak boleh kosong.'),
          backgroundColor: AppColors.redAlert,
        ),
      );
      return;
    }

    final description = _descCtrl.text.trim().isNotEmpty
        ? _descCtrl.text.trim()
        : 'Kelas mata kuliah $name yang diampu oleh ${_repository.lecturer.name}.';

    if (AppState.instance.isAuthenticated) {
      try {
        await AppState.instance.createCourseOnApi(
          title: name,
          categoryLabel: 'Pemrograman',
          description: description,
          price: 199000,
          status: 'active',
          semester: _semesterCtrl.text.trim(),
          room: _roomCtrl.text.trim(),
          scheduleSummary: _scheduleCtrl.text.trim(),
        );
      } on ApiException catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message), backgroundColor: AppColors.redAlert),
          );
        }
        return;
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal membuat kelas ke server: $e'),
              backgroundColor: AppColors.redAlert,
            ),
          );
        }
        return;
      }
    } else {
      final newClass = Classroom(
        id: 'cls-${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        code: _codeCtrl.text.trim().isNotEmpty ? _codeCtrl.text.trim() : 'TI-NEW',
        room: _roomCtrl.text.trim().isNotEmpty ? _roomCtrl.text.trim() : 'Ruang Teori R.201',
        schedule: _scheduleCtrl.text.trim().isNotEmpty ? _scheduleCtrl.text.trim() : 'Senin, 08:00 WIB',
        semester: _semesterCtrl.text.trim().isNotEmpty ? _semesterCtrl.text.trim() : 'Semester Ganjil 2026/2027',
        studentCount: 30,
        description: description,
        bannerColor: AppColors.primary,
        bannerColorEnd: AppColors.royalPurple,
        icon: Icons.menu_book_rounded,
        assignments: [],
        materials: [],
        forumPosts: [],
        students: _repository.classrooms.isNotEmpty ? _repository.classrooms.first.students : [],
      );

      _repository.addClassroom(newClass);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text('Kelas "$name" berhasil dibuat!'),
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
        title: const Text(
          'Buat Kelas Baru',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
            boxShadow: AppColors.softShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Informasi Kelas & Mata Kuliah',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              const SizedBox(height: 4),
              const Text(
                'Lengkapi jadwal dan ruangan untuk diterbitkan ke portal mahasiswa.',
                style: TextStyle(fontSize: 12.5, color: AppColors.textGrey),
              ),
              const SizedBox(height: 20),

              CustomTextField(
                label: 'Nama Mata Kuliah',
                hint: 'Contoh: Pemrograman Mobile (Flutter)',
                controller: _nameCtrl,
                prefixIcon: Icons.menu_book_rounded,
                isRequired: true,
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Program Studi',
                      hint: 'S1 Teknik Informatika',
                      controller: _deptCtrl,
                      prefixIcon: Icons.school_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      label: 'Kode Kelas',
                      hint: 'TI-MOB-4A',
                      controller: _codeCtrl,
                      prefixIcon: Icons.qr_code_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              CustomTextField(
                label: 'Semester / Periode',
                hint: 'Semester Ganjil 2026/2027',
                controller: _semesterCtrl,
                prefixIcon: Icons.calendar_today_rounded,
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'Jadwal (Hari & Jam)',
                      hint: 'Senin, 08:00 WIB',
                      controller: _scheduleCtrl,
                      prefixIcon: Icons.access_time_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      label: 'Ruangan / Lab',
                      hint: 'Lab Multimedia 2',
                      controller: _roomCtrl,
                      prefixIcon: Icons.meeting_room_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              CustomTextField(
                label: 'Deskripsi / Silabus Ringkas',
                hint: 'Uraikan target pembelajaran mata kuliah ini...',
                controller: _descCtrl,
                prefixIcon: Icons.description_outlined,
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              CustomButton(
                text: 'Simpan & Terbitkan Kelas',
                icon: Icons.check_circle_outline_rounded,
                onPressed: _submitClass,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

