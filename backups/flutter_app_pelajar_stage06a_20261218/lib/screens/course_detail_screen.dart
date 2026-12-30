import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../services/app_service.dart';
import 'cart_screen.dart';
import 'checkout_screen.dart';
import 'main_navigation_screen.dart';

/// Halaman Detail Produk / Detail Kursus EDUVIA
/// Mengimplementasikan seluruh 6 Frame Figma:
/// - Frame 1: Detail Produk Pemrograman Mobile
/// - Frame 2: Pop-up "Dimasukkan ke Keranjang" (Mobile)
/// - Frame 3: Pop-up "Vedio Berhasil di Putar" (Mobile)
/// - Frame 4: Detail Produk Pemrograman Laravel / Web
/// - Frame 5: Pop-up "Dimasukkan ke Keranjang" (Laravel)
/// - Frame 6: Pop-up "Vedio Berhasil di Putar" (Laravel)
class CourseDetailScreen extends StatelessWidget {
  final Course? course;
  final bool showBottomNav;

  const CourseDetailScreen({
    super.key,
    this.course,
    this.showBottomNav = true,
  });

  // Skema warna sesuai spesifikasi presisi Figma
  static const Color cyanAppBar = Color(0xFF7FD9E0);
  static const Color scaffoldBg = Color(0xFFFFFAF5);
  static const Color badgeBg = Color(0xFFCDFDA6);
  static const Color badgeText = Color(0xFF2FB300);
  static const Color descBoxBg = Color(0xFFD9D9D9);
  static const Color priceColor = Color(0xFF520BE1);
  static const Color buyButtonColor = Color(0xFFF82020);
  static const Color navBgColor = Color(0xFF88E2E5);

  // Warna Dialog
  static const Color dialogDarkBg = Color.fromRGBO(90, 88, 88, 0.92);
  static const Color dialogGreyButton = Color(0xFFD9D9D9);
  static const Color dialogGreenButton = Color(0xFFADEFBC);

  bool get _isPython {
    final title = course?.title.toLowerCase() ?? '';
    return title.contains('python');
  }

  bool get _isLaravel {
    final title = course?.title.toLowerCase() ?? '';
    return title.contains('web') || title.contains('laravel');
  }

  String get _displayTitle {
    if (_isPython) return 'Pemrograman Python';
    if (_isLaravel) return 'Pemrograman Laravel';
    return course?.title ?? 'Pemrograman Mobile';
  }

  String get _bannerAsset {
    if (_isPython) return 'assets/images/course_python.png';
    if (_isLaravel) return 'assets/images/course_web.png';
    return course?.assetImage ?? 'assets/images/course_flutter.png';
  }

  String get _summaryText {
    if (_isPython) {
      return 'Kuasai pemrograman Pelajari sintaks dasar, variabel, percabangan, perulangan, fungsi, struktur data, pemrograman berorientasi objek (OOP), hingga pengolahan data dan integrasi API untuk membangun program yang efisien, fleksibel, dan siap dikembangkan ke berbagai kebutuhan teknologi.';
    }
    if (_isLaravel) {
      return 'Kuasai pembuatan aplikasi web modern dari nol menggunakan Laravel dan PHP. Pelajari routing, MVC, Blade templating, database MySQL, Eloquent ORM, autentikasi, hingga integrasi REST API untuk membangun aplikasi web yang dinamis, aman, dan terstruktur.';
    }
    return 'Kuasai pembuatan aplikasi Android & iOS dari nol menggunakan Flutter dan Dart. Pelajari widget, state management Provider/Bloc, REST API, hingga publikasi ke Play Store.';
  }

  String get _studentCountText {
    if (_isPython || _isLaravel) return '800 Siswa';
    return '200 Siswa';
  }

  String get _descriptionText {
    if (_isPython) {
      return 'Kuasai pemrograman Pelajari sintaks dasar, variabel, percabangan, perulangan, fungsi, struktur data, pemrograman berorientasi objek (OOP), hingga pengolahan data dan integrasi API untuk membangun program yang efisien, fleksibel, dan siap dikembangkan ke berbagai kebutuhan teknologi.';
    }
    if (_isLaravel) {
      return 'Kuasai pembuatan aplikasi web modern dari nol menggunakan Laravel dan PHP. Pelajari routing, MVC, Blade templating, database MySQL, Eloquent ORM, autentikasi, hingga integrasi REST API untuk membangun aplikasi web yang dinamis, aman, dan terstruktur.';
    }
    return 'Pemrograman Mobile\nEksplorasi dunia pengembangan aplikasi mobile melalui desain antarmuka modern, interaktif, dan intuitif. Pelajari bagaimana aplikasi dirancang dan dikembangkan menggunakan teknologi seperti Flutter untuk menciptakan pengalaman digital yang menarik, responsif, dan mudah digunakan.\nDesign Focus: Mobile UI/UX · Flutter Development · Interactive Design · User Experience';
  }

  String get _priceFormatted {
    if (_isPython || _isLaravel) return 'Rp. 99.000';
    return course?.priceFormatted ?? 'Rp. 199.000';
  }

  String get _originalPriceFormatted => 'Rp. 219.000';

  Course _getCurrentCourse() {
    if (course != null) return course!;
    if (_isPython) {
      return Course.allCourses.firstWhere(
        (c) => c.title.toLowerCase().contains('python'),
        orElse: () => Course.allCourses[2],
      );
    }
    if (_isLaravel) {
      return Course.allCourses.firstWhere(
        (c) => c.title.toLowerCase().contains('web'),
        orElse: () => Course.allCourses[1],
      );
    }
    return Course.allCourses[0];
  }

  /// Pop-up 1 — "Dimasukkan ke Keranjang" (Detail Produk 2 & Detail Produk 4)
  static void showAddToCartDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: const Color.fromRGBO(255, 255, 255, 0.25),
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 46),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
          decoration: BoxDecoration(
            color: dialogDarkBg,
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
              // Lingkaran garis putih dengan ikon centang putih
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Center(
                  child: Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Teks Konfirmasi
              const Text(
                'Dimasukkan ke Keranjang',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              // Tombol Kapsul "Oke" Abu-Abu
              SizedBox(
                width: 82,
                height: 28,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: dialogGreyButton,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Oke',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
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

  /// Pop-up 2 — "Vedio Berhasil di Putar" (Saat Tombol Play di Banner Video Diklik)
  static void showVideoPlayedDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 46),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
          decoration: BoxDecoration(
            color: dialogDarkBg,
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
              // Lingkaran garis putih dengan ikon centang putih
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Center(
                  child: Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Teks Konfirmasi (sesuai ejaan persis Figma: "Vedio Berhasil di Putar")
              const Text(
                'Vedio Berhasil di Putar',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              // Tombol Kapsul "Oke" Hijau Pastel
              SizedBox(
                width: 82,
                height: 28,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: dialogGreenButton,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Oke',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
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

  void _handleBottomNavTap(BuildContext context, int index) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => MainNavigationScreen(initialIndex: index),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: cyanAppBar,
        elevation: 0,
        toolbarHeight: 56,
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(14)),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail Kursus',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.shopping_cart_outlined,
              color: Colors.black,
              size: 24,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CartScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Konten Scrollable
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ==========================================
                  // 1. Banner Video Preview dengan Tombol Play
                  // ==========================================
                  _buildVideoBanner(context),
                  const SizedBox(height: 12),

                  // ==========================================
                  // 2. Baris Kategori & Update
                  // ==========================================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Programming',
                          style: TextStyle(
                            color: badgeText,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Text(
                        'Update 20 oktober',
                        style: TextStyle(
                          color: Color(0xFF555555),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // ==========================================
                  // 3. Judul Kursus & Paragraf Ringkasan
                  // ==========================================
                  Text(
                    _displayTitle,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _summaryText,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF222222),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ==========================================
                  // 4. Dua Kotak Statistik (Rating & Siswa)
                  // ==========================================
                  Row(
                    children: [
                      // Kotak Rating
                      Expanded(
                        child: _buildStatBox(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.star_rounded,
                                color: Color(0xFFFFC107),
                                size: 20,
                              ),
                              SizedBox(width: 2),
                              Text(
                                '4.5 ',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              Text(
                                '(1000k)',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF666666),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Kotak Jumlah Siswa
                      Expanded(
                        child: _buildStatBox(
                          child: Text(
                            _studentCountText,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1E1E1E),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ==========================================
                  // 5. Seksi Deskripsi
                  // ==========================================
                  const Text(
                    'Deskripsi',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: descBoxBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      _descriptionText,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFF222222),
                        height: 1.45,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            ),
          ),

          // ==========================================
          // 6. Bar Pembelian (Harga, Keranjang, Beli)
          // ==========================================
          _buildPurchaseBar(context),

          // ==========================================
          // 7. Bottom Navigation Bar
          // ==========================================
          if (showBottomNav) _buildBottomNavigationBar(context),
        ],
      ),
    );
  }

  Widget _buildVideoBanner(BuildContext context) {
    return Container(
      height: 165,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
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
          onTap: () => showVideoPlayedDialog(context),
          borderRadius: BorderRadius.circular(14),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Gambar Banner dengan Opacity ~0.75
                Opacity(
                  opacity: 0.75,
                  child: Image.asset(
                    _bannerAsset,
                    height: 165,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        _buildFallbackBanner(),
                  ),
                ),

                // Tombol Play Lingkaran Semi-Transparan di Tengah
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: Color.fromRGBO(255, 255, 255, 0.55),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: Color(0xFF5A5858),
                      size: 36,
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

  Widget _buildFallbackBanner() {
    Color color = const Color(0xFF53C5F8);
    IconData icon = Icons.phone_android_rounded;
    String label = 'Flutter Tutorial';

    if (_isPython) {
      color = const Color(0xFF386EA0);
      icon = Icons.terminal_rounded;
      label = 'python';
    } else if (_isLaravel) {
      color = const Color(0xFFF05340);
      icon = Icons.laptop_mac_rounded;
      label = 'Laravel Tutorials';
    }

    return Container(
      height: 165,
      width: double.infinity,
      color: color,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 44,
              color: Colors.white,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox({required Widget child}) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFCCCCCC), width: 0.8),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Center(child: child),
    );
  }

  Widget _buildPurchaseBar(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.black12, width: 0.8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Kolom Harga
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _priceFormatted,
                style: const TextStyle(
                  color: priceColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Text(
                _originalPriceFormatted,
                style: const TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: Color(0xFF888888),
                  fontSize: 9.5,
                ),
              ),
            ],
          ),

          // Tombol Ikon Keranjang & Tombol Beli Kursus
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.shopping_cart_outlined,
                  color: Colors.black,
                  size: 26,
                ),
                onPressed: () {
                  final currentCourse = _getCurrentCourse();
                  AppService.instance.addToCart(currentCourse);
                  showAddToCartDialog(context);
                },
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 96,
                height: 34,
                child: ElevatedButton(
                  onPressed: () {
                    final currentCourse = _getCurrentCourse();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CheckoutScreen(
                          course: currentCourse,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buyButtonColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'Beli Kursus',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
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
            _buildNavItem(context, 0, Icons.home_filled, 'Beranda'),
            _buildNavItem(context, 1, Icons.search, 'Explore'),
            _buildNavItem(context, 2, Icons.menu_book_rounded, 'Kursus Saya'),
            _buildNavItem(context, 3, Icons.person, 'Profile'),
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
              color: const Color(0xFF222222),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFF222222),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
