import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_illustrations.dart';

class AccountVerifiedSuccessScreen extends StatelessWidget {
  const AccountVerifiedSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),

              // Lingkaran mint lembut 100px dengan CreditCardIllustration(size: 60)
              Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(
                  color: Color(0xFFE6F8EE),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const CreditCardIllustration(size: 60),
              ),

              const SizedBox(height: 24),

              // Judul: Rekening Terverifikasi!
              const Text(
                'Rekening Terverifikasi!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textHeading,
                ),
              ),

              const SizedBox(height: 8),

              // Subtitle
              const Text(
                'Rekening baru berhasil ditautkan dan langsung siap digunakan untuk pencairan dana.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF6E7191),
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 24),

              // Tombol: Kembali ke Daftar Rekening
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    // Kembali ke bank wallet list atau pop
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      Navigator.pushReplacementNamed(context, '/bank_wallet_list');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonPurple,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Kembali ke Daftar Rekening',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

