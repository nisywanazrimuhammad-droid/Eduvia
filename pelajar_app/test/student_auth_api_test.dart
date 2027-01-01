import 'dart:convert';

import 'package:flutter_app/core/config/app_config.dart';
import 'package:flutter_app/models/course_model.dart';
import 'package:flutter_app/services/api_client.dart';
import 'package:flutter_app/services/fcm_service.dart';
import 'package:flutter_app/services/student_auth_service.dart';
import 'package:flutter_app/services/token_storage_service.dart';
import 'package:flutter_app/services/user_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    UserSession.instance.reset();
    await TokenStorageService.instance.clearSession();
    ApiClient.instance.setHttpClientForTest(null);
  });

  tearDown(() async {
    ApiClient.instance.setHttpClientForTest(null);
    await TokenStorageService.instance.clearSession();
    UserSession.instance.reset();
  });

  test('StudentAuthService syncs Firebase user to /v1/auth/firebase-sync and updates UserSession', () async {
    late Map<String, dynamic> capturedBody;
    late String capturedPath;

    ApiClient.instance.setHttpClientForTest(
      MockClient((http.Request request) async {
        capturedPath = request.url.path;
        capturedBody = jsonDecode(request.body) as Map<String, dynamic>;

        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Sinkronisasi akun Firebase berhasil.',
            'data': {
              'token': 'sanctum-pelajar-token-123',
              'profile_complete': true,
              'user': {
                'id': 42,
                'firebase_uid': 'uid-student-42',
                'auth_provider': 'firebase_email',
                'name': 'Nadia Putri',
                'nim': '23010188',
                'fakultas': 'Ilmu Komputer',
                'jurusan': 'Teknik Informatika',
                'email': 'nadia@eduvia.test',
                'role': 'student',
                'notification_enabled': true,
                'is_active': true,
                'profile_complete': true,
              },
            },
          }),
          200,
        );
      }),
    );

    final result = await StudentAuthService.instance.syncWithBackend(
      firebaseUid: 'uid-student-42',
      name: 'Nadia Putri',
      email: 'nadia@eduvia.test',
      nim: '23010188',
      fakultas: 'Ilmu Komputer',
      jurusan: 'Teknik Informatika',
    );

    expect(capturedPath, '/api/v1/auth/firebase-sync');
    expect(capturedBody['firebase_uid'], 'uid-student-42');
    expect(capturedBody['nim'], '23010188');
    expect(capturedBody['fakultas'], 'Ilmu Komputer');
    expect(capturedBody['jurusan'], 'Teknik Informatika');

    expect(result.token, 'sanctum-pelajar-token-123');
    expect(result.profileComplete, isTrue);
    expect(await TokenStorageService.instance.getToken(), 'sanctum-pelajar-token-123');
    expect(UserSession.instance.isAuthenticated, isTrue);
    expect(UserSession.instance.userId, 42);
    expect(UserSession.instance.namaMahasiswa, 'Nadia Putri');
    expect(UserSession.instance.nim, '23010188');
    expect(UserSession.instance.fakultas, 'Ilmu Komputer');
    expect(UserSession.instance.jurusan, 'Teknik Informatika');
    expect(UserSession.instance.notificationEnabled, isTrue);
  });

  test('StudentAuthService updateProfile and logout use Bearer token and clean session', () async {
    TokenStorageService.instance.setTokenForTest('token-pelajar-xyz');
    final recordedRequests = <Map<String, dynamic>>[];

    ApiClient.instance.setHttpClientForTest(
      MockClient((http.Request request) async {
        recordedRequests.add({
          'method': request.method,
          'path': request.url.path,
          'auth': request.headers['Authorization'],
          'body': request.body.isNotEmpty ? jsonDecode(request.body) : null,
        });

        if (request.url.path == '/api/v1/profile') {
          return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'id': 7,
                'name': 'Nadia Putri',
                'nim': '23010188',
                'fakultas': 'Ilmu Komputer',
                'jurusan': 'Sistem Informasi',
                'email': 'nadia@eduvia.test',
                'role': 'student',
                'notification_enabled': false,
                'profile_complete': true,
              },
            }),
            200,
          );
        }

        return http.Response(
          jsonEncode({'success': true, 'data': null, 'message': 'Token dicabut'}),
          200,
        );
      }),
    );

    await StudentAuthService.instance.updateProfile(notificationEnabled: false);
    expect(UserSession.instance.notificationEnabled, isFalse);
    expect(UserSession.instance.jurusan, 'Sistem Informasi');

    await StudentAuthService.instance.logout();
    expect(UserSession.instance.isAuthenticated, isFalse);
    expect(await TokenStorageService.instance.getToken(), isNull);

    expect(recordedRequests.length, 2);
    expect(recordedRequests[0]['method'], 'PUT');
    expect(recordedRequests[0]['path'], '/api/v1/profile');
    expect(recordedRequests[0]['auth'], 'Bearer token-pelajar-xyz');
    expect(recordedRequests[1]['method'], 'POST');
    expect(recordedRequests[1]['path'], '/api/v1/auth/logout');
    expect(recordedRequests[1]['auth'], 'Bearer token-pelajar-xyz');
  });

  test('ApiClient clears stored token on 401 and FcmService resolves student routes', () async {
    TokenStorageService.instance.setTokenForTest('expired-token');

    ApiClient.instance.setHttpClientForTest(
      MockClient((_) async {
        return http.Response(
          jsonEncode({'success': false, 'message': 'Unauthenticated.'}),
          401,
        );
      }),
    );

    await expectLater(
      () => ApiClient.instance.get('/v1/auth/me'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401)),
    );
    expect(await TokenStorageService.instance.getToken(), isNull);
    expect(AppConfig.apiBaseUrl, contains('/api'));

    expect(
      FcmService.resolveRouteFromData({'category': 'schedule'}),
      '/my-courses',
    );
    expect(
      FcmService.resolveRouteFromData({'route': '/explore'}),
      '/explore',
    );
    expect(
      FcmService.decodePayload('{"category":"payment","order_id":5}'),
      {'category': 'payment', 'order_id': 5},
    );
  });

  test('StudentAuthService falls back cleanly to Laravel email/password API when Firebase is unavailable', () async {
    ApiClient.instance.setHttpClientForTest(
      MockClient((http.Request request) async {
        if (request.url.path == '/api/v1/auth/register' ||
            request.url.path == '/api/v1/auth/login') {
          return http.Response(
            jsonEncode({
              'success': true,
              'message': 'OK',
              'data': {
                'token': 'sanctum-direct-token',
                'profile_complete': true,
                'user': {
                  'id': 88,
                  'name': 'Nazri',
                  'nim': '24010011',
                  'fakultas': 'Teknik',
                  'jurusan': 'Informatika',
                  'email': 'nazri@eduvia.test',
                  'role': 'student',
                  'notification_enabled': true,
                  'is_active': true,
                  'profile_complete': true,
                },
              },
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 88,
              'name': 'Nazri',
              'email': 'nazri@eduvia.test',
              'role': 'student',
              'notification_enabled': true,
            },
          }),
          200,
        );
      }),
    );

    final reg = await StudentAuthService.instance.registerWithEmail(
      name: 'Nazri',
      nim: '24010011',
      fakultas: 'Teknik',
      jurusan: 'Informatika',
      email: 'nazri@eduvia.test',
      password: 'password123',
    );
    expect(reg.token, 'sanctum-direct-token');
    expect(UserSession.instance.isAuthenticated, isTrue);

    final restored = await StudentAuthService.instance.restoreSession();
    expect(restored, isTrue);

    await StudentAuthService.instance.changePassword(
      currentPassword: 'password123',
      newPassword: 'password456',
    );

    // Verifikasi alias kategori Programming mencocokkan kursus Web/Mobile/Python dari pengajar
    final webCourse = const Course(
      id: '101',
      title: 'Belajar Laravel',
      instructor: 'Pak Budi',
      rating: 4.9,
      reviewCount: 10,
      price: 150000,
      category: 'Web',
      isAvailable: true,
    );
    final filtered = Course.filter(category: 'Programming', source: [webCourse]);
    expect(filtered.length, 1);
  });
}
