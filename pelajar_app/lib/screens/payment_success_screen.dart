import 'package:flutter/material.dart';
import 'main_navigation_screen.dart';

/// Halaman Sukses Pembayaran EDUVIA
/// Sesuai spesifikasi Halaman 9 & Frame Desain Figma "Sukses pembayaran":
/// - Layar putih bersih #FFFFFF penuh
/// - Lingkaran biru muda #8DE3E6 dengan ikon centang putih besar di tengah
/// - Judul tebal "Pembayaran Berhasil!"
/// - Subjudul "Kamu sudah berhasil membeli\nkursus,nikmati dan\nSelamat belajar!"
/// - Tombol kapsul cyan #42E6E6 "Lihat kursus saya" (membuka tab Kursus Saya)
/// - Tombol teks "Kembali ke Beranda" di bawahnya (membuka tab Beranda)
class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key});

  static const Color circleCyan = Color(0xFF8DE3E6);
  static const Color buttonCyan = Color(0xFF42E6E6);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(flex: 2),

                // Lingkaran Centang Cyan Besar
                Container(
                  width: 90,
                  height: 90,
                  decoration: const BoxDecoration(
                    color: circleCyan,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 54,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Judul "Pembayaran Berhasil!"
                const Text(
                  'Pembayaran Berhasil!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E1E1E),
                  ),
                ),
                const SizedBox(height: 10),

                // Subjudul
                const Text(
                  'Kamu sudah berhasil membeli\nkursus,nikmati dan\nSelamat belajar!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF555555),
                    height: 1.45,
                  ),
                ),

                const Spacer(flex: 2),

                // Tombol Kapsul "Lihat kursus saya"
                SizedBox(
                  width: 175,
                  height: 40,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const MainNavigationScreen(initialIndex: 2),
                        ),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonCyan,
                      foregroundColor: Colors.black,
                      elevation: 0,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                    ),
                    child: const Text(
                      'Lihat kursus saya',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Link Tombol Teks "Kembali ke Beranda"
                TextButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const MainNavigationScreen(initialIndex: 0),
                      ),
                      (route) => false,
                    );
                  },
                  child: const Text(
                    'Kembali ke Beranda',
                    style: TextStyle(
                      color: Color(0xFF555555),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

