import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/state/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../data/dummy_repository.dart';
import '../../../models/schedule_model.dart';
import '../../../services/api_client.dart';
import '../../../services/live_class_launcher.dart';
import '../../course/screens/class_detail_screen.dart';
import '../../course/screens/course_detail_screen.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AppState.instance.isAuthenticated) {
        _refreshSchedules();
      }
    });
  }

  Future<void> _refreshSchedules() async {
    try {
      await AppState.instance.refreshSchedules();
    } catch (e) {
      if (mounted) {
        _showSnackBar(
          'Gagal memuat jadwal mengajar: $e',
          isError: true,
        );
      }
    }
  }

  void _showSnackBar(String message, {bool isError = false, bool isSuccess = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError
              ? AppColors.redAlert
              : (isSuccess ? AppColors.greenActive : AppColors.primaryDark),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
  }

  Future<void> _handleLaunchMeeting(String? meetingUrl) async {
    final result = await LiveClassLauncher.instance.launch(meetingUrl);
    if (!mounted) return;

    if (!result.isSuccess) {
      _showSnackBar(result.message, isError: true);
    }
  }

  Future<void> _handleCopyMeetingLink(String? meetingUrl) async {
    final trimmed = meetingUrl?.trim() ?? '';
    if (trimmed.isEmpty) {
      _showSnackBar(
        'Link kelas live belum tersedia untuk disalin.',
        isError: true,
      );
      return;
    }

    await Clipboard.setData(ClipboardData(text: trimmed));
    if (!mounted) return;
    _showSnackBar('Link kelas live berhasil disalin', isSuccess: true);
  }

  void _showScheduleDetailSheet({
    ScheduleModel? schedule,
    required String title,
    required String? subtitleCourse,
    required String timeText,
    required String locationText,
    required bool isOffline,
    required String? meetingUrl,
    VoidCallback? onOpenCourse,
  }) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        final hasLink = meetingUrl != null && meetingUrl.trim().isNotEmpty;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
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
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isOffline
                            ? AppColors.blueLight
                            : AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isOffline ? 'Tatap Muka' : 'Kelas Live Jitsi',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isOffline
                              ? AppColors.blueInfo
                              : AppColors.buttonPurple,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (onOpenCourse != null)
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetCtx);
                          onOpenCourse();
                        },
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        label: const Text('Buka Kelas'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                if (subtitleCourse != null && subtitleCourse.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitleCourse,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 16,
                      color: AppColors.textGrey,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      timeText,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: AppColors.textGrey,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        locationText,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.onboardingCardBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.authBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Link Ruang Kelas Live (Jitsi Meet)',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.buttonPurple,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hasLink
                            ? meetingUrl.trim()
                            : 'Link kelas live belum tersedia',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: hasLink
                              ? AppColors.textDark
                              : AppColors.textGrey,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(sheetCtx);
                            _handleLaunchMeeting(meetingUrl);
                          },
                          icon: const Icon(Icons.videocam_rounded, size: 19),
                          label: const Text(
                            'Mulai Kelas Live',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.buttonPurple,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 46,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetCtx);
                          _handleCopyMeetingLink(meetingUrl);
                        },
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: const Text('Salin Link'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.buttonPurple,
                          side: const BorderSide(
                            color: AppColors.buttonPurple,
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (schedule != null && schedule.backendId != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(sheetCtx);
                            _showEditScheduleSheet(schedule);
                          },
                          icon: const Icon(Icons.edit_calendar_rounded, size: 17),
                          label: const Text('Atur Jadwal'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textDark,
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pop(sheetCtx);
                            _confirmDeleteSchedule(schedule);
                          },
                          icon: const Icon(Icons.delete_outline_rounded, size: 17),
                          label: const Text('Hapus Jadwal'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.redAlert,
                            side: const BorderSide(color: Color(0xFFFCA5A5)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showAddScheduleSheet() => _showScheduleFormSheet();

  Future<void> _showEditScheduleSheet(ScheduleModel existing) =>
      _showScheduleFormSheet(existing: existing);

  Future<void> _confirmDeleteSchedule(ScheduleModel schedule) async {
    if (schedule.backendId == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Hapus Jadwal Mengajar?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Jadwal "${schedule.title}" akan dihapus dari daftar mengajar.',
          style: const TextStyle(fontSize: 13.5, color: AppColors.textSubtitle),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.redAlert,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await AppState.instance.deleteScheduleOnApi(schedule.backendId!);
      if (mounted) {
        _showSnackBar('Jadwal mengajar berhasil dihapus.', isSuccess: true);
      }
    } on ApiException catch (e) {
      if (mounted) _showSnackBar(e.message, isError: true);
    } catch (e) {
      if (mounted) _showSnackBar('Gagal menghapus jadwal: $e', isError: true);
    }
  }

  Future<void> _showScheduleFormSheet({ScheduleModel? existing}) async {
    final isEditing = existing != null;
    var courses = AppState.instance.courses
        .where((c) => c.backendId != null)
        .toList();
    if (courses.isEmpty && AppState.instance.isAuthenticated) {
      try {
        await AppState.instance.refreshCourses();
        courses = AppState.instance.courses
            .where((c) => c.backendId != null)
            .toList();
      } catch (_) {}
    }
    if (!mounted) return;
    if (!isEditing && courses.isEmpty && AppState.instance.isAuthenticated) {
      _showSnackBar(
        'Buat kelas terlebih dahulu sebelum menambahkan jadwal.',
        isError: true,
      );
      return;
    }

    int? selectedCourseId = existing?.courseId ??
        (courses.isNotEmpty ? courses.first.backendId : 1);
    if (courses.isNotEmpty &&
        !courses.any((c) => c.backendId == selectedCourseId)) {
      selectedCourseId = courses.first.backendId;
    }

    String toShortTime(String? raw, String fallback) {
      if (raw == null || raw.trim().isEmpty) return fallback;
      final parts = raw.trim().split(':');
      return parts.length >= 2 ? '${parts[0]}:${parts[1]}' : raw.trim();
    }

    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final startCtrl = TextEditingController(
      text: toShortTime(existing?.startTime, '08:00'),
    );
    final endCtrl = TextEditingController(
      text: toShortTime(existing?.endTime, '10:00'),
    );
    final roomCtrl = TextEditingController(text: existing?.room ?? '');
    final meetingUrlCtrl =
        TextEditingController(text: existing?.meetingUrl ?? '');
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    String selectedDay =
        (existing != null && days.contains(existing.dayOfWeek))
            ? existing.dayOfWeek
            : 'Senin';
    bool isOffline = existing?.isOffline ?? false;
    bool isSubmitting = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 14,
                  bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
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
                      Text(
                        isEditing
                            ? 'Atur / Edit Jadwal Mengajar'
                            : 'Tambah Jadwal Mengajar',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (courses.isNotEmpty) ...[
                        const Text(
                          'Pilih Kelas',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<int>(
                          initialValue: selectedCourseId,
                          items: courses
                              .map(
                                (c) => DropdownMenuItem<int>(
                                  value: c.backendId,
                                  child: Text(
                                    c.title,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            setModalState(() => selectedCourseId = val);
                          },
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.authBorder,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextField(
                        controller: titleCtrl,
                        decoration: InputDecoration(
                          labelText: 'Judul Sesi / Topik',
                          hintText: 'Contoh: Kelas Live Pertemuan 1',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: selectedDay,
                              items: days
                                  .map(
                                    (d) => DropdownMenuItem<String>(
                                      value: d,
                                      child: Text(d),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setModalState(() => selectedDay = val);
                                }
                              },
                              decoration: InputDecoration(
                                labelText: 'Hari',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: startCtrl,
                              decoration: InputDecoration(
                                labelText: 'Mulai (HH:MM)',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: endCtrl,
                              decoration: InputDecoration(
                                labelText: 'Selesai (HH:MM)',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: roomCtrl,
                              decoration: InputDecoration(
                                labelText: 'Ruang / Keterangan',
                                hintText: 'Jitsi Meet / Lab 1',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            children: [
                              const Text(
                                'Tatap Muka',
                                style: TextStyle(fontSize: 11.5),
                              ),
                              Switch(
                                value: isOffline,
                                activeThumbColor: AppColors.buttonPurple,
                                onChanged: (val) {
                                  setModalState(() => isOffline = val);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: meetingUrlCtrl,
                        keyboardType: TextInputType.url,
                        decoration: InputDecoration(
                          labelText: 'Link Jitsi Meet (Opsional)',
                          hintText: 'Kosongkan untuk auto-generate',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.onboardingCardBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.authBorder),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 16,
                              color: AppColors.buttonPurple,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Link Jitsi Meet akan dibuat secara otomatis oleh server setelah jadwal disimpan.',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSubtitle,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: isSubmitting
                              ? null
                              : () async {
                                  final title = titleCtrl.text.trim();
                                  if (title.isEmpty) {
                                    _showSnackBar(
                                      'Judul sesi jadwal wajib diisi.',
                                      isError: true,
                                    );
                                    return;
                                  }

                                  setModalState(() => isSubmitting = true);
                                  try {
                                    if (isEditing &&
                                        existing.backendId != null) {
                                      await AppState.instance
                                          .updateScheduleOnApi(
                                        scheduleId: existing.backendId!,
                                        courseId: selectedCourseId ??
                                            existing.courseId ??
                                            1,
                                        title: title,
                                        dayOfWeek: selectedDay,
                                        startTime: startCtrl.text.trim(),
                                        endTime: endCtrl.text.trim(),
                                        room: roomCtrl.text.trim(),
                                        isOffline: isOffline,
                                        meetingUrl: meetingUrlCtrl.text.trim(),
                                      );
                                    } else {
                                      await AppState.instance
                                          .createScheduleOnApi(
                                        courseId: selectedCourseId ?? 1,
                                        title: title,
                                        dayOfWeek: selectedDay,
                                        startTime: startCtrl.text.trim(),
                                        endTime: endCtrl.text.trim(),
                                        room: roomCtrl.text.trim(),
                                        isOffline: isOffline,
                                        meetingUrl: meetingUrlCtrl.text.trim(),
                                      );
                                    }
                                    if (sheetCtx.mounted) {
                                      Navigator.pop(sheetCtx);
                                    }
                                    _showSnackBar(
                                      isEditing
                                          ? 'Jadwal mengajar berhasil diperbarui!'
                                          : 'Jadwal & link Jitsi Meet berhasil dibuat!',
                                      isSuccess: true,
                                    );
                                  } on ApiException catch (e) {
                                    if (modalCtx.mounted) {
                                      setModalState(() => isSubmitting = false);
                                    }
                                    _showSnackBar(e.message, isError: true);
                                  } catch (e) {
                                    if (modalCtx.mounted) {
                                      setModalState(() => isSubmitting = false);
                                    }
                                    _showSnackBar(
                                      'Gagal menyimpan jadwal: $e',
                                      isError: true,
                                    );
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.buttonPurple,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'Simpan Jadwal',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildScheduleCard({
    ScheduleModel? schedule,
    required String title,
    String? courseTitle,
    required String timeText,
    required String locationText,
    required bool isOffline,
    required String? meetingUrl,
    required IconData leadingIcon,
    required Color leadingColor,
    required VoidCallback onOpenCourse,
  }) {
    final cleanUrl = meetingUrl?.trim() ?? '';
    final hasLink = cleanUrl.isNotEmpty;

    return CustomCard(
      onTap: () => _showScheduleDetailSheet(
        schedule: schedule,
        title: title,
        subtitleCourse: courseTitle,
        timeText: timeText,
        locationText: locationText,
        isOffline: isOffline,
        meetingUrl: meetingUrl,
        onOpenCourse: onOpenCourse,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: leadingColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(leadingIcon, color: leadingColor, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isOffline
                                ? AppColors.blueLight
                                : AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isOffline ? 'Tatap Muka' : 'Live',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isOffline
                                  ? AppColors.blueInfo
                                  : AppColors.buttonPurple,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          size: 14,
                          color: AppColors.textGrey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          timeText,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.textGrey,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            locationText,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textGrey,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              if (schedule != null && schedule.backendId != null)
                IconButton(
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: AppColors.buttonPurple,
                  ),
                  tooltip: 'Atur Jadwal',
                  onPressed: () => _showEditScheduleSheet(schedule),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                ),
              IconButton(
                icon: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.primary,
                ),
                tooltip: 'Buka Kelas',
                onPressed: onOpenCourse,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              ),
            ],
          ),
          const Divider(height: 20, color: AppColors.border),
          Row(
            children: [
              Icon(
                Icons.link_rounded,
                size: 15,
                color: hasLink ? AppColors.buttonPurple : AppColors.textLightGrey,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  hasLink ? cleanUrl : 'Link kelas live belum tersedia',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: hasLink ? AppColors.textSubtitle : AppColors.textLightGrey,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton.icon(
                    onPressed: () => _handleLaunchMeeting(meetingUrl),
                    icon: const Icon(Icons.videocam_rounded, size: 18),
                    label: const Text(
                      'Mulai Kelas Live',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.buttonPurple,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 40,
                width: 42,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.authBorder),
                ),
                child: IconButton(
                  onPressed: () => _handleCopyMeetingLink(meetingUrl),
                  icon: const Icon(
                    Icons.copy_rounded,
                    size: 18,
                    color: AppColors.buttonPurple,
                  ),
                  tooltip: 'Salin Link',
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final apiScheduleModels = AppState.instance.scheduleModels;
        final classrooms = ClassroomRepository.instance.classrooms;
        final useApiSchedules =
            AppState.instance.isAuthenticated && apiScheduleModels.isNotEmpty;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            title: const Text(
              'Jadwal Mengajar Dosen',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                onPressed: _showAddScheduleSheet,
                icon: const Icon(
                  Icons.add_circle_outline_rounded,
                  color: AppColors.buttonPurple,
                ),
                tooltip: 'Tambah Jadwal',
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _refreshSchedules,
            color: AppColors.buttonPurple,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                if (AppState.instance.isLoadingSchedules)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: LinearProgressIndicator(
                      minHeight: 2.5,
                      color: AppColors.buttonPurple,
                      backgroundColor: Color(0xFFF0EDFD),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: AppColors.bannerGradient,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: AppColors.purpleShadow,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.calendar_month_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tahun Ajaran 2026/2027',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Semester Ganjil • Jadwal & Kelas Live Jitsi Meet',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Agenda Mengajar Mingguan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _showAddScheduleSheet,
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Tambah Jadwal'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.buttonPurple,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (useApiSchedules)
                  ...apiScheduleModels.map((sch) {
                    return _buildScheduleCard(
                      schedule: sch,
                      title: sch.title,
                      courseTitle: sch.courseTitle,
                      timeText: '${sch.dayOfWeek}, ${sch.formattedTimeRange}',
                      locationText: sch.displayLocation,
                      isOffline: sch.isOffline,
                      meetingUrl: sch.meetingUrl,
                      leadingIcon: sch.isOffline
                          ? Icons.location_on_rounded
                          : Icons.videocam_rounded,
                      leadingColor: AppColors.primary,
                      onOpenCourse: () {
                        if (sch.courseId != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CourseDetailScreen(
                                courseId: '${sch.courseId}',
                                initialTitle: sch.courseTitle ?? sch.title,
                              ),
                            ),
                          );
                        }
                      },
                    );
                  })
                else if (AppState.instance.isAuthenticated &&
                    !AppState.instance.isLoadingSchedules)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        'Belum ada jadwal mengajar terdaftar.',
                        style: TextStyle(color: AppColors.textGrey, fontSize: 14),
                      ),
                    ),
                  )
                else
                  ...classrooms.map((cls) {
                    return _buildScheduleCard(
                      title: cls.name,
                      courseTitle: cls.code,
                      timeText: cls.schedule,
                      locationText: cls.room,
                      isOffline: false,
                      meetingUrl: cls.meetingUrl,
                      leadingIcon: cls.icon,
                      leadingColor: cls.bannerColor,
                      onOpenCourse: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ClassDetailScreen(classId: cls.id),
                          ),
                        );
                      },
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }
}
