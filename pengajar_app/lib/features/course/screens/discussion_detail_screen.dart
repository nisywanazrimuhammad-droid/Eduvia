import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'reply_discussion_screen.dart';

class DiscussionDetailScreen extends StatelessWidget {
  final String studentName;
  final String questionTitle;
  final String questionBody;
  final int? discussionId;
  final String? officialAnswer;

  const DiscussionDetailScreen({
    super.key,
    this.studentName = 'Rian Pratama',
    this.questionTitle = 'Elemen tidak mau ke tengah dengan flexbox',
    this.questionBody =
        'Pak, saya coba justify-content center tapi elemennya tetap di kiri. Kenapa ya?',
    this.discussionId,
    this.officialAnswer,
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
          'Pertanyaan Siswa',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Judul Soal
              Text(
                questionTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textHeading,
                ),
              ),
              const SizedBox(height: 12),

              // Isi Keluhan/Pertanyaan
              Text(
                questionBody,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: Color(0xFF4A5568),
                ),
              ),
              const SizedBox(height: 28),

              // Tombol Aksi: "Jawab Pertanyaan Siswa"
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReplyDiscussionScreen(
                          studentName: studentName,
                          questionTitle: questionTitle,
                          discussionId: discussionId,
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
                    'Jawab Pertanyaan Siswa',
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
    );
  }
}

