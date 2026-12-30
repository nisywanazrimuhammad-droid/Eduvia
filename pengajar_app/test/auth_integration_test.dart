import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/core/state/app_state.dart';
import 'package:flutter_app/features/auth/screens/login_screen.dart';
import 'package:flutter_app/features/auth/screens/register_screen.dart';

void main() {
  testWidgets('LoginScreen renders Google Sign-In button and validates email/password',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(),
      ),
    );

    expect(find.text('Masuk dengan Google'), findsOneWidget);

    await tester.tap(find.text('Masuk ke Dashboard'));
    await tester.pump();
    expect(find.text('Harap masukkan alamat email yang valid.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'pengajar@eduvia.id');
    await tester.enterText(find.byType(TextFormField).last, '123');
    await tester.tap(find.text('Masuk ke Dashboard'));
    await tester.pump();
    expect(find.text('Harap masukkan password minimal 6 karakter.'), findsOneWidget);
  });

  testWidgets('RegisterScreen renders Google button and validates required fields',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: RegisterScreen(),
      ),
    );

    expect(find.text('Daftar dengan Google'), findsOneWidget);

    await tester.tap(find.text('Daftar Akun Pengajar'));
    await tester.pump();
    expect(find.text('Harap masukkan nama lengkap pengajar.'), findsOneWidget);
  });

  test('AppState syncAuthenticatedUser updates user and wallet state cleanly', () {
    final state = AppState.instance;
    state.reset();

    state.syncAuthenticatedUser(
      {
        'id': 7,
        'name': 'Pak Hendra Gunawan',
        'email': 'hendra@eduvia.id',
        'bio': 'Dosen Basis Data',
        'role': {'name': 'instructor'},
      },
      walletData: {'balance': '3500000.00'},
    );

    expect(state.isAuthenticated, isTrue);
    expect(state.currentUserId, 7);
    expect(state.currentUserName, 'Pak Hendra Gunawan');
    expect(state.currentUserEmail, 'hendra@eduvia.id');
    expect(state.currentUserBio, 'Dosen Basis Data');
    expect(state.currentUserRole, 'instructor');
    expect(state.currentBalance, 3500000.0);
    expect(state.userInitials, 'PH');

    state.clearAuthSession();
    expect(state.isAuthenticated, isFalse);
    expect(state.currentUserId, isNull);
    expect(state.userInitials, 'PA');
  });
}
