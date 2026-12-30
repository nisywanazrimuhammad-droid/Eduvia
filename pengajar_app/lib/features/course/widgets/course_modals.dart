import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class CourseModals {
  /// Modal Peringatan Validasi Form
  static Future<void> showValidationModal(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Ikon Segitiga Peringatan Tanda Seru Hitam
                const Icon(
                  Icons.warning_rounded,
                  size: 52,
                  color: Color(0xFF1A1A24),
                ),
                const SizedBox(height: 18),

                // Judul
                const Text(
                  'Data Belum Lengkap!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textHeading,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),

                // Pesan
                const Text(
                  'Harap isi kolom Judul Kursus dan unggah Thumbnail sebelum menerbitkan.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSubtitle,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // Tombol "Lengkapi Sekarang"
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.buttonPurple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Lengkapi Sekarang',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Modal Konfirmasi Draft Tersimpan
  static Future<void> showDraftModal(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Ikon Disket/Simpan 3D
                const Icon(
                  Icons.save_rounded,
                  size: 52,
                  color: Color(0xFF576574),
                ),
                const SizedBox(height: 18),

                // Judul
                const Text(
                  'Draft Tersimpan!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textHeading,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),

                // Pesan
                const Text(
                  'Kursus Anda tersimpan aman dan bisa dilanjutkan kapan pun di tab Draft.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSubtitle,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),

                // Tombol "Buka Tab Draft"
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx); // Tutup dialog
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/my_courses',
                        (route) => route.isFirst,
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
                      'Buka Tab Draft',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

