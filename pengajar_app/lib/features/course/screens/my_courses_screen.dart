import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/state/app_state.dart';
import '../models/course_model.dart';

class MyCoursesScreen extends StatefulWidget {
  final bool showBackButton;
  final String? initialDeletedNotification;

  const MyCoursesScreen({
    super.key,
    this.showBackButton = false,
    this.initialDeletedNotification,
  });

  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen> {
  int _selectedStatusIndex = 0; // 0: Semua, 1: Aktif, 2: Draft
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _deletedNotificationMessage;

  @override
  void initState() {
    super.initState();
    _deletedNotificationMessage = widget.initialDeletedNotification;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AppState.instance.isAuthenticated) {
        _refreshCourses();
      }
    });
  }

  Future<void> _refreshCourses() async {
    try {
      await AppState.instance.refreshCourses();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat daftar kelas: $e'),
            backgroundColor: AppColors.redAlert,
          ),
        );
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic> && args['deletedCourse'] != null) {
      final courseToDelete = args['deletedCourse'] as String;
      AppState.instance.deleteCourse(courseToDelete);
      _deletedNotificationMessage = '✓ Kursus $courseToDelete berhasil dihapus dari katalog';
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Course> get _filteredCourses {
    return AppState.instance.courses.where((item) {
      if (_selectedStatusIndex == 1 && item.status != 'Aktif') return false;
      if (_selectedStatusIndex == 2 && item.status != 'Draft') return false;

      if (_searchQuery.trim().isNotEmpty) {
        if (!item.title.toLowerCase().contains(_searchQuery.toLowerCase())) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final filtered = _filteredCourses;

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Column(
              children: [
                // Frame 36: Toast / Banner Feedback Terhapus (Hijau Zamrud #10B981)
                if (_deletedNotificationMessage != null)
                  Container(
                    width: double.infinity,
                    color: const Color(0xFF10B981),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _deletedNotificationMessage!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _deletedNotificationMessage = null;
                            });
                          },
                          child: const Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Main Scrollable Area
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshCourses,
                    color: AppColors.buttonPurple,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (AppState.instance.isLoadingCourses)
                            const Padding(
                              padding: EdgeInsets.only(bottom: 10),
                              child: LinearProgressIndicator(
                                minHeight: 2.5,
                                color: AppColors.buttonPurple,
                                backgroundColor: Color(0xFFF0EDFD),
                              ),
                            ),
                        // Header Section (Back Chevron + Title + Breadcrumb)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () {
                                if (widget.showBackButton || Navigator.canPop(context)) {
                                  Navigator.pop(context);
                                }
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: const Padding(
                                padding: EdgeInsets.fromLTRB(0, 2, 8, 2),
                                child: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: AppColors.buttonPurple,
                                  size: 18,
                                ),
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  'Kelas Saya',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1E1B39),
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'SkillSpace / Area Pengajar',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF6E7191),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Heading: Kelola semua kelas
                        const Text(
                          'Kelola semua kelas',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E1B39),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Kolom Pencarian (Search Bar)
                        Container(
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
                          child: TextField(
                            controller: _searchController,
                            onChanged: (val) {
                              setState(() {
                                _searchQuery = val;
                              });
                            },
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF1E1B39),
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              prefixIcon: Icon(
                                Icons.search_rounded,
                                color: Color(0xFF94A3B8),
                                size: 20,
                              ),
                              hintText: 'Cari kelas...',
                              hintStyle: TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 14,
                              ),
                              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            ),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Filter Status (Horizontal Pills)
                        Row(
                          children: [
                            _buildFilterPill('Semua', 0),
                            const SizedBox(width: 8),
                            _buildFilterPill('Aktif', 1),
                            const SizedBox(width: 8),
                            _buildFilterPill('Draft', 2),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // List Kartu Kelas
                        if (filtered.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            alignment: Alignment.center,
                            child: const Text(
                              'Tidak ada kelas ditemukan.',
                              style: TextStyle(
                                color: Color(0xFF6E7191),
                                fontSize: 14,
                              ),
                            ),
                          )
                        else
                          ...filtered.map((item) => _buildClassCard(item)),

                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                  ),
                ),

                // Tombol Sticky Bawah: "+ Buat Kelas Baru"
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/create_course_step1');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.buttonPurple,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        '+ Buat Kelas Baru',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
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

  Widget _buildFilterPill(String title, int index) {
    final isSelected = _selectedStatusIndex == index;
    Color bg;
    Color textColor;

    if (isSelected) {
      bg = const Color(0xFFEDE9FE);
      textColor = AppColors.buttonPurple;
    } else {
      if (title == 'Aktif') {
        bg = const Color(0xFFF5F3FF);
        textColor = AppColors.buttonPurple;
      } else {
        bg = const Color(0xFFF1F5F9);
        textColor = const Color(0xFF64748B);
      }
    }

    return InkWell(
      onTap: () {
        setState(() {
          _selectedStatusIndex = index;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: textColor,
          ),
        ),
      ),
    );
  }

  Widget _buildClassCard(Course item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.pushNamed(
            context,
            '/course_detail',
            arguments: item,
          );
          if (result is Map && result['deleted'] == true) {
            final title = result['title'] ?? item.title;
            setState(() {
              _deletedNotificationMessage = '✓ Kursus $title berhasil dihapus dari katalog';
            });
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF1F5F9), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Leading Thumbnail (56x56)
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE9FE),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: item.hasPlayIcon
                    ? const Icon(
                        Icons.play_arrow_rounded,
                        color: AppColors.buttonPurple,
                        size: 30,
                      )
                    : null,
              ),
              const SizedBox(width: 14),

              // Column Detail
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E1B39),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.studentCount} siswa • ${item.price ?? 'Rp199.000'}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDE9FE),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        item.status,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.buttonPurple,
                        ),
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
