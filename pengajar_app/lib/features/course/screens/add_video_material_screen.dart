import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/dashed_border_painter.dart';
import '../../../core/state/app_state.dart';
import '../../../services/api_client.dart';
import '../../../services/course_api_service.dart';
import '../../../utils/youtube_url_helper.dart';
import '../models/course_model.dart';
import 'video_player_preview_screen.dart';

class AddVideoMaterialScreen extends StatefulWidget {
  final String courseTitle;
  final CourseModule? initialModule;

  const AddVideoMaterialScreen({
    super.key,
    this.courseTitle = 'Pemrograman Web',
    this.initialModule,
  });

  @override
  State<AddVideoMaterialScreen> createState() => _AddVideoMaterialScreenState();
}

class _AddVideoMaterialScreenState extends State<AddVideoMaterialScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _youtubeUrlController = TextEditingController();
  bool _hasUploadedVideo = false;
  bool _isSaving = false;
  bool _isCheckingYouTube = false;
  String? _resolvedVideoId;
  String? _youtubeThumbnailUrl;

  bool get _isEditing => widget.initialModule != null;

  @override
  void initState() {
    super.initState();
    final mod = widget.initialModule;
    if (mod != null) {
      _titleController.text = mod.title;
      _durationController.text = mod.duration.contains('•')
          ? mod.duration.split('•').first.trim()
          : mod.duration;
      if (mod.fileUrl != null && mod.fileUrl!.trim().isNotEmpty) {
        _youtubeUrlController.text = mod.fileUrl!.trim();
        _resolvedVideoId = YouTubeUrlHelper.extractVideoId(mod.fileUrl);
        _youtubeThumbnailUrl =
            mod.thumbnail ?? YouTubeUrlHelper.thumbnailUrl(mod.fileUrl);
        _hasUploadedVideo = true;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    _youtubeUrlController.dispose();
    super.dispose();
  }

  void _syncLocalYouTubePreview(String raw) {
    final id = YouTubeUrlHelper.extractVideoId(raw);
    setState(() {
      _resolvedVideoId = id;
      _youtubeThumbnailUrl =
          id != null ? YouTubeUrlHelper.thumbnailUrl(raw) : null;
      _hasUploadedVideo = id != null || raw.trim().isNotEmpty;
    });
  }

  Future<void> _inspectYouTubeLink() async {
    final raw = _youtubeUrlController.text.trim();
    if (raw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tempel link YouTube terlebih dahulu.')),
      );
      return;
    }

    final localId = YouTubeUrlHelper.extractVideoId(raw);
    if (localId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Link YouTube tidak valid. Contoh: https://youtu.be/...'),
          backgroundColor: AppColors.redAlert,
        ),
      );
      return;
    }

    _syncLocalYouTubePreview(raw);
    if (!AppState.instance.isAuthenticated) {
      return;
    }

    setState(() => _isCheckingYouTube = true);
    try {
      final meta = await CourseApiService.instance.inspectYouTubeUrl(raw);
      if (!mounted) return;
      final apiTitle = meta['title']?.toString().trim() ?? '';
      final apiDuration = meta['duration_label']?.toString().trim() ?? '';
      final apiThumb = meta['thumbnail_url']?.toString().trim() ?? '';
      if (_titleController.text.trim().isEmpty && apiTitle.isNotEmpty) {
        _titleController.text = apiTitle;
      }
      if (_durationController.text.trim().isEmpty && apiDuration.isNotEmpty) {
        _durationController.text = apiDuration;
      }
      setState(() {
        if (apiThumb.isNotEmpty) {
          _youtubeThumbnailUrl = apiThumb;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Metadata video YouTube berhasil diperiksa!'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    } catch (_) {
      // Tetap gunakan thumbnail & ID YouTube lokal saat offline/tanpa API key.
    } finally {
      if (mounted) {
        setState(() => _isCheckingYouTube = false);
      }
    }
  }

  Future<void> _saveVideo() async {
    if (_isSaving) return;
    final title = _titleController.text.trim();
    final duration = _durationController.text.trim();
    final rawYoutubeUrl = _youtubeUrlController.text.trim();

    if (rawYoutubeUrl.isNotEmpty &&
        !YouTubeUrlHelper.isYouTubeUrl(rawYoutubeUrl) &&
        Uri.tryParse(rawYoutubeUrl)?.hasAbsolutePath != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Format link YouTube tidak valid.'),
          backgroundColor: AppColors.redAlert,
        ),
      );
      return;
    }

    final normalizedUrl = YouTubeUrlHelper.watchUrl(rawYoutubeUrl) ??
        (rawYoutubeUrl.isNotEmpty ? rawYoutubeUrl : null);

    final finalTitle = title.isNotEmpty ? title : 'CSS Flexbox & Grid';
    final rawDuration = duration.isNotEmpty ? duration : '20 menit';
    final finalDuration = rawDuration.contains('•')
        ? rawDuration
        : (normalizedUrl != null && YouTubeUrlHelper.isYouTubeUrl(normalizedUrl)
            ? '$rawDuration • YouTube'
            : '$rawDuration • Video HD');

    setState(() => _isSaving = true);
    try {
      final CourseModule newModule;
      if (_isEditing) {
        newModule = await AppState.instance.updateModuleOnApi(
          courseIdOrTitle: widget.courseTitle,
          existingModule: widget.initialModule!,
          title: finalTitle,
          durationLabel: finalDuration,
          fileUrl: normalizedUrl,
        );
      } else {
        newModule = await AppState.instance.addModuleOnApi(
          courseIdOrTitle: widget.courseTitle,
          title: finalTitle,
          type: 'video',
          durationLabel: finalDuration,
          fileUrl: normalizedUrl,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _isEditing
                      ? 'Video "$finalTitle" berhasil diperbarui!'
                      : 'Video "$finalTitle" berhasil ditambahkan!',
                ),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

      Navigator.pop(context, {
        'title': finalTitle,
        'duration': finalDuration,
        'type': 'video',
        'file_url': newModule.fileUrl,
        'module': newModule,
      });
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
            content: Text('Gagal menyimpan modul video: $e'),
            backgroundColor: AppColors.redAlert,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textHeading),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing ? 'Edit Video Materi' : 'Tambah Video Materi',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textHeading,
          ),
        ),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Hapus Modul',
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.redAlert),
              onPressed: _isSaving
                  ? null
                  : () async {
                      final navigator = Navigator.of(context);
                      final messenger = ScaffoldMessenger.of(context);
                      await AppState.instance.deleteModuleOnApi(
                        courseIdOrTitle: widget.courseTitle,
                        module: widget.initialModule!,
                      );
                      if (!mounted) return;
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Modul video berhasil dihapus.'),
                          backgroundColor: Color(0xFF10B981),
                        ),
                      );
                      navigator.pop();
                    },
            ),
        ],
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Label 1: Judul Modul
                      const Text(
                        'Judul Modul',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textHeading,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _titleController,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textHeading,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Contoh: CSS Flexbox & Grid',
                          hintStyle: const TextStyle(color: AppColors.authHint, fontSize: 14),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFE2DDFE), width: 1.2),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.buttonPurple, width: 1.5),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Label 2: File Video Pelajaran
                      const Text(
                        'File Video Pelajaran',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textHeading,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Kotak Upload Dashed (Border #93C5FD, bg #F0F7FF, tinggi 95px)
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _hasUploadedVideo = !_hasUploadedVideo;
                          });
                          ScaffoldMessenger.of(context)
                            ..clearSnackBars()
                            ..showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Tempelkan tautan video YouTube pada kolom di bawah untuk menyimpan materi.',
                                ),
                                duration: Duration(seconds: 2),
                              ),
                            );
                        },
                        child: CustomPaint(
                          painter: const DashedBorderPainter(
                            color: Color(0xFF93C5FD),
                            radius: 14,
                            strokeWidth: 1.5,
                            dashLength: 6,
                            gapLength: 4,
                          ),
                          child: Container(
                            width: double.infinity,
                            height: 95,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0F7FF),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: _hasUploadedVideo
                                  ? Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: const [
                                        Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 22),
                                        SizedBox(width: 8),
                                        Text(
                                          'flexbox_grid.mp4 (45 MB)',
                                          style: TextStyle(
                                            color: Color(0xFF1E1B39),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: const [
                                            Text('📹 ', style: TextStyle(fontSize: 16)),
                                            Text(
                                              'Unggah Video MP4',
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF2563EB),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        const Text(
                                          '1080p disarankan, maks 500MB',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF6E7191),
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Label 3: Durasi Video
                      const Text(
                        'Link Video YouTube',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textHeading,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _youtubeUrlController,
                              keyboardType: TextInputType.url,
                              onChanged: _syncLocalYouTubePreview,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textHeading,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Tempel link: https://youtu.be/...',
                                hintStyle: const TextStyle(
                                  color: AppColors.authHint,
                                  fontSize: 13,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                prefixIcon: const Icon(
                                  Icons.ondemand_video_rounded,
                                  color: Color(0xFFE53935),
                                  size: 20,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFE2DDFE),
                                    width: 1.2,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: AppColors.buttonPurple,
                                    width: 1.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 46,
                            child: OutlinedButton(
                              onPressed:
                                  _isCheckingYouTube ? null : _inspectYouTubeLink,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.buttonPurple,
                                side: const BorderSide(
                                  color: AppColors.buttonPurple,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _isCheckingYouTube
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(
                                      'Cek',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                            ),
                          ),
                        ],
                      ),
                      if (_resolvedVideoId != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF6F5FF),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2DDFE)),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  _youtubeThumbnailUrl ??
                                      YouTubeUrlHelper.thumbnailUrl(
                                        _resolvedVideoId!,
                                      )!,
                                  width: 84,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    width: 84,
                                    height: 50,
                                    color: const Color(0xFF1F1D2B),
                                    child: const Icon(
                                      Icons.play_circle_fill_rounded,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'ID YouTube: $_resolvedVideoId',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textHeading,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    InkWell(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                VideoPlayerPreviewScreen(
                                              title: _titleController.text
                                                      .trim()
                                                      .isNotEmpty
                                                  ? _titleController.text.trim()
                                                  : 'Preview Video YouTube',
                                              moduleTitle: _titleController.text
                                                      .trim()
                                                      .isNotEmpty
                                                  ? _titleController.text.trim()
                                                  : 'Preview Video Modul',
                                              duration: _durationController.text
                                                      .trim()
                                                      .isNotEmpty
                                                  ? _durationController.text
                                                      .trim()
                                                  : 'Video YouTube',
                                              videoUrl: _youtubeUrlController
                                                  .text
                                                  .trim(),
                                            ),
                                          ),
                                        );
                                      },
                                      child: const Text(
                                        '▶ Cek Preview Video',
                                        style: TextStyle(
                                          fontSize: 12,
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
                      ],
                      const SizedBox(height: 18),

                      const Text(
                        'Durasi Video',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textHeading,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _durationController,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textHeading,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Contoh: 20 menit',
                          hintStyle: const TextStyle(color: AppColors.authHint, fontSize: 14),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFFE2DDFE), width: 1.2),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.buttonPurple, width: 1.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Tombol Sticky Bawah: Simpan Video
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveVideo,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonPurple,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Simpan Video',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

