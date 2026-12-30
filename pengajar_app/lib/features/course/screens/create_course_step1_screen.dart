import 'package:flutter/material.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../services/api_client.dart';
import '../widgets/course_modals.dart';
import 'create_course_step2_screen.dart';

class CreateCourseStep1Screen extends StatefulWidget {
  const CreateCourseStep1Screen({super.key});

  @override
  State<CreateCourseStep1Screen> createState() => _CreateCourseStep1ScreenState();
}

class _CreateCourseStep1ScreenState extends State<CreateCourseStep1Screen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  String _selectedCategory = 'Pemrograman';
  bool _isSavingDraft = false;

  final List<String> _fallbackCategories = const [
    'Pemrograman',
    'Desain UI/UX',
    'Mobile App',
    'AI & Data',
  ];

  List<String> get _categories {
    if (AppState.instance.isAuthenticated &&
        AppState.instance.categories.isNotEmpty) {
      return AppState.instance.categories
          .map((c) => c['name']?.toString() ?? '')
          .where((n) => n.isNotEmpty)
          .toList();
    }
    return _fallbackCategories;
  }

  @override
  void initState() {
    super.initState();
    if (_categories.isNotEmpty) {
      _selectedCategory = _categories.first;
    }
    if (AppState.instance.isAuthenticated &&
        AppState.instance.categories.isEmpty) {
      AppState.instance.refreshCategories().then((_) {
        if (mounted && _categories.isNotEmpty) {
          setState(() {
            if (!_categories.contains(_selectedCategory)) {
              _selectedCategory = _categories.first;
            }
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _handleSaveDraft() async {
    if (!AppState.instance.isAuthenticated ||
        _titleController.text.trim().isEmpty) {
      CourseModals.showDraftModal(context);
      return;
    }
    if (_isSavingDraft) return;
    setState(() => _isSavingDraft = true);
    try {
      await AppState.instance.createCourseOnApi(
        title: _titleController.text.trim(),
        categoryLabel: _selectedCategory,
        description: _descController.text.trim(),
        price: 0,
        status: 'draft',
      );
      if (mounted) {
        CourseModals.showDraftModal(context);
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.redAlert),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan draft: $e'),
            backgroundColor: AppColors.redAlert,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingDraft = false);
    }
  }

  void _handleNextStep() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap masukkan judul kursus terlebih dahulu.'),
          backgroundColor: AppColors.redAlert,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateCourseStep2Screen(
          title: title,
          category: _selectedCategory,
          description: _descController.text.trim(),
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
          'Buat Kursus (1/2)',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Label 1: Judul Kursus
                  const Text(
                    'Judul Kursus',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textHeading,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _titleController,
                    style: const TextStyle(fontSize: 14, color: AppColors.textHeading),
                    decoration: InputDecoration(
                      hintText: 'Contoh: Pemrograman Flutter',
                      hintStyle: const TextStyle(fontSize: 14, color: AppColors.authHint),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2DDFE), width: 1.2),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2DDFE), width: 1.2),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.buttonPurple, width: 1.5),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Label 2: Kategori
                  const Text(
                    'Kategori',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textHeading,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    items: _categories.map((cat) {
                      return DropdownMenuItem<String>(
                        value: cat,
                        child: Text(cat, style: const TextStyle(fontSize: 14, color: AppColors.textHeading)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedCategory = val;
                        });
                      }
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2DDFE), width: 1.2),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2DDFE), width: 1.2),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.buttonPurple, width: 1.5),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Label 3: Deskripsi Lengkap
                  const Text(
                    'Deskripsi Lengkap',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textHeading,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descController,
                    maxLines: 5,
                    style: const TextStyle(fontSize: 14, color: AppColors.textHeading),
                    decoration: InputDecoration(
                      hintText: 'Jelaskan apa saja yang dipelajari siswa...',
                      hintStyle: const TextStyle(fontSize: 14, color: AppColors.authHint),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2DDFE), width: 1.2),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2DDFE), width: 1.2),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.buttonPurple, width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Action Bar (Row 2 Tombol)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFF0EDFD), width: 1.2)),
            ),
            child: Row(
              children: [
                // Tombol "Simpan Draft"
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: _handleSaveDraft,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.buttonPurple, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Simpan Draft',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.buttonPurple,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Tombol "Lanjut Step 2 ➔"
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _handleNextStep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonPurple,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Lanjut Step 2 ➔',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
