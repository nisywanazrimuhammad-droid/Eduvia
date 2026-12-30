import 'package:flutter/material.dart';

class AppColors {
  // Palet Utama EduVia Mitra Pengajar (Ungu / Violet Elegan)
  static const Color primary = Color(0xFF6C5CE7);
  static const Color primaryDark = Color(0xFF5644D8);
  static const Color primaryLight = Color(0xFFF0EDFF);
  static const Color primaryLavender = Color(0xFFE8E4FF);
  static const Color secondary = Color(0xFF7048E8);
  static const Color deepPurple = Color(0xFF4A3E9E);
  static const Color royalPurple = Color(0xFF8A7CF8);

  // Splash & Onboarding Spesifik Sesuai Figma
  static const Color splashPurpleStart = Color(0xFF6351EB);
  static const Color splashPurpleEnd = Color(0xFF4B36DA);
  static const Color buttonPurple = Color(0xFF5B43EA);
  static const Color onboardingCardBg = Color(0xFFF3F2FD);
  static const Color dotActive = Color(0xFF5B43EA);
  static const Color dotInactive = Color(0xFFDCD8FC);
  static const Color textSubtitle = Color(0xFF6E7191);

  // Auth Flow Spesifik Sesuai Figma
  static const Color authBubble = Color(0xFFEFEAFD);
  static const Color authBorder = Color(0xFFE2DDFE);
  static const Color authHint = Color(0xFF9E9EA7);
  static const Color textHeading = Color(0xFF1E1B39);

  // Background & Kartu
  static const Color background = Color(0xFFF8F9FE);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);

  // Aksen Status & Indikator
  static const Color greenActive = Color(0xFF00B894);
  static const Color greenLight = Color(0xFFE6FAF3);
  static const Color orangeRating = Color(0xFFFD9644);
  static const Color orangeLight = Color(0xFFFFF3E8);
  static const Color starYellow = Color(0xFFFFB300);
  static const Color redAlert = Color(0xFFD63031);
  static const Color redLight = Color(0xFFFFECEC);
  static const Color blueInfo = Color(0xFF0984E3);
  static const Color blueLight = Color(0xFFEBF5FF);

  // Tipografi & Border
  static const Color textDark = Color(0xFF2D3436);
  static const Color textGrey = Color(0xFF636E72);
  static const Color textLightGrey = Color(0xFFA4B0BE);
  static const Color border = Color(0xFFECEFF5);
  static const Color borderLight = Color(0xFFF3F5FA);

  // Gradasi Sesuai Figma
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [deepPurple, primary, royalPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient headerGradient = LinearGradient(
    colors: [Color(0xFF3F348C), Color(0xFF6C5CE7)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient bannerGradient = LinearGradient(
    colors: [primaryDark, royalPurple],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient walletGradient = LinearGradient(
    colors: [Color(0xFF3E328A), Color(0xFF5B4BD7), Color(0xFF8A7CF8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Soft Drop Shadows
  static List<BoxShadow> get softShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get purpleShadow => [
        BoxShadow(
          color: primary.withValues(alpha: 0.28),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];
}

