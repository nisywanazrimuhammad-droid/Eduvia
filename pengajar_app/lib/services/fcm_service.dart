import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'api_client.dart';
import 'token_storage_service.dart';

/// Top-level background handler untuk FCM ketika aplikasi berada di background / terminated.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('FCM background Firebase init warning: $e');
  }

  debugPrint(
    'FCM background message received: ${message.messageId} data=${message.data}',
  );
}

/// Mengelola Firebase Cloud Messaging (FCM): izin Android 13+, token refresh,
/// notifikasi foreground banner via Local Notifications, dan navigasi saat notifikasi diklik.
class FcmService {
  FcmService._();

  static final FcmService instance = FcmService._();

  static const String highImportanceChannelId = 'eduvia_high_importance';
  static const String highImportanceChannelName = 'Notifikasi Penting EduVia';
  static const String highImportanceChannelDescription =
      'Menampilkan pemberitahuan jadwal kelas, diskusi, transaksi, dan pengumuman EduVia Pengajar.';

  static const Set<String> allowedNotificationRoutes = {
    '/notifications',
    '/schedule',
    '/messages',
    '/wallet',
    '/income_statistics',
    '/income_history',
    '/course_discussions',
    '/my_courses',
    '/enrolled_students',
    '/main',
  };

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// Trigger reaktif ketika ada notifikasi masuk di foreground.
  final ValueNotifier<int> foregroundEventCount = ValueNotifier<int>(0);

  GlobalKey<NavigatorState>? _navigatorKey;
  bool _initialized = false;
  String? _currentToken;
  Map<String, dynamic>? _pendingNotificationData;

  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<RemoteMessage>? _onMessageSubscription;
  StreamSubscription<RemoteMessage>? _onMessageOpenedAppSubscription;

  bool get isFirebaseAvailable => Firebase.apps.isNotEmpty;

  String? get currentToken => _currentToken;

  Map<String, dynamic>? get pendingNotificationData => _pendingNotificationData;

  /// Menginisialisasi Local Notifications + FCM listener secara aman.
  Future<void> initialize({
    GlobalKey<NavigatorState>? navigatorKey,
  }) async {
    if (navigatorKey != null) {
      _navigatorKey = navigatorKey;
    }

    if (_initialized || !isFirebaseAvailable) {
      return;
    }
    _initialized = true;

    try {
      await _initializeLocalNotifications();
      await requestNotificationPermission();

      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      await _captureInitialToken();
      _attachMessagingListeners();
      await _captureTerminatedLaunchPayload();
    } catch (e) {
      debugPrint('FCM initialize warning: $e');
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
    );

    await _localNotifications.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final data = decodePayload(response.payload);
        navigateForNotificationData(data);
      },
    );

    if (defaultTargetPlatform == TargetPlatform.android) {
      const channel = AndroidNotificationChannel(
        highImportanceChannelId,
        highImportanceChannelName,
        description: highImportanceChannelDescription,
        importance: Importance.high,
        playSound: true,
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }
  }

  /// Meminta izin notifikasi runtime termasuk Android 13+ (POST_NOTIFICATIONS).
  Future<bool> requestNotificationPermission() async {
    if (!isFirebaseAvailable) {
      return false;
    }

    try {
      final settings = await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidGranted = await _localNotifications
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
        if (androidGranted == false) {
          return false;
        }
      }

      return settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    } catch (e) {
      debugPrint('FCM permission request warning: $e');
      return false;
    }
  }

  Future<void> _captureInitialToken() async {
    final token = await getToken();
    if (token != null && token.isNotEmpty) {
      await syncTokenToBackend(token: token);
    }
  }

  void _attachMessagingListeners() {
    // Tetap gunakan token FCM (bukan FID register/onRegistered) karena backend Laravel
    // menggunakan kreait/firebase-php 8.8.0 yang menargetkan MessageTarget::TOKEN.
    // ignore: deprecated_member_use
    _tokenRefreshSubscription ??= FirebaseMessaging.instance.onTokenRefresh
        .listen((newToken) async {
      _currentToken = newToken;
      await syncTokenToBackend(token: newToken);
    });

    _onMessageSubscription ??=
        FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      foregroundEventCount.value++;
      await showForegroundNotification(message);
    });

    _onMessageOpenedAppSubscription ??=
        FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      navigateForNotificationData(message.data);
    });
  }

  Future<void> _captureTerminatedLaunchPayload() async {
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _pendingNotificationData = Map<String, dynamic>.from(initialMessage.data);
      return;
    }

    final launchDetails =
        await _localNotifications.getNotificationAppLaunchDetails();
    final payload = launchDetails?.notificationResponse?.payload;
    if ((launchDetails?.didNotificationLaunchApp ?? false) &&
        payload != null &&
        payload.isNotEmpty) {
      _pendingNotificationData = decodePayload(payload);
    }
  }

  /// Mengambil FCM token perangkat saat ini jika Firebase telah siap.
  Future<String?> getToken() async {
    if (!isFirebaseAvailable) {
      return _currentToken;
    }

    try {
      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        _currentToken = token;
      }
      return _currentToken;
    } catch (e) {
      debugPrint('FCM getToken warning: $e');
      return _currentToken;
    }
  }

  /// Mengirim token FCM perangkat ke backend Laravel apabila user sudah memiliki sesi Sanctum.
  Future<bool> syncTokenToBackend({String? token}) async {
    try {
      final authToken = await TokenStorageService.instance.getToken();
      if (authToken == null || authToken.isEmpty) {
        return false;
      }

      final resolvedToken =
          (token != null && token.isNotEmpty) ? token : await getToken();
      if (resolvedToken == null || resolvedToken.isEmpty) {
        return false;
      }

      final deviceType = _resolveDeviceType();
      await ApiClient.instance.post(
        '/notifications/token',
        body: {
          'token': resolvedToken,
          'device_type': deviceType,
        },
      );
      return true;
    } catch (e) {
      debugPrint('FCM syncTokenToBackend warning: $e');
      return false;
    }
  }

  /// Menonaktifkan token FCM perangkat pada backend Laravel.
  Future<void> deactivateTokenOnBackend({String? token}) async {
    try {
      final authToken = await TokenStorageService.instance.getToken();
      if (authToken == null || authToken.isEmpty) {
        return;
      }

      final resolvedToken =
          (token != null && token.isNotEmpty) ? token : await getToken();
      if (resolvedToken == null || resolvedToken.isEmpty) {
        return;
      }

      await ApiClient.instance.delete(
        '/notifications/token',
        body: {'token': resolvedToken},
      );
    } catch (e) {
      debugPrint('FCM deactivateTokenOnBackend warning: $e');
    }
  }

  /// Menampilkan heads-up notification lokal ketika FCM diterima saat aplikasi foreground.
  Future<void> showForegroundNotification(RemoteMessage message) async {
    final title = message.notification?.title ??
        message.data['title']?.toString() ??
        'EduVia Pengajar';
    final body =
        message.notification?.body ?? message.data['body']?.toString() ?? '';

    if (title.isEmpty && body.isEmpty) {
      return;
    }

    try {
      await _localNotifications.show(
        id: message.hashCode & 0x7fffffff,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            highImportanceChannelId,
            highImportanceChannelName,
            channelDescription: highImportanceChannelDescription,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: jsonEncode(message.data),
      );
    } catch (e) {
      debugPrint('Gagal menampilkan notifikasi lokal foreground: $e');
    }
  }

  /// Mengeksekusi navigasi tertunda jika aplikasi dibuka dari kondisi terminated via klik notifikasi.
  bool consumePendingNotificationNavigation() {
    final pending = _pendingNotificationData;
    if (pending == null) {
      return false;
    }
    _pendingNotificationData = null;
    return navigateForNotificationData(pending);
  }

  /// Menjalankan navigasi ke halaman yang sesuai dengan kategori atau rute payload notifikasi.
  bool navigateForNotificationData(Map<String, dynamic> data) {
    final navigator = _navigatorKey?.currentState;
    if (navigator == null) {
      _pendingNotificationData = Map<String, dynamic>.from(data);
      return false;
    }

    final targetRoute = resolveRouteForNotification(data);
    navigator.pushNamed(targetRoute);
    return true;
  }

  /// Menentukan route Flutter berdasarkan payload FCM (`route` atau `category`).
  static String resolveRouteForNotification(Map<String, dynamic> data) {
    final explicitRoute = data['route']?.toString().trim();
    if (explicitRoute != null &&
        allowedNotificationRoutes.contains(explicitRoute)) {
      return explicitRoute;
    }

    final category =
        (data['category']?.toString() ?? '').toLowerCase().trim();
    switch (category) {
      case 'schedule':
        return '/schedule';
      case 'message':
        return '/messages';
      case 'discussion':
        return '/course_discussions';
      case 'transaction':
        return '/income_statistics';
      case 'course':
        return '/my_courses';
      case 'submission':
        return '/enrolled_students';
      default:
        return '/notifications';
    }
  }

  /// Mengurai string payload JSON dari local notification ke Map.
  static Map<String, dynamic> decodePayload(String? payload) {
    if (payload == null || payload.trim().isEmpty) {
      return const <String, dynamic>{};
    }

    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return decoded.map(
          (key, value) => MapEntry(key.toString(), value),
        );
      }
    } catch (_) {
      // Abaikan payload non-JSON
    }
    return const <String, dynamic>{};
  }

  @visibleForTesting
  void setPendingNotificationDataForTest(Map<String, dynamic>? data) {
    _pendingNotificationData =
        data == null ? null : Map<String, dynamic>.from(data);
  }

  @visibleForTesting
  void setNavigatorKeyForTest(GlobalKey<NavigatorState>? navigatorKey) {
    _navigatorKey = navigatorKey;
  }

  String _resolveDeviceType() {
    if (kIsWeb) {
      return 'web';
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return 'ios';
    }
    return 'android';
  }
}
