import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

class LiveClassLaunchResult {
  final bool launched;
  final String message;

  const LiveClassLaunchResult({
    required this.launched,
    required this.message,
  });
}

/// Helper terpusat untuk membuka link ruang kelas live Jitsi Meet atau URL eksternal.
class LiveClassLauncher {
  LiveClassLauncher._();

  @visibleForTesting
  static Future<bool> Function(Uri uri)? launcherOverride;

  static bool isValidMeetingUrl(String? rawUrl) {
    if (rawUrl == null) return false;
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return false;
    }
    final scheme = uri.scheme.toLowerCase();
    return scheme == 'https' || scheme == 'http';
  }

  static Future<LiveClassLaunchResult> launch(String? rawUrl) async {
    final trimmed = rawUrl?.trim() ?? '';
    if (!isValidMeetingUrl(trimmed)) {
      return const LiveClassLaunchResult(
        launched: false,
        message: 'Link kelas live Jitsi Meet belum tersedia untuk jadwal ini.',
      );
    }

    final uri = Uri.parse(trimmed);
    try {
      final launched = launcherOverride != null
          ? await launcherOverride!(uri)
          : await launchUrl(uri, mode: LaunchMode.externalApplication);

      if (launched) {
        return const LiveClassLaunchResult(
          launched: true,
          message: 'Membuka ruang kelas live Jitsi Meet...',
        );
      }

      return const LiveClassLaunchResult(
        launched: false,
        message:
            'Gagal membuka browser untuk Jitsi Meet. Anda dapat menyalin link kelas secara manual.',
      );
    } catch (_) {
      return const LiveClassLaunchResult(
        launched: false,
        message:
            'Tidak dapat membuka aplikasi browser di perangkat ini. Silakan salin link kelas.',
      );
    }
  }
}
