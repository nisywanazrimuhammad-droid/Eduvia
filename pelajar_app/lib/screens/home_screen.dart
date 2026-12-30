import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../services/app_service.dart';
import '../widgets/course_thumbnail.dart';
import 'cart_screen.dart';
import 'course_detail_screen.dart';
import 'explore_catalog_screen.dart';
import 'notification_screen.dart';

/// Halaman Beranda EDUVIA
class HomeScreen extends StatefulWidget {
  final void Function(String category)? onNavigateToExplore;

  const HomeScreen({
    super.key,
    this.onNavigateToExplore,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color cyanGradientTop = Color(0xFF88E2E5);
  static const Color cyanBanner = Color(0xFF9CE7E9);
  static const Color pricePurple = Color(0xFF520BE1);

  bool get _isWidgetTestBinding => WidgetsBinding.instance.runtimeType
      .toString()
      .contains('TestWidgetsFlutterBinding');

  @override
  void initState() {
    super.initState();
    if (!_isWidgetTestBinding) {
      AppService.instance.loadPublicCatalog();
    }
  }

  void _openExplore(BuildContext context, [String category = 'Semua']) {
    if (widget.onNavigateToExplore != null) {
      widget.onNavigateToExplore!(category);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ExploreCatalogScreen(initialCategory: category),
        ),
      );
    }
  }

  void _onCourseCardTapped(BuildContext context, Course course) {
    if (course.canPurchaseOrOpen) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CourseDetailScreen(course: course),
        ),
      );
    } else {
      ExploreCatalogScreen.showUnavailableDialog(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppService.instance,
      builder: (context, _) {
        final popularCourses = AppService.instance.effectivePopularCourses;
        return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==========================================
            // HEADER ATAS (GRADASI CYAN KE PUTIH)
            // ==========================================
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    cyanGradientTop,
                    Colors.white,
                  ],
                  stops: [0.0, 0.95],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Baris Atas (Logo, Eduvia, Keranjang & Lonceng)
                      Row(
                        children: [
                          // Avatar Putih dengan Logo Eduvia
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Image.asset(
                                'assets/images/logo_eduvia.png',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => const Icon(
                                  Icons.menu_book_rounded,
                                  color: Color(0xFF52BFCC),
                                  size: 22,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Teks "Eduvia" Putih Tebal
                          const Text(
                            'Eduvia',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),

                          const Spacer(),

                          // Ikon Keranjang
                          IconButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const CartScreen(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.shopping_cart_outlined,
                              color: Color(0xFF1E1E1E),
                              size: 22,
                            ),
                          ),

                          // Ikon Lonceng Notifikasi
                          IconButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const NotificationScreen(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.notifications_none_rounded,
                              color: Color(0xFF1E1E1E),
                              size: 24,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Sapaan "Selamat Datang"
                      const Text(
                        'Selamat Datang',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 2),

                      // Subjudul "Mau belajar apa hari ini?"
                      const Text(
                        'Mau belajar apa hari ini?',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Search Bar Kapsul Putih
                      GestureDetector(
                        onTap: () => _openExplore(context),
                        child: Container(
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: const [
                              BoxShadow(
                                color: Color.fromRGBO(0, 0, 0, 0.05),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: const [
                              SizedBox(width: 14),
                              Icon(Icons.search, color: Colors.grey, size: 20),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Cari kursus atau materi...',
                                  style: TextStyle(
                                    color: Color(0xFF9E9E9E),
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ==========================================
            // SEKSI "KATEGORI"
            // ==========================================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kategori',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 5 Tombol Ikon Kategori
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildCategoryItem(
                          context,
                          'Programming',
                          Icons.code_rounded,
                          const Color(0xFFE0F2FE),
                          const Color(0xFF0284C7),
                        ),
                        const SizedBox(width: 14),
                        _buildCategoryItem(
                          context,
                          'Design',
                          Icons.palette_outlined,
                          const Color(0xFFFEF3C7),
                          const Color(0xFFD97706),
                        ),
                        const SizedBox(width: 14),
                        _buildCategoryItem(
                          context,
                          'Basis Data',
                          Icons.storage_rounded,
                          const Color(0xFFDCFCE7),
                          const Color(0xFF16A34A),
                        ),
                        const SizedBox(width: 14),
                        _buildCategoryItem(
                          context,
                          'Language',
                          Icons.translate_rounded,
                          const Color(0xFFFEE2E2),
                          const Color(0xFFDC2626),
                        ),
                        const SizedBox(width: 14),
                        _buildCategoryItem(
                          context,
                          'Lainnya',
                          Icons.settings_outlined,
                          const Color(0xFFF3E8FF),
                          const Color(0xFF9333EA),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ==========================================
            // BANNER "UPGRADE SKILL KAMU"
            // ==========================================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cyanBanner,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.05),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Kolom Teks Kiri
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Upgrade Skill Kamu',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Belajar dari ahlinya, kapan saja',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Tombol Kapsul Putih "Lihat Kelasnya"
                          GestureDetector(
                            onTap: () => _openExplore(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Text(
                                'Lihat Kelasnya',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Ikon Buku Terbuka Putih Besar di Kanan
                    Container(
                      width: 74,
                      height: 74,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.menu_book_rounded,
                          size: 54,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),

            // ==========================================
            // SEKSI "KELAS POPULER" (HORIZONTAL SCROLL)
            // ==========================================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Kelas Populer',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _openExplore(context),
                    child: const Text(
                      'Lihat Semua >',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: pricePurple,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ListView Horizontal Kelas Populer (Tinggi 195px)
            SizedBox(
              height: 195,
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: popularCourses.length,
                separatorBuilder: (context, index) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final course = popularCourses[index];
                  return _buildPopularCourseCard(context, course);
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
      },
    );
  }

  /// Tombol Kategori Kotak Putih Membulat (52x52)
  Widget _buildCategoryItem(
    BuildContext context,
    String label,
    IconData icon,
    Color bgIconColor,
    Color iconColor,
  ) {
    return GestureDetector(
      onTap: () => _openExplore(context, label),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.05),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: bgIconColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  /// Kartu Kursus Kelas Populer Horizontal (190px Width)
  Widget _buildPopularCourseCard(BuildContext context, Course course) {
    return GestureDetector(
      onTap: () => _onCourseCardTapped(context, course),
      child: Container(
        width: 190,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.06),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Atas (Tinggi 105px)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              child: SizedBox(
                width: double.infinity,
                height: 105,
                child: CourseThumbnail(
                  thumbnailUrl: course.thumbnailUrl,
                  assetImage: course.assetImage,
                  fallbackColor: course.fallbackColor,
                  fallbackIcon: course.fallbackIcon,
                  width: double.infinity,
                  height: 105,
                  iconSize: 44,
                ),
              ),
            ),

            // Detail Bawah
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    course.instructor,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF777777),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    course.priceFormatted,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: pricePurple,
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
}
