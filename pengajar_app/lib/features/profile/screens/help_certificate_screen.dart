import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class HelpCertificateScreen extends StatelessWidget {
  const HelpCertificateScreen({super.key});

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
          'Bantuan: Sertifikat',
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
                'Sistem Penerbitan Sertifikat Siswa',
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
                'Sertifikat diterbitkan secara otomatis dengan tanda tangan digital instruktur dan watermark resmi EduVia.',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF6E7191),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),

              // Kotak Syarat
              Container(
                width: double.infinity,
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
                child: const Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: 'Siswa wajib menyelesaikan '),
                      TextSpan(
                        text: '100% video materi',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: ' dan memperoleh '),
                      TextSpan(
                        text: 'skor kuis minimal 75',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      TextSpan(text: ' untuk membuka sertifikat.'),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textHeading,
                    height: 1.5,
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
}

