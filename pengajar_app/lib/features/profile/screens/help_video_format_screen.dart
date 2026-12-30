import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class HelpVideoFormatScreen extends StatelessWidget {
  const HelpVideoFormatScreen({super.key});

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
          'Bantuan: Video Modul',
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
                'Ketentuan Format Video & Modul',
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
                'Agar video dapat diputar lancar oleh seluruh siswa di aplikasi EduVia:',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF6E7191),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),

              // 3 Kotak Spesifikasi
              _buildSpecBox(
                richSpan: const TextSpan(
                  children: [
                    TextSpan(
                      text: 'Format Video: ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text: 'Wajib MP4 (H.264) atau MOV dengan resolusi minimal 720p (disarankan Full HD 1080p).',
                    ),
                  ],
                ),
              ),

              _buildSpecBox(
                richSpan: const TextSpan(
                  children: [
                    TextSpan(
                      text: 'Ukuran Maksimal: ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text: 'Maksimal 500 MB per modul video.',
                    ),
                  ],
                ),
              ),

              _buildSpecBox(
                richSpan: const TextSpan(
                  children: [
                    TextSpan(
                      text: 'Dokumen Materi: ',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    TextSpan(
                      text: 'Format PDF, PPT, atau ZIP dengan batas maksimal 50 MB.',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecBox({required TextSpan richSpan}) {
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

