import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class VideoPlayerPreviewScreen extends StatefulWidget {
  final String title;
  final String moduleTitle;
  final String duration;
  final int viewsCount;
  final String description;

  const VideoPlayerPreviewScreen({
    super.key,
    this.title = 'Pengenalan HTML',
    this.moduleTitle = 'Pengenalan HTML Dasar',
    this.duration = '15 menit',
    this.viewsCount = 120,
    this.description =
        'Pelajari anatomi tag HTML5, struktur tag head, body, dan cara menjalankan di browser lokal.',
  });

  @override
  State<VideoPlayerPreviewScreen> createState() => _VideoPlayerPreviewScreenState();
}

class _VideoPlayerPreviewScreenState extends State<VideoPlayerPreviewScreen> {
  bool _isPlaying = false;
  final double _playbackProgress = 0.35; // Simulated 35% watched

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
          widget.title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Video Player Container (Kotak rasio 16:9, tinggi 210px, gradasi ungu #6351EB ke #4B36DA)
              Container(
                margin: const EdgeInsets.all(16),
                height: 210,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6351EB), Color(0xFF4B36DA)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4B36DA).withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Video Content Background Watermark / Grid Lines
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0.08,
                        child: Icon(Icons.play_circle_filled_rounded, size: 160, color: Colors.white),
                      ),
                    ),

                    // Play / Pause Button di Tengah Video (Lingkaran Putih Bersih 56px)
                    Center(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _isPlaying = !_isPlaying;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                              _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              color: AppColors.buttonPurple,
                              size: 32,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Progress Bar Video Player Bawah
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: 12,
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: _playbackProgress,
                              minHeight: 4,
                              backgroundColor: Colors.white.withValues(alpha: 0.3),
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _isPlaying ? '05:15' : '00:00',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                '15:00',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Section Info Materi
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Judul Modul
                    Text(
                      widget.moduleTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textHeading,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Sub-meta Ungu Kebiruan
                    Text(
                      'Modul 1 • ${widget.duration} • ${widget.viewsCount} Siswa Sudah Nonton',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.buttonPurple,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Garis Pemisah Halus
                    const Divider(color: Color(0xFFF0EDFD), thickness: 1),
                    const SizedBox(height: 10),

                    // Deskripsi Materi
                    Text(
                      widget.description,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: Color(0xFF6E7191),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
