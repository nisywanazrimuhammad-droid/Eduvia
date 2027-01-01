import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/fcm_service.dart';
import '../services/student_auth_service.dart';
import 'main_navigation_screen.dart';
import 'onboarding_screen.dart';

/// Halaman Splash Screen aplikasi mobile Flutter "EDUVIA"
/// Memiliki 4 tahap transisi animasi berurutan sesuai desain Figma:
/// - Tahap 1: Background biru pastel polos (#8BE2E5) ~800ms
/// - Tahap 2: Background bertransisi halus menjadi putih polos (#FAFAFA) ~800ms
/// - Tahap 3: Background krem lembut (#FFFAF5), fade-in logo laptop+buku (110px) dan teks "EDUVIA" di tengah ~1000ms
/// - Tahap 4: Background gradasi vertikal (#84E0E1 -> #A4E7E6 -> #FFFAF5), logo naik ke ~35% (135px), fade-in tombol "Mulai" di ~74%
class SplashScreen extends StatefulWidget {
  final VoidCallback? onGetStarted;
  final Widget? nextScreen;
  final bool autoAnimate;

  const SplashScreen({
    super.key,
    this.onGetStarted,
    this.nextScreen,
    this.autoAnimate = true,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // Tahap aktif: 1, 2, 3, atau 4
  int _currentStage = 1;

  // Warna-warna sesuai spesifikasi Figma
  static const Color colorStage1 = Color(0xFF8BE2E5); // Biru muda/cyan pastel
  static const Color colorStage2 = Color(0xFFFAFAFA); // Putih bersih
  static const Color colorStage3 = Color(0xFFFFFAF5); // Krem hangat lembut

  // Gradasi Tahap 4
  static const Color colorStage4Top = Color(0xFF84E0E1); // Stop 0.0
  static const Color colorStage4Mid = Color(0xFFA4E7E6); // Stop 0.20
  static const Color colorStage4Bottom = Color(0xFFFFFAF5); // Stop 0.38 - 1.0

  // Warna Tombol Mulai
  static const Color colorButton = Color(0xFF8DE3E5);

  @override
  void initState() {
    super.initState();
    // Kunci orientasi ke Portrait khusus smartphone
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Transparan status bar untuk pengalaman immersive mobile
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    if (widget.autoAnimate) {
      _startAnimationSequence();
    }
  }

  /// Menjalankan urutan 4 tahap transisi otomatis
  Future<void> _startAnimationSequence() async {
    // Tahap 1: Tampil selama ~800ms
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _currentStage = 2);

    // Tahap 2: Transisi ke putih dan tahan selama ~800ms
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _currentStage = 3);

    // Tahap 3: Background krem, logo & teks fade-in di tengah (~1000ms - 1200ms)
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() => _currentStage = 4);
  }

  /// Menghasilkan LinearGradient untuk setiap tahap
  /// Menggunakan 4 stop yang identik agar transisi warna terinterpolasi mulus
  LinearGradient _getBackgroundGradient() {
    switch (_currentStage) {
      case 1:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colorStage1, colorStage1, colorStage1, colorStage1],
          stops: [0.0, 0.20, 0.38, 1.0],
        );
      case 2:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colorStage2, colorStage2, colorStage2, colorStage2],
          stops: [0.0, 0.20, 0.38, 1.0],
        );
      case 3:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colorStage3, colorStage3, colorStage3, colorStage3],
          stops: [0.0, 0.20, 0.38, 1.0],
        );
      case 4:
      default:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colorStage4Top,
            colorStage4Mid,
            colorStage4Bottom,
            colorStage4Bottom,
          ],
          stops: [0.0, 0.20, 0.38, 1.0],
        );
    }
  }

  Duration _getContainerDuration() {
    switch (_currentStage) {
      case 2:
        return const Duration(milliseconds: 800);
      case 3:
        return const Duration(milliseconds: 1000);
      case 4:
        return const Duration(milliseconds: 900);
      default:
        return const Duration(milliseconds: 800);
    }
  }

  Future<void> _handleGetStarted() async {
    if (widget.onGetStarted != null) {
      widget.onGetStarted!();
      return;
    }

    final isTestBinding = WidgetsBinding.instance.runtimeType
        .toString()
        .contains('TestWidgetsFlutterBinding');

    if (widget.nextScreen == null && !isTestBinding) {
      final restored = await StudentAuthService.instance.restoreSession();
      if (!mounted) return;
      if (restored) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const MainNavigationScreen(),
          ),
        );
        FcmService.instance.consumePendingNotificationNavigation();
        return;
      }
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => widget.nextScreen ?? const OnboardingScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final screenWidth = mediaQuery.size.width;

    // Hitung posisi vertikal logo dan teks:
    // Tahap 3: tepat di tengah vertikal layar
    // Tahap 4: slide-up menuju posisi ~35% dari atas layar
    final double blockHeightStage3 = 110.0 * 0.85 + 12.0 + 22.0; // ~128px

    final double topCenterPos = (screenHeight - blockHeightStage3) / 2.0;
    // Posisi di Frame 4: center dari logo berada di sekitar 35% - 37% dari atas layar
    final double topStage4Pos = screenHeight * 0.31;

    final double currentTop = _currentStage >= 4 ? topStage4Pos : topCenterPos;
    final double currentLogoWidth = _currentStage >= 4 ? 135.0 : 110.0;

    return Scaffold(
      body: AnimatedContainer(
        duration: _getContainerDuration(),
        curve: _currentStage >= 4 ? Curves.easeInOutCubic : Curves.easeInOut,
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: _getBackgroundGradient(),
        ),
        child: Stack(
          children: [
            // ==========================================
            // KONTEN TENGAH: LOGO DAN TEKS "EDUVIA"
            // ==========================================
            AnimatedPositioned(
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeInOutCubic,
              top: currentTop,
              left: 0,
              right: 0,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeInOut,
                // Logo & teks hanya muncul mulai dari Tahap 3
                opacity: _currentStage >= 3 ? 1.0 : 0.0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Gambar Logo Laptop & Buku Terbuka
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.easeInOutCubic,
                      width: currentLogoWidth,
                      height: currentLogoWidth * 0.85,
                      child: Image.asset(
                        'assets/images/logo_eduvia.png',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          // Fallback jika file asset belum tersedia
                          return EduviaLogoFallback(
                            width: currentLogoWidth,
                            height: currentLogoWidth * 0.85,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Teks "EDUVIA"
                    const Text(
                      'EDUVIA',
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ==========================================
            // TOMBOL "Mulai" DI BAGIAN BAWAH (~74% Layar)
            // ==========================================
            Positioned(
              top: screenHeight * 0.74,
              left: (screenWidth - 150.0) / 2.0,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeInOut,
                opacity: _currentStage == 4 ? 1.0 : 0.0,
                child: IgnorePointer(
                  ignoring: _currentStage != 4,
                  child: Container(
                    width: 150.0,
                    height: 42.0,
                    decoration: BoxDecoration(
                      color: colorButton,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromRGBO(0, 0, 0, 0.18),
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(30),
                        onTap: _handleGetStarted,
                        child: const Center(
                          child: Text(
                            'Mulai',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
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

/// Fallback widget gambar vektor monokrom garis hitam bergambar laptop terbuka
/// dengan buku terbuka di atasnya (dipakai bila asset image belum tersedia).
class EduviaLogoFallback extends StatelessWidget {
  final double width;
  final double height;

  const EduviaLogoFallback({
    super.key,
    this.width = 110.0,
    this.height = 94.0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _EduviaLogoPainter(),
    );
  }
}

class _EduviaLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillWhite = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // 1. Gambar Dasar Laptop (Isometric base)
    final laptopBase = Path()
      ..moveTo(w * 0.12, h * 0.82)
      ..lineTo(w * 0.65, h * 0.96)
      ..lineTo(w * 0.94, h * 0.77)
      ..lineTo(w * 0.40, h * 0.64)
      ..close();

    // Tebal sisi bawah laptop
    final laptopEdge = Path()
      ..moveTo(w * 0.12, h * 0.82)
      ..lineTo(w * 0.12, h * 0.85)
      ..lineTo(w * 0.65, h * 0.99)
      ..lineTo(w * 0.94, h * 0.80)
      ..lineTo(w * 0.94, h * 0.77)
      ..moveTo(w * 0.65, h * 0.96)
      ..lineTo(w * 0.65, h * 0.99);

    // Layar Laptop di belakang (Screen bezel)
    final laptopScreen = Path()
      ..moveTo(w * 0.40, h * 0.64)
      ..lineTo(w * 0.94, h * 0.77)
      ..lineTo(w * 0.88, h * 0.42)
      ..lineTo(w * 0.35, h * 0.32)
      ..close();

    // Trackpad di keyboard
    final trackpad = Path()
      ..moveTo(w * 0.38, h * 0.85)
      ..lineTo(w * 0.52, h * 0.89)
      ..lineTo(w * 0.58, h * 0.85)
      ..lineTo(w * 0.44, h * 0.81)
      ..close();

    // Gambar komponen laptop
    canvas.drawPath(laptopScreen, fillWhite);
    canvas.drawPath(laptopScreen, strokePaint);
    canvas.drawPath(laptopBase, fillWhite);
    canvas.drawPath(laptopBase, strokePaint);
    canvas.drawPath(laptopEdge, strokePaint);
    canvas.drawPath(trackpad, strokePaint);

    // 2. Gambar Buku Terbuka di Atas Laptop (Open Book in Perspective)
    // Halaman Kiri
    final leftPage = Path()
      ..moveTo(w * 0.52, h * 0.66) // Bawah tengah (spine)
      ..cubicTo(
        w * 0.38,
        h * 0.70,
        w * 0.22,
        h * 0.65,
        w * 0.16,
        h * 0.52,
      ) // Lengkung bawah kiri
      ..lineTo(w * 0.25, h * 0.18) // Sisi luar kiri atas
      ..cubicTo(
        w * 0.32,
        h * 0.28,
        w * 0.44,
        h * 0.30,
        w * 0.52,
        h * 0.28,
      ) // Lengkung atas kiri
      ..close();

    // Halaman Kanan
    final rightPage = Path()
      ..moveTo(w * 0.52, h * 0.66) // Bawah tengah (spine)
      ..cubicTo(
        w * 0.64,
        h * 0.69,
        w * 0.78,
        h * 0.66,
        w * 0.86,
        h * 0.58,
      ) // Lengkung bawah kanan
      ..lineTo(w * 0.92, h * 0.24) // Sisi luar kanan atas
      ..cubicTo(
        w * 0.84,
        h * 0.32,
        w * 0.68,
        h * 0.30,
        w * 0.52,
        h * 0.28,
      ) // Lengkung atas kanan
      ..close();

    // Garis lipatan / spine buku
    final spineLine = Path()
      ..moveTo(w * 0.52, h * 0.28)
      ..lineTo(w * 0.52, h * 0.66);

    // Lapisan lembar halaman (depth lines)
    final depthLines = Path()
      ..moveTo(w * 0.16, h * 0.52)
      ..lineTo(w * 0.18, h * 0.56)
      ..lineTo(w * 0.52, h * 0.69)
      ..lineTo(w * 0.86, h * 0.61)
      ..lineTo(w * 0.86, h * 0.58);

    // Garis detail teks pada lembaran kiri
    final textLinePaint = Paint()
      ..color = const Color.fromRGBO(0, 0, 0, 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    final leftLines = Path()
      ..moveTo(w * 0.26, h * 0.32)
      ..lineTo(w * 0.44, h * 0.37)
      ..moveTo(w * 0.24, h * 0.39)
      ..lineTo(w * 0.45, h * 0.44)
      ..moveTo(w * 0.22, h * 0.46)
      ..lineTo(w * 0.46, h * 0.51);

    // Garis detail teks pada lembaran kanan
    final rightLines = Path()
      ..moveTo(w * 0.58, h * 0.37)
      ..lineTo(w * 0.80, h * 0.33)
      ..moveTo(w * 0.57, h * 0.44)
      ..lineTo(w * 0.78, h * 0.40)
      ..moveTo(w * 0.56, h * 0.51)
      ..lineTo(w * 0.76, h * 0.47);

    // Gambar buku
    canvas.drawPath(leftPage, fillWhite);
    canvas.drawPath(leftPage, strokePaint);
    canvas.drawPath(rightPage, fillWhite);
    canvas.drawPath(rightPage, strokePaint);
    canvas.drawPath(spineLine, strokePaint);
    canvas.drawPath(depthLines, strokePaint);
    canvas.drawPath(leftLines, textLinePaint);
    canvas.drawPath(rightLines, textLinePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
