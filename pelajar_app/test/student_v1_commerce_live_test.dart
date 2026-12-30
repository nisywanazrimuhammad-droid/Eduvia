import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_app/models/course_model.dart';
import 'package:flutter_app/screens/checkout_screen.dart';
import 'package:flutter_app/screens/course_videos_screen.dart';
import 'package:flutter_app/screens/payment_success_screen.dart';
import 'package:flutter_app/services/api_client.dart';
import 'package:flutter_app/services/app_service.dart';
import 'package:flutter_app/services/live_class_launcher.dart';
import 'package:flutter_app/services/token_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    AppService.instance.reset();
    await TokenStorageService.instance.clearSession();
    ApiClient.instance.setHttpClientForTest(null);
    LiveClassLauncher.launcherOverride = null;
  });

  tearDown(() async {
    LiveClassLauncher.launcherOverride = null;
    ApiClient.instance.setHttpClientForTest(null);
    await TokenStorageService.instance.clearSession();
    AppService.instance.reset();
  });

  test('AppService loads catalog, syncs cart, and preserves Jitsi schedule in myCourses', () async {
    TokenStorageService.instance.setTokenForTest('pelajar-token-v1');
    final calledPaths = <String>[];

    ApiClient.instance.setHttpClientForTest(
      MockClient((http.Request request) async {
        calledPaths.add('${request.method} ${request.url.path}');

        if (request.url.path == '/api/v1/categories') {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                {
                  'id': 1,
                  'name': 'Programming',
                  'slug': 'programming',
                  'icon': 'code',
                },
              ],
            }),
            200,
          );
        }

        if (request.url.path == '/api/v1/courses') {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                {
                  'id': 10,
                  'title': 'Arsitektur API Modern',
                  'slug': 'arsitektur-api-modern',
                  'instructor': 'Bu Ananda',
                  'summary': 'Laravel + Flutter terpadu',
                  'description': 'Materi REST API',
                  'price': 199000,
                  'price_formatted': 'Rp. 199.000',
                  'original_price': 299000,
                  'original_price_formatted': 'Rp. 299.000',
                  'rating': 4.9,
                  'review_count': 120,
                  'student_count': 310,
                  'is_popular': true,
                  'is_available': true,
                  'category': {'id': 1, 'name': 'Programming', 'slug': 'programming'},
                },
              ],
            }),
            200,
          );
        }

        if (request.method == 'POST' && request.url.path == '/api/v1/cart/items') {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {'id': 88, 'course_id': 10},
            }),
            201,
          );
        }

        if (request.url.path == '/api/v1/cart') {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'items_count': 1,
                'total_amount': 199000,
                'items': [
                  {
                    'id': 88,
                    'course_id': 10,
                    'course': {
                      'id': 10,
                      'title': 'Arsitektur API Modern',
                      'instructor': 'Bu Ananda',
                      'price': 199000,
                      'price_formatted': 'Rp. 199.000',
                      'is_available': true,
                    },
                  },
                ],
              },
            }),
            200,
          );
        }

        if (request.url.path == '/api/v1/my-courses') {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                {
                  'id': 55,
                  'course_id': 10,
                  'status': 'active',
                  'progress_percent': 25,
                  'course': {
                    'id': 10,
                    'title': 'Arsitektur API Modern',
                    'instructor': 'Bu Ananda',
                    'price': 199000,
                    'price_formatted': 'Rp. 199.000',
                    'schedules': [
                      {
                        'id': 301,
                        'course_id': 10,
                        'title': 'Live Kickoff Jitsi',
                        'day_of_week': 'Senin',
                        'start_time': '09:00',
                        'end_time': '11:00',
                        'meeting_url': 'https://meet.jit.si/EduVia-10-ABC123',
                      },
                    ],
                  },
                },
              ],
            }),
            200,
          );
        }

        return http.Response(jsonEncode({'success': true, 'data': []}), 200);
      }),
    );

    await AppService.instance.loadPublicCatalog(force: true);
    expect(AppService.instance.apiCategories.length, 1);
    expect(AppService.instance.apiCatalogCourses.first.numericCourseId, 10);

    await AppService.instance.addCourseToCartSynced(
      AppService.instance.apiCatalogCourses.first,
    );
    expect(AppService.instance.cartItems.length, 1);
    expect(AppService.instance.cartItems.first.cartItemId, 88);

    await AppService.instance.refreshMyCoursesFromApi();
    expect(AppService.instance.myPurchasedCourses.length, 1);
    final enrolledCourse = AppService.instance.myPurchasedCourses.first;
    expect(enrolledCourse.enrollmentId, 55);
    expect(enrolledCourse.progressPercent, 25);
    expect(
      enrolledCourse.schedules.first.meetingUrl,
      'https://meet.jit.si/EduVia-10-ABC123',
    );
    expect(calledPaths, contains('POST /api/v1/cart/items'));
  });

  testWidgets(
    'CheckoutScreen runs check-ongkir, creates order, and completes Midtrans sandbox mock payment',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      TokenStorageService.instance.setTokenForTest('pelajar-checkout-token');
      bool callbackExecuted = false;

      ApiClient.instance.setHttpClientForTest(
        MockClient((http.Request request) async {
          if (request.url.path == '/api/v1/shipping/check-ongkir') {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'courier': 'JNE',
                  'is_sandbox_mock': true,
                  'services': [
                    {
                      'service': 'REG',
                      'description': 'Layanan Reguler',
                      'cost': 17000,
                      'etd': '2-3 hari',
                    },
                  ],
                },
              }),
              200,
            );
          }

          if (request.url.path == '/api/v1/orders') {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'id': 77,
                  'order_code': 'EDV-TEST-77',
                  'total_amount': 199000,
                  'status': 'pending',
                },
              }),
              201,
            );
          }

          if (request.url.path == '/api/v1/payments/midtrans/create') {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'is_sandbox_mock': true,
                  'snap_token': 'SNAP-MOCK-77',
                  'redirect_url': '',
                  'order': {
                    'id': 77,
                    'order_code': 'EDV-TEST-77',
                    'total_amount': 216000,
                    'status': 'pending',
                  },
                },
              }),
              200,
            );
          }

          if (request.url.path == '/api/v1/payments/midtrans/callback') {
            callbackExecuted = true;
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'id': 77,
                  'order_code': 'EDV-TEST-77',
                  'total_amount': 216000,
                  'status': 'PAID',
                },
              }),
              200,
            );
          }

          if (request.url.path == '/api/v1/my-courses') {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': [
                  {
                    'id': 91,
                    'course_id': 10,
                    'status': 'active',
                    'progress_percent': 0,
                    'course': {
                      'id': 10,
                      'title': 'Pemrograman Mobile API',
                      'instructor': 'Bu Ananda',
                      'price': 199000,
                      'price_formatted': 'Rp. 199.000',
                      'schedules': [],
                    },
                  },
                ],
              }),
              200,
            );
          }

          return http.Response(
            jsonEncode({
              'success': true,
              'data': {'items_count': 0, 'total_amount': 0, 'items': []},
            }),
            200,
          );
        }),
      );

      const course = Course(
        id: '10',
        apiId: 10,
        title: 'Pemrograman Mobile API',
        instructor: 'Oleh Bu Ananda',
        rating: 4.8,
        reviewCount: 200,
        price: 199000,
        priceFormatted: 'Rp. 199.000',
        category: 'Programming',
        isAvailable: true,
      );

      await tester.pumpWidget(
        const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: CheckoutScreen(course: course, showBottomNav: false),
        ),
      );

      await tester.tap(find.text('Bank BCA'));
      await tester.pumpAndSettle();

      // Aktifkan opsi pengiriman modul cetak + cek ongkir
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Nama Penerima'),
        'Rizky Mahasiswa',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Alamat Lengkap Pengiriman'),
        'Jl. Merdeka No. 10',
      );
      await tester.tap(find.text('Cek Ongkir'));
      await tester.pumpAndSettle();

      expect(find.text('REG • Rp. 17.000 (2-3 hari)'), findsOneWidget);
      expect(find.text('Rp. 216.000'), findsOneWidget);

      await tester.tap(find.text('Bayar dan mulai\nbelajar'));
      await tester.pumpAndSettle();

      expect(find.text('Pembayaran Midtrans (Mode Sandbox)'), findsOneWidget);
      await tester.tap(find.text('Konfirmasi Bayar Sekarang'));
      await tester.pumpAndSettle();

      expect(callbackExecuted, isTrue);
      expect(find.byType(PaymentSuccessScreen), findsOneWidget);
      expect(AppService.instance.myPurchasedCourses.length, 1);
    },
  );

  testWidgets(
    'CourseVideosScreen loads API lessons, toggles progress, and launches/copies Jitsi Meet link',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      TokenStorageService.instance.setTokenForTest('pelajar-learn-token');

      Uri? launchedUri;
      LiveClassLauncher.launcherOverride = (Uri uri) async {
        launchedUri = uri;
        return true;
      };

      String? copiedClipboard;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedClipboard =
              (call.arguments as Map<dynamic, dynamic>)['text'] as String?;
        }
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      ApiClient.instance.setHttpClientForTest(
        MockClient((http.Request request) async {
          if (request.url.path == '/api/v1/courses/10/lessons') {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': [
                  {
                    'id': 501,
                    'course_id': 10,
                    'title': 'Video Pengantar Flutter',
                    'type': 'video',
                    'file_url': 'https://youtube.com/watch?v=demo123',
                    'duration_label': '15 menit',
                    'duration_seconds': 900,
                    'order_index': 1,
                  },
                  {
                    'id': 502,
                    'course_id': 10,
                    'title': 'Modul PDF Arsitektur',
                    'type': 'pdf',
                    'file_url': 'https://example.test/modul.pdf',
                    'duration_label': '10 halaman',
                    'order_index': 2,
                  },
                ],
              }),
              200,
            );
          }

          if (request.url.path == '/api/v1/my-courses/55') {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'id': 55,
                  'learning_progress': [],
                },
              }),
              200,
            );
          }

          if (request.url.path == '/api/v1/lessons/501/progress') {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'progress': {'id': 1, 'lesson_id': 501, 'is_completed': true},
                  'enrollment': {'id': 55, 'progress_percent': 50},
                },
              }),
              200,
            );
          }

          return http.Response(jsonEncode({'success': true, 'data': {}}), 200);
        }),
      );

      const enrolledCourse = Course(
        id: '10',
        apiId: 10,
        enrollmentId: 55,
        title: 'Arsitektur API Modern',
        instructor: 'Oleh Bu Ananda',
        rating: 4.9,
        reviewCount: 100,
        price: 199000,
        category: 'Programming',
      );
      AppService.instance.myPurchasedCourses.add(enrolledCourse);

      const myCourseItem = MyCourseItem(
        id: '10',
        courseId: 10,
        enrollmentId: 55,
        title: 'Arsitektur API Modern',
        instructor: 'Oleh Bu Ananda',
        assetImage: 'assets/images/course_flutter.png',
        fallbackColor: Color(0xFF53C5F8),
        fallbackLabel: 'Flutter Tutorial',
        schedules: [
          StudentScheduleItem(
            id: 301,
            courseId: 10,
            title: 'Live Jitsi Class',
            dayOfWeek: 'Senin',
            startTime: '09:00',
            endTime: '11:00',
            meetingUrl: 'https://meet.jit.si/EduVia-10-LIVE99',
          ),
        ],
      );

      await tester.pumpWidget(
        const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: CourseVideosScreen(
            course: myCourseItem,
            showBottomNav: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Jadwal Kelas Live (Jitsi Meet)'), findsOneWidget);
      expect(find.text('Live Jitsi Class'), findsOneWidget);
      expect(find.text('Video Pengantar Flutter'), findsOneWidget);
      expect(find.text('Modul PDF Arsitektur'), findsOneWidget);

      await tester.tap(find.text('Gabung Kelas Live'));
      await tester.pumpAndSettle();
      expect(launchedUri.toString(), 'https://meet.jit.si/EduVia-10-LIVE99');

      await tester.tap(find.byIcon(Icons.copy_rounded));
      await tester.pumpAndSettle();
      expect(copiedClipboard, 'https://meet.jit.si/EduVia-10-LIVE99');
      expect(find.text('Link kelas live berhasil disalin'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.radio_button_unchecked_rounded).first);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      expect(AppService.instance.myPurchasedCourses.first.progressPercent, 50);

      final invalidRes = await LiveClassLauncher.launch('');
      expect(invalidRes.launched, isFalse);
    },
  );
}
