import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class HelpWithdrawalScreen extends StatelessWidget {
  const HelpWithdrawalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textHeading),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Bantuan: Tarik Saldo',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Judul Artikel
              const Text(
                'Bagaimana Cara Mencairkan Saldo Pendapatan?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textHeading,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 12),

              // Paragraf Pembuka
              const Text(
                'Instruktur dapat mencairkan penghasilan kursus kapan saja dengan saldo minimal Rp 50.000 ke rekening yang terdaftar.',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF6E7191),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),

              // 3 Kotak Langkah
              _buildStepBox(
                richSpan: const TextSpan(
                  children: [
                    TextSpan(
                      text: 'Langkah 1: ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: 'Masuk ke menu '),
                    TextSpan(
                      text: 'Statistik',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: ' lalu tekan tombol '),
                    TextSpan(
                      text: 'Tarik Saldo',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: '.'),
                  ],
                ),
              ),

              _buildStepBox(
                richSpan: const TextSpan(
                  children: [
                    TextSpan(
                      text: 'Langkah 2: ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: 'Masukkan nominal penarikan dan pilih rekening tujuan ('),
                    TextSpan(
                      text: 'BCA/Mandiri/E-Wallet',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: ').'),
                  ],
                ),
              ),

              _buildStepBox(
                richSpan: const TextSpan(
                  children: [
                    TextSpan(
                      text: 'Langkah 3: ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: 'Tekan '),
                    TextSpan(
                      text: 'Konfirmasi',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: '. Dana akan masuk maksimal '),
                    TextSpan(
                      text: '1×24 jam kerja',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(text: ' tanpa biaya admin.'),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Tombol: Coba Tarik Saldo Sekarang
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/withdraw_balance');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonPurple,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Coba Tarik Saldo Sekarang',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepBox({required TextSpan richSpan}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FE),
        borderRadius: BorderRadius.circular(10),
        border: const Border(
          left: BorderSide(
            color: AppColors.buttonPurple,
            width: 4,
          ),
        ),
      ),
      child: Text.rich(
        richSpan,
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.textHeading,
          height: 1.5,
        ),
      ),
    );
  }
}

