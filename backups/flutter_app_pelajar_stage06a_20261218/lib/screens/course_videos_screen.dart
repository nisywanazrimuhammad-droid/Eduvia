import 'package:flutter/material.dart';
import '../models/course_model.dart';
import 'main_navigation_screen.dart';

/// Halaman Detail Daftar Video Materi Kursus Saya
/// Mengimplementasikan Frame 2 (Mobile), Frame 3 (Web), Frame 4 (Python),
/// serta Pop-up Dialog Frame 5, Frame 6, & Frame 7.
class CourseVideosScreen extends StatelessWidget {
  final MyCourseItem course;
  final VoidCallback? onBack;
  final bool showBottomNav;

  const CourseVideosScreen({
    super.key,
    required this.course,
    this.onBack,
    this.showBottomNav = true,
  });

  static const Color cyanAppBar = Color(0xFF9CE7E9);
  static const Color navBgColor = Color(0xFF88E2E5);
  static const Color bottomCardColor = Color(0xFFE1E1E1);

  /// Menampilkan Pop-up Dialog: "Fitur sedang dalam Tahap Pengembangan Terima Kasih" (Frame 5, 6, & 7)
  static void showDevelopingFeatureDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 36),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Fitur sedang dalam Tahap\nPengembangan Terima\nKasih',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF1E1E1E),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: 86,
                height: 34,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cyanAppBar,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'Oke',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleBack(BuildContext context) {
    if (onBack != null) {
      onBack!();
    } else if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void _handleBottomNavTap(BuildContext context, int index) {
    if (index == 2) {
      // Tab "Kursus Saya" sudah aktif, kembali ke daftar kursus
      _handleBack(context);
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => MainNavigationScreen(initialIndex: index),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: cyanAppBar,
        elevation: 0,
        toolbarHeight: 56,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => _handleBack(context),
        ),
        title: const Text(
          'Kursus Saya',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        itemCount: 3, // 3 video cards per kursus sesuai Figma
        separatorBuilder: (context, index) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          return _buildVideoCard(context, index);
        },
      ),
      bottomNavigationBar: showBottomNav ? _buildBottomNavigationBar(context) : null,
    );
  }

  Widget _buildVideoCard(BuildContext context, int index) {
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => showDevelopingFeatureDialog(context),
          borderRadius: BorderRadius.circular(14),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Banner Gambar dengan Opacity semi-transparan (~0.65)
                    Opacity(
                      opacity: 0.65,
                      child: Image.asset(
                        course.assetImage,
                        height: 110,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            _buildFallbackBanner(course, dimmed: true),
                      ),
                    ),

                    // Bagian Informasi Bawah dengan warna background abu-abu muda #E1E1E1
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      color: bottomCardColor,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: Color(0xFF777777),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            course.instructor,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF888888),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Tombol Play Lingkaran Gelap Semi-Transparan di Tengah
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.fromRGBO(74, 74, 74, 0.85),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackBanner(MyCourseItem item, {bool dimmed = false}) {
    return Container(
      height: 110,
      width: double.infinity,
      color: dimmed
          ? item.fallbackColor.withValues(alpha: 0.65)
          : item.fallbackColor,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(item.fallbackIcon, size: 36, color: Colors.white),
            const SizedBox(height: 4),
            Text(
              item.fallbackLabel,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    return Container(
      height: 64,
      decoration: const BoxDecoration(
        color: navBgColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(context, 0, Icons.home_filled, 'Beranda', false),
            _buildNavItem(context, 1, Icons.search, 'Explore', false),
            _buildNavItem(context, 2, Icons.menu_book_rounded, 'Kursus Saya', true),
            _buildNavItem(context, 3, Icons.person, 'Profile', false),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    int index,
    IconData icon,
    String label,
    bool isSelected,
  ) {
    return Expanded(
      child: InkWell(
        onTap: () => _handleBottomNavTap(context, index),
        borderRadius: BorderRadius.circular(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected ? Colors.black : const Color(0xFF222222),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? Colors.black : const Color(0xFF222222),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
