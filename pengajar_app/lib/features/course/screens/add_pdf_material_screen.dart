import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dashed_border_painter.dart';
import '../../../core/state/app_state.dart';
import '../../../services/api_client.dart';

class AddPdfMaterialScreen extends StatefulWidget {
  final String courseTitle;

  const AddPdfMaterialScreen({
    super.key,
    this.courseTitle = 'Pemrograman Web',
  });

  @override
  State<AddPdfMaterialScreen> createState() => _AddPdfMaterialScreenState();
}

class _AddPdfMaterialScreenState extends State<AddPdfMaterialScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  bool _hasUploadedPdf = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _saveDocument() async {
    if (_isSaving) return;
    final title = _titleController.text.trim();
    final finalTitle = title.isNotEmpty ? title : 'Cheat Sheet Tag HTML5';

    setState(() => _isSaving = true);
    try {
      final newModule = await AppState.instance.addModuleOnApi(
        courseIdOrTitle: widget.courseTitle,
        title: finalTitle,
        type: 'pdf',
        durationLabel: 'Dokumen PDF • Siap Unduh',
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Dokumen "$finalTitle" berhasil ditambahkan!',
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

      Navigator.pop(context, {
        'title': finalTitle,
        'duration': 'Dokumen PDF • Siap Unduh',
        'type': 'pdf',
        'module': newModule,
      });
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
            content: Text('Gagal menyimpan modul PDF: $e'),
            backgroundColor: AppColors.redAlert,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textHeading),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Tambah File PDF/PPT',
          style: TextStyle(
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
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Label 1: Judul Ringkasan Dokumen
                      const Text(
                        'Judul Ringkasan Dokumen',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textHeading,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _titleController,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textHeading,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Contoh: Cheat Sheet Tag HTML5',
                          hintStyle: const TextStyle(color: AppColors.authHint, fontSize: 14),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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

                      // Label 2: Unggah Dokumen Pendukung
                      const Text(
                        'Unggah Dokumen Pendukung',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textHeading,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Kotak Dashed Upload PDF
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _hasUploadedPdf = !_hasUploadedPdf;
                          });
                        },
                        child: CustomPaint(
                          painter: const DashedBorderPainter(
                            color: Color(0xFFA594F9),
                            radius: 14,
                            strokeWidth: 1.5,
                            dashLength: 6,
                            gapLength: 4,
                          ),
                          child: Container(
                            width: double.infinity,
                            height: 95,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFBFBFE),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: _hasUploadedPdf
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: const [
                                        Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 22),
                                        SizedBox(width: 8),
                                        Text(
                                          'cheat_sheet_html5.pdf (3.2 MB)',
                                          style: TextStyle(
                                            color: Color(0xFF1E1B39),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: const [
                                            Text('📑 ', style: TextStyle(fontSize: 16)),
                                            Text(
                                              'Upload File PDF',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.buttonPurple,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        const Text(
                                          'Format PDF atau PPT, maks 50MB',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF6E7191),
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Tombol Sticky Bawah: Simpan Dokumen
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveDocument,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Simpan Dokumen',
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

