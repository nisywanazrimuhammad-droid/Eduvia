import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

enum LiveClassLaunchStatus {
  launched,
  emptyUrl,
  invalidUrl,
  failed,
}

class LiveClassLaunchResult {
  final LiveClassLaunchStatus status;
  final String message;

  const LiveClassLaunchResult({
    required this.status,
    required this.message,
  });

  bool get isSuccess => status == LiveClassLaunchStatus.launched;
}

typedef ExternalUrlLauncher = Future<bool> Function(Uri uri, LaunchMode mode);

/// Helper aman untuk membuka link kelas live Jitsi Meet di aplikasi/browser eksternal.
class LiveClassLauncher {
  LiveClassLauncher._();

  static final LiveClassLauncher instance = LiveClassLauncher._();

  ExternalUrlLauncher? _launcherOverride;

  @visibleForTesting
  void setLauncherForTest(ExternalUrlLauncher? launcher) {
    _launcherOverride = launcher;
  }

  Future<LiveClassLaunchResult> launch(String? rawUrl) async {
    final trimmed = rawUrl?.trim() ?? '';
    if (trimmed.isEmpty) {
      return const LiveClassLaunchResult(
        status: LiveClassLaunchStatus.emptyUrl,
        message: 'Link kelas live belum tersedia untuk jadwal ini.',
      );
    }

    final uri = Uri.tryParse(trimmed);
    final scheme = uri?.scheme.toLowerCase();
    if (uri == null ||
        (scheme != 'https' && scheme != 'http') ||
        uri.host.isEmpty) {
      return const LiveClassLaunchResult(
        status: LiveClassLaunchStatus.invalidUrl,
        message: 'Format link kelas live tidak valid.',
      );
    }

    try {
      final launcher = _launcherOverride ??
          ((Uri target, LaunchMode mode) => launchUrl(target, mode: mode));
      final ok = await launcher(uri, LaunchMode.externalApplication);
      if (!ok) {
        return const LiveClassLaunchResult(
          status: LiveClassLaunchStatus.failed,
          message:
              'Tidak dapat membuka link kelas live. Pastikan browser terpasang di perangkat.',
        );
      }

      return const LiveClassLaunchResult(
        status: LiveClassLaunchStatus.launched,
        message: 'Membuka ruang kelas live...',
      );
    } catch (_) {
      return const LiveClassLaunchResult(
        status: LiveClassLaunchStatus.failed,
        message:
            'Gagal membuka link kelas live. Pastikan koneksi dan aplikasi browser tersedia.',
      );
    }
  }
}
