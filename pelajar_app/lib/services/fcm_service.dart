import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'api_client.dart';
import 'token_storage_service.dart';

/// Top-level background handler untuk FCM aplikasi pelajar.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('FCM background Firebase init warning: $e');
  }
}

/// Mengelola Firebase Cloud Messaging (FCM) pada aplikasi pelajar EduVia.
class FcmService {
  FcmService._();

  static final FcmService instance = FcmService._();

  static const String highImportanceChannelId = 'eduvia_high_importance';
  static const String highImportanceChannelName = 'Notifikasi EduVia';
  static const String highImportanceChannelDescription =
      'Menampilkan informasi jadwal kelas live, pesanan, pengiriman modul, dan pembaruan kursus.';

  static const Set<String> allowedNotificationRoutes = {
    '/main',
    '/my-courses',
    '/explore',
    '/cart',
    '/profile',
  };

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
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

      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        await syncTokenToBackend(token: token);
      }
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

  void _attachMessagingListeners() {
    // Tetap gunakan token FCM karena backend Laravel menargetkan MessageTarget::TOKEN.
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

  Future<String?> getToken() async {
    if (!isFirebaseAvailable) {
      return _currentToken;
    }

    try {
      // Tetap gunakan token FCM karena backend Laravel menargetkan MessageTarget::TOKEN.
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

      await ApiClient.instance.post(
        '/notifications/token',
        body: {
          'token': resolvedToken,
          'device_type': _resolveDeviceType(),
        },
      );
      return true;
    } catch (e) {
      debugPrint('FCM syncTokenToBackend warning: $e');
      return false;
    }
  }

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

  Future<void> showForegroundNotification(RemoteMessage message) async {
    final title = message.notification?.title ??
        message.data['title']?.toString() ??
        'EduVia';
    final body =
        message.notification?.body ?? message.data['body']?.toString() ?? '';

    if (title.isEmpty && body.isEmpty) {
      return;
    }

    try {
      await _localNotifications.show(
        id: message.messageId?.hashCode ?? DateTime.now().millisecond,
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
          iOS: DarwinNotificationDetails(),
        ),
        payload: jsonEncode(message.data),
      );
    } catch (e) {
      debugPrint('Show foreground notification warning: $e');
    }
  }

  @visibleForTesting
  static Map<String, dynamic> decodePayload(String? payload) {
    if (payload == null || payload.trim().isEmpty) {
      return const {};
    }
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      return const {};
    }
    return const {};
  }

  @visibleForTesting
  static String resolveRouteFromData(Map<String, dynamic> data) {
    final explicitRoute = data['route']?.toString().trim();
    if (explicitRoute != null &&
        allowedNotificationRoutes.contains(explicitRoute)) {
      return explicitRoute;
    }

    final category = data['category']?.toString().trim().toLowerCase();
    switch (category) {
      case 'schedule':
      case 'order':
      case 'payment':
      case 'course':
        return '/my-courses';
      default:
        return '/main';
    }
  }

  void consumePendingNotificationNavigation() {
    final pending = _pendingNotificationData;
    if (pending == null) {
      return;
    }
    _pendingNotificationData = null;
    navigateForNotificationData(pending);
  }

  void navigateForNotificationData(Map<String, dynamic> data) {
    final navigator = _navigatorKey?.currentState;
    if (navigator == null) {
      _pendingNotificationData = Map<String, dynamic>.from(data);
      return;
    }

    final route = resolveRouteFromData(data);
    navigator.pushNamed(route, arguments: data);
  }

  String _resolveDeviceType() {
    if (kIsWeb) return 'web';
    if (defaultTargetPlatform == TargetPlatform.iOS) return 'ios';
    return 'android';
  }
}
