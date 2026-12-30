import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_illustrations.dart';
import '../../../core/state/app_state.dart';
import '../../../models/lecturer_model.dart';
import '../../course/models/course_model.dart';

class DashboardScreen extends StatefulWidget {
  final Lecturer? currentLecturer;

  const DashboardScreen({super.key, this.currentLecturer});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AppState.instance.isAuthenticated &&
          AppState.instance.dashboardSummary.isEmpty) {
        _refreshData();
      }
    });
  }

  Future<void> _refreshData() async {
    try {
      await Future.wait([
        AppState.instance.refreshDashboard(),
        AppState.instance.refreshCourses(),
      ]);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat dashboard: $e'),
            backgroundColor: AppColors.redAlert,
          ),
        );
      }
    }
  }

  String get _greetingName {
    if (widget.currentLecturer != null) {
      return widget.currentLecturer!.name;
    }
    return AppState.instance.currentUserName;
  }

  String get _studentsStatValue {
    if (!AppState.instance.isAuthenticated) {
      return '1.2k';
    }
    final summaryCount =
        (AppState.instance.dashboardSummary['total_students'] as num?)?.toInt();
    final total = summaryCount ??
        AppState.instance.courses.fold<int>(0, (sum, c) => sum + c.studentCount);
    if (total >= 1000) {
      return '${(total / 1000).toStringAsFixed(1)}k';
    }
    return '$total';
  }

  String get _ratingStatValue {
    if (!AppState.instance.isAuthenticated || AppState.instance.courses.isEmpty) {
      return '4.8';
    }
    final rated = AppState.instance.courses.where((c) => c.rating > 0).toList();
    if (rated.isEmpty) return '4.8';
    final avg =
        rated.fold<double>(0, (sum, c) => sum + c.rating) / rated.length;
    return avg.toStringAsFixed(1);
  }

  String get _incomeStatValue {
    if (!AppState.instance.isAuthenticated) {
      return '5.2jt';
    }
    final raw = (AppState.instance.dashboardSummary['total_income'] as num?)
            ?.toDouble() ??
        AppState.instance.currentBalance;
    if (raw >= 1000000) {
      return '${(raw / 1000000).toStringAsFixed(1)}jt';
    }
    if (raw >= 1000) {
      return '${(raw / 1000).round()}rb';
    }
    return '${raw.round()}';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: RefreshIndicator(
            onRefresh: _refreshData,
            color: AppColors.buttonPurple,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                // ==========================================
                // HEADER CARD UNGU (FIGMA SCREEN 15)
                // ==========================================
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 50, bottom: 24, left: 20, right: 20),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF6351EB), Color(0xFF503CD8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Sisi Kiri: Ikon Toga Wisuda + Sapaan
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(
                                child: GraduationCapIllustration(size: 32),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Selamat datang,',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _greetingName,
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: -0.2,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Sisi Kanan: Lonceng Notifikasi Emas
                      InkWell(
                        onTap: () {
                          Navigator.pushNamed(context, '/notifications');
                        },
                        borderRadius: BorderRadius.circular(24),
                        child: Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: GoldenBellIllustration(size: 22),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (AppState.instance.isLoadingDashboard)
                  const LinearProgressIndicator(
                    minHeight: 2.5,
                    color: AppColors.buttonPurple,
                    backgroundColor: Color(0xFFF0EDFD),
                  ),

                const SizedBox(height: 20),

                // ==========================================
                // 4 KARTU STATISTIK CEPAT (4 KOLOM)
                // ==========================================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _buildStatItem(
                        icon: const Icon(Icons.people_alt_rounded, color: Color(0xFF2F80ED), size: 18),
                        bgColor: const Color(0xFFEBF3FE),
                        value: _studentsStatValue,
                        label: 'Pelajar',
                      ),
                      const SizedBox(width: 8),
                      _buildStatItem(
                        icon: const Icon(Icons.menu_book_rounded, color: Color(0xFF00B894), size: 18),
                        bgColor: const Color(0xFFE6FAF3),
                        value: '${AppState.instance.activeCourseCount}',
                        label: 'Kursus',
                      ),
                      const SizedBox(width: 8),
                      _buildStatItem(
                        icon: const Icon(Icons.star_rounded, color: Color(0xFFF39C12), size: 20),
                        bgColor: const Color(0xFFFEF9E7),
                        value: _ratingStatValue,
                        label: 'Rating',
                      ),
                      const SizedBox(width: 8),
                      _buildStatItem(
                        icon: const Center(child: MoneyBagIllustration(size: 18)),
                        bgColor: const Color(0xFFFEF9E7),
                        value: _incomeStatValue,
                        label: 'Pendapatan',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ==========================================
                // SEKSI "KURSUS AKTIF" (DINAMIS DARI APPSTATE)
                // ==========================================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Kursus Aktif',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textHeading,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, '/my_courses');
                        },
                        child: const Text(
                          'Lihat Semua',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.buttonPurple,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Daftar Kursus Aktif Dinamis dari AppState.courses
                ...AppState.instance.courses.map((course) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
                    child: _buildCourseCard(course: course),
                  );
                }),

                const SizedBox(height: 12),

                // ==========================================
                // TOMBOL AKSI "+ Buat Kursus Baru"
                // ==========================================
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/create_course_step1');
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
                        '+ Buat Kursus Baru',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, '/schedule');
                      },
                      icon: const Icon(Icons.video_call_rounded, size: 20),
                      label: const Text(
                        'Jadwal Mengajar & Kelas Live',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.buttonPurple,
                        side: const BorderSide(
                          color: AppColors.authBorder,
                          width: 1.4,
                        ),
                        backgroundColor: const Color(0xFFF3F2FD),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
        );
      },
    );
  }

  Widget _buildStatItem({
    required Widget icon,
    required Color bgColor,
    required String value,
    required String label,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF0EDFD), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              child: Center(child: icon),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textHeading,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSubtitle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseCard({
    required Course course,
  }) {
    return InkWell(
      onTap: () async {
        final result = await Navigator.pushNamed(
          context,
          '/course_detail',
          arguments: course,
        );
        if (result is Map && result['deleted'] == true) {
          final title = result['title'] ?? course.title;
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('✓ Kursus $title berhasil dihapus dari katalog'),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        }
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF0EDFD), width: 1.2),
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
            // Thumbnail Kotak Rounded Ungu Gradasi (56x56)
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    course.thumbnailColor,
                    course.thumbnailColorEnd ?? course.thumbnailColor,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Icon(course.icon, color: Colors.white, size: 28),
              ),
            ),
            const SizedBox(width: 14),

            // Judul, Subtitle, & Progress Bar
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textHeading,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${course.studentCount} Pelajar • ⭐ ${course.rating}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSubtitle,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // LinearProgressIndicator Ungu
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: const LinearProgressIndicator(
                      value: 0.5,
                      minHeight: 5,
                      backgroundColor: Color(0xFFEFEAFD),
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.buttonPurple),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
