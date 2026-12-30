import 'package:flutter/material.dart';
import '../models/course_model.dart';
import 'student_api_service.dart';
import 'token_storage_service.dart';

/// Service terpusat untuk mengelola state global Katalog, Keranjang, Kursus Saya,
/// dan Notifikasi pada aplikasi EDUVIA (sinkron dengan REST API `/api/v1/*`).
class AppService extends ChangeNotifier {
  static final AppService instance = AppService._internal();
  factory AppService() => instance;
  AppService._internal();

  /// Daftar item kursus di keranjang (wajib kosong saat inisialisasi awal).
  final List<Course> cartItems = [];

  /// Daftar kursus yang sudah dibeli / dimiliki pengguna.
  final List<Course> myPurchasedCourses = [];

  /// Data katalog dari REST API `/v1/categories` dan `/v1/courses`.
  final List<StudentCategoryItem> apiCategories = [];
  final List<Course> apiCatalogCourses = [];
  final List<StudentNotificationItem> notifications = [];

  bool isLoadingCatalog = false;
  bool isLoadingCart = false;
  bool isLoadingMyCourses = false;
  bool isLoadingNotifications = false;
  bool _hasLoadedCatalog = false;

  Future<bool> get hasAuthenticatedSession async {
    final token = await TokenStorageService.instance.getToken();
    return token != null && token.isNotEmpty;
  }

  List<Course> get effectivePopularCourses {
    if (apiCatalogCourses.isEmpty) {
      return Course.popularCourses;
    }
    final popular = apiCatalogCourses.where((c) => c.isPopular).toList();
    return popular.isNotEmpty
        ? popular
        : apiCatalogCourses.take(5).toList();
  }

  List<Course> get effectiveCatalogCourses =>
      apiCatalogCourses.isNotEmpty ? apiCatalogCourses : Course.allCourses;

  /// Mencocokkan ID numerik DB ketika tombol ditekan pada kartu katalog fallback.
  Course resolveCourseWithApiId(Course course) {
    if (course.numericCourseId != null) {
      return course;
    }
    final lowerTitle = course.title.toLowerCase();
    for (final apiCourse in apiCatalogCourses) {
      if (apiCourse.title.toLowerCase() == lowerTitle) {
        return apiCourse;
      }
    }
    return course;
  }

  Future<void> loadPublicCatalog({bool force = false}) async {
    if (isLoadingCatalog || (_hasLoadedCatalog && !force)) {
      return;
    }
    isLoadingCatalog = true;
    notifyListeners();

    try {
      final results = await Future.wait([
        StudentApiService.instance.fetchCategories(),
        StudentApiService.instance.fetchCourses(perPage: 50),
      ]);
      final fetchedCategories = results[0] as List<StudentCategoryItem>;
      final fetchedCourses = results[1] as List<Course>;

      apiCategories
        ..clear()
        ..addAll(fetchedCategories);
      apiCatalogCourses
        ..clear()
        ..addAll(fetchedCourses);
      _hasLoadedCatalog = true;
    } catch (_) {
      // Tetap gunakan fallback lokal bila offline atau server tidak menyala.
    } finally {
      isLoadingCatalog = false;
      notifyListeners();
    }
  }

  Future<void> syncAuthenticatedData() async {
    if (!await hasAuthenticatedSession) {
      return;
    }
    await Future.wait([
      refreshCartFromApi(),
      refreshMyCoursesFromApi(),
      refreshNotificationsFromApi(),
    ]);
  }

  Future<void> refreshCartFromApi() async {
    if (!await hasAuthenticatedSession) return;
    isLoadingCart = true;
    notifyListeners();
    try {
      final cart = await StudentApiService.instance.fetchCart();
      cartItems
        ..clear()
        ..addAll(cart.items);
    } catch (_) {
      // Pertahankan state terakhir jika jaringan gagal sementara.
    } finally {
      isLoadingCart = false;
      notifyListeners();
    }
  }

  Future<void> refreshMyCoursesFromApi() async {
    if (!await hasAuthenticatedSession) return;
    isLoadingMyCourses = true;
    notifyListeners();
    try {
      final enrolled = await StudentApiService.instance.fetchMyCourses();
      myPurchasedCourses
        ..clear()
        ..addAll(enrolled);
    } catch (_) {
      // Pertahankan state terakhir jika jaringan gagal sementara.
    } finally {
      isLoadingMyCourses = false;
      notifyListeners();
    }
  }

  Future<void> refreshNotificationsFromApi() async {
    if (!await hasAuthenticatedSession) return;
    isLoadingNotifications = true;
    notifyListeners();
    try {
      final fetched = await StudentApiService.instance.fetchNotifications();
      notifications
        ..clear()
        ..addAll(fetched);
    } catch (_) {
      // Pertahankan state terakhir.
    } finally {
      isLoadingNotifications = false;
      notifyListeners();
    }
  }

  Future<void> markNotificationReadSynced(int notificationId) async {
    final idx = notifications.indexWhere((n) => n.id == notificationId);
    if (idx != -1) {
      notifications[idx] = notifications[idx].copyWith(isRead: true);
      notifyListeners();
    }
    if (!await hasAuthenticatedSession) return;
    try {
      final updated =
          await StudentApiService.instance.markNotificationRead(notificationId);
      final targetIdx = notifications.indexWhere((n) => n.id == notificationId);
      if (targetIdx != -1) {
        notifications[targetIdx] = updated;
        notifyListeners();
      }
    } catch (_) {}
  }

  // ==========================================
  // METODE KERANJANG (CART)
  // ==========================================

  bool addToCart(Course course) {
    final bool alreadyInCart = cartItems.any(
      (c) =>
          c.id == course.id ||
          c.title.toLowerCase() == course.title.toLowerCase(),
    );
    if (!alreadyInCart) {
      cartItems.add(course);
      notifyListeners();
      return true;
    }
    return false;
  }

  /// Menambahkan ke keranjang secara lokal sekaligus menyinkronkan ke `POST /v1/cart/items`.
  Future<void> addCourseToCartSynced(Course course) async {
    final resolved = resolveCourseWithApiId(course);
    addToCart(resolved);

    if (!await hasAuthenticatedSession) return;
    final courseId = resolved.numericCourseId;
    if (courseId == null) return;

    try {
      await StudentApiService.instance.addCartItem(courseId);
      await refreshCartFromApi();
    } catch (_) {
      // Biarkan state lokal / biarkan caller menangani jika perlu.
    }
  }

  bool removeFromCart(Course course) {
    final int initialLength = cartItems.length;
    cartItems.removeWhere(
      (c) =>
          c.id == course.id ||
          c.title.toLowerCase() == course.title.toLowerCase(),
    );
    final bool removed = cartItems.length < initialLength;
    if (removed) {
      notifyListeners();
    }
    return removed;
  }

  Future<void> removeCartItemSynced(Course course) async {
    final cartItemId = course.cartItemId;
    removeFromCart(course);
    if (!await hasAuthenticatedSession || cartItemId == null) return;
    try {
      await StudentApiService.instance.removeCartItem(cartItemId);
    } catch (_) {}
  }

  void removeFromCartAt(int index) {
    if (index >= 0 && index < cartItems.length) {
      cartItems.removeAt(index);
      notifyListeners();
    }
  }

  Future<void> removeCartItemAtSynced(int index) async {
    if (index < 0 || index >= cartItems.length) return;
    final item = cartItems[index];
    await removeCartItemSynced(item);
  }

  void clearCart() {
    if (cartItems.isNotEmpty) {
      cartItems.clear();
      notifyListeners();
    }
  }

  Future<void> clearCartSynced() async {
    final idsToDelete =
        cartItems.map((c) => c.cartItemId).whereType<int>().toList();
    clearCart();
    if (!await hasAuthenticatedSession || idsToDelete.isEmpty) return;
    for (final id in idsToDelete) {
      try {
        await StudentApiService.instance.removeCartItem(id);
      } catch (_) {}
    }
  }

  bool isInCart(Course course) {
    return cartItems.any(
      (c) =>
          c.id == course.id ||
          c.title.toLowerCase() == course.title.toLowerCase(),
    );
  }

  // ==========================================
  // METODE KURSUS SAYA (MY PURCHASED COURSES)
  // ==========================================

  bool purchaseCourse(Course course) {
    final bool alreadyPurchased = myPurchasedCourses.any(
      (c) =>
          c.id == course.id ||
          c.title.toLowerCase() == course.title.toLowerCase(),
    );
    if (!alreadyPurchased) {
      myPurchasedCourses.add(course);
    }
    cartItems.removeWhere(
      (c) =>
          c.id == course.id ||
          c.title.toLowerCase() == course.title.toLowerCase(),
    );
    notifyListeners();
    return !alreadyPurchased;
  }

  bool removePurchasedCourse(Course course) {
    final int initialLength = myPurchasedCourses.length;
    myPurchasedCourses.removeWhere(
      (c) =>
          c.id == course.id ||
          c.title.toLowerCase() == course.title.toLowerCase(),
    );
    final bool removed = myPurchasedCourses.length < initialLength;
    if (removed) {
      notifyListeners();
    }
    return removed;
  }

  void removePurchasedCourseAt(int index) {
    if (index >= 0 && index < myPurchasedCourses.length) {
      myPurchasedCourses.removeAt(index);
      notifyListeners();
    }
  }

  void clearPurchasedCourses() {
    if (myPurchasedCourses.isNotEmpty) {
      myPurchasedCourses.clear();
      notifyListeners();
    }
  }

  bool isPurchased(Course course) {
    return myPurchasedCourses.any(
      (c) =>
          c.id == course.id ||
          c.title.toLowerCase() == course.title.toLowerCase(),
    );
  }

  void updateEnrollmentProgressLocally(int courseId, double progressPercent) {
    final idx =
        myPurchasedCourses.indexWhere((c) => c.numericCourseId == courseId);
    if (idx != -1) {
      myPurchasedCourses[idx] =
          myPurchasedCourses[idx].copyWith(progressPercent: progressPercent);
      notifyListeners();
    }
  }

  void clearSessionData() {
    cartItems.clear();
    myPurchasedCourses.clear();
    notifications.clear();
    notifyListeners();
  }

  void reset() {
    cartItems.clear();
    myPurchasedCourses.clear();
    apiCategories.clear();
    apiCatalogCourses.clear();
    notifications.clear();
    _hasLoadedCatalog = false;
    notifyListeners();
  }
}
