import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/config/app_config.dart';
import 'api_client.dart';
import 'fcm_service.dart';
import 'token_storage_service.dart';
import 'user_session.dart';

class StudentAuthResult {
  final String token;
  final bool profileComplete;
  final Map<String, dynamic> user;

  const StudentAuthResult({
    required this.token,
    required this.profileComplete,
    required this.user,
  });
}

/// Mengelola autentikasi Firebase Pelajar (Email/Password & Google Sign-In)
/// serta sinkronisasi token Laravel Sanctum via `/api/v1/auth/*`.
class StudentAuthService {
  static final StudentAuthService instance = StudentAuthService._internal();
  factory StudentAuthService() => instance;
  StudentAuthService._internal();

  bool _googleInitialized = false;

  bool get isFirebaseAvailable => Firebase.apps.isNotEmpty;

  fb.FirebaseAuth get _auth => fb.FirebaseAuth.instance;

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: AppConfig.googleWebClientId,
    );
    _googleInitialized = true;
  }

  /// Mendaftarkan pelajar baru (Firebase Auth jika aktif, atau langsung via REST API Laravel).
  Future<StudentAuthResult> registerWithEmail({
    required String name,
    required String nim,
    required String fakultas,
    required String jurusan,
    required String email,
    required String password,
  }) async {
    if (!isFirebaseAvailable) {
      final fcmToken = await FcmService.instance.getToken();
      final response = await ApiClient.instance.post(
        '/v1/auth/register',
        authenticated: false,
        body: {
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
          if (nim.trim().isNotEmpty) 'nim': nim.trim(),
          if (fakultas.trim().isNotEmpty) 'fakultas': fakultas.trim(),
          if (jurusan.trim().isNotEmpty) 'jurusan': jurusan.trim(),
          if (fcmToken != null && fcmToken.isNotEmpty) 'fcm_token': fcmToken,
          'platform': _resolvePlatform(),
          'device_name': 'flutter_${defaultTargetPlatform.name}',
        },
      );
      return _persistAuthResponse(response);
    }

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final fbUser = credential.user;
      if (fbUser == null) {
        throw const ApiException(
          statusCode: 500,
          message: 'Akun Firebase gagal dibuat.',
        );
      }

      await fbUser.updateDisplayName(name.trim());
      await fbUser.reload();

      final current = _auth.currentUser ?? fbUser;
      final fcmToken = await FcmService.instance.getToken();

      return await syncWithBackend(
        firebaseUid: current.uid,
        name: name.trim(),
        email: current.email ?? email.trim(),
        authProvider: 'firebase_email',
        nim: nim.trim(),
        fakultas: fakultas.trim(),
        jurusan: jurusan.trim(),
        fcmToken: fcmToken,
      );
    } on fb.FirebaseAuthException catch (e) {
      throw ApiException(
        statusCode: 400,
        message: _mapFirebaseAuthError(e),
      );
    }
  }

  /// Masuk dengan Email & Password (Firebase Auth atau fallback langsung REST API Laravel).
  Future<StudentAuthResult> loginWithEmail({
    required String email,
    required String password,
  }) async {
    if (!isFirebaseAvailable) {
      final fcmToken = await FcmService.instance.getToken();
      final response = await ApiClient.instance.post(
        '/v1/auth/login',
        authenticated: false,
        body: {
          'email': email.trim(),
          'password': password,
          if (fcmToken != null && fcmToken.isNotEmpty) 'fcm_token': fcmToken,
          'platform': _resolvePlatform(),
          'device_name': 'flutter_${defaultTargetPlatform.name}',
        },
      );
      return _persistAuthResponse(response);
    }

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final fbUser = credential.user;
      if (fbUser == null) {
        throw const ApiException(
          statusCode: 401,
          message: 'Autentikasi Firebase gagal.',
        );
      }

      final fcmToken = await FcmService.instance.getToken();
      final resolvedEmail = fbUser.email ?? email.trim();
      final resolvedName = _deriveDisplayName(
        displayName: fbUser.displayName,
        email: resolvedEmail,
      );

      return await syncWithBackend(
        firebaseUid: fbUser.uid,
        name: resolvedName,
        email: resolvedEmail,
        authProvider: 'firebase_email',
        fcmToken: fcmToken,
      );
    } on fb.FirebaseAuthException catch (e) {
      throw ApiException(
        statusCode: 401,
        message: _mapFirebaseAuthError(e),
      );
    }
  }

  /// Login atau registrasi menggunakan akun Google lalu sinkronisasi ke `/v1/auth/firebase-sync`.
  Future<StudentAuthResult> signInWithGoogle() async {
    _ensureFirebaseReady();

    try {
      await _ensureGoogleInitialized();

      final googleUser = await GoogleSignIn.instance.authenticate(
        scopeHint: const ['email', 'profile'],
      );

      final String? idToken = googleUser.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const ApiException(
          statusCode: 401,
          message: 'Google Sign-In tidak mengembalikan ID Token.',
        );
      }

      String? accessToken;
      try {
        final authClient = await googleUser.authorizationClient
            .authorizationForScopes(const ['email', 'profile']);
        accessToken = authClient?.accessToken;
      } catch (_) {
        // accessToken opsional ketika idToken sudah tersedia.
      }

      final credential = fb.GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: accessToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final fbUser = userCredential.user;
      if (fbUser == null) {
        throw const ApiException(
          statusCode: 401,
          message: 'Autentikasi Firebase dengan Google gagal.',
        );
      }

      final fcmToken = await FcmService.instance.getToken();
      final resolvedEmail = fbUser.email ?? googleUser.email;
      final resolvedName = _deriveDisplayName(
        displayName: fbUser.displayName ?? googleUser.displayName,
        email: resolvedEmail,
      );

      return await syncWithBackend(
        firebaseUid: fbUser.uid,
        name: resolvedName,
        email: resolvedEmail,
        authProvider: 'google',
        fcmToken: fcmToken,
      );
    } on GoogleSignInException catch (e) {
      throw ApiException(
        statusCode: 400,
        message: _mapGoogleSignInError(e),
      );
    } on fb.FirebaseAuthException catch (e) {
      throw ApiException(
        statusCode: 401,
        message: _mapFirebaseAuthError(e),
      );
    }
  }

  /// Sinkronisasi identitas pengguna ke endpoint `/api/v1/auth/firebase-sync`.
  Future<StudentAuthResult> syncWithBackend({
    required String firebaseUid,
    required String name,
    required String email,
    String authProvider = 'firebase_email',
    String? nim,
    String? fakultas,
    String? jurusan,
    String? fcmToken,
  }) async {
    final response = await ApiClient.instance.post(
      '/v1/auth/firebase-sync',
      authenticated: false,
      body: {
        'firebase_uid': firebaseUid,
        'name': name,
        'email': email,
        'auth_provider': authProvider,
        if (nim != null && nim.isNotEmpty) 'nim': nim,
        if (fakultas != null && fakultas.isNotEmpty) 'fakultas': fakultas,
        if (jurusan != null && jurusan.isNotEmpty) 'jurusan': jurusan,
        if (fcmToken != null && fcmToken.isNotEmpty) 'fcm_token': fcmToken,
        'platform': _resolvePlatform(),
        'device_name': 'flutter_${defaultTargetPlatform.name}',
      },
    );

    final data = response['data'] as Map<String, dynamic>? ?? {};
    final token = (data['token'] as String?) ?? '';
    final user = data['user'] as Map<String, dynamic>? ?? {};
    final profileComplete = (data['profile_complete'] as bool?) ??
        (user['profile_complete'] as bool?) ??
        false;

    if (token.isEmpty) {
      throw const ApiException(
        statusCode: 500,
        message: 'Server tidak mengembalikan token sesi pelajar.',
      );
    }

    await TokenStorageService.instance.saveSession(
      token: token,
      role: (user['role'] as String?) ?? 'student',
      userId: user['id'] as int?,
      name: user['name'] as String?,
      email: user['email'] as String?,
    );

    UserSession.instance.syncFromApiUser(user);
    unawaited(FcmService.instance.syncTokenToBackend());

    return StudentAuthResult(
      token: token,
      profileComplete: profileComplete,
      user: user,
    );
  }

  Future<StudentAuthResult> _persistAuthResponse(
    Map<String, dynamic> response,
  ) async {
    final data = response['data'] as Map<String, dynamic>? ?? {};
    final token = (data['token'] as String?) ?? '';
    final user = data['user'] as Map<String, dynamic>? ?? {};
    final profileComplete = (data['profile_complete'] as bool?) ??
        (user['profile_complete'] as bool?) ??
        false;

    if (token.isEmpty) {
      throw const ApiException(
        statusCode: 500,
        message: 'Server tidak mengembalikan token sesi pelajar.',
      );
    }

    await TokenStorageService.instance.saveSession(
      token: token,
      role: (user['role'] as String?) ?? 'student',
      userId: user['id'] as int?,
      name: user['name'] as String?,
      email: user['email'] as String?,
    );

    UserSession.instance.syncFromApiUser(user);
    unawaited(FcmService.instance.syncTokenToBackend());

    return StudentAuthResult(
      token: token,
      profileComplete: profileComplete,
      user: user,
    );
  }

  /// Memulihkan sesi Sanctum tersimpan atau sinkron ulang memakai pengguna Firebase aktif.
  Future<bool> restoreSession() async {
    final savedToken = await TokenStorageService.instance.getToken();
    if (savedToken != null && savedToken.isNotEmpty) {
      try {
        final meResponse = await ApiClient.instance.get('/v1/auth/me');
        final data = meResponse['data'];
        if (data is Map<String, dynamic>) {
          UserSession.instance.syncFromApiUser(data);
          unawaited(FcmService.instance.syncTokenToBackend());
          return true;
        }
      } catch (_) {
        // Token lama tidak valid/kadaluarsa, lanjutkan cek Firebase jika tersedia.
      }
    }

    if (!isFirebaseAvailable) {
      return false;
    }

    final fbUser = _auth.currentUser;
    if (fbUser == null) {
      return false;
    }

    final email = fbUser.email;
    if (email == null || email.isEmpty) {
      return false;
    }

    try {
      final fcmToken = await FcmService.instance.getToken();
      await syncWithBackend(
        firebaseUid: fbUser.uid,
        name: _deriveDisplayName(
          displayName: fbUser.displayName,
          email: email,
        ),
        email: email,
        authProvider: _resolveFirebaseProvider(fbUser),
        fcmToken: fcmToken,
      );
      return true;
    } catch (e) {
      debugPrint('Gagal memulihkan sesi pelajar: $e');
      return false;
    }
  }

  /// Memperbarui profil atau preferensi notifikasi melalui `/api/v1/profile`.
  Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? nim,
    String? fakultas,
    String? jurusan,
    bool? notificationEnabled,
  }) async {
    final response = await ApiClient.instance.put(
      '/v1/profile',
      body: {
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
        if (nim != null && nim.trim().isNotEmpty) 'nim': nim.trim(),
        if (fakultas != null && fakultas.trim().isNotEmpty)
          'fakultas': fakultas.trim(),
        if (jurusan != null && jurusan.trim().isNotEmpty)
          'jurusan': jurusan.trim(),
        'notification_enabled': ?notificationEnabled,
      },
    );

    final user = response['data'] as Map<String, dynamic>? ?? {};
    if (user.isNotEmpty) {
      UserSession.instance.syncFromApiUser(user);
    } else if (notificationEnabled != null) {
      UserSession.instance.setNotificationEnabled(notificationEnabled);
    }
    return user;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    _ensureFirebaseReady();

    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on fb.FirebaseAuthException catch (e) {
      throw ApiException(
        statusCode: 400,
        message: _mapFirebaseAuthError(e),
      );
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (!isFirebaseAvailable) {
      await ApiClient.instance.post(
        '/v1/auth/change-password',
        body: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );
      UserSession.instance.updatePassword(newPassword);
      return;
    }

    final fbUser = _auth.currentUser;
    if (fbUser == null || fbUser.email == null) {
      throw const ApiException(
        statusCode: 401,
        message: 'Sesi pengguna tidak ditemukan. Silakan masuk kembali.',
      );
    }

    final hasPasswordProvider = fbUser.providerData
        .any((info) => info.providerId == fb.EmailAuthProvider.PROVIDER_ID);
    if (!hasPasswordProvider) {
      throw const ApiException(
        statusCode: 400,
        message:
            'Akun Google Sign-In mengelola kata sandi langsung melalui akun Google Anda.',
      );
    }

    try {
      final cred = fb.EmailAuthProvider.credential(
        email: fbUser.email!,
        password: currentPassword,
      );
      await fbUser.reauthenticateWithCredential(cred);
      await fbUser.updatePassword(newPassword);
      UserSession.instance.updatePassword(newPassword);
    } on fb.FirebaseAuthException catch (e) {
      throw ApiException(
        statusCode: 400,
        message: _mapFirebaseAuthError(e),
      );
    }
  }

  /// Logout dari `/api/v1/auth/logout`, nonaktifkan token FCM, lalu bersihkan sesi lokal & Firebase.
  Future<void> logout() async {
    try {
      final token = await TokenStorageService.instance.getToken();
      if (token != null && token.isNotEmpty) {
        await FcmService.instance.deactivateTokenOnBackend();
        await ApiClient.instance.post('/v1/auth/logout');
      }
    } catch (_) {
      // Tetap lanjutkan logout lokal walaupun offline.
    }

    await TokenStorageService.instance.clearSession();

    if (isFirebaseAvailable) {
      try {
        await _auth.signOut();
      } catch (_) {}
    }

    if (_googleInitialized) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }

    UserSession.instance.logout();
  }

  void _ensureFirebaseReady() {
    if (!isFirebaseAvailable) {
      throw const ApiException(
        statusCode: 500,
        message:
            'Login Google membutuhkan google-services.json untuk com.eduvia.pelajar. Gunakan pendaftaran atau login Email & Kata Sandi.',
      );
    }
  }

  String _deriveDisplayName({String? displayName, required String email}) {
    final cleaned = displayName?.trim() ?? '';
    if (cleaned.isNotEmpty) {
      return cleaned;
    }
    final prefix = email.split('@').first.trim();
    if (prefix.isEmpty) {
      return 'Mahasiswa EduVia';
    }
    return prefix;
  }

  String _resolveFirebaseProvider(fb.User user) {
    final isGoogle =
        user.providerData.any((p) => p.providerId == 'google.com');
    return isGoogle ? 'google' : 'firebase_email';
  }

  String _resolvePlatform() {
    if (kIsWeb) return 'web';
    if (defaultTargetPlatform == TargetPlatform.iOS) return 'ios';
    return 'android';
  }

  String _mapFirebaseAuthError(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format alamat email tidak valid.';
      case 'user-disabled':
        return 'Akun ini dinonaktifkan oleh administrator.';
      case 'user-not-found':
        return 'Akun dengan email tersebut tidak ditemukan.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password yang Anda masukkan salah.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk atau gunakan email lain.';
      case 'weak-password':
        return 'Password terlalu lemah. Gunakan minimal 6 karakter.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan gagal. Silakan coba lagi nanti.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah saat menghubungi server autentikasi.';
      case 'requires-recent-login':
        return 'Demi keamanan, silakan keluar dan masuk kembali sebelum mengganti kata sandi.';
      default:
        return e.message ?? 'Terjadi kesalahan autentikasi (${e.code}).';
    }
  }

  String _mapGoogleSignInError(GoogleSignInException e) {
    switch (e.code) {
      case GoogleSignInExceptionCode.canceled:
        return 'Login dengan Google dibatalkan.';
      case GoogleSignInExceptionCode.interrupted:
        return 'Proses login Google terinterupsi. Silakan coba lagi.';
      case GoogleSignInExceptionCode.clientConfigurationError:
        return 'Konfigurasi Google Sign-In/SHA-1 belum sesuai di Firebase Console.';
      default:
        return e.description ?? 'Gagal masuk menggunakan akun Google.';
    }
  }
}
