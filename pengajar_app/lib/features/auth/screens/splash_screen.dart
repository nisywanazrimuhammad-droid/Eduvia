import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_illustrations.dart';
import '../../../services/fcm_service.dart';
import '../../../services/firebase_auth_service.dart';
import 'role_selection_screen.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback? onGetStarted;

  const SplashScreen({super.key, this.onGetStarted});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final PageController _pageController;
  int _currentPage = 0;
  Timer? _timer;

  final List<Map<String, dynamic>> _slides = [
    {
      'title': 'EduVia',
      'subtitle': 'Portal Pengajar Online Terdepan',
      'icon': const GraduationCapIllustration(size: 52),
    },
    {
      'title': 'Mitra Pengajar',
      'subtitle': 'Bagikan ilmumu dan raih ribuan siswa aktif',
      'icon': const BriefcaseIllustration(size: 50),
    },
    {
      'title': 'Bangun Portofolio',
      'subtitle': 'Jadilah instruktur profesional bersertifikasi',
      'icon': const GoldenStarIllustration(size: 50),
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 2400), (timer) {
      if (!mounted) return;
      if (_currentPage < _slides.length - 1) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      } else {
        _timer?.cancel();
        _navigateToRoleSelection();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _navigateToRoleSelection() async {
    if (!mounted) return;
    _timer?.cancel();
    if (widget.onGetStarted != null) {
      widget.onGetStarted!();
      return;
    }

    if (FirebaseAuthService.instance.isFirebaseAvailable) {
      final restored = await FirebaseAuthService.instance.restoreSession();
      if (!mounted) return;
      if (restored) {
        Navigator.pushReplacementNamed(context, '/main');
        FcmService.instance.consumePendingNotificationNavigation();
        return;
      }
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const RoleSelectionScreen()),
    );
  }

  void _handleTap() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _navigateToRoleSelection();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: _handleTap,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.splashPurpleStart, AppColors.splashPurpleEnd],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemCount: _slides.length,
                    itemBuilder: (context, index) {
                      final item = _slides[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 36),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Rounded Square Icon Container (90x90) with subtle white border
                            Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.35),
                                  width: 1.2,
                                ),
                              ),
                              child: Center(
                                child: item['icon'] as Widget,
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Judul Putih Tebal 28px
                            Text(
                              item['title'] as String,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.3,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),

                            // Subtitle Putih 14px Centered
                            Text(
                              item['subtitle'] as String,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withValues(alpha: 0.9),
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Linear Progress Bar Rounded (Lebar 140px, Tinggi 6px)
                Padding(
                  padding: const EdgeInsets.only(bottom: 48),
                  child: Container(
                    width: 140,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeInOut,
                      width: 140 * ((_currentPage + 1) / _slides.length),
                      height: 6,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                      ),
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
}
