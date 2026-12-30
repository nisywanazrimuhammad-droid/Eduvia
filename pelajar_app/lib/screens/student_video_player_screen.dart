import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../models/course_model.dart';
import '../services/app_service.dart';
import '../services/live_class_launcher.dart';
import '../services/student_api_service.dart';
import '../utils/youtube_url_helper.dart';

/// Pemutar video YouTube di dalam kelas untuk pelajar EduVia,
/// terintegrasi dengan pencatatan progres belajar (`/api/v1/lessons/{id}/progress`).
class StudentVideoPlayerScreen extends StatefulWidget {
  final String courseTitle;
  final StudentLessonItem initialLesson;
  final List<StudentLessonItem> allVideoLessons;

  const StudentVideoPlayerScreen({
    super.key,
    required this.courseTitle,
    required this.initialLesson,
    this.allVideoLessons = const [],
  });

  @override
  State<StudentVideoPlayerScreen> createState() =>
      _StudentVideoPlayerScreenState();
}

class _StudentVideoPlayerScreenState extends State<StudentVideoPlayerScreen> {
  static const Color cyanAppBar = Color(0xFF9CE7E9);

  late StudentLessonItem _currentLesson;
  late List<StudentLessonItem> _playlist;
  WebViewController? _webViewController;
  bool _isUpdatingProgress = false;

  @override
  void initState() {
    super.initState();
    _currentLesson = widget.initialLesson;
    _playlist = widget.allVideoLessons.isNotEmpty
        ? List<StudentLessonItem>.from(widget.allVideoLessons)
        : [widget.initialLesson];
    _loadCurrentVideoIntoWebView();
  }

  void _loadCurrentVideoIntoWebView() {
    final videoId = YouTubeUrlHelper.extractVideoId(_currentLesson.fileUrl);
    if (videoId == null || WebViewPlatform.instance == null) {
      _webViewController = null;
      return;
    }

    _webViewController ??= WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted);

    _webViewController!.loadHtmlString(
      YouTubeUrlHelper.buildEmbeddedPlayerHtml(videoId),
      baseUrl: 'https://www.youtube-nocookie.com',
    );
  }

  void _selectLesson(StudentLessonItem lesson) {
    if (lesson.id == _currentLesson.id) return;
    setState(() {
      _currentLesson = lesson;
      _loadCurrentVideoIntoWebView();
    });
  }

  Future<void> _toggleCompleted() async {
    if (_isUpdatingProgress) return;
    final targetState = !_currentLesson.isCompleted;
    setState(() => _isUpdatingProgress = true);

    try {
      final newPercent = await StudentApiService.instance.updateLessonProgress(
        lessonId: _currentLesson.id,
        isCompleted: targetState,
        lastWatchedSecond: targetState ? _currentLesson.durationSeconds : 0,
      );
      if (!mounted) return;
      final updated = _currentLesson.copyWith(isCompleted: targetState);
      setState(() {
        _currentLesson = updated;
        _playlist = _playlist
            .map((item) => item.id == updated.id ? updated : item)
            .toList();
      });
      if (newPercent != null) {
        AppService.instance.updateEnrollmentProgressLocally(
          _currentLesson.courseId,
          newPercent,
        );
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            targetState
                ? 'Materi "${_currentLesson.title}" ditandai selesai!'
                : 'Status materi "${_currentLesson.title}" diperbarui.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui progres: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdatingProgress = false);
      }
    }
  }

  Future<void> _openInExternalYouTube() async {
    final watchUrl =
        YouTubeUrlHelper.watchUrl(_currentLesson.fileUrl) ??
            _currentLesson.fileUrl;
    final res = await LiveClassLauncher.launch(watchUrl);
    if (!mounted) return;
    if (!res.launched) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final videoId = YouTubeUrlHelper.extractVideoId(_currentLesson.fileUrl);
    final hasWebView = videoId != null && _webViewController != null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.pop(context, _currentLesson);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: cyanAppBar,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context, _currentLesson),
          ),
          title: Text(
            widget.courseTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 15.5,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: ListView(
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: hasWebView
                  ? WebViewWidget(controller: _webViewController!)
                  : _buildFallbackVideoBanner(videoId),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _currentLesson.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.ondemand_video_rounded,
                        size: 16,
                        color: Color(0xFFE53935),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _currentLesson.displayDuration,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  if (_currentLesson.description != null &&
                      _currentLesson.description!.trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      _currentLesson.description!.trim(),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF334155),
                        height: 1.45,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed:
                              _isUpdatingProgress ? null : _toggleCompleted,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _currentLesson.isCompleted
                                ? const Color(0xFF2E7D32)
                                : cyanAppBar,
                            foregroundColor: _currentLesson.isCompleted
                                ? Colors.white
                                : Colors.black,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: _isUpdatingProgress
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Icon(
                                  _currentLesson.isCompleted
                                      ? Icons.check_circle_rounded
                                      : Icons.check_circle_outline_rounded,
                                  size: 18,
                                ),
                          label: Text(
                            _currentLesson.isCompleted
                                ? 'Materi Selesai'
                                : 'Tandai Selesai',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: _openInExternalYouTube,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.black87,
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.open_in_new_rounded, size: 17),
                        label: const Text(
                          'YouTube',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  if (_playlist.length > 1) ...[
                    const SizedBox(height: 20),
                    const Text(
                      'Daftar Video di Kelas Ini',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ..._playlist.map((lesson) {
                      final isSelected = lesson.id == _currentLesson.id;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Material(
                          color: isSelected
                              ? const Color(0xFFE0F7FA)
                              : const Color(0xFFF8FAFC),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isSelected ? cyanAppBar : Colors.black12,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            onTap: () => _selectLesson(lesson),
                            leading: Icon(
                              lesson.isCompleted
                                  ? Icons.check_circle_rounded
                                  : Icons.play_circle_fill_rounded,
                              color: lesson.isCompleted
                                  ? const Color(0xFF2E7D32)
                                  : const Color(0xFF006064),
                            ),
                            title: Text(
                              lesson.title,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              lesson.displayDuration,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackVideoBanner(String? videoId) {
    final thumbUrl = _currentLesson.thumbnail ??
        (videoId != null ? YouTubeUrlHelper.thumbnailUrl(videoId) : null);

    return Container(
      color: const Color(0xFF0F172A),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (thumbUrl != null && thumbUrl.startsWith('http'))
            Opacity(
              opacity: 0.55,
              child: Image.network(
                thumbUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: _openInExternalYouTube,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE53935),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  videoId != null
                      ? 'Video YouTube ($videoId)'
                      : 'Video Materi Kelas',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
