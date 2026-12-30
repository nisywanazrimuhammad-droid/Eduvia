import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_app/core/config/app_config.dart';
import 'package:flutter_app/core/state/app_state.dart';
import 'package:flutter_app/data/dummy_repository.dart';
import 'package:flutter_app/features/home/screens/dashboard_screen.dart';
import 'package:flutter_app/features/notification/screens/notification_screen.dart';
import 'package:flutter_app/features/profile/screens/bank_wallet_list_screen.dart';
import 'package:flutter_app/services/api_client.dart';
import 'package:flutter_app/services/course_api_service.dart';
import 'package:flutter_app/services/learning_api_service.dart';
import 'package:flutter_app/services/token_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response _jsonResponse(Object body, [int status = 200]) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    status,
    headers: const {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  setUp(() async {
    AppState.instance.clearAuthSession();
    TokenStorageService.instance.setTokenForTest(null);
    ApiClient.instance.setHttpClientForTest(null);
  });

  tearDown(() async {
    ApiClient.instance.setHttpClientForTest(null);
    TokenStorageService.instance.setTokenForTest(null);
    AppState.instance.clearAuthSession();
  });

  test('AppConfig uses emulator localhost default URL on non-Android host', () {
    expect(AppConfig.apiBaseUrl, endsWith('/api'));
  });

  test('ApiClient sends Bearer token and parses 422 validation ApiException',
      () async {
    TokenStorageService.instance.setTokenForTest('sanctum-test-token-abc');

    String? capturedAuth;
    ApiClient.instance.setHttpClientForTest(
      MockClient((request) async {
        capturedAuth = request.headers['Authorization'];
        return _jsonResponse(
          {
            'success': false,
            'message': 'Nominal penarikan melebihi saldo.',
            'errors': {
              'amount': ['Nominal penarikan melebihi saldo.']
            },
          },
          422,
        );
      }),
    );

    await expectLater(
      () => ApiClient.instance.post('/wallet/withdraw', body: {'amount': 9999999}),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 422)
            .having((e) => e.message, 'message', 'Nominal penarikan melebihi saldo.'),
      ),
    );
    expect(capturedAuth, 'Bearer sanctum-test-token-abc');
  });

  test(
      'AppState bootstrapAuthenticatedData, CRUD, wallet & profile sync work via REST API',
      () async {
    TokenStorageService.instance.setTokenForTest('sanctum-live-token');
    AppState.instance.syncAuthenticatedUser(
      {
        'id': 2,
        'name': 'Dr. Ananda API',
        'email': 'ananda.api@eduvia.id',
        'bio': 'Dosen API',
        'role': {'name': 'instructor'},
      },
      walletData: {'balance': '3200000', 'monthly_income': '5000000'},
    );

    double currentApiBalance = 3200000.0;
    final List<Map<String, dynamic>> courseStore = [
      {
        'id': 11,
        'category_id': 2,
        'code': 'API-101',
        'title': 'Arsitektur Microservices',
        'description': 'Belajar REST API Laravel 13.',
        'price': 299000.0,
        'status': 'active',
        'rating_avg': 4.9,
        'enrollments_count': 42,
        'modules_count': 1,
        'category': {'id': 2, 'name': 'Mobile', 'slug': 'mobile'},
        'modules': [
          {
            'id': 201,
            'course_id': 11,
            'title': 'Pengenalan Service Layer',
            'type': 'video',
            'duration_label': '18 menit • Video HD',
            'sort_order': 1,
          }
        ],
      },
    ];
    final List<Map<String, dynamic>> txStore = [
      {
        'id': 501,
        'order_code': 'EDV-INC-001',
        'type': 'instructor_income',
        'amount': 1200000.0,
        'status': 'paid',
        'description': 'Honor Kelas Microservices',
        'created_at': '2026-12-18T10:00:00Z',
      },
    ];

    ApiClient.instance.setHttpClientForTest(
      MockClient((request) async {
        final path = request.url.path;
        final method = request.method;

        if (method == 'GET' && path.endsWith('/dashboard')) {
          return _jsonResponse({
            'success': true,
            'data': {
              'summary': {
                'total_courses': courseStore.length,
                'total_students': 42,
                'total_income': 4500000.0,
              },
              'wallet': {
                'balance': currentApiBalance,
                'monthly_income': 5000000.0,
              },
              'recent_courses': courseStore,
            },
          });
        }
        if (method == 'GET' && path.endsWith('/categories')) {
          return _jsonResponse({
            'success': true,
            'data': [
              {'id': 1, 'name': 'Web', 'slug': 'web'},
              {'id': 2, 'name': 'Mobile', 'slug': 'mobile'},
            ],
          });
        }
        if (method == 'GET' && path.endsWith('/courses')) {
          return _jsonResponse({'success': true, 'data': courseStore});
        }
        if (method == 'POST' && path.endsWith('/courses')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final created = {
            'id': 12,
            'category_id': body['category_id'] ?? 1,
            'code': 'API-102',
            'title': body['title'],
            'description': body['description'] ?? '',
            'price': body['price'] ?? 199000,
            'status': body['status'] ?? 'active',
            'rating_avg': 5.0,
            'enrollments_count': 0,
            'modules': [],
            'category': {'id': 2, 'name': 'Mobile', 'slug': 'mobile'},
          };
          courseStore.insert(0, created);
          return _jsonResponse({'success': true, 'data': created}, 201);
        }
        if (method == 'POST' && path.endsWith('/courses/11/modules')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          return _jsonResponse(
            {
              'success': true,
              'data': {
                'id': 202,
                'course_id': 11,
                'title': body['title'],
                'type': body['type'],
                'duration_label': body['duration_label'],
                'sort_order': 2,
              },
            },
            201,
          );
        }
        if (method == 'GET' && path.endsWith('/schedules')) {
          return _jsonResponse({
            'success': true,
            'data': [
              {
                'id': 31,
                'course_id': 11,
                'title': 'Kuliah Microservices',
                'day_of_week': 'Senin',
                'start_time': '08:00:00',
                'end_time': '10:30:00',
                'room': 'Lab API 1',
                'is_offline': true,
                'course': {'id': 11, 'title': 'Arsitektur Microservices'},
              }
            ],
          });
        }
        if (method == 'GET' && path.endsWith('/wallet')) {
          return _jsonResponse({
            'success': true,
            'data': {
              'wallet': {
                'balance': currentApiBalance,
                'monthly_income': 5000000.0,
              },
              'bank_accounts': [
                {
                  'id': 88,
                  'bank_name': 'Bank Negara Indonesia (BNI)',
                  'account_number': '0099887766',
                  'account_holder': 'Dr. Ananda API',
                  'account_type': 'bank',
                  'is_primary': true,
                }
              ],
            },
          });
        }
        if (method == 'GET' && path.endsWith('/transactions')) {
          return _jsonResponse({'success': true, 'data': txStore});
        }
        if (method == 'POST' && path.endsWith('/wallet/withdraw')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final amt = (body['amount'] as num).toDouble();
          currentApiBalance -= amt;
          final newTx = {
            'id': 502,
            'order_code': 'EDV-WD-NEW',
            'type': 'withdrawal',
            'amount': amt,
            'status': 'pending',
            'description': 'Penarikan ke BNI',
            'created_at': '2026-12-18T11:00:00Z',
          };
          txStore.insert(0, newTx);
          return _jsonResponse(
            {
              'success': true,
              'data': {
                'wallet': {'balance': currentApiBalance, 'monthly_income': 5000000.0},
                'transaction': newTx,
              },
            },
            201,
          );
        }
        if (method == 'GET' && path.endsWith('/notifications')) {
          return _jsonResponse({
            'success': true,
            'data': {
              'unread_count': 1,
              'notifications': [
                {
                  'id': 901,
                  'title': 'Notifikasi Baru dari Server',
                  'body': 'Mahasiswa baru bergabung ke kelas Anda.',
                  'category': 'course',
                  'is_read': false,
                  'sent_at': '2026-12-18T09:00:00Z',
                }
              ],
            },
          });
        }
        if (method == 'GET' && path.endsWith('/messages/conversations')) {
          return _jsonResponse({
            'success': true,
            'data': [
              {
                'peer': {'id': 10, 'name': 'Rizky Siswa', 'nip': '220108'},
                'last_message': {
                  'id': 701,
                  'body': 'Selamat sore Bu Ananda',
                  'course': {'id': 11, 'title': 'Arsitektur Microservices'},
                  'created_at': '2026-12-18T08:00:00Z',
                },
                'unread_count': 1,
              }
            ],
          });
        }
        if (method == 'GET' && path.endsWith('/enrollments')) {
          return _jsonResponse({
            'success': true,
            'data': [
              {
                'id': 401,
                'course_id': 11,
                'student_id': 10,
                'progress_percent': 80,
                'completed_modules': 1,
                'status': 'active',
                'student': {'id': 10, 'name': 'Rizky Siswa', 'email': 'rizky@eduvia.id'},
              }
            ],
          });
        }
        if (method == 'GET' && path.endsWith('/discussions')) {
          return _jsonResponse({'success': true, 'data': []});
        }
        if (method == 'PUT' && path.endsWith('/auth/profile')) {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          return _jsonResponse({
            'success': true,
            'data': {
              'id': 2,
              'name': body['name'],
              'email': 'ananda.api@eduvia.id',
              'bio': body['bio'],
              'role': {'name': 'instructor'},
              'wallet': {'balance': currentApiBalance, 'monthly_income': 5000000.0},
            },
          });
        }

        return _jsonResponse({'success': true, 'data': []});
      }),
    );

    await AppState.instance.bootstrapAuthenticatedData();

    expect(AppState.instance.courses.length, 1);
    expect(AppState.instance.courses.first.title, 'Arsitektur Microservices');
    expect(AppState.instance.courses.first.backendId, 11);
    expect(AppState.instance.currentBalance, 3200000.0);
    expect(AppState.instance.bankAccounts.first['bank_name'], 'Bank Negara Indonesia (BNI)');
    expect(AppState.instance.notificationItems.length, 1);
    expect(ClassroomRepository.instance.classrooms.length, 1);
    expect(ClassroomRepository.instance.classrooms.first.name, 'Arsitektur Microservices');

    // Test Create Course via API
    final createdCourse = await AppState.instance.createCourseOnApi(
      title: 'Laravel & Flutter Pro',
      categoryLabel: 'Mobile',
      description: 'Full-Stack Mobile',
      price: 350000,
    );
    expect(createdCourse.backendId, 12);
    expect(AppState.instance.courses.length, 2);

    // Test Add Module via API
    final addedModule = await AppState.instance.addModuleOnApi(
      courseIdOrTitle: '11',
      title: 'Autentikasi Sanctum',
      type: 'video',
      durationLabel: '25 menit • Video HD',
    );
    expect(addedModule.backendId, 202);
    expect(AppState.instance.getCourse('11')?.modules.length, 2);

    // Test Withdraw via API
    await AppState.instance.withdrawOnApi(
      bankAccountId: 88,
      amount: 700000,
    );
    expect(AppState.instance.currentBalance, 2500000.0);
    expect(AppState.instance.withdrawalHistory.length, 1);
    expect(AppState.instance.withdrawalHistory.first.amount, 700000.0);

    // Test Update Profile via API
    await AppState.instance.updateProfileOnApi({
      'name': 'Prof. Ananda Updated',
      'bio': 'Dosen Ahli Flutter',
    });
    expect(AppState.instance.currentUserName, 'Prof. Ananda Updated');
    expect(ClassroomRepository.instance.lecturer.name, 'Prof. Ananda Updated');
  });

  testWidgets(
    'Authenticated Dashboard, Notifications & BankWalletList render API data and mark read',
    timeout: const Timeout(Duration(seconds: 20)),
    (WidgetTester tester) async {
      TokenStorageService.instance.setTokenForTest('sanctum-widget-token');
      AppState.instance.syncAuthenticatedUser({
        'id': 2,
        'name': 'Dr. Ananda API',
        'email': 'ananda.api@eduvia.id',
        'role': {'name': 'instructor'},
      });

      int readCalls = 0;
      ApiClient.instance.setHttpClientForTest(
        MockClient((request) async {
          final path = request.url.path;
          if (request.method == 'GET' && path.endsWith('/dashboard')) {
            return _jsonResponse({
              'success': true,
              'data': {
                'summary': {'total_students': 75, 'total_income': 4500000.0},
                'wallet': {'balance': 2100000.0, 'monthly_income': 4500000.0},
              },
            });
          }
          if (request.method == 'GET' && path.endsWith('/courses')) {
            return _jsonResponse({
              'success': true,
              'data': [
                {
                  'id': 11,
                  'title': 'Arsitektur Microservices',
                  'price': 299000.0,
                  'status': 'active',
                  'rating_avg': 4.9,
                  'enrollments_count': 75,
                  'category': {'id': 2, 'name': 'Mobile', 'slug': 'mobile'},
                }
              ],
            });
          }
          if (request.method == 'GET' && path.endsWith('/notifications')) {
            return _jsonResponse({
              'success': true,
              'data': {
                'unread_count': 1,
                'notifications': [
                  {
                    'id': 901,
                    'title': 'Notifikasi Baru dari Server',
                    'body': 'Terdapat pengumpulan tugas baru.',
                    'category': 'submission',
                    'is_read': false,
                    'sent_at': '2026-12-18T10:00:00Z',
                  }
                ],
              },
            });
          }
          if (request.method == 'PATCH' &&
              path.endsWith('/notifications/901/read')) {
            readCalls++;
            return _jsonResponse(
              {'success': true, 'data': {'id': 901, 'is_read': true}},
            );
          }
          if (request.method == 'GET' && path.endsWith('/wallet')) {
            return _jsonResponse({
              'success': true,
              'data': {
                'wallet': {'balance': 2100000.0, 'monthly_income': 4500000.0},
                'bank_accounts': [
                  {
                    'id': 88,
                    'bank_name': 'Bank Negara Indonesia (BNI)',
                    'account_number': '0099887766',
                    'account_holder': 'Dr. Ananda API',
                    'account_type': 'bank',
                    'is_primary': true,
                  }
                ],
              },
            });
          }
          if (request.method == 'GET' && path.endsWith('/transactions')) {
            return _jsonResponse({'success': true, 'data': []});
          }
          return _jsonResponse({'success': true, 'data': []});
        }),
      );

      await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Dr. Ananda API'), findsOneWidget);
      expect(find.text('Arsitektur Microservices'), findsOneWidget);

      await tester.pumpWidget(const MaterialApp(home: NotificationScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Notifikasi Baru dari Server'), findsOneWidget);
      await tester.tap(find.text('Notifikasi Baru dari Server'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(readCalls, 1);

      await tester.pumpWidget(const MaterialApp(home: BankWalletListScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Bank Negara Indonesia (BNI)'), findsOneWidget);
      expect(find.text('0099887766'), findsOneWidget);
    },
  );

  test(
    'CourseApiService and LearningApiService execute schedules, grading, certificate, discussions & messages',
    () async {
      TokenStorageService.instance.setTokenForTest('sanctum-learning-token');

      String? gradedMethod;
      int? gradedScore;
      String? solvedAnswer;
      String? sentChatBody;

      ApiClient.instance.setHttpClientForTest(
        MockClient((request) async {
          final path = request.url.path;
          final method = request.method;

          if (method == 'POST' && path.endsWith('/schedules')) {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            return _jsonResponse(
              {
                'success': true,
                'data': {
                  'id': 91,
                  'course_id': body['course_id'],
                  'title': body['title'],
                  'day_of_week': body['day_of_week'],
                },
              },
              201,
            );
          }
          if (method == 'POST' && path.endsWith('/enrollments/401/certificate')) {
            return _jsonResponse({
              'success': true,
              'data': {
                'id': 401,
                'status': 'completed',
                'progress_percent': 100,
                'certificate_code': 'EDUVIA-CERT-2026-0401-ABCD',
              },
            });
          }
          if (method == 'POST' && path.endsWith('/submissions/77/grade')) {
            gradedMethod = method;
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            gradedScore = body['grade'] as int?;
            return _jsonResponse({
              'success': true,
              'data': {
                'id': 77,
                'grade': gradedScore,
                'is_graded': true,
              },
            });
          }
          if (method == 'PATCH' && path.endsWith('/discussions/55/solve')) {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            solvedAnswer = body['official_answer']?.toString();
            return _jsonResponse({
              'success': true,
              'data': {
                'id': 55,
                'is_answered': true,
                'official_answer': solvedAnswer,
              },
            });
          }
          if (method == 'POST' && path.endsWith('/messages')) {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            sentChatBody = body['body']?.toString();
            return _jsonResponse(
              {
                'success': true,
                'data': {
                  'id': 888,
                  'receiver_id': body['receiver_id'],
                  'body': sentChatBody,
                },
              },
              201,
            );
          }
          return _jsonResponse({'success': true, 'data': {}});
        }),
      );

      final schedule = await CourseApiService.instance.createSchedule({
        'course_id': 11,
        'title': 'Kuliah Pengayaan',
        'day_of_week': 'Kamis',
        'start_time': '09:00',
        'end_time': '11:00',
      });
      expect(schedule['id'], 91);

      final cert = await LearningApiService.instance.issueCertificate(401);
      expect(cert['certificate_code'], 'EDUVIA-CERT-2026-0401-ABCD');

      final graded = await LearningApiService.instance.gradeSubmission(
        77,
        grade: 94,
        feedback: 'Sangat baik',
      );
      expect(gradedMethod, 'POST');
      expect(gradedScore, 94);
      expect(graded['is_graded'], isTrue);

      final solved = await LearningApiService.instance.solveDiscussion(
        55,
        'Gunakan Display Flex pada parent element.',
      );
      expect(solved['is_answered'], isTrue);
      expect(solvedAnswer, 'Gunakan Display Flex pada parent element.');

      final chat = await LearningApiService.instance.sendMessage(
        receiverId: 10,
        courseId: 11,
        body: 'Silakan cek feedback tugas terbaru ya.',
      );
      expect(chat['id'], 888);
      expect(sentChatBody, 'Silakan cek feedback tugas terbaru ya.');
    },
  );
}
