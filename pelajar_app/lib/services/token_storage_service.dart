import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Menyimpan token Sanctum API dan metadata sesi pelajar secara aman di perangkat.
class TokenStorageService {
  static final TokenStorageService instance = TokenStorageService._internal();
  factory TokenStorageService() => instance;
  TokenStorageService._internal();

  static const _keyApiToken = 'eduvia_pelajar_api_token';
  static const _keyUserRole = 'eduvia_pelajar_user_role';
  static const _keyUserId = 'eduvia_pelajar_user_id';
  static const _keyUserName = 'eduvia_pelajar_user_name';
  static const _keyUserEmail = 'eduvia_pelajar_user_email';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  String? _inMemoryToken;

  bool get _isWidgetTestBinding => WidgetsBinding.instance.runtimeType
      .toString()
      .contains('TestWidgetsFlutterBinding');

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
    if (_isWidgetTestBinding) return;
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
      // Abaikan kegagalan platform channel saat unit/widget test.
    }
  }

  Future<String?> getToken() async {
    if (_inMemoryToken != null && _inMemoryToken!.isNotEmpty) {
      return _inMemoryToken;
    }
    if (_isWidgetTestBinding) {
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
    if (_isWidgetTestBinding) return null;
    try {
      return await _storage.read(key: _keyUserRole);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSession() async {
    _inMemoryToken = null;
    if (_isWidgetTestBinding) return;
    try {
      await _storage.delete(key: _keyApiToken);
      await _storage.delete(key: _keyUserRole);
      await _storage.delete(key: _keyUserId);
      await _storage.delete(key: _keyUserName);
      await _storage.delete(key: _keyUserEmail);
    } catch (_) {
      // Abaikan kegagalan platform channel saat unit/widget test.
    }
  }
}
