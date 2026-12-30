import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_illustrations.dart';
import '../../../data/dummy_repository.dart';
import 'class_detail_screen.dart';

class CoursePublishSuccessScreen extends StatelessWidget {
  final String? courseTitle;

  const CoursePublishSuccessScreen({super.key, this.courseTitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Lingkaran Ilustrasi Hijau Mint Lembut (110px) dengan Party Popper
                      Container(
                        width: 110,
                        height: 110,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE8F8F0),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: PartyPopperIllustration(size: 64),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Judul: "Kursus Berhasil Tayang!"
                      const Text(
                        'Kursus Berhasil Tayang!',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textHeading,
                          letterSpacing: -0.3,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),

                      // Deskripsi
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Kursus barumu sudah aktif dan dapat dibeli oleh seluruh pelajar di marketplace EduVia.',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSubtitle,
                            height: 1.45,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Action Buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                children: [
                  // Tombol Utama: "+ Tambah Materi Video"
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        final repo = ClassroomRepository.instance;
                        if (repo.classrooms.isNotEmpty) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ClassDetailScreen(
                                classId: repo.classrooms.first.id,
                              ),
                            ),
                          );
                        } else {
                          Navigator.pushNamedAndRemoveUntil(context, '/main', (r) => false);
                        }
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
                        '+ Tambah Materi Video',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Tombol Sekunder: "Kembali ke Kursus Saya"
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/main',
                        (route) => false,
                      );
                    },
                    child: const Text(
                      'Kembali ke Kursus Saya',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.buttonPurple,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

