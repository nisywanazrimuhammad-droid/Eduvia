import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AuthBackground extends StatelessWidget {
  final Widget child;

  const AuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Lingkaran Dekoratif Pojok Kanan Atas
          Positioned(
            top: -size.width * 0.22,
            right: -size.width * 0.22,
            child: Container(
              width: size.width * 0.85,
              height: size.width * 0.85,
              decoration: const BoxDecoration(
                color: AppColors.authBubble,
                shape: BoxShape.circle,
              ),
            ),
          ),

          // Lingkaran Dekoratif Pojok Kiri Bawah
          Positioned(
            bottom: -size.width * 0.25,
            left: -size.width * 0.25,
            child: Container(
              width: size.width * 0.85,
              height: size.width * 0.85,
              decoration: const BoxDecoration(
                color: AppColors.authBubble,
                shape: BoxShape.circle,
              ),
            ),
          ),

          // Konten Layar
          SafeArea(
            child: child,
          ),
        ],
      ),
    );
  }
}

