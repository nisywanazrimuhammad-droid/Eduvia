import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_illustrations.dart';
import '../../home/screens/main_navigation_screen.dart';

class PayoutSuccessScreen extends StatelessWidget {
  final String amount;
  final String recipientInfo;

  const PayoutSuccessScreen({
    super.key,
    this.amount = 'Rp 1.000.000',
    this.recipientInfo = 'BCA Bu Ananda',
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Lingkaran Hijau Mint Lembut 100px dengan Ilustrasi Uang Terbang 💸
                Container(
                  width: 100,
                  height: 100,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE6F8EE),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: FlyingMoneyIllustration(size: 58),
                  ),
                ),
                const SizedBox(height: 24),

                // Judul Permintaan Terkirim!
                const Text(
                  'Permintaan Terkirim!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textHeading,
                  ),
                ),
                const SizedBox(height: 12),

                // Deskripsi Estimasi Payout
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'Dana $amount sedang dikirimkan ke rekening $recipientInfo (Estimasi maksimal 1×24 jam).',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: Color(0xFF6E7191),
                    ),
                  ),
                ),
                const SizedBox(height: 36),

                // Tombol: Kembali ke Statistik
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MainNavigationScreen(initialIndex: 2),
                        ),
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
                      'Kembali ke Statistik',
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
      ),
    );
  }
}

