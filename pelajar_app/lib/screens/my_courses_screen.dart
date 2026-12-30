import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../services/app_service.dart';
import '../widgets/course_thumbnail.dart';
import 'course_videos_screen.dart';

/// Halaman Kursus Saya EDUVIA
/// Mengimplementasikan Frame 1 (Daftar Kursus yang telah dibeli dengan Tombol "Mulai" & Tombol "Hapus"),
/// Tampilan Kosong jika belum ada kursus yang dibeli,
/// serta mengalir ke Halaman Detail Video (Frame 2, 3, & 4).
class MyCoursesScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;
  final MyCourseItem? initialCourse;

  const MyCoursesScreen({
    super.key,
    this.onBackToHome,
    this.initialCourse,
  });

  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen> {
  MyCourseItem? _selectedCourse;

  static const Color cyanAppBar = Color(0xFF9CE7E9);
  static const Color cyanButton = Color(0xFF9CE7E9);

  bool get _isWidgetTestBinding => WidgetsBinding.instance.runtimeType
      .toString()
      .contains('TestWidgetsFlutterBinding');

  @override
  void initState() {
    super.initState();
    _selectedCourse = widget.initialCourse;
    AppService.instance.addListener(_onServiceChanged);
    if (!_isWidgetTestBinding) {
      AppService.instance.refreshMyCoursesFromApi();
    }
  }

  @override
  void dispose() {
    AppService.instance.removeListener(_onServiceChanged);
    super.dispose();
  }

  void _onServiceChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(covariant MyCoursesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCourse != oldWidget.initialCourse) {
      _selectedCourse = widget.initialCourse;
    }
  }

  void _handleBack() {
    if (_selectedCourse != null) {
      setState(() {
        _selectedCourse = null;
      });
    } else if (widget.onBackToHome != null) {
      widget.onBackToHome!();
    } else if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void _onCourseStart(MyCourseItem course) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CourseVideosScreen(course: course),
      ),
    );
  }

  /// Menampilkan dialog konfirmasi hapus 1 kursus dari Kursus Saya
  void _confirmDeleteCourse(Course course) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 42),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
          decoration: BoxDecoration(
            color: const Color.fromRGBO(90, 88, 88, 0.92),
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Center(
                  child: Icon(
                    Icons.delete_outline,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Apakah Anda yakin ingin\nmenghapus kursus\n"${course.title}" ?',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 74,
                    height: 28,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogCtx);
                        AppService.instance.removePurchasedCourse(course);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFADEFBC),
                        foregroundColor: Colors.black,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Yaa',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 74,
                    height: 28,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogCtx),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC72626),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Tidak',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Menampilkan dialog konfirmasi membersihkan seluruh kursus
  void _confirmClearAllCourses() {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 42),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 22),
          decoration: BoxDecoration(
            color: const Color.fromRGBO(90, 88, 88, 0.92),
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Center(
                  child: Icon(
                    Icons.delete_sweep_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Apakah Anda yakin ingin\nmembersihkan seluruh kursus\ndari Kursus Saya ?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 74,
                    height: 28,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogCtx);
                        AppService.instance.clearPurchasedCourses();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFADEFBC),
                        foregroundColor: Colors.black,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Yaa',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 74,
                    height: 28,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogCtx),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC72626),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Tidak',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedCourse != null) {
      return CourseVideosScreen(
        course: _selectedCourse!,
        onBack: _handleBack,
        showBottomNav: false, // Ditangani oleh Scaffold / MainNavigationScreen
      );
    }

    final purchasedCourses = AppService.instance.myPurchasedCourses;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: cyanAppBar,
        elevation: 0,
        toolbarHeight: 56,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: _handleBack,
        ),
        title: const Text(
          'Kursus Saya',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (purchasedCourses.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.black, size: 22),
              tooltip: 'Bersihkan Semua Kursus',
              onPressed: _confirmClearAllCourses,
            ),
        ],
      ),
      body: purchasedCourses.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(
                      Icons.menu_book_outlined,
                      size: 70,
                      color: Color(0xFFCBD5E1),
                    ),
                    SizedBox(height: 14),
                    Text(
                      'Belum Ada Kursus yang Dibeli.\nSilakan beli kursus terlebih dahulu di Beranda atau Katalog.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF555555),
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              itemCount: purchasedCourses.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final course = purchasedCourses[index];
                return _buildCourseCard(course);
              },
            ),
    );
  }

  Widget _buildCourseCard(Course course) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12, width: 0.8),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Kursus Bagian Atas
            CourseThumbnail(
              thumbnailUrl: course.thumbnailUrl,
              assetImage: course.assetImage,
              fallbackColor: course.fallbackColor,
              fallbackIcon: course.fallbackIcon,
              height: 110,
              width: double.infinity,
              fallbackLabel: _resolveFallbackLabel(course),
            ),

            // Informasi Kursus & Tombol "Hapus" & Tombol "Mulai" Bagian Bawah
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          course.instructor,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF666666),
                          ),
                        ),
                        if (course.enrollmentId != null ||
                            course.schedules.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              if (course.enrollmentId != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE0F7FA),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Progres ${course.progressPercent.round()}%',
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF006064),
                                    ),
                                  ),
                                ),
                              if (course.schedules.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F5E9),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${course.schedules.length} Kelas Live',
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1B5E20),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  // Tombol Ikon Hapus Kursus
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Color(0xFFE53935),
                      size: 22,
                    ),
                    tooltip: 'Hapus Kursus',
                    onPressed: () => _confirmDeleteCourse(course),
                  ),
                  const SizedBox(width: 4),

                  // Tombol Kapsul "Mulai"
                  SizedBox(
                    width: 76,
                    height: 26,
                    child: ElevatedButton(
                      onPressed: () => _onCourseStart(course.toMyCourseItem()),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: cyanButton,
                        foregroundColor: Colors.black,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Mulai',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _resolveFallbackLabel(Course item) {
    final lower = item.title.toLowerCase();
    if (lower.contains('mobile') || lower.contains('flutter')) {
      return 'Flutter Tutorial';
    }
    if (lower.contains('web') || lower.contains('laravel')) {
      return 'Laravel Tutorials';
    }
    if (lower.contains('python')) {
      return 'python';
    }
    return item.title;
  }
}
