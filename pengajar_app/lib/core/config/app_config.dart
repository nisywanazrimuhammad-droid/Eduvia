import 'package:flutter/foundation.dart';

/// Konfigurasi endpoint backend & kredensial publik klien.
class AppConfig {
  static const String _envApiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Base URL REST API tunggal eduvia_backend (/api/v1).
  /// Android emulator menggunakan 10.0.2.2; Chrome/Web & Desktop menggunakan 127.0.0.1.
  static String get apiBaseUrl {
    if (_envApiBaseUrl.isNotEmpty) {
      return _envApiBaseUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api/v1';
    }
    return 'http://127.0.0.1:8000/api/v1';
  }

  /// OAuth Web Client ID publik dari google-services.json untuk Google Sign-In.
  static const String googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue:
        '796595412511-mr526470g01audatsb2f601v78oh1cgd.apps.googleusercontent.com',
  );
}
