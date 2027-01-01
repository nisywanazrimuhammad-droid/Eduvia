/// Helper parsing & normalisasi URL YouTube untuk input, preview, dan pemutar kelas.
class YouTubeUrlHelper {
  YouTubeUrlHelper._();

  static final RegExp _idPattern = RegExp(r'^[A-Za-z0-9_-]{11}$');

  static String? extractVideoId(String? rawUrl) {
    if (rawUrl == null) return null;
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return null;

    if (_idPattern.hasMatch(trimmed)) {
      return trimmed;
    }

    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.host.isEmpty) return null;

    final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');

    if (host == 'youtu.be') {
      final segments =
          uri.pathSegments.where((segment) => segment.isNotEmpty).toList();
      if (segments.isEmpty) return null;
      final candidate = segments.first;
      return _idPattern.hasMatch(candidate) ? candidate : null;
    }

    if (host == 'youtube.com' ||
        host == 'm.youtube.com' ||
        host == 'youtube-nocookie.com') {
      final segments =
          uri.pathSegments.where((segment) => segment.isNotEmpty).toList();
      if (segments.isNotEmpty && segments.first == 'watch') {
        final v = uri.queryParameters['v'] ?? '';
        return _idPattern.hasMatch(v) ? v : null;
      }
      if (segments.length >= 2 &&
          const {'embed', 'shorts', 'live', 'v'}.contains(segments.first)) {
        final candidate = segments[1];
        return _idPattern.hasMatch(candidate) ? candidate : null;
      }
    }

    return null;
  }

  static bool isYouTubeUrl(String? rawUrl) => extractVideoId(rawUrl) != null;

  static String? watchUrl(String? rawUrl) {
    final id = extractVideoId(rawUrl);
    return id == null ? null : 'https://www.youtube.com/watch?v=$id';
  }

  static String? embedUrl(String? rawUrl) {
    final id = extractVideoId(rawUrl);
    return id == null
        ? null
        : 'https://www.youtube.com/embed/$id?playsinline=1&rel=0';
  }

  static String? thumbnailUrl(String? rawUrl) {
    final id = extractVideoId(rawUrl);
    return id == null ? null : 'https://img.youtube.com/vi/$id/hqdefault.jpg';
  }

  static String buildEmbeddedPlayerHtml(String videoId) {
    final safeId = _idPattern.hasMatch(videoId) ? videoId : '';
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0">
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    html, body { width: 100%; height: 100%; background: #0B0F19; overflow: hidden; }
    iframe { width: 100%; height: 100%; border: 0; }
  </style>
</head>
<body>
  <iframe
    src="https://www.youtube.com/embed/$safeId?playsinline=1&rel=0&modestbranding=1"
    referrerpolicy="strict-origin-when-cross-origin"
    allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
    allowfullscreen>
  </iframe>
</body>
</html>
''';
  }
}
