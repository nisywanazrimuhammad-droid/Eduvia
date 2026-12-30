import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/state/app_state.dart';
import '../../../models/lecturer_model.dart';
import '../../../services/firebase_auth_service.dart';
import '../widgets/in_dev_modal.dart';

class InstructorProfileScreen extends StatelessWidget {
  final bool isBottomNavTab;
  final Lecturer? currentLecturer;
  final VoidCallback? onBackToHome;

  const InstructorProfileScreen({
    super.key,
    this.isBottomNavTab = false,
    this.currentLecturer,
    this.onBackToHome,
  });

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Keluar Akun',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textHeading,
            ),
          ),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari akun EduVia Mitra Pengajar?',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF6E7191),
            ),
          ),
          actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text(
                'Batal',
                style: TextStyle(
                  color: Color(0xFF6E7191),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogCtx);
                await FirebaseAuthService.instance.logout();
                if (context.mounted) {
                  Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53E3E),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text(
                'Keluar',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final userName = AppState.instance.currentUserName;
        final userEmail = AppState.instance.currentUserEmail;

        return Scaffold(
          backgroundColor: const Color(0xFFFAFAFD),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            automaticallyImplyLeading: !isBottomNavTab && Navigator.canPop(context),
            leading: (!isBottomNavTab && Navigator.canPop(context))
                ? IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppColors.textHeading),
                    onPressed: () => Navigator.pop(context),
                  )
                : null,
            title: const Text(
              'Profil Instruktur',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textHeading,
              ),
            ),
            centerTitle: false,
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.textHeading,
                  size: 22,
                ),
                tooltip: 'Edit Profil',
                onPressed: () {
                  Navigator.pushNamed(context, '/edit_profile');
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // Header Profil (Centered)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  color: Colors.white,
                  child: Column(
                    children: [
                      // CircleAvatar ungu #5B43EA 72px dengan inisial "PA"
                      Container(
                        width: 72,
                        height: 72,
                        decoration: const BoxDecoration(
                          color: AppColors.buttonPurple,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          AppState.instance.userInitials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Nama Instruktur
                      Text(
                        userName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textHeading,
                        ),
                      ),
                      const SizedBox(height: 4),

                      // Email
                      Text(
                        userEmail,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF6E7191),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Badge Terverifikasi
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          '⭐ Pengajar Terverifikasi',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD97706),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

            const SizedBox(height: 16),

            // Menu List Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEFEAFD), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildMenuItem(
                      context,
                      icon: Icons.edit_outlined,
                      title: 'Edit Profil',
                      onTap: () {
                        Navigator.pushNamed(context, '/edit_profile');
                      },
                    ),
                    _buildDivider(),
                    _buildMenuItem(
                      context,
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'Daftar Rekening & E-Wallet',
                      onTap: () {
                        Navigator.pushNamed(context, '/bank_wallet_list');
                      },
                    ),
                    _buildDivider(),
                    _buildMenuItem(
                      context,
                      icon: Icons.lock_outline_rounded,
                      title: 'Ganti Password',
                      onTap: () {
                        Navigator.pushNamed(context, '/change_password');
                      },
                    ),
                    _buildDivider(),
                    _buildMenuItem(
                      context,
                      icon: Icons.help_outline_rounded,
                      title: 'Pusat Bantuan & FAQ',
                      onTap: () {
                        Navigator.pushNamed(context, '/help_center');
                      },
                    ),
                    _buildDivider(),
                    _buildMenuItem(
                      context,
                      icon: Icons.settings_outlined,
                      title: 'Fitur Tambahan (Dev)',
                      onTap: () {
                        showInDevModal(context);
                      },
                    ),
                    _buildDivider(),
                    _buildMenuItem(
                      context,
                      icon: Icons.logout_rounded,
                      title: 'Keluar Akun',
                      textColor: const Color(0xFFE53E3E),
                      iconColor: const Color(0xFFE53E3E),
                      onTap: () => _showLogoutDialog(context),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
      },
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: Color(0xFFF4F2FF),
      indent: 16,
      endIndent: 16,
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    Color textColor = AppColors.textHeading,
    Color iconColor = const Color(0xFF6E7191),
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: textColor == const Color(0xFFE53E3E)
                  ? const Color(0xFFE53E3E)
                  : const Color(0xFFB4B7C9),
            ),
          ],
        ),
      ),
    );
  }
}

