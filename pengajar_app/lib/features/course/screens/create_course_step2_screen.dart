import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/state/app_state.dart';
import '../../../services/api_client.dart';
import '../widgets/course_modals.dart';

class CreateCourseStep2Screen extends StatefulWidget {
  final String? title;
  final String? category;
  final String? description;

  const CreateCourseStep2Screen({
    super.key,
    this.title,
    this.category,
    this.description,
  });

  @override
  State<CreateCourseStep2Screen> createState() => _CreateCourseStep2ScreenState();
}

class _CreateCourseStep2ScreenState extends State<CreateCourseStep2Screen> {
  final TextEditingController _priceController = TextEditingController(text: 'Rp 199.000');
  bool _hasUploadedThumbnail = false;
  bool _isPublishing = false;

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  void _handleValidationTest() {
    CourseModals.showValidationModal(context);
  }

  Future<void> _handlePublish() async {
    if (_isPublishing) return;

    final title = (widget.title != null && widget.title!.trim().isNotEmpty)
        ? widget.title!.trim()
        : 'Pemrograman Baru';
    final cleanPriceDigits =
        _priceController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final double numericPrice = double.tryParse(cleanPriceDigits) ?? 199000.0;
    final category = widget.category ?? 'Web';

    setState(() => _isPublishing = true);
    try {
      await AppState.instance.createCourseOnApi(
        title: title,
        categoryLabel: category,
        description: widget.description ?? '',
        price: numericPrice,
        status: 'active',
      );

      if (mounted) {
        Navigator.pushNamed(
          context,
          '/course_publish_success',
          arguments: title,
        );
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
            content: Text('Gagal mempublikasikan kelas: $e'),
            backgroundColor: AppColors.redAlert,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isPublishing = false);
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
          'Atur Harga & Cover',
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
                  // Label 1: Harga Tiket Kursus (Rp)
                  const Text(
                    'Harga Tiket Kursus (Rp)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textHeading,
                    ),
                  ),
                  const SizedBox(height: 8),

                  TextFormField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textHeading,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Rp 199.000',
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

                  const SizedBox(height: 24),

                  // Label 2: Unggah Gambar Cover
                  const Text(
                    'Unggah Gambar Cover',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textHeading,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Kotak Upload Dotted / Dashed Border
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _hasUploadedThumbnail = !_hasUploadedThumbnail;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            _hasUploadedThumbnail
                                ? 'Cover thumbnail berhasil diunggah!'
                                : 'Thumbnail dibatalkan.',
                          ),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                    child: CustomPaint(
                      painter: _DashedBorderPainter(
                        color: const Color(0xFFA594F9),
                        radius: 14,
                        strokeWidth: 1.5,
                        dashLength: 6,
                        gapLength: 4,
                      ),
                      child: Container(
                        width: double.infinity,
                        height: 110,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBFBFE),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _hasUploadedThumbnail
                                        ? Icons.check_circle_rounded
                                        : Icons.photo_camera_rounded,
                                    color: _hasUploadedThumbnail
                                        ? const Color(0xFF22C55E)
                                        : AppColors.buttonPurple,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _hasUploadedThumbnail
                                        ? 'Thumbnail Terunggah'
                                        : 'Upload Thumbnail',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: _hasUploadedThumbnail
                                          ? const Color(0xFF22C55E)
                                          : AppColors.buttonPurple,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                '1280 x 720 px, maks 5MB',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFA0A3BD),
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

          // Bottom Action Row (Row 2 Tombol: Tes Validasi & Publikasikan!)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFF0EDFD), width: 1.2)),
            ),
            child: Row(
              children: [
                // Tombol 1: "Tes Validasi"
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: _handleValidationTest,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.buttonPurple, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Tes Validasi',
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

                // Tombol 2: "Publikasikan!"
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isPublishing ? null : _handlePublish,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonPurple,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isPublishing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Publikasikan!',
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

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;

  _DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
    required this.dashLength,
    required this.gapLength,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(radius),
        ),
      );

    final pathMetrics = path.computeMetrics();
    for (final metric in pathMetrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final double len = (distance + dashLength < metric.length)
            ? dashLength
            : metric.length - distance;
        final extractPath = metric.extractPath(distance, distance + len);
        canvas.drawPath(extractPath, paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
