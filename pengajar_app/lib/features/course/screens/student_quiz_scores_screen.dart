import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class StudentScoreItem {
  final String name;
  final String initial;
  final String duration;
  final int score;

  const StudentScoreItem({
    required this.name,
    required this.initial,
    required this.duration,
    required this.score,
  });
}

class StudentQuizScoresScreen extends StatelessWidget {
  final String quizTitle;

  const StudentQuizScoresScreen({
    super.key,
    this.quizTitle = 'Nilai Kuis Siswa',
  });

  static const List<StudentScoreItem> defaultStudents = [
    StudentScoreItem(
      name: 'Budi Santoso',
      initial: 'B',
      duration: 'Waktu: 8 menit',
      score: 95,
    ),
    StudentScoreItem(
      name: 'Ani Lestari',
      initial: 'A',
      duration: 'Waktu: 6 menit',
      score: 100,
    ),
    StudentScoreItem(
      name: 'Siti Rahma',
      initial: 'S',
      duration: 'Waktu: 9 menit',
      score: 90,
    ),
    StudentScoreItem(
      name: 'Rian Pratama',
      initial: 'R',
      duration: 'Waktu: 12 menit',
      score: 85,
    ),
  ];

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
        title: Text(
          quizTitle,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          itemCount: defaultStudents.length,
          itemBuilder: (context, index) {
            final student = defaultStudents[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFEFEAFD), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Leading: CircleAvatar ungu solid #5B43EA (diameter 40px)
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.buttonPurple,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        student.initial,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Info Siswa (Title & Subtitle)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textHeading,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          student.duration,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6E7191),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Trailing: Pill badge rounded lavender #F3F2FD border #DCD8FC
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F2FD),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFDCD8FC), width: 1),
                    ),
                    child: Text(
                      'Skor ${student.score}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.buttonPurple,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

