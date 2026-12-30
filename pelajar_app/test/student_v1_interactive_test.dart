import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_app/models/course_model.dart';
import 'package:flutter_app/screens/course_videos_screen.dart';
import 'package:flutter_app/screens/interactive/course_assignments_screen.dart';
import 'package:flutter_app/screens/interactive/course_chat_screen.dart';
import 'package:flutter_app/screens/interactive/course_discussion_screen.dart';
import 'package:flutter_app/screens/interactive/student_certificate_screen.dart';
import 'package:flutter_app/services/api_client.dart';
import 'package:flutter_app/services/app_service.dart';
import 'package:flutter_app/services/token_storage_service.dart';
import 'package:flutter_app/services/user_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    AppService.instance.reset();
    UserSession.instance.reset();
    await TokenStorageService.instance.clearSession();
    ApiClient.instance.setHttpClientForTest(null);
  });

  tearDown(() async {
    ApiClient.instance.setHttpClientForTest(null);
    await TokenStorageService.instance.clearSession();
    UserSession.instance.reset();
    AppService.instance.reset();
  });

  testWidgets(
    'CourseVideosScreen navigates to Tugas & Kuis and submits answer to /v1/assignments/{id}/submissions',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      TokenStorageService.instance.setTokenForTest('pelajar-interactive-token');
      bool submitted = false;

      ApiClient.instance.setHttpClientForTest(
        MockClient((http.Request request) async {
          if (request.url.path == '/api/v1/courses/10/lessons') {
            return http.Response(jsonEncode({'success': true, 'data': []}), 200);
          }

          if (request.url.path == '/api/v1/courses/10/assignments') {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': [
                  {
                    'id': 801,
                    'course_id': 10,
                    'title': 'Kuis Flutter Dasar',
                    'description': 'Pilih jawaban yang paling tepat.',
                    'type': 'quiz',
                    'max_points': 100,
                    'questions': [
                      {
                        'id': 901,
                        'question_text': 'Method wajib StatefulWidget?',
                        'type': 'multiple_choice',
                        'options_json': ['createState()', 'initApp()'],
                        'points': 100,
                      },
                    ],
                    'my_submission': submitted
                        ? {
                            'id': 1,
                            'answer_text': 'Method wajib StatefulWidget?: createState()',
                            'is_submitted': true,
                            'is_graded': true,
                            'is_late': false,
                            'grade': 100,
                            'feedback': 'Bagus!',
                          }
                        : null,
                  },
                ],
              }),
              200,
            );
          }

          if (request.url.path == '/api/v1/assignments/801/submissions') {
            submitted = true;
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'id': 1,
                  'answer_text': 'Method wajib StatefulWidget?: createState()',
                  'is_submitted': true,
                  'is_graded': false,
                  'is_late': false,
                },
              }),
              201,
            );
          }

          return http.Response(jsonEncode({'success': true, 'data': {}}), 200);
        }),
      );

      const course = MyCourseItem(
        id: '10',
        courseId: 10,
        instructorId: 2,
        enrollmentId: 55,
        title: 'Pemrograman Mobile',
        instructor: 'Oleh Bu Ananda',
        assetImage: 'assets/images/course_flutter.png',
        fallbackColor: Color(0xFF53C5F8),
        fallbackLabel: 'Flutter Tutorial',
      );

      await tester.pumpWidget(
        const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: CourseVideosScreen(course: course, showBottomNav: false),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tugas & Kuis'));
      await tester.pumpAndSettle();

      expect(find.byType(CourseAssignmentsScreen), findsOneWidget);
      expect(find.text('Kuis Flutter Dasar'), findsOneWidget);

      await tester.tap(find.text('Kerjakan Sekarang'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('createState()'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kirim Jawaban'));
      await tester.pumpAndSettle();

      expect(submitted, isTrue);
      expect(find.text('Nilai: 100/100'), findsOneWidget);
      expect(find.text('Catatan Pengajar: Bagus!'), findsOneWidget);
    },
  );

  testWidgets(
    'CourseDiscussionScreen, CourseChatScreen, and StudentCertificateScreen render and interact with /api/v1/*',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      TokenStorageService.instance.setTokenForTest('pelajar-interactive-token');
      UserSession.instance.syncFromApiUser({
        'id': 9,
        'name': 'Nadia Mahasiswa',
        'nim': '23010777',
        'email': 'nadia@eduvia.test',
        'role': 'student',
      });

      ApiClient.instance.setHttpClientForTest(
        MockClient((http.Request request) async {
          if (request.url.path == '/api/v1/courses/10/discussions' &&
              request.method == 'GET') {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': [
                  {
                    'id': 601,
                    'course_id': 10,
                    'module_info': 'Modul 1',
                    'question_title': 'Apa fungsi State?',
                    'question_body': 'Mengapa StatefulWidget terpisah?',
                    'is_answered': true,
                    'official_answer': 'State menyimpan data dinamis widget.',
                    'answerer': {'name': 'Bu Ananda'},
                    'user': {'name': 'Nadia Mahasiswa'},
                    'likes_count': 2,
                    'comments_count': 0,
                  },
                ],
              }),
              200,
            );
          }

          if (request.url.path == '/api/v1/messages' && request.method == 'GET') {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': [
                  {
                    'id': 701,
                    'sender_id': 2,
                    'receiver_id': 9,
                    'course_id': 10,
                    'body': 'Silakan pelajari modul PDF terlebih dahulu.',
                    'is_read': false,
                    'sender': {'name': 'Bu Ananda'},
                  },
                ],
              }),
              200,
            );
          }

          if (request.url.path == '/api/v1/messages' &&
              request.method == 'POST') {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'id': 702,
                  'sender_id': 9,
                  'receiver_id': 2,
                  'course_id': 10,
                  'body': 'Baik Bu, terima kasih!',
                  'is_read': false,
                  'sender': {'name': 'Nadia Mahasiswa'},
                },
              }),
              201,
            );
          }

          if (request.url.path == '/api/v1/my-courses/55/certificate') {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'enrollment_id': 55,
                  'course_id': 10,
                  'certificate_code': 'EDUVIA-CERT-2026-0055-AB12',
                  'student_name': 'Nadia Mahasiswa',
                  'student_nim': '23010777',
                  'course_title': 'Pemrograman Mobile',
                  'instructor_name': 'Bu Ananda',
                  'progress_percent': 100,
                },
              }),
              200,
            );
          }

          return http.Response(jsonEncode({'success': true, 'data': {}}), 200);
        }),
      );

      // 1. Diskusi
      await tester.pumpWidget(
        const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: CourseDiscussionScreen(
            courseId: 10,
            courseTitle: 'Pemrograman Mobile',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Apa fungsi State?'), findsOneWidget);
      expect(find.text('Terjawab'), findsOneWidget);

      // 2. Chat Pengajar
      await tester.pumpWidget(
        const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: CourseChatScreen(
            instructorId: 2,
            instructorName: 'Bu Ananda',
            courseId: 10,
            courseTitle: 'Pemrograman Mobile',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Silakan pelajari modul PDF terlebih dahulu.'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField), 'Baik Bu, terima kasih!');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();
      expect(find.text('Baik Bu, terima kasih!'), findsOneWidget);

      // 3. Sertifikat
      await tester.pumpWidget(
        const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: StudentCertificateScreen(
            enrollmentId: 55,
            courseTitle: 'Pemrograman Mobile',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('SERTIFIKAT KELULUSAN EDUVIA'), findsOneWidget);
      expect(find.text('Nadia Mahasiswa'), findsOneWidget);
      expect(find.text('EDUVIA-CERT-2026-0055-AB12'), findsOneWidget);
    },
  );
}
