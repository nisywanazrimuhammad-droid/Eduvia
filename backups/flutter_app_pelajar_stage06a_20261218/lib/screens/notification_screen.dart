import 'package:flutter/material.dart';

/// Halaman Notifikasi EDUVIA
/// Dibuka saat menekan ikon lonceng di kanan atas Beranda.
class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  static const Color cyanAppBar = Color(0xFF9CE7E9);
  static const Color iconGrey = Color(0xFFB8B5C0);
  static const Color textGrey = Color(0xFF555555);
  static const Color navBgColor = Color(0xFF88E2E5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: cyanAppBar,
        elevation: 0,
        toolbarHeight: 56,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              // Ikon Lonceng Besar Garis Abu-abu
              Icon(
                Icons.notifications_none_outlined,
                size: 90,
                color: iconGrey,
              ),
              SizedBox(height: 16),

              // Pesan 4 Baris Rata Tengah
              Text(
                'Kamu belum memiliki notifikasi.\nYuk, mulai belajar dan temukan\nkursus yang sesuai dengan\nminatmu!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: textGrey,
                  fontSize: 13,
                  height: 1.45,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        height: 64,
        decoration: const BoxDecoration(
          color: navBgColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(context, Icons.home_filled, 'Beranda', false, onTap: () => Navigator.pop(context)),
            _buildNavItem(context, Icons.search, 'Explore', false, onTap: () => Navigator.pop(context)),
            _buildNavItem(context, Icons.menu_book_rounded, 'Kursus Saya', false),
            _buildNavItem(context, Icons.person, 'Profile', false),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, String label, bool isSelected, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 24,
            color: const Color(0xFF1E1E1E),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E1E1E),
            ),
          ),
        ],
      ),
    );
  }
}

