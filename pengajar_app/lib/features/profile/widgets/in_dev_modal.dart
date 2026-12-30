import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Menampilkan Dialog Modal Fitur Dalam Pengembangan (Frame 68: Modal In-Dev)
void showInDevModal(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (dialogCtx) {
      return Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Ikon Roda Gerigi Mesin ⚙️
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F2FF),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.settings_rounded,
                  size: 38,
                  color: Color(0xFF4A4B65),
                ),
              ),

              const SizedBox(height: 14),

              // Judul: Tahap Pengembangan
              const Text(
                'Tahap Pengembangan',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textHeading,
                ),
              ),

              const SizedBox(height: 8),

              // Pesan / Subtitle
              const Text(
                'Fitur sedang dalam Tahap Pengembangan.\nTerima Kasih atas dukungan Anda!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF6E7191),
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 20),

              // Tombol: Oke, Mengerti
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonPurple,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Oke, Mengerti',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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

