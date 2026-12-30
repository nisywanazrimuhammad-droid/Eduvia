import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_app/core/state/app_state.dart';
import 'package:flutter_app/features/home/screens/dashboard_screen.dart';
import 'package:flutter_app/features/home/screens/schedule_screen.dart';
import 'package:flutter_app/models/schedule_model.dart';
import 'package:flutter_app/services/api_client.dart';
import 'package:flutter_app/services/course_api_service.dart';
import 'package:flutter_app/services/live_class_launcher.dart';
import 'package:flutter_app/services/token_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:url_launcher/url_launcher.dart';

http.Response _jsonResponse(Object body, [int status = 200]) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    status,
    headers: const {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    AppState.instance.clearAuthSession();
    TokenStorageService.instance.setTokenForTest(null);
    ApiClient.instance.setHttpClientForTest(null);
    LiveClassLauncher.instance.setLauncherForTest(null);
  });

  tearDown(() {
    LiveClassLauncher.instance.setLauncherForTest(null);
    ApiClient.instance.setHttpClientForTest(null);
    TokenStorageService.instance.setTokenForTest(null);
    AppState.instance.clearAuthSession();
  });

  test('ScheduleModel parses meeting_url and formats time cleanly', () {
    final model = ScheduleModel.fromApiJson({
      'id': 15,
      'course_id': 4,
      'instructor_id': 2,
      'title': 'Kelas Live Flutter State',
      'day_of_week': 'Jumat',
      'start_time': '19:00:00',
      'end_time': '20:30:00',
      'room': 'Jitsi Meet',
      'location_name': 'Online via Jitsi Meet',
      'is_offline': false,
      'meeting_url': 'https://meet.jit.si/EduVia-4-AbCdEf1234',
      'course': {'id': 4, 'code': 'FLUT-04', 'title': 'Flutter Lanjut'},
    });

    expect(model.backendId, 15);
    expect(model.courseId, 4);
    expect(model.hasMeetingUrl, isTrue);
    expect(model.meetingUrl, 'https://meet.jit.si/EduVia-4-AbCdEf1234');
    expect(model.formattedTimeRange, '19:00 - 20:30');
    expect(model.courseTitle, 'Flutter Lanjut');
    expect(model.toApiJson()['meeting_url'], 'https://meet.jit.si/EduVia-4-AbCdEf1234');

    final emptyLink = ScheduleModel.fromApiJson({
      'id': 16,
      'course_id': 4,
      'title': 'Sesi Tanpa Link',
      'day_of_week': 'Sabtu',
      'start_time': '09:00',
      'end_time': '11:00',
      'meeting_url': '   ',
    });
    expect(emptyLink.hasMeetingUrl, isFalse);
    expect(emptyLink.meetingUrl, isNull);
  });

  test('CourseApiService reads meeting_url from schedule endpoints', () async {
    TokenStorageService.instance.setTokenForTest('sanctum-jitsi-token');
    ApiClient.instance.setHttpClientForTest(
      MockClient((request) async {
        if (request.method == 'GET' && request.url.path.endsWith('/schedules')) {
          return _jsonResponse({
            'success': true,
            'data': [
              {
                'id': 101,
                'course_id': 11,
                'title': 'Live Mentoring API',
                'day_of_week': 'Senin',
                'start_time': '08:00:00',
                'end_time': '10:00:00',
                'is_offline': false,
                'meeting_url': 'https://meet.jit.si/EduVia-11-LiveToken1',
              },
            ],
          });
        }
        if (request.method == 'POST' && request.url.path.endsWith('/schedules')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          return _jsonResponse(
            {
              'success': true,
              'data': {
                'id': 102,
                'course_id': body['course_id'],
                'title': body['title'],
                'day_of_week': body['day_of_week'],
                'start_time': body['start_time'],
                'end_time': body['end_time'],
                'is_offline': false,
                'meeting_url': 'https://meet.jit.si/EduVia-11-Generated9',
              },
            },
            201,
          );
        }
        return _jsonResponse({'success': true, 'data': []});
      }),
    );

    final list = await CourseApiService.instance.fetchScheduleModels();
    expect(list.length, 1);
    expect(list.first.meetingUrl, 'https://meet.jit.si/EduVia-11-LiveToken1');

    final created = await CourseApiService.instance.createScheduleModel({
      'course_id': 11,
      'title': 'Live Baru',
      'day_of_week': 'Selasa',
      'start_time': '09:00',
      'end_time': '11:00',
    });
    expect(created.meetingUrl, 'https://meet.jit.si/EduVia-11-Generated9');
  });

  test('LiveClassLauncher handles empty, invalid, failed, and valid URLs safely',
      () async {
    final emptyRes = await LiveClassLauncher.instance.launch('');
    expect(emptyRes.status, LiveClassLaunchStatus.emptyUrl);

    final invalidRes = await LiveClassLauncher.instance.launch('javascript:alert(1)');
    expect(invalidRes.status, LiveClassLaunchStatus.invalidUrl);

    LiveClassLauncher.instance.setLauncherForTest((_, _) async => false);
    final falseRes = await LiveClassLauncher.instance
        .launch('https://meet.jit.si/EduVia-1-TestFail');
    expect(falseRes.status, LiveClassLaunchStatus.failed);

    LiveClassLauncher.instance.setLauncherForTest((_, _) async {
      throw Exception('No browser available');
    });
    final throwRes = await LiveClassLauncher.instance
        .launch('https://meet.jit.si/EduVia-1-TestThrow');
    expect(throwRes.status, LiveClassLaunchStatus.failed);

    Uri? launchedUri;
    LaunchMode? launchedMode;
    LiveClassLauncher.instance.setLauncherForTest((uri, mode) async {
      launchedUri = uri;
      launchedMode = mode;
      return true;
    });

    final okRes = await LiveClassLauncher.instance
        .launch('https://meet.jit.si/EduVia-1-ValidRoom');
    expect(okRes.isSuccess, isTrue);
    expect(launchedUri.toString(), 'https://meet.jit.si/EduVia-1-ValidRoom');
    expect(launchedMode, LaunchMode.externalApplication);
  });

  testWidgets(
    'ScheduleScreen displays Jitsi link, launches external app, copies link, and handles empty/failed URLs safely',
    (WidgetTester tester) async {
      TokenStorageService.instance.setTokenForTest('sanctum-widget-jitsi');
      AppState.instance.syncAuthenticatedUser({
        'id': 2,
        'name': 'Dr. Ananda Jitsi',
        'email': 'ananda@eduvia.id',
        'role': {'name': 'instructor'},
      });

      ApiClient.instance.setHttpClientForTest(
        MockClient((request) async {
          if (request.method == 'GET' && request.url.path.endsWith('/schedules')) {
            return _jsonResponse({
              'success': true,
              'data': [
                {
                  'id': 1,
                  'course_id': 11,
                  'title': 'Kelas Live Mobile Flutter',
                  'day_of_week': 'Senin',
                  'start_time': '08:00:00',
                  'end_time': '10:00:00',
                  'room': 'Ruang Jitsi',
                  'is_offline': false,
                  'meeting_url': 'https://meet.jit.si/EduVia-11-FlutterLive',
                  'course': {'id': 11, 'title': 'Pemrograman Mobile'},
                },
                {
                  'id': 2,
                  'course_id': 12,
                  'title': 'Kelas Tanpa Link Live',
                  'day_of_week': 'Selasa',
                  'start_time': '10:00:00',
                  'end_time': '12:00:00',
                  'room': 'Lab 1',
                  'is_offline': true,
                  'meeting_url': null,
                  'course': {'id': 12, 'title': 'Pemrograman Web'},
                },
              ],
            });
          }
          return _jsonResponse({'success': true, 'data': []});
        }),
      );

      String? clipboardCopiedText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall methodCall) async {
          if (methodCall.method == 'Clipboard.setData') {
            final args = methodCall.arguments as Map?;
            clipboardCopiedText = args?['text']?.toString();
          }
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      Uri? launchedUri;
      LaunchMode? launchedMode;
      bool shouldFailLaunch = false;
      LiveClassLauncher.instance.setLauncherForTest((uri, mode) async {
        if (shouldFailLaunch) return false;
        launchedUri = uri;
        launchedMode = mode;
        return true;
      });

      await tester.pumpWidget(const MaterialApp(home: ScheduleScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Kelas Live Mobile Flutter'), findsOneWidget);
      expect(find.text('https://meet.jit.si/EduVia-11-FlutterLive'), findsOneWidget);
      expect(find.text('Kelas Tanpa Link Live'), findsOneWidget);
      expect(find.text('Link kelas live belum tersedia'), findsOneWidget);

      // Tap "Mulai Kelas Live" on first card -> launches external browser mode
      await tester.tap(find.text('Mulai Kelas Live').first);
      await tester.pumpAndSettle();
      expect(launchedUri.toString(), 'https://meet.jit.si/EduVia-11-FlutterLive');
      expect(launchedMode, LaunchMode.externalApplication);

      // Tap "Salin Link" icon on first card -> copies to clipboard + SnackBar
      await tester.tap(find.byTooltip('Salin Link').first);
      await tester.pumpAndSettle();
      expect(clipboardCopiedText, 'https://meet.jit.si/EduVia-11-FlutterLive');
      expect(find.text('Link kelas live berhasil disalin'), findsOneWidget);

      // Tap "Mulai Kelas Live" when launcher fails -> safe SnackBar, no crash
      shouldFailLaunch = true;
      await tester.tap(find.text('Mulai Kelas Live').first);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Tidak dapat membuka link kelas live'),
        findsOneWidget,
      );

      // Dismiss floating SnackBar so it does not obscure the second card button
      ScaffoldMessenger.of(tester.element(find.byType(ScheduleScreen)))
          .removeCurrentSnackBar();
      await tester.pumpAndSettle();

      // Tap "Mulai Kelas Live" on card with empty meeting_url -> safe SnackBar
      await tester.ensureVisible(find.text('Mulai Kelas Live').at(1));
      await tester.tap(find.text('Mulai Kelas Live').at(1));
      await tester.pumpAndSettle();
      expect(
        find.text('Link kelas live belum tersedia untuk jadwal ini.'),
        findsOneWidget,
      );

      ScaffoldMessenger.of(tester.element(find.byType(ScheduleScreen)))
          .removeCurrentSnackBar();
      await tester.pumpAndSettle();

      // Tap "Salin Link" on card with empty meeting_url -> safe SnackBar
      await tester.tap(find.byTooltip('Salin Link').at(1));
      await tester.pumpAndSettle();
      expect(
        find.text('Link kelas live belum tersedia untuk disalin.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Add schedule sheet displays automatic Jitsi note and creates schedule via API',
    (WidgetTester tester) async {
      TokenStorageService.instance.setTokenForTest('sanctum-add-schedule');
      AppState.instance.syncAuthenticatedUser({
        'id': 2,
        'name': 'Dr. Ananda',
        'email': 'ananda@eduvia.id',
        'role': {'name': 'instructor'},
      });

      ApiClient.instance.setHttpClientForTest(
        MockClient((request) async {
          if (request.method == 'GET' && request.url.path.endsWith('/courses')) {
            return _jsonResponse({
              'success': true,
              'data': [
                {
                  'id': 11,
                  'title': 'Pemrograman Web',
                  'price': 199000,
                  'status': 'active',
                  'category': {'id': 1, 'name': 'Web', 'slug': 'web'},
                },
              ],
            });
          }
          if (request.method == 'GET' && request.url.path.endsWith('/schedules')) {
            return _jsonResponse({'success': true, 'data': []});
          }
          if (request.method == 'POST' && request.url.path.endsWith('/schedules')) {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            return _jsonResponse(
              {
                'success': true,
                'data': {
                  'id': 55,
                  'course_id': body['course_id'],
                  'title': body['title'],
                  'day_of_week': body['day_of_week'],
                  'start_time': body['start_time'],
                  'end_time': body['end_time'],
                  'is_offline': body['is_offline'] ?? false,
                  'meeting_url': 'https://meet.jit.si/EduVia-11-AutoServer',
                  'course': {'id': 11, 'title': 'Pemrograman Web'},
                },
              },
              201,
            );
          }
          return _jsonResponse({'success': true, 'data': []});
        }),
      );

      await tester.pumpWidget(const MaterialApp(home: ScheduleScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(find.byTooltip('Tambah Jadwal'));
      await tester.pumpAndSettle();

      expect(find.text('Tambah Jadwal Mengajar'), findsOneWidget);
      expect(
        find.text(
          'Link Jitsi Meet akan dibuat secara otomatis oleh server setelah jadwal disimpan.',
        ),
        findsOneWidget,
      );

      await tester.enterText(
        find.widgetWithText(TextField, 'Judul Sesi / Topik'),
        'Kelas Live Sprint Review',
      );
      await tester.tap(find.text('Simpan Jadwal'));
      await tester.pumpAndSettle();

      expect(find.text('Kelas Live Sprint Review'), findsOneWidget);
      expect(find.text('https://meet.jit.si/EduVia-11-AutoServer'), findsOneWidget);
    },
  );

  testWidgets('DashboardScreen navigates to ScheduleScreen via Jadwal shortcut',
      (WidgetTester tester) async {
    AppState.instance.reset();

    await tester.pumpWidget(
      MaterialApp(
        routes: {
          '/schedule': (_) => const ScheduleScreen(),
        },
        home: const DashboardScreen(),
      ),
    );

    final jadwalBtn = find.text('Jadwal Mengajar & Kelas Live');
    expect(jadwalBtn, findsOneWidget);

    await tester.ensureVisible(jadwalBtn);
    await tester.tap(jadwalBtn);
    await tester.pumpAndSettle();

    expect(find.text('Jadwal Mengajar Dosen'), findsOneWidget);
    expect(find.text('Mulai Kelas Live'), findsWidgets);
  });
}
