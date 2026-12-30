import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Menyimpan Sanctum API token dan metadata sesi secara aman di perangkat.
class TokenStorageService {
  static final TokenStorageService instance = TokenStorageService._internal();
  factory TokenStorageService() => instance;
  TokenStorageService._internal();

  static const _keyApiToken = 'eduvia_api_token';
  static const _keyUserRole = 'eduvia_user_role';
  static const _keyUserId = 'eduvia_user_id';
  static const _keyUserName = 'eduvia_user_name';
  static const _keyUserEmail = 'eduvia_user_email';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  String? _inMemoryToken;

  @visibleForTesting
  void setTokenForTest(String? token) {
    _inMemoryToken = token;
  }

  Future<void> saveSession({
    required String token,
    required String role,
    int? userId,
    String? name,
    String? email,
  }) async {
    _inMemoryToken = token;
    try {
      await _storage.write(key: _keyApiToken, value: token);
      await _storage.write(key: _keyUserRole, value: role);
      if (userId != null) {
        await _storage.write(key: _keyUserId, value: userId.toString());
      }
      if (name != null) {
        await _storage.write(key: _keyUserName, value: name);
      }
      if (email != null) {
        await _storage.write(key: _keyUserEmail, value: email);
      }
    } catch (_) {
      // Abaikan kegagalan platform channel saat widget test
    }
  }

  Future<String?> getToken() async {
    if (_inMemoryToken != null && _inMemoryToken!.isNotEmpty) {
      return _inMemoryToken;
    }
    try {
      _inMemoryToken = await _storage.read(key: _keyApiToken);
      return _inMemoryToken;
    } catch (_) {
      return _inMemoryToken;
    }
  }

  Future<String?> getSavedRole() async {
    try {
      return await _storage.read(key: _keyUserRole);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSession() async {
    _inMemoryToken = null;
    try {
      await _storage.delete(key: _keyApiToken);
      await _storage.delete(key: _keyUserRole);
      await _storage.delete(key: _keyUserId);
      await _storage.delete(key: _keyUserName);
      await _storage.delete(key: _keyUserEmail);
    } catch (_) {
      // Abaikan kegagalan platform channel saat widget test
    }
  }
}
