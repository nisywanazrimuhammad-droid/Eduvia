import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/state/app_state.dart';
import '../../../services/api_client.dart';
import '../models/course_model.dart';
import '../widgets/delete_course_modal.dart';
import 'edit_course_screen.dart';
import 'add_video_material_screen.dart';
import 'add_pdf_material_screen.dart';
import 'video_player_preview_screen.dart';
import 'quiz_management_screen.dart';
import 'course_discussions_screen.dart';
import 'enrolled_students_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  final Course? course;
  final String courseId;
  final String initialTitle;
  final String initialPrice;
  final double rating;
  final int studentCount;
  final String status;

  const CourseDetailScreen({
    super.key,
    this.course,
    this.courseId = 'course-1',
    this.initialTitle = 'Pemrograman Web',
    this.initialPrice = '199000',
    this.rating = 4.8,
    this.studentCount = 120,
    this.status = 'Aktif',
  });

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  bool _requestedRemoteDetail = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_requestedRemoteDetail && AppState.instance.isAuthenticated) {
      _requestedRemoteDetail = true;
      final course = _resolveCourse(context);
      if (course.backendId != null) {
        AppState.instance
            .fetchCourseDetailFromApi(course.backendId!)
            .catchError((_) => null);
      }
    }
  }

  Course _resolveCourse(BuildContext context) {
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    Course? currentCourse;

    if (routeArgs is Course) {
      currentCourse = routeArgs;
    } else if (routeArgs is String) {
      currentCourse = AppState.instance.getCourse(routeArgs);
    } else if (widget.course != null) {
      currentCourse = widget.course;
    }

    if (currentCourse != null) {
      final latest = AppState.instance.getCourse(currentCourse.id) ??
          AppState.instance.getCourse(currentCourse.title);
      if (latest != null) {
        return latest;
      }
      return currentCourse;
    }

    final fromState = AppState.instance.getCourse(widget.courseId) ??
        AppState.instance.getCourse(widget.initialTitle);
    if (fromState != null) {
      return fromState;
    }

    if (AppState.instance.courses.isNotEmpty) {
      return AppState.instance.courses.first;
    }

    return Course(
      id: widget.courseId,
      title: widget.initialTitle,
      category: 'Web',
      status: widget.status,
      rating: widget.rating,
      studentCount: widget.studentCount,
      price: widget.initialPrice,
      thumbnailColor: const Color(0xFF6C52F0),
      thumbnailColorEnd: const Color(0xFF8C76FF),
      modules: Course.defaultWebModules,
      quizzes: Course.defaultWebQuizzes,
      discussions: Course.defaultWebDiscussions,
    );
  }

  void _showAddModuleOptions(Course course) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Pilih Jenis Materi Baru',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textHeading,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F7FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.videocam_rounded, color: Color(0xFF2563EB)),
                  ),
                  title: const Text(
                    'Tambah Video Materi (YouTube)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  subtitle: const Text(
                    'Tempel tautan YouTube & cek preview video pembelajaran',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6E7191)),
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await Navigator.push<Map<String, dynamic>>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddVideoMaterialScreen(courseTitle: course.title),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F2FD),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.picture_as_pdf_rounded, color: AppColors.buttonPurple),
                  ),
                  title: const Text(
                    'Tambah Dokumen PDF/PPT',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  subtitle: const Text(
                    'Unggah modul bacaan, slide presentasi, atau rangkuman',
                    style: TextStyle(fontSize: 12, color: Color(0xFF6E7191)),
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await Navigator.push<Map<String, dynamic>>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddPdfMaterialScreen(courseTitle: course.title),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openEditCourse(Course course) async {
    final rawPrice = course.price ?? '199000';
    final cleanPrice = rawPrice.replaceAll(RegExp(r'[^0-9]'), '');

    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => EditCourseScreen(
          initialTitle: course.title,
          initialPrice: cleanPrice.isNotEmpty ? cleanPrice : '199000',
        ),
      ),
    );

    if (result != null && mounted) {
      final newTitle = result['title'] as String?;
      final newPrice = result['price'] as String?;
      final cleanPrice = (newPrice ?? '').replaceAll(RegExp(r'[^0-9]'), '');
      final parsedPrice = double.tryParse(cleanPrice) ?? course.rawPrice ?? 199000.0;

      try {
        await AppState.instance.updateCourseOnApi(
          course,
          title: (newTitle != null && newTitle.trim().isNotEmpty)
              ? newTitle.trim()
              : course.title,
          price: parsedPrice,
        );
      } on ApiException catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message), backgroundColor: AppColors.redAlert),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal memperbarui kelas: $e'),
              backgroundColor: AppColors.redAlert,
            ),
          );
        }
      }
    }
  }

  void _confirmDeleteCourse(Course course) async {
    final confirmed = await showDeleteCourseConfirmation(
      context,
      courseTitle: course.title,
    );

    if (confirmed == true && mounted) {
      try {
        await AppState.instance.deleteCourseOnApi(course);
        if (!mounted) return;
        Navigator.pop(context, {
          'deleted': true,
          'courseId': course.id,
          'title': course.title,
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ Kursus ${course.title} berhasil dihapus dari katalog'),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      } on ApiException catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message), backgroundColor: AppColors.redAlert),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Gagal menghapus kelas: $e'),
              backgroundColor: AppColors.redAlert,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final course = _resolveCourse(context);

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
              'Detail Kursus',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textHeading,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Color(0xFFF59E0B), size: 22),
                tooltip: 'Edit Kursus',
                onPressed: () => _openEditCourse(course),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Video Thumbnail Banner (Aspek Rasio 16:9, tinggi 190px)
                        Container(
                          width: double.infinity,
                          height: 190,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                course.thumbnailColor,
                                course.thumbnailColorEnd ?? const Color(0xFF8C76FF),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Play button lingkaran transparan di tengah
                              Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.25),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    width: 2,
                                  ),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.play_arrow_rounded,
                                    color: Colors.white,
                                    size: 36,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Section Info Kursus
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                course.title,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textHeading,
                                ),
                              ),
                              const SizedBox(height: 8),

                              // Baris Meta: Rating, Siswa, Badge Status
                              Row(
                                children: [
                                  Text(
                                    '⭐ ${course.rating.toStringAsFixed(1)}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textHeading,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  InkWell(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => EnrolledStudentsScreen(
                                            courseTitle: course.title,
                                            studentCount: course.studentCount,
                                            courseId: course.backendId,
                                          ),
                                        ),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(6),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                      child: Text(
                                        '👥 ${course.studentCount} Pelajar',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.textSubtitle,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: course.isActive
                                          ? const Color(0xFFE6F8EE)
                                          : const Color(0xFFFEF3C7),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      course.status,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: course.isActive
                                            ? const Color(0xFF22C55E)
                                            : const Color(0xFFD97706),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Statistik 3 Metrik (Container Lavender #F3F2FD)
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F2FD),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              // Metrik 1: Materi
                              Expanded(
                                child: Column(
                                  children: [
                                    Text(
                                      '${course.modules.length}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.buttonPurple,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    const Text(
                                      'Materi',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF6E7191),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Container(width: 1, height: 26, color: const Color(0xFFDCD8FC)),

                              // Metrik 2: Kuis Ujian
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => QuizManagementScreen(
                                          courseTitle: course.title,
                                          initialQuizzes: course.quizzes,
                                          courseId: course.backendId,
                                        ),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Column(
                                    children: [
                                      Text(
                                        '${course.quizzes.length} Kuis',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.buttonPurple,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Ujian',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF6E7191),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              Container(width: 1, height: 26, color: const Color(0xFFDCD8FC)),

                              // Metrik 3: Diskusi Tanya Jawab
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => CourseDiscussionsScreen(
                                          courseTitle: course.title,
                                          initialDiscussions: course.discussions,
                                          courseId: course.backendId,
                                        ),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Column(
                                    children: [
                                      Text(
                                        '${course.discussions.length} Diskusi',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.buttonPurple,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      const Text(
                                        'Tanya Jawab',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF6E7191),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Section Daftar Modul Video
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Daftar Modul Video',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textHeading,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => _showAddModuleOptions(course),
                                child: const Text(
                                  '+ Tambah',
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

                        const SizedBox(height: 10),

                        // List Modul Interaktif Dinamis
                        if (course.modules.isEmpty)
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
                            ),
                            child: const Center(
                              child: Text(
                                'Belum ada modul. Tekan "+ Tambah" untuk mengunggah.',
                                style: TextStyle(fontSize: 12.5, color: Color(0xFF6B7280)),
                              ),
                            ),
                          )
                        else
                          ...course.modules.asMap().entries.map((entry) {
                            final index = entry.key;
                            final mod = entry.value;
                            final isVideo = mod.type == 'video';

                            return InkWell(
                              onTap: () {
                                if (isVideo) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => VideoPlayerPreviewScreen(
                                        title: mod.title,
                                        moduleTitle: mod.title,
                                        duration: mod.duration.contains('•')
                                            ? mod.duration.split('•')[0].trim()
                                            : mod.duration,
                                        videoUrl: mod.fileUrl,
                                        description: mod.description ??
                                            'Pelajari materi video ini secara bertahap dan cek tautan YouTube yang terhubung.',
                                      ),
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Membuka ${mod.title}'),
                                      backgroundColor: AppColors.buttonPurple,
                                      behavior: SnackBarBehavior.floating,
                                      duration: const Duration(seconds: 2),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFEFEAFD), width: 1.2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.02),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    // Leading: Lingkaran Ungu Solid Diameter 32px
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: const BoxDecoration(
                                        color: AppColors.buttonPurple,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${index + 1}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),

                                    // Title & Subtitle
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            mod.title,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textHeading,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            mod.duration,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF6E7191),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Trailing: Edit Video (YouTube link) & Ikon Play / Dokumen
                                    if (isVideo)
                                      IconButton(
                                        tooltip: 'Edit Modul / Link YouTube',
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          color: Color(0xFF6E7191),
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  AddVideoMaterialScreen(
                                                courseTitle: course.title,
                                                initialModule: mod,
                                              ),
                                            ),
                                          );
                                        },
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 32,
                                          minHeight: 32,
                                        ),
                                      ),
                                    Icon(
                                      isVideo ? Icons.play_arrow_rounded : Icons.description_outlined,
                                      color: AppColors.buttonPurple,
                                      size: 26,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),

                // Bottom Action Row: + Modul & Hapus Kursus
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      // Tombol Kiri: + Modul (Outlined Ungu)
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () => _showAddModuleOptions(course),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.buttonPurple, width: 1.2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            child: const Text(
                              '+ Modul',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.buttonPurple,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Tombol Kanan: 🗑️ Hapus Kursus (Soft Pink / Red Container)
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () => _confirmDeleteCourse(course),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFDECEC),
                              foregroundColor: const Color(0xFFE53E3E),
                              elevation: 0,
                              shadowColor: Colors.transparent,
                              side: const BorderSide(color: Color(0xFFFCA5A5), width: 1),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            child: const Text(
                              '🗑️ Hapus Kursus',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFE53E3E),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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
