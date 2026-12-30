import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_illustrations.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback? onFinish;

  const OnboardingScreen({super.key, this.onFinish});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      'title': 'Mengajar Lebih Mudah',
      'desc':
          'Buat dan kelola kursus online kamu dengan mudah, jangkau ribuan pelajar di seluruh Indonesia.',
      'illustration': const GraduationCapIllustration(size: 88),
    },
    {
      'title': 'Pantau Perkembangan',
      'desc':
          'Lihat statistik kursusmu secara real-time, pantau kemajuan pelajar dan tingkatkan kualitas.',
      'illustration': const BarChartIllustration(size: 84),
    },
    {
      'title': 'Raih Penghasilan',
      'desc':
          'Monetisai keahlianmu dan dapatkan penghasilan tambahan dari setiap pelajar yang mendaftar.',
      'illustration': const MoneyBagIllustration(size: 88),
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishOnboarding() {
    if (widget.onFinish != null) {
      widget.onFinish!();
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  void _handleNext() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header: Tombol Teks "SKIP" di pojok kanan atas
            Padding(
              padding: const EdgeInsets.only(top: 14, right: 24, left: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: _finishOnboarding,
                    behavior: HitTestBehavior.opaque,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                      child: Text(
                        'SKIP',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.buttonPurple,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // PageView untuk 3 Halaman Onboarding
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 16),

                        // Card Ilustrasi Lavender #F3F2FD dengan Border Radius 20px
                        Expanded(
                          flex: 11,
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.onboardingCardBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Center(
                              child: page['illustration'] as Widget,
                            ),
                          ),
                        ),

                        const SizedBox(height: 28),

                        // Judul Slide
                        Text(
                          page['title'] as String,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E2022),
                            letterSpacing: -0.2,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 12),

                        // Deskripsi Slide
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            page['desc'] as String,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.textSubtitle,
                              height: 1.45,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),

                        const Spacer(flex: 2),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Bagian Bawah: 3 Dots Indicator & Tombol Navigasi (NEXT / MULAI)
            Padding(
              padding: const EdgeInsets.only(bottom: 36, top: 10),
              child: Column(
                children: [
                  // 3 Dots Indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (index) {
                        final isActive = index == _currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: isActive ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isActive ? AppColors.dotActive : AppColors.dotInactive,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Tombol Pill Navigasi: NEXT atau MULAI
                  SizedBox(
                    width: 140,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: _handleNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonPurple,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        _currentPage == _pages.length - 1 ? 'MULAI' : 'NEXT',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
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
}
