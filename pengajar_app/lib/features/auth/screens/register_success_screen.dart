import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_illustrations.dart';
import '../../../core/widgets/auth_background.dart';

class RegisterSuccessScreen extends StatelessWidget {
  final String? lecturerName;

  const RegisterSuccessScreen({super.key, this.lecturerName});

  @override
  Widget build(BuildContext context) {
    final name = lecturerName ??
        (ModalRoute.of(context)?.settings.arguments as String?) ??
        'Bu Ananda';

    return AuthBackground(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Ikon Centang Hijau Lembut 3D
              const SuccessCheckmarkIllustration(size: 100),
              const SizedBox(height: 32),

              // Judul: "Pendaftaran Sukses!" (Tebal 24px)
              const Text(
                'Pendaftaran Sukses!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textHeading,
                  letterSpacing: -0.2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),

              // Deskripsi Sambutan
              Text(
                'Selamat datang $name! Akun instruktur Anda telah diverifikasi oleh tim EduVia.',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSubtitle,
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 36),

              // Tombol: "Buka Dashboard Pengajar"
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/main',
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Buka Dashboard Pengajar',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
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
}

