import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'student_quiz_scores_screen.dart';

class QuizStatisticsScreen extends StatelessWidget {
  final String quizTitle;
  final int studentCount;
  final double averageScore;
  final int passRatePercent;

  const QuizStatisticsScreen({
    super.key,
    this.quizTitle = 'Statistik Kuis 1',
    this.studentCount = 95,
    this.averageScore = 88.5,
    this.passRatePercent = 92,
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
        child: Column(
          children: [
            // Kotak Skor Ringkasan (Card Lavender #F3F2FD)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F2FD),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  // Kolom 1: Siswa Ikut
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          '$studentCount',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.buttonPurple,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Siswa Ikut',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF6E7191),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(width: 1, height: 32, color: const Color(0xFFDCD8FC)),

                  // Kolom 2: Rata Nilai
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          averageScore.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.buttonPurple,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Rata Nilai',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF6E7191),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(width: 1, height: 32, color: const Color(0xFFDCD8FC)),

                  // Kolom 3: Lulus
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          '$passRatePercent%',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF22C55E),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Lulus',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF6E7191),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 4),

            // Tombol "Lihat Daftar Nilai Siswa"
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const StudentQuizScoresScreen(),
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
                    'Lihat Daftar Nilai Siswa',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
