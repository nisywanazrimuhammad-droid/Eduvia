import 'package:flutter/material.dart';

/// Model data mahasiswa / pengguna di aplikasi EDUVIA.
class UserModel {
  final int? id;
  final String namaMahasiswa;
  final String nim;
  final String fakultas;
  final String jurusan;
  final String email;
  final String password;
  final String role;
  final String authProvider;
  final bool notificationEnabled;
  final bool profileComplete;

  const UserModel({
    this.id,
    required this.namaMahasiswa,
    required this.nim,
    required this.fakultas,
    required this.jurusan,
    required this.email,
    required this.password,
    this.role = 'student',
    this.authProvider = 'firebase_email',
    this.notificationEnabled = true,
    this.profileComplete = false,
  });

  UserModel copyWith({
    int? id,
    String? namaMahasiswa,
    String? nim,
    String? fakultas,
    String? jurusan,
    String? email,
    String? password,
    String? role,
    String? authProvider,
    bool? notificationEnabled,
    bool? profileComplete,
  }) {
    return UserModel(
      id: id ?? this.id,
      namaMahasiswa: namaMahasiswa ?? this.namaMahasiswa,
      nim: nim ?? this.nim,
      fakultas: fakultas ?? this.fakultas,
      jurusan: jurusan ?? this.jurusan,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      authProvider: authProvider ?? this.authProvider,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      profileComplete: profileComplete ?? this.profileComplete,
    );
  }
}

/// Service global untuk mengelola sesi dan identitas mahasiswa di EDUVIA.
class UserSession extends ChangeNotifier {
  static final UserSession instance = UserSession._internal();
  factory UserSession() => instance;
  UserSession._internal();

  static const UserModel _defaultGuestUser = UserModel(
    namaMahasiswa: 'Eduvia',
    nim: '-',
    fakultas: '-',
    jurusan: '-',
    email: 'Eduvia.@email.com',
    password: '',
  );

  /// Data mahasiswa yang didaftarkan dari Halaman Daftar (RegisterScreen).
  UserModel? _registeredUser;

  /// Data pengguna aktif saat ini (sedang login).
  UserModel _currentUser = _defaultGuestUser;
  bool _isAuthenticated = false;

  UserModel? get registeredUser => _registeredUser;
  UserModel get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;

  int? get userId => _currentUser.id;
  String get namaMahasiswa => _currentUser.namaMahasiswa;
  String get nim => _currentUser.nim;
  String get fakultas => _currentUser.fakultas;
  String get jurusan => _currentUser.jurusan;
  String get email => _currentUser.email;
  String get password => _currentUser.password;
  String get role => _currentUser.role;
  bool get notificationEnabled => _currentUser.notificationEnabled;
  bool get profileComplete => _currentUser.profileComplete;

  /// Menyimpan data mahasiswa baru saat berhasil menekan "Daftar" di RegisterScreen.
  void register({
    required String namaMahasiswa,
    required String nim,
    required String fakultas,
    required String jurusan,
    required String email,
    required String password,
  }) {
    _registeredUser = UserModel(
      namaMahasiswa: namaMahasiswa.trim(),
      nim: nim.trim(),
      fakultas: fakultas.trim(),
      jurusan: jurusan.trim(),
      email: email.trim(),
      password: password.trim(),
      profileComplete: nim.trim().isNotEmpty &&
          fakultas.trim().isNotEmpty &&
          jurusan.trim().isNotEmpty,
    );
    notifyListeners();
  }

  /// Sinkronisasi sesi dari payload UserResource backend `/api/v1/*`.
  void syncFromApiUser(Map<String, dynamic> user) {
    final name = (user['name'] as String?)?.trim();
    final nim = (user['nim'] as String?)?.trim();
    final fakultas = ((user['fakultas'] ?? user['faculty']) as String?)?.trim();
    final jurusan =
        ((user['jurusan'] ?? user['department']) as String?)?.trim();
    final email = (user['email'] as String?)?.trim();
    final role = (user['role'] as String?)?.trim();
    final provider = (user['auth_provider'] as String?)?.trim();

    _currentUser = UserModel(
      id: user['id'] as int?,
      namaMahasiswa: (name != null && name.isNotEmpty) ? name : 'Mahasiswa EduVia',
      nim: (nim != null && nim.isNotEmpty) ? nim : '-',
      fakultas: (fakultas != null && fakultas.isNotEmpty) ? fakultas : '-',
      jurusan: (jurusan != null && jurusan.isNotEmpty) ? jurusan : '-',
      email: (email != null && email.isNotEmpty) ? email : _currentUser.email,
      password: '',
      role: (role != null && role.isNotEmpty) ? role : 'student',
      authProvider:
          (provider != null && provider.isNotEmpty) ? provider : 'firebase_email',
      notificationEnabled: (user['notification_enabled'] as bool?) ?? true,
      profileComplete: (user['profile_complete'] as bool?) ?? false,
    );
    _isAuthenticated = true;
    notifyListeners();
  }

  void setNotificationEnabled(bool enabled) {
    _currentUser = _currentUser.copyWith(notificationEnabled: enabled);
    notifyListeners();
  }

  /// Menangani alur login lokal (fallback widget test / sesi terdaftar).
  void login({required String email, required String password}) {
    final cleanEmail = email.trim();
    final cleanPassword = password.trim();

    if (_registeredUser != null &&
        _registeredUser!.email.toLowerCase() == cleanEmail.toLowerCase()) {
      _currentUser = _registeredUser!;
    } else {
      _currentUser = UserModel(
        namaMahasiswa: 'Eduvia',
        nim: '-',
        fakultas: '-',
        jurusan: '-',
        email: cleanEmail,
        password: cleanPassword,
      );
    }
    _isAuthenticated = true;
    notifyListeners();
  }

  /// Memperbarui kata sandi user aktif saat berhasil diubah di ProfileScreen.
  void updatePassword(String newPassword) {
    final cleanPass = newPassword.trim();
    _currentUser = _currentUser.copyWith(password: cleanPass);
    if (_registeredUser != null &&
        _registeredUser!.email.toLowerCase() ==
            _currentUser.email.toLowerCase()) {
      _registeredUser = _registeredUser!.copyWith(password: cleanPass);
    }
    notifyListeners();
  }

  /// Reset sesi user saat menekan "Keluar" (Logout).
  void logout() {
    _currentUser = _defaultGuestUser;
    _isAuthenticated = false;
    notifyListeners();
  }

  /// Reset total state (misalnya untuk pengujian unit/widget).
  void reset() {
    _registeredUser = null;
    logout();
  }
}
