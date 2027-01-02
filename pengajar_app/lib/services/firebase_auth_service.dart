import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/config/app_config.dart';
import '../core/state/app_state.dart';
import '../data/dummy_repository.dart';
import '../models/lecturer_model.dart';
import 'api_client.dart';
import 'fcm_service.dart';
import 'token_storage_service.dart';

class AuthResult {
  final bool isNewUser;
  final String token;
  final Map<String, dynamic> user;

  const AuthResult({
    required this.isNewUser,
    required this.token,
    required this.user,
  });
}

/// Mengelola autentikasi Firebase (Email/Password & Google Sign-In) serta sinkronisasi Laravel Sanctum.
class FirebaseAuthService {
  static final FirebaseAuthService instance = FirebaseAuthService._internal();
  factory FirebaseAuthService() => instance;
  FirebaseAuthService._internal();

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

  /// Registrasi akun baru dengan Email & Password lalu sinkronisasi ke MySQL melalui Laravel.
  Future<AuthResult> registerWithEmail({
    required String name,
    required String email,
    required String password,
    String role = 'instructor',
  }) async {
    _ensureFirebaseReady();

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

      final idToken = await _auth.currentUser?.getIdToken(true);
      if (idToken == null || idToken.isEmpty) {
        throw const ApiException(
          statusCode: 401,
          message: 'Gagal mendapatkan Firebase ID Token.',
        );
      }

      return await _syncWithBackend(
        idToken: idToken,
        role: role,
        name: name.trim(),
      );
    } on fb.FirebaseAuthException catch (e) {
      throw ApiException(
        statusCode: 400,
        message: _mapFirebaseAuthError(e),
      );
    }
  }

  /// Login dengan Email & Password lalu verifikasi token ke backend Laravel.
  Future<AuthResult> loginWithEmail({
    required String email,
    required String password,
    String role = 'instructor',
  }) async {
    _ensureFirebaseReady();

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

      final idToken = await fbUser.getIdToken(true);
      if (idToken == null || idToken.isEmpty) {
        throw const ApiException(
          statusCode: 401,
          message: 'Gagal memperoleh Firebase ID Token.',
        );
      }

      return await _syncWithBackend(
        idToken: idToken,
        role: role,
      );
    } on fb.FirebaseAuthException catch (e) {
      throw ApiException(
        statusCode: 401,
        message: _mapFirebaseAuthError(e),
      );
    }
  }

  /// Login atau Registrasi menggunakan Google Sign-In lalu verifikasi ke backend Laravel.
  Future<AuthResult> signInWithGoogle({String role = 'instructor'}) async {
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
        // accessToken opsional ketika idToken sudah tersedia untuk Firebase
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
          message: 'Autentikasi Firebase dengan akun Google gagal.',
        );
      }

      final firebaseIdToken = await fbUser.getIdToken(true);
      if (firebaseIdToken == null || firebaseIdToken.isEmpty) {
        throw const ApiException(
          statusCode: 401,
          message: 'Gagal mengambil Firebase ID Token.',
        );
      }

      return await _syncWithBackend(
        idToken: firebaseIdToken,
        role: role,
        name: fbUser.displayName ?? googleUser.displayName,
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

  /// Kirim email reset password melalui Firebase Authentication.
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

  /// Ganti password akun Firebase dengan re-autentikasi password lama.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _ensureFirebaseReady();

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
            'Akun Anda terhubung melalui Google Sign-In sehingga password dikelola melalui akun Google Anda.',
      );
    }

    try {
      final cred = fb.EmailAuthProvider.credential(
        email: fbUser.email!,
        password: currentPassword,
      );
      await fbUser.reauthenticateWithCredential(cred);
      await fbUser.updatePassword(newPassword);
    } on fb.FirebaseAuthException catch (e) {
      throw ApiException(
        statusCode: 400,
        message: _mapFirebaseAuthError(e),
      );
    }
  }

  /// Memulihkan sesi login saat aplikasi dibuka agar pengguna tidak perlu login ulang.
  Future<bool> restoreSession() async {
    if (!isFirebaseAvailable) {
      return false;
    }

    final fbUser = _auth.currentUser;
    if (fbUser == null) {
      return false;
    }

    final savedToken = await TokenStorageService.instance.getToken();
    if (savedToken != null && savedToken.isNotEmpty) {
      try {
        final profileRes = await ApiClient.instance.get('/auth/me');
        final data = profileRes['data'];
        if (data is Map<String, dynamic>) {
          _applyUserToAppState(data);
          unawaited(FcmService.instance.syncTokenToBackend());
          unawaited(AppState.instance.bootstrapAuthenticatedData());
          return true;
        }
      } catch (_) {
        // Token Sanctum mungkin kadaluarsa/terhapus -> coba sinkron ulang memakai ID Token Firebase
      }
    }

    try {
      final freshIdToken = await fbUser.getIdToken(true);
      if (freshIdToken != null && freshIdToken.isNotEmpty) {
        final savedRole =
            await TokenStorageService.instance.getSavedRole() ??
                AppState.instance.selectedRole;
        await _syncWithBackend(idToken: freshIdToken, role: savedRole);
        return true;
      }
    } catch (e) {
      debugPrint('Gagal memulihkan sesi Firebase: $e');
    }

    return false;
  }

  /// Logout dari Laravel Sanctum, penyimpanan token, Firebase Auth, dan Google Sign-In.
  Future<void> logout({String? fcmToken}) async {
    try {
      final token = await TokenStorageService.instance.getToken();
      if (token != null && token.isNotEmpty) {
        final effectiveFcmToken =
            fcmToken ?? await FcmService.instance.getToken();
        await ApiClient.instance.post(
          '/auth/logout',
          body: effectiveFcmToken != null && effectiveFcmToken.isNotEmpty
              ? {'fcm_token': effectiveFcmToken}
              : null,
        );
      }
    } catch (_) {
      // Tetap lanjutkan logout lokal walau offline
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

    AppState.instance.clearAuthSession();
  }

  Future<AuthResult> _syncWithBackend({
    required String idToken,
    required String role,
    String? name,
  }) async {
    final fbUser = isFirebaseAvailable ? _auth.currentUser : null;
    final firebaseUid = fbUser?.uid ?? idToken;
    final email = fbUser?.email ?? '';
    final effectiveName =
        (name != null && name.isNotEmpty) ? name : (fbUser?.displayName ?? 'Pengajar EduVia');
    final isGoogle = fbUser?.providerData.any(
          (info) => info.providerId == fb.GoogleAuthProvider.PROVIDER_ID,
        ) ??
        false;
    final platform = kIsWeb
        ? 'web'
        : (defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android');
    final fcmToken = await FcmService.instance.getToken();

    final response = await ApiClient.instance.post(
      '/auth/firebase-sync',
      authenticated: false,
      body: {
        'firebase_uid': firebaseUid,
        'name': effectiveName,
        'email': email,
        'auth_provider': isGoogle ? 'google' : 'firebase_email',
        'role': role,
        if (fcmToken != null && fcmToken.isNotEmpty) 'fcm_token': fcmToken,
        'platform': platform,
        'device_name': 'flutter_${defaultTargetPlatform.name}',
      },
    );

    final data = response['data'] as Map<String, dynamic>? ?? {};
    final token = (data['token'] as String?) ?? '';
    final user = data['user'] as Map<String, dynamic>? ?? {};
    final isNewUser = (data['is_new_user'] as bool?) ?? false;

    if (token.isEmpty) {
      throw const ApiException(
        statusCode: 500,
        message: 'Server tidak mengembalikan token sesi.',
      );
    }

    final rawRole = user['role'];
    final effectiveRole = rawRole is Map
        ? ((rawRole['name'] as String?) ?? role)
        : (rawRole is String && rawRole.isNotEmpty ? rawRole : role);

    await TokenStorageService.instance.saveSession(
      token: token,
      role: effectiveRole,
      userId: user['id'] as int?,
      name: user['name'] as String?,
      email: user['email'] as String?,
    );

    _applyUserToAppState(user);
    unawaited(FcmService.instance.syncTokenToBackend());
    unawaited(AppState.instance.bootstrapAuthenticatedData());

    return AuthResult(
      isNewUser: isNewUser,
      token: token,
      user: user,
    );
  }

  void _applyUserToAppState(Map<String, dynamic> user) {
    final wallet = user['wallet'] as Map<String, dynamic>?;
    AppState.instance.syncAuthenticatedUser(user, walletData: wallet);

    ClassroomRepository.instance.setLecturer(
      Lecturer(
        name: (user['name'] as String?) ?? AppState.instance.currentUserName,
        nip: (user['nip'] as String?) ?? '19850412 201012 2 001',
        title: (user['title'] as String?) ?? 'Dosen Pengampu & Instruktur EduVia',
        department: (user['department'] as String?) ??
            'Program Studi S1 Teknik Informatika',
        faculty: (user['faculty'] as String?) ?? 'Fakultas Ilmu Komputer',
        university:
            (user['university'] as String?) ?? 'Universitas Eduvia Indonesia',
        email: (user['email'] as String?) ?? AppState.instance.currentUserEmail,
        phone: (user['phone'] as String?) ?? '+62 812-3456-7890',
        notifyNewSubmission: (user['notify_new_submission'] as bool?) ?? true,
        notifyForumDiscussion:
            (user['notify_forum_discussion'] as bool?) ?? true,
        notifyDeadlineReminder:
            (user['notify_deadline_reminder'] as bool?) ?? true,
      ),
    );
  }

  void _ensureFirebaseReady() {
    if (!isFirebaseAvailable) {
      throw const ApiException(
        statusCode: 500,
        message: 'Konfigurasi Firebase belum aktif pada perangkat ini.',
      );
    }
  }

  String _mapFirebaseAuthError(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format alamat email tidak valid.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan oleh administrator.';
      case 'user-not-found':
        return 'Akun dengan email tersebut tidak ditemukan.';
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password yang Anda masukkan salah.';
      case 'email-already-in-use':
        return 'Email ini sudah terdaftar. Silakan masuk atau gunakan email lain.';
      case 'weak-password':
        return 'Password terlalu lemah. Gunakan minimal 8 karakter kombinasi huruf dan angka.';
      case 'operation-not-allowed':
        return 'Metode login ini belum diaktifkan di Firebase Console.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan gagal. Silakan tunggu beberapa saat.';
      case 'network-request-failed':
        return 'Koneksi internet bermasalah saat menghubungi server autentikasi.';
      case 'requires-recent-login':
        return 'Demi keamanan, silakan keluar dan masuk kembali sebelum mengubah password.';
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
        return 'Konfigurasi Google Sign-In/SHA-1 belum sesuai. Periksa Firebase Console.';
      default:
        return e.description ?? 'Gagal masuk menggunakan akun Google.';
    }
  }
}
