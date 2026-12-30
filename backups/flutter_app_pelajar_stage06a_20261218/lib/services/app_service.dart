import 'package:flutter/material.dart';
import '../models/course_model.dart';

/// Service terpusat untuk mengelola state global Keranjang dan Kursus Saya di aplikasi EDUVIA.
class AppService extends ChangeNotifier {
  // Singleton pattern
  static final AppService instance = AppService._internal();
  factory AppService() => instance;
  AppService._internal();

  /// Daftar item kursus di keranjang.
  /// Sesuai aturan: AWALNYA WAJIB KOSONG [], jangan diisi data dummy dari awal.
  final List<Course> cartItems = [];

  /// Daftar kursus yang sudah dibeli oleh pengguna.
  /// Sesuai aturan: AWALNYA WAJIB KOSONG [], jangan diisi data dummy dari awal.
  final List<Course> myPurchasedCourses = [];

  // ==========================================
  // METODE KERANJANG (CART)
  // ==========================================

  /// Menambahkan kursus ke keranjang jika belum ada (cegah duplikasi)
  bool addToCart(Course course) {
    final bool alreadyInCart = cartItems.any(
      (c) => c.id == course.id || c.title.toLowerCase() == course.title.toLowerCase(),
    );
    if (!alreadyInCart) {
      cartItems.add(course);
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Menghapus satu kursus dari keranjang berdasarkan objek kursus
  bool removeFromCart(Course course) {
    final int initialLength = cartItems.length;
    cartItems.removeWhere(
      (c) => c.id == course.id || c.title.toLowerCase() == course.title.toLowerCase(),
    );
    final bool removed = cartItems.length < initialLength;
    if (removed) {
      notifyListeners();
    }
    return removed;
  }

  /// Menghapus item keranjang pada indeks tertentu
  void removeFromCartAt(int index) {
    if (index >= 0 && index < cartItems.length) {
      cartItems.removeAt(index);
      notifyListeners();
    }
  }

  /// Membersihkan seluruh isi keranjang
  void clearCart() {
    if (cartItems.isNotEmpty) {
      cartItems.clear();
      notifyListeners();
    }
  }

  /// Mengecek apakah kursus sudah ada di keranjang
  bool isInCart(Course course) {
    return cartItems.any(
      (c) => c.id == course.id || c.title.toLowerCase() == course.title.toLowerCase(),
    );
  }

  // ==========================================
  // METODE KURSUS SAYA (MY PURCHASED COURSES)
  // ==========================================

  /// Memasukkan kursus yang dibayar ke dalam `myPurchasedCourses`
  /// dan menghapusnya dari `cartItems`
  bool purchaseCourse(Course course) {
    final bool alreadyPurchased = myPurchasedCourses.any(
      (c) => c.id == course.id || c.title.toLowerCase() == course.title.toLowerCase(),
    );
    if (!alreadyPurchased) {
      myPurchasedCourses.add(course);
    }
    // Hapus kursus yang sudah dibayar dari keranjang
    cartItems.removeWhere(
      (c) => c.id == course.id || c.title.toLowerCase() == course.title.toLowerCase(),
    );
    notifyListeners();
    return !alreadyPurchased;
  }

  /// Menghapus kursus dari daftar "Kursus Saya"
  bool removePurchasedCourse(Course course) {
    final int initialLength = myPurchasedCourses.length;
    myPurchasedCourses.removeWhere(
      (c) => c.id == course.id || c.title.toLowerCase() == course.title.toLowerCase(),
    );
    final bool removed = myPurchasedCourses.length < initialLength;
    if (removed) {
      notifyListeners();
    }
    return removed;
  }

  /// Menghapus kursus pada indeks tertentu dari "Kursus Saya"
  void removePurchasedCourseAt(int index) {
    if (index >= 0 && index < myPurchasedCourses.length) {
      myPurchasedCourses.removeAt(index);
      notifyListeners();
    }
  }

  /// Membersihkan seluruh daftar "Kursus Saya"
  void clearPurchasedCourses() {
    if (myPurchasedCourses.isNotEmpty) {
      myPurchasedCourses.clear();
      notifyListeners();
    }
  }

  /// Mengecek apakah kursus sudah dibeli
  bool isPurchased(Course course) {
    return myPurchasedCourses.any(
      (c) => c.id == course.id || c.title.toLowerCase() == course.title.toLowerCase(),
    );
  }

  /// Reset semua data ke kondisi awal (kosong)
  void reset() {
    cartItems.clear();
    myPurchasedCourses.clear();
    notifyListeners();
  }
}

