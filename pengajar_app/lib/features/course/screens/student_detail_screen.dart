import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'grade_assignment_screen.dart';
import 'student_certificate_screen.dart';

class StudentDetailScreen extends StatelessWidget {
  final String studentName;
  final String email;
  final String initial;
  final String courseTitle;
  final int? enrollmentId;
  final int? courseId;
  final int? submissionId;
  final String? certificateCode;

  const StudentDetailScreen({
    super.key,
    this.studentName = 'Budi Santoso',
    this.email = 'budi.santoso@gmail.com',
    this.initial = 'B',
    this.courseTitle = 'Pemrograman Web Dasar',
    this.enrollmentId,
    this.courseId,
    this.submissionId,
    this.certificateCode,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textHeading),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail Siswa',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            children: [
              const SizedBox(height: 10),

              // Profile Section (Avatar, Nama, Email)
              Center(
                child: Column(
                  children: [
                    // Avatar Ungu Solid 68px
                    Container(
                      width: 68,
                      height: 68,
                      decoration: const BoxDecoration(
                        color: AppColors.buttonPurple,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Nama Siswa
                    Text(
                      studentName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textHeading,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Email Siswa
                    Text(
                      email,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6E7191),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 36),

              // Tombol 1: Beri Nilai Tugas Praktik (Ungu Solid)
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => GradeAssignmentScreen(
                          studentName: studentName,
                          courseTitle: courseTitle,
                          submissionId: submissionId,
                        ),
                      ),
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
                    'Beri Nilai Tugas Praktik',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Tombol 2: Lihat Sertifikat Siswa (Outlined Ungu)
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => StudentCertificateScreen(
                          recipientName: studentName,
                          courseTitle: courseTitle,
                          enrollmentId: enrollmentId,
                          certificateCode: certificateCode,
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.buttonPurple, width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Lihat Sertifikat Siswa',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.buttonPurple,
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

