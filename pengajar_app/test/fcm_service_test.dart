import 'package:flutter/material.dart';
import 'package:flutter_app/main.dart';
import 'package:flutter_app/services/fcm_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('resolveRouteForNotification maps categories and whitelisted routes', () {
    expect(
      FcmService.resolveRouteForNotification({'category': 'schedule'}),
      '/schedule',
    );
    expect(
      FcmService.resolveRouteForNotification({'category': 'message'}),
      '/messages',
    );
    expect(
      FcmService.resolveRouteForNotification({'category': 'discussion'}),
      '/course_discussions',
    );
    expect(
      FcmService.resolveRouteForNotification({'category': 'transaction'}),
      '/income_statistics',
    );
    expect(
      FcmService.resolveRouteForNotification({'category': 'course'}),
      '/my_courses',
    );
    expect(
      FcmService.resolveRouteForNotification({'category': 'submission'}),
      '/enrolled_students',
    );
    expect(
      FcmService.resolveRouteForNotification({'category': 'system'}),
      '/notifications',
    );
    expect(
      FcmService.resolveRouteForNotification({'route': '/wallet'}),
      '/wallet',
    );
    // Rute tidak terdaftar harus fallback ke kategori atau /notifications
    expect(
      FcmService.resolveRouteForNotification({
        'route': '/arbitrary_unknown_route',
        'category': 'schedule',
      }),
      '/schedule',
    );
  });

  test('decodePayload handles valid JSON, empty string, and malformed strings', () {
    expect(
      FcmService.decodePayload('{"category":"schedule","course_id":"12"}'),
      {'category': 'schedule', 'course_id': '12'},
    );
    expect(FcmService.decodePayload(''), isEmpty);
    expect(FcmService.decodePayload('not-json'), isEmpty);
  });

  test('FcmService initialize and token helpers no-op safely without Firebase init',
      () async {
    final fcm = FcmService.instance;
    expect(fcm.isFirebaseAvailable, isFalse);

    await fcm.initialize(navigatorKey: EduviaDosenApp.navigatorKey);
    expect(await fcm.requestNotificationPermission(), isFalse);
    expect(await fcm.syncTokenToBackend(), isFalse);
    await fcm.deactivateTokenOnBackend();
  });

  testWidgets(
      'FcmService routes tapped notification via navigatorKey cleanly',
      (WidgetTester tester) async {
    final testNavigatorKey = GlobalKey<NavigatorState>();

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: testNavigatorKey,
        initialRoute: '/',
        routes: {
          '/': (_) => const Scaffold(body: Text('Home Placeholder')),
          '/schedule': (_) => const Scaffold(body: Text('Schedule Target')),
          '/notifications': (_) =>
              const Scaffold(body: Text('Notifications Target')),
        },
      ),
    );

    final fcm = FcmService.instance;
    fcm.setNavigatorKeyForTest(testNavigatorKey);

    fcm.setPendingNotificationDataForTest({'category': 'schedule'});
    final navigated = fcm.consumePendingNotificationNavigation();
    expect(navigated, isTrue);

    await tester.pumpAndSettle();
    expect(find.text('Schedule Target'), findsOneWidget);
    expect(fcm.pendingNotificationData, isNull);

    final secondNav = fcm.navigateForNotificationData({'category': 'general'});
    expect(secondNav, isTrue);

    await tester.pumpAndSettle();
    expect(find.text('Notifications Target'), findsOneWidget);

    fcm.setNavigatorKeyForTest(null);
    fcm.setPendingNotificationDataForTest(null);
  });
}
