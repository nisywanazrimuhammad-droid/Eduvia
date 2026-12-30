import 'package:flutter/material.dart';

/// Model data mahasiswa / pengguna di aplikasi EDUVIA.
class UserModel {
  final String namaMahasiswa;
  final String nim;
  final String fakultas;
  final String jurusan;
  final String email;
  final String password;

  const UserModel({
    required this.namaMahasiswa,
    required this.nim,
    required this.fakultas,
    required this.jurusan,
    required this.email,
    required this.password,
  });

  UserModel copyWith({
    String? namaMahasiswa,
    String? nim,
    String? fakultas,
    String? jurusan,
    String? email,
    String? password,
  }) {
    return UserModel(
      namaMahasiswa: namaMahasiswa ?? this.namaMahasiswa,
      nim: nim ?? this.nim,
      fakultas: fakultas ?? this.fakultas,
      jurusan: jurusan ?? this.jurusan,
      email: email ?? this.email,
      password: password ?? this.password,
    );
  }
}

/// Service global sederhana untuk mengelola sesi dan identitas mahasiswa di EDUVIA.
class UserSession extends ChangeNotifier {
  // Singleton pattern
  static final UserSession instance = UserSession._internal();
  factory UserSession() => instance;
  UserSession._internal();

  /// Data mahasiswa yang didaftarkan dari Halaman Daftar (RegisterScreen)
  UserModel? _registeredUser;

  /// Data pengguna aktif saat ini (sedang login)
  UserModel _currentUser = const UserModel(
    namaMahasiswa: 'Eduvia',
    nim: '-',
    fakultas: '-',
    jurusan: '-',
    email: 'Eduvia.@email.com',
    password: '',
  );

  UserModel? get registeredUser => _registeredUser;
  UserModel get currentUser => _currentUser;

  String get namaMahasiswa => _currentUser.namaMahasiswa;
  String get nim => _currentUser.nim;
  String get fakultas => _currentUser.fakultas;
  String get jurusan => _currentUser.jurusan;
  String get email => _currentUser.email;
  String get password => _currentUser.password;

  /// Menyimpan data mahasiswa baru saat berhasil menekan "Daftar" di RegisterScreen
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
    );
    notifyListeners();
  }

  /// Menangani alur login di LoginScreen:
  /// - Jika email cocok dengan data yang baru didaftarkan, gunakan seluruh data pendaftaran.
  /// - Jika login langsung, set email sesuai input dan sediakan nilai default yang rapi.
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
    notifyListeners();
  }

  /// Memperbarui kata sandi user aktif saat berhasil diubah di ProfileScreen
  void updatePassword(String newPassword) {
    final cleanPass = newPassword.trim();
    _currentUser = _currentUser.copyWith(password: cleanPass);
    if (_registeredUser != null &&
        _registeredUser!.email.toLowerCase() == _currentUser.email.toLowerCase()) {
      _registeredUser = _registeredUser!.copyWith(password: cleanPass);
    }
    notifyListeners();
  }

  /// Reset sesi user saat menekan "Keluar" (Logout)
  void logout() {
    _currentUser = const UserModel(
      namaMahasiswa: 'Eduvia',
      nim: '-',
      fakultas: '-',
      jurusan: '-',
      email: 'Eduvia.@email.com',
      password: '',
    );
    notifyListeners();
  }

  /// Reset total state (misalnya untuk pengujian unit/widget)
  void reset() {
    _registeredUser = null;
    logout();
  }
}
