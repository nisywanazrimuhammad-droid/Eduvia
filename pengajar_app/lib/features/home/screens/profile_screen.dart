import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/custom_dialog.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../data/dummy_repository.dart';
import '../../../models/lecturer_model.dart';
import '../../../services/firebase_auth_service.dart';
import '../../auth/screens/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final Lecturer? currentLecturer;
  final VoidCallback? onBackToHome;

  const ProfileScreen({super.key, this.currentLecturer, this.onBackToHome});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ClassroomRepository _repository = ClassroomRepository.instance;
  Lecturer get _lecturer => _repository.lecturer;

  void _handleLogout() {
    CustomDialog.showConfirm(
      context,
      message: 'Apakah Anda yakin ingin keluar dari akun Pengajar?',
      yesText: 'Keluar',
      noText: 'Batal',
      yesColor: AppColors.redAlert,
      onYes: () async {
        await FirebaseAuthService.instance.logout();
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
            (route) => false,
          );
        }
      },
    );
  }

  void _showEditProfileDialog() {
    final lecturer = _repository.lecturer;
    final nameCtrl = TextEditingController(text: lecturer.name);
    final nipCtrl = TextEditingController(text: lecturer.nip);
    final titleCtrl = TextEditingController(text: lecturer.title);
    final deptCtrl = TextEditingController(text: lecturer.department);
    final phoneCtrl = TextEditingController(text: lecturer.phone);
    final emailCtrl = TextEditingController(text: lecturer.email);

    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.edit_rounded, color: AppColors.primary, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Edit Profil Pengajar',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CustomTextField(label: 'Nama Lengkap & Gelar', hint: 'Dr. Nama, M.Kom', controller: nameCtrl),
                const SizedBox(height: 12),
                CustomTextField(label: 'Nomor Induk Pegawai (NIP)', hint: '19850101...', controller: nipCtrl),
                const SizedBox(height: 12),
                CustomTextField(label: 'Jabatan Fungsional', hint: 'Dosen Tetap...', controller: titleCtrl),
                const SizedBox(height: 12),
                CustomTextField(label: 'Program Studi', hint: 'S1 Teknik Informatika', controller: deptCtrl),
                const SizedBox(height: 12),
                CustomTextField(label: 'Nomor Kontak HP / WA', hint: '+62 812...', controller: phoneCtrl),
                const SizedBox(height: 12),
                CustomTextField(label: 'Email Kampus', hint: 'dosen@eduvia.ac.id', controller: emailCtrl),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Batal', style: TextStyle(color: AppColors.textGrey)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        final updated = lecturer.copyWith(
                          name: nameCtrl.text.trim().isNotEmpty ? nameCtrl.text.trim() : lecturer.name,
                          nip: nipCtrl.text.trim().isNotEmpty ? nipCtrl.text.trim() : lecturer.nip,
                          title: titleCtrl.text.trim().isNotEmpty ? titleCtrl.text.trim() : lecturer.title,
                          department: deptCtrl.text.trim().isNotEmpty ? deptCtrl.text.trim() : lecturer.department,
                          phone: phoneCtrl.text.trim().isNotEmpty ? phoneCtrl.text.trim() : lecturer.phone,
                          email: emailCtrl.text.trim().isNotEmpty ? emailCtrl.text.trim() : lecturer.email,
                        );
                        setState(() {
                          _repository.setLecturer(updated);
                        });
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Profil Pengajar berhasil diperbarui!'),
                            backgroundColor: AppColors.primaryDark,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showNotificationSettingsModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(22),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Pengaturan Notifikasi',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 14),
                  SwitchListTile(
                    title: const Text('Notifikasi Tugas Masuk', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Kirim pemberitahuan saat mahasiswa mengumpulkan tugas', style: TextStyle(fontSize: 11.5, color: AppColors.textGrey)),
                    activeThumbColor: AppColors.primary,
                    value: _lecturer.notifyNewSubmission,
                    onChanged: (val) {
                      setModalState(() => _lecturer.notifyNewSubmission = val);
                      setState(() {});
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Diskusi Forum Kelas', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Kirim pemberitahuan komentar dan pertanyaan baru', style: TextStyle(fontSize: 11.5, color: AppColors.textGrey)),
                    activeThumbColor: AppColors.primary,
                    value: _lecturer.notifyForumDiscussion,
                    onChanged: (val) {
                      setModalState(() => _lecturer.notifyForumDiscussion = val);
                      setState(() {});
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Pengingat Deadline Tugas', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                    subtitle: const Text('Peringatan 24 jam sebelum tenggat waktu pengumpulan berakhir', style: TextStyle(fontSize: 11.5, color: AppColors.textGrey)),
                    activeThumbColor: AppColors.primary,
                    value: _lecturer.notifyDeadlineReminder,
                    onChanged: (val) {
                      setModalState(() => _lecturer.notifyDeadlineReminder = val);
                      setState(() {});
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showBankAccountsModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              children: [
                Icon(Icons.account_balance_rounded, color: AppColors.primary, size: 22),
                SizedBox(width: 8),
                Text(
                  'Rekening Bank Terdaftar',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.credit_card_rounded, color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _repository.wallet.bankName,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_repository.wallet.accountNumber} • a.n. ${_repository.wallet.accountHolder}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.greenLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Utama',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.greenActive),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Fitur tambah rekening sekunder dapat diatur melalui verifikasi admin kampus.'),
                      backgroundColor: AppColors.primaryDark,
                    ),
                  );
                },
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Tambah Rekening Bank Baru'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFaqModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Bantuan & Panduan Mitra Dosen',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              const SizedBox(height: 14),
              _buildFaqItem(
                'Bagaimana cara membuat tugas atau kuis baru?',
                'Buka kelas yang Anda ampu, pilih tab "Tugas / Kuis", lalu tekan tombol "+ Buat Tugas Baru". Anda dapat mengatur deadline serta memasukkan butir soal pilihan ganda maupun essay.',
              ),
              _buildFaqItem(
                'Kapan saldo honor mengajar dapat dicairkan?',
                'Honor mengajar dapat ditarik kapan saja melalui menu Dompet ke rekening bank terdaftar Anda (BCA, Mandiri, BNI, BRI) tanpa potongan biaya admin.',
              ),
              _buildFaqItem(
                'Bagaimana cara memberikan feedback dan nilai?',
                'Di tab Tugas / Kuis, klik tugas yang ingin dievaluasi, pilih mahasiswa yang sudah mengumpulkan, masukkan skor nilai (0-100) dan catatan feedback lalu tekan Simpan.',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFaqItem(String q, String a) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(q, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 4),
            Text(a, style: const TextStyle(fontSize: 12, color: AppColors.textGrey, height: 1.4)),
          ],
        ),
      ),
    );
  }

  void _showPrivacyModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Kebijakan Privasi & Ketentuan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              const SizedBox(height: 12),
              const Text(
                'EduVia berkomitmen untuk menjaga keamanan data civitas akademika dan privasi pengajar. Semua data nilai, materi pembelajaran, dan informasi rekening perbankan dienkripsi sesuai standar keamanan perbankan digital.',
                style: TextStyle(fontSize: 13, color: AppColors.textGrey, height: 1.5),
              ),
              const SizedBox(height: 10),
              const Text(
                'Mitra pengajar memiliki hak penuh atas kekayaan intelektual silabus dan materi perkuliahan yang diunggah ke platform.',
                style: TextStyle(fontSize: 13, color: AppColors.textGrey, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalStudents = 0;
    for (var c in _repository.classrooms) {
      totalStudents += c.studentCount;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 54, bottom: 28, left: 20, right: 20),
              decoration: const BoxDecoration(
                gradient: AppColors.headerGradient,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: const Icon(Icons.person_rounded, size: 50, color: Colors.white),
                      ),
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt_rounded, size: 16, color: AppColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _lecturer.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _lecturer.title,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'NIP: ${_lecturer.nip}',
                    style: const TextStyle(fontSize: 11.5, color: Colors.white70),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: _showEditProfileDialog,
                    icon: const Icon(Icons.edit_rounded, size: 14, color: AppColors.primary),
                    label: const Text(
                      'Edit Profil Dosen',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: CustomCard(
                margin: EdgeInsets.zero,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem('Kelas Aktif', '${_repository.classrooms.length}', Icons.class_rounded, AppColors.primary),
                    Container(width: 1, height: 32, color: AppColors.border),
                    _buildStatItem('Mahasiswa', '$totalStudents', Icons.people_rounded, AppColors.greenActive),
                    Container(width: 1, height: 32, color: AppColors.border),
                    _buildStatItem('Rating Dosen', '4.9 ★', Icons.star_rounded, AppColors.starYellow),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: CustomCard(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    _buildMenuItem(
                      Icons.person_outline_rounded,
                      'Informasi Akun & Perguruan Tinggi',
                      _lecturer.university,
                      onTap: _showEditProfileDialog,
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _buildMenuItem(
                      Icons.notifications_outlined,
                      'Pengaturan Notifikasi',
                      'Kelola pengingat tugas & forum',
                      onTap: _showNotificationSettingsModal,
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _buildMenuItem(
                      Icons.account_balance_outlined,
                      'Rekening Pencairan Honor',
                      '${_repository.wallet.bankName} • ${_repository.wallet.accountNumber}',
                      onTap: _showBankAccountsModal,
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _buildMenuItem(
                      Icons.help_outline_rounded,
                      'Bantuan & Panduan Mitra Dosen',
                      'FAQ dan tutorial penggunaan',
                      onTap: _showFaqModal,
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    _buildMenuItem(
                      Icons.privacy_tip_outlined,
                      'Kebijakan Privasi & Ketentuan',
                      'Syarat & ketentuan EduVia',
                      onTap: _showPrivacyModal,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _handleLogout,
                  icon: const Icon(Icons.logout_rounded, color: AppColors.redAlert, size: 18),
                  label: const Text(
                    'Keluar dari Akun Pengajar',
                    style: TextStyle(
                      color: AppColors.redAlert,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.redAlert),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 10.5, color: AppColors.textGrey),
        ),
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String title, String subtitle, {VoidCallback? onTap}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.textDark),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
      ),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: AppColors.textLightGrey),
      onTap: onTap,
    );
  }
}
