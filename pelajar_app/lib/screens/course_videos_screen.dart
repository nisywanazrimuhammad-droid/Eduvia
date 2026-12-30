import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/course_model.dart';
import '../services/app_service.dart';
import '../services/live_class_launcher.dart';
import '../services/student_api_service.dart';
import '../utils/youtube_url_helper.dart';
import '../widgets/course_thumbnail.dart';
import 'interactive/course_assignments_screen.dart';
import 'interactive/course_chat_screen.dart';
import 'interactive/course_discussion_screen.dart';
import 'interactive/student_certificate_screen.dart';
import 'main_navigation_screen.dart';
import 'student_video_player_screen.dart';

/// Halaman Detail Materi & Jadwal Kelas Live (Jitsi Meet) Kursus Saya.
/// Mempertahankan 3 kartu Figma untuk mode demo lokal sekaligus terhubung ke
/// `/api/v1/courses/{id}/lessons`, `/api/v1/lessons/{id}/progress`, dan `schedules` Jitsi Meet.
class CourseVideosScreen extends StatefulWidget {
  final MyCourseItem course;
  final VoidCallback? onBack;
  final bool showBottomNav;

  const CourseVideosScreen({
    super.key,
    required this.course,
    this.onBack,
    this.showBottomNav = true,
  });

  static const Color cyanAppBar = Color(0xFF9CE7E9);
  static const Color navBgColor = Color(0xFF88E2E5);
  static const Color bottomCardColor = Color(0xFFE1E1E1);

  /// Menampilkan Pop-up Dialog: "Fitur sedang dalam Tahap Pengembangan Terima Kasih" (Frame 5, 6, & 7)
  static void showDevelopingFeatureDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 36),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Fitur sedang dalam Tahap\nPengembangan Terima\nKasih',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF1E1E1E),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: 86,
                height: 34,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cyanAppBar,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'Oke',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  State<CourseVideosScreen> createState() => _CourseVideosScreenState();
}

class _CourseVideosScreenState extends State<CourseVideosScreen> {
  bool _isLoadingLessons = false;
  List<StudentLessonItem> _lessons = [];
  String? _loadError;
  final Set<int> _updatingLessonIds = {};

  bool get _hasBackendCourse => widget.course.numericCourseId != null;

  @override
  void initState() {
    super.initState();
    if (_hasBackendCourse) {
      _loadLessons();
    }
  }

  Future<void> _loadLessons() async {
    final courseId = widget.course.numericCourseId;
    if (courseId == null) return;

    setState(() {
      _isLoadingLessons = true;
      _loadError = null;
    });

    try {
      final fetched = await StudentApiService.instance.fetchCourseLessons(
        courseId,
        enrollmentId: widget.course.enrollmentId,
      );
      if (!mounted) return;
      setState(() {
        _lessons = fetched;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Gagal memuat materi kursus: $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingLessons = false;
        });
      }
    }
  }

  Future<void> _toggleLessonCompletion(StudentLessonItem lesson) async {
    if (_updatingLessonIds.contains(lesson.id)) return;
    final targetState = !lesson.isCompleted;
    setState(() {
      _updatingLessonIds.add(lesson.id);
    });

    try {
      final newPercent = await StudentApiService.instance.updateLessonProgress(
        lessonId: lesson.id,
        isCompleted: targetState,
        lastWatchedSecond:
            targetState ? lesson.durationSeconds : lesson.lastWatchedSecond,
      );
      if (!mounted) return;
      setState(() {
        _lessons = _lessons
            .map(
              (item) => item.id == lesson.id
                  ? item.copyWith(isCompleted: targetState)
                  : item,
            )
            .toList();
      });
      final courseId = widget.course.numericCourseId;
      if (courseId != null && newPercent != null) {
        AppService.instance
            .updateEnrollmentProgressLocally(courseId, newPercent);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui progres materi: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _updatingLessonIds.remove(lesson.id);
        });
      }
    }
  }

  Future<void> _openMaterial(StudentLessonItem lesson) async {
    if (!lesson.hasPlayableUrl) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tautan materi "${lesson.title}" belum tersedia dari pengajar.',
          ),
        ),
      );
      return;
    }

    if (lesson.isVideo) {
      final videoLessons = _lessons
          .where((item) => item.isVideo && item.hasPlayableUrl)
          .toList();
      final updatedLesson = await Navigator.push<StudentLessonItem>(
        context,
        MaterialPageRoute(
          builder: (_) => StudentVideoPlayerScreen(
            courseTitle: widget.course.title,
            initialLesson: lesson,
            allVideoLessons: videoLessons.isNotEmpty ? videoLessons : [lesson],
          ),
        ),
      );
      if (updatedLesson != null && mounted) {
        setState(() {
          _lessons = _lessons
              .map((item) =>
                  item.id == updatedLesson.id ? updatedLesson : item)
              .toList();
        });
      }
      return;
    }

    final result = await LiveClassLauncher.launch(lesson.fileUrl);
    if (!mounted) return;
    if (!result.launched) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );
    }
  }

  Future<void> _joinLiveClass(StudentScheduleItem schedule) async {
    final result = await LiveClassLauncher.launch(schedule.meetingUrl);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor:
              result.launched ? const Color(0xFF00796B) : Colors.redAccent,
        ),
      );
  }

  Future<void> _copyLiveClassLink(StudentScheduleItem schedule) async {
    final url = schedule.meetingUrl?.trim() ?? '';
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Link kelas live Jitsi Meet belum tersedia.'),
        ),
      );
      return;
    }
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(content: Text('Link kelas live berhasil disalin')),
      );
  }

  void _handleBack(BuildContext context) {
    if (widget.onBack != null) {
      widget.onBack!();
    } else if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void _handleBottomNavTap(BuildContext context, int index) {
    if (index == 2) {
      _handleBack(context);
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => MainNavigationScreen(initialIndex: index),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: CourseVideosScreen.cyanAppBar,
        elevation: 0,
        toolbarHeight: 56,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => _handleBack(context),
        ),
        title: const Text(
          'Kursus Saya',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: _hasBackendCourse ? _buildBackendCourseBody() : _buildDemoCards(),
      bottomNavigationBar:
          widget.showBottomNav ? _buildBottomNavigationBar(context) : null,
    );
  }

  Widget _buildDemoCards() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: 3,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) => _buildLegacyVideoCard(context),
    );
  }

  Widget _buildBackendCourseBody() {
    final schedules = widget.course.schedules;

    return RefreshIndicator(
      onRefresh: _loadLessons,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        children: [
          Text(
            widget.course.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            widget.course.instructor,
            style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
          ),
          const SizedBox(height: 12),

          // Fitur Interaktif Kelas (Tugas/Kuis, Diskusi, Chat Pengajar, Sertifikat)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildInteractiveChip(
                icon: Icons.assignment_outlined,
                label: 'Tugas & Kuis',
                onTap: () {
                  final courseId = widget.course.numericCourseId;
                  if (courseId == null) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CourseAssignmentsScreen(
                        courseId: courseId,
                        courseTitle: widget.course.title,
                      ),
                    ),
                  );
                },
              ),
              _buildInteractiveChip(
                icon: Icons.forum_outlined,
                label: 'Forum Diskusi',
                onTap: () {
                  final courseId = widget.course.numericCourseId;
                  if (courseId == null) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CourseDiscussionScreen(
                        courseId: courseId,
                        courseTitle: widget.course.title,
                      ),
                    ),
                  );
                },
              ),
              _buildInteractiveChip(
                icon: Icons.chat_outlined,
                label: 'Tanya Pengajar',
                onTap: () {
                  final instructorId = widget.course.instructorId;
                  if (instructorId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Identitas pengajar kelas belum tersedia.',
                        ),
                      ),
                    );
                    return;
                  }
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CourseChatScreen(
                        instructorId: instructorId,
                        instructorName: widget.course.instructor,
                        courseId: widget.course.numericCourseId,
                        courseTitle: widget.course.title,
                      ),
                    ),
                  );
                },
              ),
              if (widget.course.enrollmentId != null)
                _buildInteractiveChip(
                  icon: Icons.workspace_premium_outlined,
                  label: 'Sertifikat',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StudentCertificateScreen(
                          enrollmentId: widget.course.enrollmentId!,
                          courseTitle: widget.course.title,
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Seksi Jadwal Kelas Live (Jitsi Meet)
          const Text(
            'Jadwal Kelas Live (Jitsi Meet)',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          if (schedules.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black12),
              ),
              child: const Text(
                'Belum ada jadwal kelas live dari pengajar untuk kursus ini.',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
            )
          else
            ...schedules.map(_buildScheduleLiveCard),

          const SizedBox(height: 18),
          const Text(
            'Materi Pembelajaran',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),

          if (_isLoadingLessons)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_loadError != null)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5F5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _loadError!,
                    style: const TextStyle(fontSize: 12, color: Colors.red),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _loadLessons,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            )
          else if (_lessons.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black12),
              ),
              child: const Text(
                'Belum ada modul materi yang dipublikasikan pada kursus ini.',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
            )
          else
            ..._lessons.map(_buildLessonCard),
        ],
      ),
    );
  }

  Widget _buildInteractiveChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFE0F7FA),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: CourseVideosScreen.cyanAppBar),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: Colors.black87),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleLiveCard(StudentScheduleItem schedule) {
    final hasLink = schedule.hasMeetingUrl;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF9CE7E9), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.04),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.video_call_rounded, color: Color(0xFF00796B)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  schedule.title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            schedule.timeRangeLabel,
            style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569)),
          ),
          if (hasLink) ...[
            const SizedBox(height: 4),
            Text(
              schedule.meetingUrl!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF0284C7),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _joinLiveClass(schedule),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CourseVideosScreen.cyanAppBar,
                    foregroundColor: Colors.black,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  icon: const Icon(Icons.videocam_rounded, size: 18),
                  label: const Text(
                    'Gabung Kelas Live',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Salin Link',
                onPressed: () => _copyLiveClassLink(schedule),
                icon: const Icon(Icons.copy_rounded, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLessonCard(StudentLessonItem lesson) {
    final isUpdating = _updatingLessonIds.contains(lesson.id);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: lesson.isCompleted
              ? const Color(0xFF4CAF50)
              : Colors.black12,
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => _openMaterial(lesson),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: lesson.isPdf
                    ? const Color(0xFFFFEBEE)
                    : const Color(0xFFE0F7FA),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                lesson.isPdf
                    ? Icons.picture_as_pdf_rounded
                    : Icons.play_arrow_rounded,
                color: lesson.isPdf
                    ? const Color(0xFFC62828)
                    : const Color(0xFF006064),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: InkWell(
              onTap: () => _openMaterial(lesson),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${YouTubeUrlHelper.isYouTubeUrl(lesson.fileUrl) ? 'YOUTUBE' : lesson.type.toUpperCase()} • ${lesson.displayDuration}',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF666666),
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: lesson.isCompleted
                ? 'Tandai Belum Selesai'
                : 'Tandai Selesai',
            onPressed: isUpdating ? null : () => _toggleLessonCompletion(lesson),
            icon: isUpdating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    lesson.isCompleted
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: lesson.isCompleted
                        ? const Color(0xFF2E7D32)
                        : const Color(0xFF94A3B8),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegacyVideoCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black12, width: 0.8),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => CourseVideosScreen.showDevelopingFeatureDialog(context),
          borderRadius: BorderRadius.circular(14),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CourseThumbnail(
                      thumbnailUrl: widget.course.thumbnailUrl,
                      assetImage: widget.course.assetImage,
                      fallbackColor: widget.course.fallbackColor,
                      fallbackIcon: widget.course.fallbackIcon,
                      height: 110,
                      width: double.infinity,
                      fallbackLabel: widget.course.fallbackLabel,
                      dimmed: true,
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      color: CourseVideosScreen.bottomCardColor,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.course.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: Color(0xFF777777),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.course.instructor,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF888888),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.fromRGBO(74, 74, 74, 0.85),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    return Container(
      height: 64,
      decoration: const BoxDecoration(
        color: CourseVideosScreen.navBgColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(context, 0, Icons.home_filled, 'Beranda', false),
            _buildNavItem(context, 1, Icons.search, 'Explore', false),
            _buildNavItem(
                context, 2, Icons.menu_book_rounded, 'Kursus Saya', true),
            _buildNavItem(context, 3, Icons.person, 'Profile', false),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    int index,
    IconData icon,
    String label,
    bool isSelected,
  ) {
    return Expanded(
      child: InkWell(
        onTap: () => _handleBottomNavTap(context, index),
        borderRadius: BorderRadius.circular(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 24,
              color: isSelected ? Colors.black : const Color(0xFF222222),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? Colors.black : const Color(0xFF222222),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
