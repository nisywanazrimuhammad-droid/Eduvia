import 'package:flutter/material.dart';
import 'login_screen.dart';

/// Halaman Onboarding Interaktif aplikasi mobile Flutter "EDUVIA"
/// Mengimplementasikan 3 slide onboarding sesuai desain dan alur prototype Figma secara pixel-perfect.
class OnboardingScreen extends StatefulWidget {
  final VoidCallback? onFinish;
  final Widget? nextScreen;

  const OnboardingScreen({
    super.key,
    this.onFinish,
    this.nextScreen,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Warna-warna sesuai spesifikasi Figma
  static const Color cyanSkip = Color(0xFF6AD4D9);
  static const Color cyanTitle1 = Color(0xFF48D8E8);
  static const Color cyanTitle23 = Color(0xFF2FE7F0);
  static const Color cyanButtonDot = Color(0xFF8DE3E6);
  static const Color greyInactiveDot = Color(0xFFCACACA);
  static const Color textDescColor = Color(0xFF222222);

  final List<Map<String, dynamic>> _pages = [
    {
      'title': 'Belajar SI Mudah',
      'titleColor': cyanTitle1,
      'desc':
          'Akses ratusan materi\nSistem Informasi terlengkap,\ndari basis data hingga\nanalisis sistem.',
      'image': 'assets/images/onboarding_1.png',
      'fallbackIcon': Icons.auto_stories_rounded,
    },
    {
      'title': 'Kuasai Skill Praktis',
      'titleColor': cyanTitle23,
      'desc':
          'Asah kemampuan teknis kamu\nlewat studi kasus nyata dan\nproyek industri digital',
      'image': 'assets/images/onboarding_2.png',
      'fallbackIcon': Icons.lightbulb_outline_rounded,
    },
    {
      'title': 'Raih Karir Impian',
      'titleColor': cyanTitle23,
      'desc':
          'Tingkatkan portofolio kamu\ndan siap bersaing menjadi\ntalenta IT profesional',
      'image': 'assets/images/onboarding_3.png',
      'fallbackIcon': Icons.trending_up_rounded,
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Navigasi ke halaman Login (atau halaman berikutnya)
  void _navigateToNext() {
    if (widget.onFinish != null) {
      widget.onFinish!();
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => widget.nextScreen ?? const LoginScreen(),
        ),
      );
    }
  }

  /// Menangani aksi tombol "NEXT"
  void _handleNext() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _navigateToNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ==========================================
            // TOMBOL "SKIP" DI SUDUT KANAN ATAS
            // ==========================================
            Padding(
              padding: const EdgeInsets.only(top: 16, right: 24),
              child: Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  onTap: _navigateToNext,
                  behavior: HitTestBehavior.opaque,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    child: Text(
                      'SKIP',
                      style: TextStyle(
                        color: cyanSkip,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ==========================================
            // KONTEN 3 SLIDE (PAGEVIEW)
            // ==========================================
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 36),

                          // Gambar Ilustrasi Tengah Atas (Tinggi ~190px)
                          SizedBox(
                            height: 190,
                            child: Image.asset(
                              page['image'] as String,
                              height: 190,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                // Fallback Widget bila file asset belum tersedia
                                return Container(
                                  width: 170,
                                  height: 170,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFE2F8FB),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    page['fallbackIcon'] as IconData,
                                    size: 74,
                                    color: const Color(0xFF48D8E8),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 28),

                          // Judul Slide
                          Text(
                            page['title'] as String,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: page['titleColor'] as Color,
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Deskripsi Slide
                          Text(
                            page['desc'] as String,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              color: textDescColor,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // ==========================================
            // 3 INDIKATOR TITIK (DOT INDICATORS)
            // ==========================================
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => GestureDetector(
                  onTap: () {
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentPage == index
                          ? cyanButtonDot
                          : greyInactiveDot,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 26),

            // ==========================================
            // TOMBOL KAPSUL "NEXT" DI KANAN BAWAH
            // ==========================================
            Padding(
              padding: const EdgeInsets.only(right: 28, bottom: 48),
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  width: 96,
                  height: 38,
                  decoration: BoxDecoration(
                    color: cyanButtonDot,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 5,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(22),
                      onTap: _handleNext,
                      child: const Center(
                        child: Text(
                          'NEXT',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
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

