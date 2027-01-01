import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/screens/splash_screen.dart';
import 'package:flutter_app/screens/onboarding_screen.dart';
import 'package:flutter_app/screens/login_screen.dart';
import 'package:flutter_app/screens/register_screen.dart';
import 'package:flutter_app/screens/home_screen.dart';
import 'package:flutter_app/screens/notification_screen.dart';
import 'package:flutter_app/screens/explore_catalog_screen.dart';
import 'package:flutter_app/screens/main_navigation_screen.dart';
import 'package:flutter_app/screens/profile_screen.dart';
import 'package:flutter_app/screens/my_courses_screen.dart';
import 'package:flutter_app/screens/course_videos_screen.dart';
import 'package:flutter_app/screens/course_detail_screen.dart';
import 'package:flutter_app/screens/cart_screen.dart';
import 'package:flutter_app/screens/checkout_screen.dart';
import 'package:flutter_app/screens/payment_success_screen.dart';
import 'package:flutter_app/models/course_model.dart';
import 'package:flutter_app/screens/midtrans_snap_webview_screen.dart';
import 'package:flutter_app/screens/student_video_player_screen.dart';
import 'package:flutter_app/services/app_service.dart';
import 'package:flutter_app/services/student_api_service.dart';
import 'package:flutter_app/services/user_session.dart';
import 'package:flutter_app/utils/youtube_url_helper.dart';
import 'package:flutter_app/main.dart';

void main() {
  testWidgets('SplashScreen renders all 4 transition stages accurately', (
    WidgetTester tester,
  ) async {
    bool gotStartedPressed = false;

    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: SplashScreen(
          autoAnimate: true,
          onGetStarted: () {
            gotStartedPressed = true;
          },
        ),
      ),
    );

    // Stage 1
    expect(find.text('EDUVIA'), findsOneWidget);
    expect(find.text('Mulai'), findsOneWidget);

    final logoOpacityFinder = find.byType(AnimatedOpacity);
    expect(logoOpacityFinder, findsNWidgets(2));

    AnimatedOpacity logoOpacity = tester.widget(logoOpacityFinder.first);
    expect(logoOpacity.opacity, 0.0);

    AnimatedOpacity buttonOpacity = tester.widget(logoOpacityFinder.last);
    expect(buttonOpacity.opacity, 0.0);

    // Stage 2
    await tester.pump(const Duration(milliseconds: 850));
    await tester.pump(const Duration(milliseconds: 100));

    logoOpacity = tester.widget(logoOpacityFinder.first);
    expect(logoOpacity.opacity, 0.0);

    // Stage 3
    await tester.pump(const Duration(milliseconds: 850));
    await tester.pump(const Duration(milliseconds: 100));

    logoOpacity = tester.widget(logoOpacityFinder.first);
    expect(logoOpacity.opacity, 1.0);

    // Stage 4
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump(const Duration(milliseconds: 900));

    logoOpacity = tester.widget(logoOpacityFinder.first);
    expect(logoOpacity.opacity, 1.0);
    buttonOpacity = tester.widget(logoOpacityFinder.last);
    expect(buttonOpacity.opacity, 1.0);

    // Tap Mulai
    await tester.tap(find.text('Mulai'));
    await tester.pump();
    expect(gotStartedPressed, isTrue);
  });

  testWidgets('EduviaLogoFallback renders custom vector illustration without crashing', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: EduviaLogoFallback(width: 110, height: 94),
          ),
        ),
      ),
    );

    expect(find.byType(EduviaLogoFallback), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('OnboardingScreen slides through 3 pages with NEXT and navigates to LoginScreen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: OnboardingScreen(),
      ),
    );

    expect(find.text('SKIP'), findsOneWidget);
    expect(find.text('NEXT'), findsOneWidget);
    expect(find.text('Belajar SI Mudah'), findsOneWidget);

    await tester.tap(find.widgetWithText(InkWell, 'NEXT'));
    await tester.pumpAndSettle();

    expect(find.text('Kuasai Skill Praktis'), findsOneWidget);

    await tester.tap(find.widgetWithText(InkWell, 'NEXT'));
    await tester.pumpAndSettle();

    expect(find.text('Raih Karir Impian'), findsOneWidget);

    await tester.tap(find.widgetWithText(InkWell, 'NEXT'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('LoginScreen shows Frame 5 warning dialog when empty, and dismisses with Oke', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LoginScreen(),
      ),
    );

    await tester.tap(find.widgetWithText(InkWell, 'Masuk'));
    await tester.pumpAndSettle();

    expect(
      find.text('Harap Klik Colom Email\nDan Kata Sendi Untuk\nLogin Akun Anda'),
      findsOneWidget,
    );
    expect(find.text('Oke'), findsOneWidget);

    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    expect(
      find.text('Harap Klik Colom Email\nDan Kata Sendi Untuk\nLogin Akun Anda'),
      findsNothing,
    );
  });

  testWidgets('RegisterScreen validates inputs and shows Frame 3 success dialog on valid data', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // 1. Test empty fields validation
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RegisterScreen(key: ValueKey('reg-empty')),
      ),
    );

    await tester.tap(find.widgetWithText(InkWell, 'Daftar'));
    await tester.pumpAndSettle();

    expect(
      find.text('Harap lengkapi semua data pendaftaran terlebih dahulu'),
      findsOneWidget,
    );
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    // 2. Test valid registration
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RegisterScreen(
          key: ValueKey('reg-valid'),
          initialNama: 'Budi Santoso',
          initialNim: '12345678',
          initialFakultas: 'Ilmu Komputer',
          initialJurusan: 'Sistem Informasi',
          initialEmail: 'tes12@gmail.com',
          initialPassword: 'password123',
          initialConfirmPassword: 'password123',
        ),
      ),
    );

    await tester.tap(find.widgetWithText(InkWell, 'Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Pendaftaran sukses'), findsOneWidget);
    expect(find.text('oke'), findsOneWidget);

    await tester.tap(find.text('oke'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('HomeScreen renders accurately and opens NotificationScreen from bell icon', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: HomeScreen(),
      ),
    );

    expect(find.text('Eduvia'), findsOneWidget);
    expect(find.text('Selamat Datang'), findsOneWidget);
    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Programming'), findsOneWidget);
    expect(find.text('Design'), findsOneWidget);
    expect(find.text('Basis Data'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Lainnya'), findsOneWidget);
    expect(find.text('Upgrade Skill Kamu'), findsOneWidget);
    expect(find.text('Kelas Populer'), findsOneWidget);
    expect(find.text('Pemrograman Mobile'), findsOneWidget);

    // Tap bell icon to open NotificationScreen
    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationScreen), findsOneWidget);
    expect(find.text('Notifikasi'), findsOneWidget);
    expect(
      find.text(
        'Kamu belum memiliki notifikasi.\nYuk, mulai belajar dan temukan\nkursus yang sesuai dengan\nminatmu!',
      ),
      findsOneWidget,
    );
  });

  testWidgets('ExploreCatalogScreen filters categories, handles Lainnya, and shows dialog for non-programming', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(500, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // 1. Test Frame 6: Kategori "Lainnya" menampilkan empty state
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ExploreCatalogScreen(initialCategory: 'Lainnya'),
      ),
    );

    expect(find.text('Eksplorasi Katalog'), findsOneWidget);
    expect(find.text('Produk Kategori Ini\nBelum Tersedia'), findsOneWidget);
    expect(find.byIcon(Icons.menu_book_outlined), findsOneWidget);

    // 2. Test Frame 7: Kategori non-programming memunculkan Dialog ketersediaan
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ExploreCatalogScreen(initialCategory: 'Design'),
      ),
    );

    expect(find.text('Belajar Desain UI / UX'), findsOneWidget);

    // Tap Design course -> Frame 7 Unavailable Dialog
    await tester.tap(find.text('Belajar Desain UI / UX'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Halaman Ini Belum\nTersedia Silakan Pilih\nYang Lainnya Selain\nKategori programming',
      ),
      findsOneWidget,
    );

    // Tap "Oke" in dialog
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Halaman Ini Belum\nTersedia Silakan Pilih\nYang Lainnya Selain\nKategori programming',
      ),
      findsNothing,
    );
  });

  testWidgets('MainNavigationScreen switches tabs and connects Beranda category click to Explore tab', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: MainNavigationScreen(),
      ),
    );

    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Explore'), findsWidgets);
    expect(find.text('Kursus Saya'), findsWidgets);
    expect(find.text('Profile'), findsWidgets);

    // Tap "Programming" category in Beranda -> should switch to Explore tab with Programming active
    await tester.tap(find.text('Programming'));
    await tester.pumpAndSettle();

    expect(find.text('Eksplorasi Katalog'), findsOneWidget);
    expect(find.text('Pemrograman Web'), findsOneWidget);
  });

  testWidgets('ProfileScreen renders Frame 1 and handles Notifikasi switch toggle', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    UserSession.instance.reset();

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ProfileScreen(),
      ),
    );

    // Frame 1 check (Default Session)
    expect(find.text('Profil Saya'), findsOneWidget);
    expect(find.text('E'), findsOneWidget);
    expect(find.text('Eduvia'), findsOneWidget);
    expect(find.text('Eduvia.@email.com'), findsOneWidget);
    expect(find.text('-'), findsOneWidget);
    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.text('Perbarui kata sandi'), findsOneWidget);
    expect(find.text('Keluar'), findsOneWidget);

    // Toggle switch
    final switchFinder = find.byType(Switch);
    expect(switchFinder, findsOneWidget);
    final Switch initialSwitch = tester.widget(switchFinder);
    expect(initialSwitch.value, isTrue);

    await tester.tap(switchFinder);
    await tester.pumpAndSettle();

    final Switch updatedSwitch = tester.widget(switchFinder);
    expect(updatedSwitch.value, isFalse);
  });

  testWidgets('ProfileScreen password dialog workflow (Frame 2, 3, 4) and Keluar button', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ProfileScreen(),
      ),
    );

    // 1. Open Frame 2 dialog
    await tester.tap(find.text('Perbarui kata sandi'));
    await tester.pumpAndSettle();

    expect(find.text('Masukkan sandi lama'), findsOneWidget);
    expect(find.text('Masukkan sandi Baru'), findsOneWidget);
    expect(find.text('Oke'), findsOneWidget);

    // In Frame 2, both inputs empty, button is disabled
    final okeButtonFinder = find.widgetWithText(ElevatedButton, 'Oke');
    ElevatedButton okeButton = tester.widget(okeButtonFinder);
    expect(okeButton.onPressed, isNull);

    // 2. Fill in password fields -> Frame 3
    final textFields = find.byType(TextField);
    expect(textFields, findsNWidgets(2));

    await tester.enterText(textFields.first, 'oldpassword123');
    await tester.pumpAndSettle();

    // Still disabled with only 1 field filled
    okeButton = tester.widget(okeButtonFinder);
    expect(okeButton.onPressed, isNull);

    await tester.enterText(textFields.last, 'newpassword456');
    await tester.pumpAndSettle();

    // Now enabled
    okeButton = tester.widget(okeButtonFinder);
    expect(okeButton.onPressed, isNotNull);

    // 3. Tap Oke -> Frame 4 success dialog
    await tester.tap(okeButtonFinder);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Kata Sandi Sukses\nDiperbaruhi harap Login\nakun anda kembali',
      ),
      findsOneWidget,
    );

    // 4. Tap Oke on success dialog -> navigates to LoginScreen
    await tester.tap(find.widgetWithText(ElevatedButton, 'Oke'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Masuk'), findsWidgets);
  });

  testWidgets('ProfileScreen Keluar button navigates to LoginScreen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ProfileScreen(),
      ),
    );

    // Tap "Keluar" button
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Masuk'), findsWidgets);
  });

  testWidgets('MainNavigationScreen profile tab and back to home button integration', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: MainNavigationScreen(),
      ),
    );

    // Initially on Beranda
    expect(find.text('Selamat Datang'), findsOneWidget);

    // Tap Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Profil Saya'), findsOneWidget);

    // Tap back arrow in Profile screen -> returns to Beranda
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang'), findsOneWidget);
  });

  testWidgets('MyCoursesScreen renders Frame 1 (3 courses with Mulai button) and opens CourseVideosScreen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    AppService.instance.reset();

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: MyCoursesScreen(),
      ),
    );

    // Initial empty state check
    expect(
      find.text(
        'Belum Ada Kursus yang Dibeli.\nSilakan beli kursus terlebih dahulu di Beranda atau Katalog.',
      ),
      findsOneWidget,
    );

    // Seed 3 purchased courses
    AppService.instance.myPurchasedCourses.addAll([
      Course.allCourses[0],
      Course.allCourses[1],
      Course.allCourses[2],
    ]);
    AppService.instance.notifyListeners();
    await tester.pumpAndSettle();

    // Frame 1 check
    expect(find.text('Kursus Saya'), findsOneWidget);
    expect(find.text('Pemrograman Mobile'), findsOneWidget);
    expect(find.text('Oleh Buk Ananda'), findsOneWidget);
    expect(find.text('Pemrograman Web'), findsOneWidget);
    expect(find.text('Oleh Pak Ikhwan'), findsOneWidget);
    expect(find.text('Pemrograman Python'), findsOneWidget);
    expect(find.text('Oleh Buk Annisa'), findsOneWidget);
    expect(find.text('Mulai'), findsNWidgets(3));
    expect(find.byIcon(Icons.delete_outline), findsNWidgets(3));

    // Tap "Mulai" on first course (Pemrograman Mobile) -> opens CourseVideosScreen (Frame 2)
    await tester.tap(find.text('Mulai').first);
    await tester.pumpAndSettle();

    expect(find.byType(CourseVideosScreen), findsOneWidget);
    expect(find.text('Pemrograman Mobile'), findsNWidgets(3));
    expect(find.text('Oleh Buk Ananda'), findsNWidgets(3));
  });

  testWidgets('CourseVideosScreen renders Frame 2, 3, 4 and triggers Developing Dialog (Frame 5, 6, 7)', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // 1. Test Frame 2 (Mobile) & Frame 5 (Dialog)
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CourseVideosScreen(
          course: MyCourseItem.defaultCourses[0],
        ),
      ),
    );

    expect(find.descendant(of: find.byType(AppBar), matching: find.text('Kursus Saya')), findsOneWidget);
    expect(find.text('Pemograman Mobile'), findsNWidgets(3));
    expect(find.byIcon(Icons.play_arrow_rounded), findsNWidgets(3));

    // Tap play button -> triggers Dialog Frame 5
    await tester.tap(find.byIcon(Icons.play_arrow_rounded).first);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Fitur sedang dalam Tahap\nPengembangan Terima\nKasih',
      ),
      findsOneWidget,
    );
    expect(find.text('Oke'), findsOneWidget);

    // Tap "Oke" to dismiss dialog
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Fitur sedang dalam Tahap\nPengembangan Terima\nKasih',
      ),
      findsNothing,
    );

    // 2. Test Frame 3 (Web) & Frame 6 (Dialog)
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CourseVideosScreen(
          course: MyCourseItem.defaultCourses[1],
        ),
      ),
    );

    expect(find.text('Pemograman Web'), findsNWidgets(3));
    expect(find.text('Oleh Pak Ikhwan'), findsNWidgets(3));

    // Tap card -> triggers Dialog Frame 6
    await tester.tap(find.text('Pemograman Web').first);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Fitur sedang dalam Tahap\nPengembangan Terima\nKasih',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    // 3. Test Frame 4 (Python) & Frame 7 (Dialog)
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CourseVideosScreen(
          course: MyCourseItem.defaultCourses[2],
        ),
      ),
    );

    expect(find.text('Pemrograman Python'), findsNWidgets(3));
    expect(find.text('Oleh Buk Annisa Karima'), findsNWidgets(3));

    // Tap play button -> triggers Dialog Frame 7
    await tester.tap(find.byIcon(Icons.play_arrow_rounded).last);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Fitur sedang dalam Tahap\nPengembangan Terima\nKasih',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();
  });

  testWidgets('MainNavigationScreen Kursus Saya tab and back button integration', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    AppService.instance.reset();
    AppService.instance.myPurchasedCourses.add(Course.allCourses[0]);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: MainNavigationScreen(),
      ),
    );

    // Initially on Beranda
    expect(find.text('Selamat Datang'), findsOneWidget);

    // Tap "Kursus Saya" tab (tab index 2)
    await tester.tap(find.text('Kursus Saya'));
    await tester.pumpAndSettle();

    expect(find.byType(MyCoursesScreen), findsOneWidget);
    expect(find.text('Pemrograman Mobile'), findsOneWidget);

    // Tap back arrow in MyCoursesScreen -> returns to Beranda (tab 0)
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang'), findsOneWidget);
  });

  testWidgets('CourseDetailScreen renders Detail Produk 1 (Mobile) and triggers both dialogs (Frame 2 & 3)', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CourseDetailScreen(),
      ),
    );

    // Frame 1 check
    expect(find.text('Detail Kursus'), findsOneWidget);
    expect(find.text('Programming'), findsOneWidget);
    expect(find.text('Update 20 oktober'), findsOneWidget);
    expect(find.text('Pemrograman Mobile'), findsWidgets);
    expect(
      find.text(
        'Kuasai pembuatan aplikasi Android & iOS dari nol menggunakan Flutter dan Dart. Pelajari widget, state management Provider/Bloc, REST API, hingga publikasi ke Play Store.',
      ),
      findsOneWidget,
    );
    expect(find.text('4.5 '), findsOneWidget);
    expect(find.text('(1000k)'), findsOneWidget);
    expect(find.text('200 Siswa'), findsOneWidget);
    expect(find.text('Deskripsi'), findsOneWidget);
    expect(find.text('Rp. 199.000'), findsOneWidget);
    expect(find.text('Rp. 219.000'), findsOneWidget);
    expect(find.text('Beli Kursus'), findsOneWidget);
    expect(find.byIcon(Icons.shopping_cart_outlined), findsNWidgets(2));
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);

    // 1. Test Frame 3 Dialog: Tap Play Button -> "Vedio Berhasil di Putar"
    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Vedio Berhasil di Putar'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.text('Oke'), findsOneWidget);

    // Dismiss Frame 3 Dialog
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    expect(find.text('Vedio Berhasil di Putar'), findsNothing);

    // 2. Test Frame 2 Dialog: Tap Cart Icon in Purchase Bar -> "Dimasukkan ke Keranjang"
    await tester.tap(find.byIcon(Icons.shopping_cart_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Dimasukkan ke Keranjang'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.text('Oke'), findsOneWidget);

    // Dismiss Frame 2 Dialog
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    expect(find.text('Dimasukkan ke Keranjang'), findsNothing);
  });

  testWidgets('CourseDetailScreen renders Detail Produk 3 & 4 (Laravel) with correct data', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CourseDetailScreen(
          course: Course.allCourses[1], // Pemrograman Web / Laravel
        ),
      ),
    );

    // Frame 4 check (Detail Produk 3)
    expect(find.text('Detail Kursus'), findsOneWidget);
    expect(find.text('Pemrograman Laravel'), findsOneWidget);
    expect(find.text('800 Siswa'), findsOneWidget);
    expect(find.text('Rp. 99.000'), findsOneWidget);
    expect(
      find.text(
        'Kuasai pembuatan aplikasi web modern dari nol menggunakan Laravel dan PHP. Pelajari routing, MVC, Blade templating, database MySQL, Eloquent ORM, autentikasi, hingga integrasi REST API untuk membangun aplikasi web yang dinamis, aman, dan terstruktur.',
      ),
      findsWidgets,
    );

    // Tap play button -> "Vedio Berhasil di Putar"
    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Vedio Berhasil di Putar'), findsOneWidget);

    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    // Tap cart icon -> "Dimasukkan ke Keranjang"
    await tester.tap(find.byIcon(Icons.shopping_cart_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Dimasukkan ke Keranjang'), findsOneWidget);

    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();
  });

  testWidgets('HomeScreen card click opens CourseDetailScreen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: HomeScreen(),
      ),
    );

    // Tap Pemrograman Mobile card in Kelas Populer
    await tester.tap(find.text('Pemrograman Mobile'));
    await tester.pumpAndSettle();

    expect(find.byType(CourseDetailScreen), findsOneWidget);
    expect(find.text('Detail Kursus'), findsOneWidget);
    expect(find.text('200 Siswa'), findsOneWidget);
  });

  testWidgets('ExploreCatalogScreen card click opens CourseDetailScreen for programming course', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(500, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ExploreCatalogScreen(initialCategory: 'Programming'),
      ),
    );

    // Tap Pemrograman Web in Programming catalog
    await tester.tap(find.text('Pemrograman Web'));
    await tester.pumpAndSettle();

    expect(find.byType(CourseDetailScreen), findsOneWidget);
    expect(find.text('Detail Kursus'), findsOneWidget);
    expect(find.text('Pemrograman Laravel'), findsOneWidget);
    expect(find.text('800 Siswa'), findsOneWidget);
  });

  testWidgets('CourseDetailScreen renders Detail Produk 5 & 6 (Python) with correct data and dialogs', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CourseDetailScreen(
          course: Course.allCourses[2], // Pemrograman Python
        ),
      ),
    );

    // Frame Detail Produk 5 checks
    expect(find.text('Detail Kursus'), findsOneWidget);
    expect(find.text('Pemrograman Python'), findsOneWidget);
    expect(find.text('800 Siswa'), findsOneWidget);
    expect(find.text('Rp. 99.000'), findsOneWidget);
    expect(
      find.text(
        'Kuasai pemrograman Pelajari sintaks dasar, variabel, percabangan, perulangan, fungsi, struktur data, pemrograman berorientasi objek (OOP), hingga pengolahan data dan integrasi API untuk membangun program yang efisien, fleksibel, dan siap dikembangkan ke berbagai kebutuhan teknologi.',
      ),
      findsWidgets,
    );

    // 1. Test Detail Produk 6 (Cart Dialog): Tap Cart Icon -> "Dimasukkan ke Keranjang"
    await tester.tap(find.byIcon(Icons.shopping_cart_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Dimasukkan ke Keranjang'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.text('Oke'), findsOneWidget);

    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    expect(find.text('Dimasukkan ke Keranjang'), findsNothing);

    // 2. Test Video Dialog on Python: Tap Play Button -> "Vedio Berhasil di Putar"
    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Vedio Berhasil di Putar'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(find.text('Oke'), findsOneWidget);

    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    expect(find.text('Vedio Berhasil di Putar'), findsNothing);
  });

  testWidgets('CartScreen renders all 5 items, switches selection (Frame 1-5), and updates total', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    AppService.instance.reset();
    AppService.instance.cartItems.addAll([
      Course.allCourses[0], // Pemrograman Mobile
      Course.allCourses[1], // Pemrograman Web
      Course.allCourses[2], // Pemrograman Python
      Course.allCourses[10], // Bahasa Inggris 2
      Course.allCourses[3], // Belajar Desain UI / UX
    ]);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CartScreen(initialSelectedIndex: 0),
      ),
    );

    // Frame 1 check
    expect(find.text('Keranjang'), findsOneWidget);
    expect(find.byIcon(Icons.delete), findsOneWidget);
    expect(find.text('Pemrograman Mobile'), findsOneWidget);
    expect(find.text('Pemrograman Web'), findsOneWidget);
    expect(find.text('Pemrograman Python'), findsOneWidget);
    expect(find.text('Bahasa Inggris 2'), findsOneWidget);
    expect(find.text('Belajar Desain UI / UX'), findsOneWidget);
    expect(find.text('Total Pembayaran'), findsOneWidget);
    expect(find.text('Rp. 199.000'), findsWidgets);
    expect(find.text('Bayar dan mulai\nbelajar'), findsOneWidget);

    // Switch selection to Card 2: Pemrograman Web (Frame 2)
    await tester.tap(find.text('Pemrograman Web'));
    await tester.pumpAndSettle();

    expect(find.text('Rp. 199.000'), findsWidgets);

    // Switch selection to Card 3: Pemrograman Python (Frame 3)
    await tester.tap(find.text('Pemrograman Python'));
    await tester.pumpAndSettle();

    expect(find.text('Rp. 199.000'), findsWidgets);

    // Switch selection to Card 4: Bahasa Inggris 2 (Frame 4)
    await tester.tap(find.text('Bahasa Inggris 2'));
    await tester.pumpAndSettle();

    expect(find.text('Rp. 199.000'), findsWidgets);

    // Switch selection to Card 5: Belajar Desain UI / UX (Frame 5)
    await tester.tap(find.text('Belajar Desain UI / UX'));
    await tester.pumpAndSettle();

    expect(find.text('Rp. 199.000'), findsWidgets);

    // Tap trash icon in AppBar -> opens Confirmation Dialog ("Yaa" & "Tidak")
    await tester.tap(find.byIcon(Icons.delete));
    await tester.pumpAndSettle();

    expect(
      find.text('Apakah Anda Yakin Ingin\nMembersihkan Keranjang\nAnda ?'),
      findsOneWidget,
    );
    expect(find.text('Yaa'), findsOneWidget);
    expect(find.text('Tidak'), findsOneWidget);

    // Tap "Yaa" -> opens second Dialog ("Keranjang Anda Berhasil Dibersihkan")
    await tester.tap(find.text('Yaa'));
    await tester.pumpAndSettle();

    expect(find.text('Keranjang Anda Berhasil\nDibersihkan'), findsOneWidget);
    expect(find.text('Oke'), findsOneWidget);

    // Tap "Oke" -> cart is now empty, showing empty state
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    expect(find.text('Rp. 0'), findsOneWidget);
    expect(
      find.text('Tidak Ada Produk Yang\nDitambahkan\nKekeranjang Anda'),
      findsOneWidget,
    );
  });

  testWidgets('CartScreen Bayar button navigates to CheckoutScreen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    AppService.instance.reset();
    AppService.instance.cartItems.add(Course.allCourses[0]);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CartScreen(initialSelectedIndex: 0),
      ),
    );

    // Tap "Bayar dan mulai belajar" -> opens CheckoutScreen
    await tester.tap(find.text('Bayar dan mulai\nbelajar'));
    await tester.pumpAndSettle();

    expect(find.byType(CheckoutScreen), findsOneWidget);
    expect(find.text('Check out'), findsOneWidget);
  });

  testWidgets('HomeScreen cart icon in top right opens CartScreen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: HomeScreen(),
      ),
    );

    // Tap shopping cart icon in top right
    await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(CartScreen), findsOneWidget);
    expect(find.text('Keranjang'), findsOneWidget);
  });

  testWidgets('CourseDetailScreen cart icon in AppBar opens CartScreen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CourseDetailScreen(),
      ),
    );

    // Tap cart icon in AppBar (first shopping cart icon)
    final cartIconFinder = find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(Icons.shopping_cart_outlined),
    );
    expect(cartIconFinder, findsOneWidget);

    await tester.tap(cartIconFinder);
    await tester.pumpAndSettle();

    expect(find.byType(CartScreen), findsOneWidget);
    expect(find.text('Keranjang'), findsOneWidget);
  });

  testWidgets('CheckoutScreen renders Frame 2 initial state and handles method selection (Frame 3 to 7)', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CheckoutScreen(),
      ),
    );

    // Frame 2 checks
    expect(find.text('Check out'), findsOneWidget);
    expect(find.text('Pemrograman Mobile'), findsOneWidget);
    expect(find.text('Pilih Metode Pembayaran'), findsOneWidget);
    expect(find.text('Bank BCA'), findsOneWidget);
    expect(find.text('Bank Syariah Indonesia (BSI)'), findsOneWidget);
    expect(find.text('Bayar di Tempat COD'), findsOneWidget);
    expect(find.text('QRIS'), findsWidgets);
    expect(find.text('Bank Mandiri'), findsOneWidget);
    expect(find.text('Total Pembayaran'), findsOneWidget);
    expect(find.text('Rp. 199.000'), findsWidgets);

    // 1. Select Method 1: Bank BCA (Frame 3)
    await tester.tap(find.text('Bank BCA'));
    await tester.pumpAndSettle();

    // 2. Select Method 2: BSI (Frame 4)
    await tester.tap(find.text('Bank Syariah Indonesia (BSI)'));
    await tester.pumpAndSettle();

    // 3. Select Method 3: COD (Frame 5)
    await tester.tap(find.text('Bayar di Tempat COD'));
    await tester.pumpAndSettle();

    // 4. Select Method 4: QRIS (Frame 6)
    await tester.tap(find.text('QRIS').first);
    await tester.pumpAndSettle();

    // 5. Select Method 5: Bank Mandiri (Frame 7)
    await tester.tap(find.text('Bank Mandiri'));
    await tester.pumpAndSettle();

    // Tap "Bayar dan mulai belajar" with payment method selected -> navigates to PaymentSuccessScreen
    await tester.tap(find.text('Bayar dan mulai\nbelajar'));
    await tester.pumpAndSettle();

    expect(find.byType(PaymentSuccessScreen), findsOneWidget);
    expect(find.text('Pembayaran Berhasil!'), findsOneWidget);

    // Tap "Lihat kursus saya" on PaymentSuccessScreen -> navigates to MyCoursesScreen tab
    await tester.tap(find.text('Lihat kursus saya'));
    await tester.pumpAndSettle();

    expect(find.byType(MainNavigationScreen), findsOneWidget);
    expect(find.byType(MyCoursesScreen), findsOneWidget);
  });

  testWidgets('CheckoutScreen triggers Frame 1 validation dialog when no method selected', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CheckoutScreen(),
      ),
    );

    // Tap "Bayar dan mulai belajar" without selecting any method -> Frame 1 dialog
    await tester.tap(find.text('Bayar dan mulai\nbelajar'));
    await tester.pumpAndSettle();

    expect(
      find.text('Harap Pilih Metode\nPembayaran Terlebih Dahulu'),
      findsOneWidget,
    );
    expect(find.text('Oke'), findsOneWidget);

    // Dismiss dialog
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    expect(
      find.text('Harap Pilih Metode\nPembayaran Terlebih Dahulu'),
      findsNothing,
    );
  });

  testWidgets('CourseDetailScreen Beli Kursus button opens CheckoutScreen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CourseDetailScreen(),
      ),
    );

    // Tap "Beli Kursus"
    await tester.tap(find.text('Beli Kursus'));
    await tester.pumpAndSettle();

    expect(find.byType(CheckoutScreen), findsOneWidget);
    expect(find.text('Check out'), findsOneWidget);
    expect(find.text('Pemrograman Mobile'), findsOneWidget);
  });

  testWidgets('CartScreen shows warning dialog when no item is selected and pay is tapped', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CartScreen(initialSelectedIndex: null),
      ),
    );

    // Initial state: total is Rp. 0
    expect(find.text('Rp. 0'), findsOneWidget);

    // Tap "Bayar dan mulai belajar" without any selection -> warning dialog
    await tester.tap(find.text('Bayar dan mulai\nbelajar'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Harap Pilih Produk yang\ntersedia dikeranjang Anda\nTerlebih Dahulu untuk\nmelakukan pembayaran',
      ),
      findsOneWidget,
    );
    expect(find.text('Okee'), findsOneWidget);

    // Dismiss dialog
    await tester.tap(find.text('Okee'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Harap Pilih Produk yang\ntersedia dikeranjang Anda\nTerlebih Dahulu untuk\nmelakukan pembayaran',
      ),
      findsNothing,
    );
  });

  testWidgets('PaymentSuccessScreen renders layout and Kembali ke Beranda navigates to Home', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: PaymentSuccessScreen(),
      ),
    );

    expect(find.text('Pembayaran Berhasil!'), findsOneWidget);
    expect(tester.getCenter(find.text('Pembayaran Berhasil!')).dx, closeTo(200.0, 2.0));
    expect(tester.getCenter(find.text('Lihat kursus saya')).dx, closeTo(200.0, 2.0));
    expect(
      find.text(
        'Kamu sudah berhasil membeli\nkursus,nikmati dan\nSelamat belajar!',
      ),
      findsOneWidget,
    );
    expect(find.text('Lihat kursus saya'), findsOneWidget);
    expect(find.text('Kembali ke Beranda'), findsOneWidget);

    // Tap "Kembali ke Beranda" -> navigates to MainNavigation tab 0 (Beranda)
    await tester.tap(find.text('Kembali ke Beranda'));
    await tester.pumpAndSettle();

    expect(find.byType(MainNavigationScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('EduviaApp root initializes with SplashScreen and routes', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const EduviaApp());

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('EDUVIA'), findsOneWidget);

    // Complete splash screen timers to cleanly finish test
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Dynamic Cart Flow: add single course from CourseDetailScreen and see 1 item in CartScreen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    AppService.instance.reset();

    // 1. Open CourseDetailScreen for Pemrograman Python
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CourseDetailScreen(course: Course.allCourses[2]),
      ),
    );

    // Tap cart icon in bottom purchase bar
    await tester.tap(find.byIcon(Icons.shopping_cart_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Dimasukkan ke Keranjang'), findsOneWidget);
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    // Verify AppService cartItems has exactly 1 course
    expect(AppService.instance.cartItems.length, 1);
    expect(AppService.instance.cartItems.first.title, 'Pemrograman Python');

    // 2. Open CartScreen
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CartScreen(),
      ),
    );

    // Only Pemrograman Python is rendered in CartScreen
    expect(find.text('Pemrograman Python'), findsOneWidget);
    expect(find.text('Pemrograman Mobile'), findsNothing);
    expect(find.text('Pemrograman Web'), findsNothing);

    // Tap to select it
    await tester.tap(find.text('Pemrograman Python'));
    await tester.pumpAndSettle();
    expect(find.text('Rp. 199.000'), findsWidgets);

    // Delete item with confirmation dialog
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('Apakah Anda Yakin Ingin\nMenghapus Kursus\n"Pemrograman Python" ?'), findsOneWidget);
    await tester.tap(find.text('Yaa'));
    await tester.pumpAndSettle();

    expect(AppService.instance.cartItems, isEmpty);
    expect(find.text('Tidak Ada Produk Yang\nDitambahkan\nKekeranjang Anda'), findsOneWidget);
  });

  testWidgets('Dynamic Purchase Flow: buy course -> added to myPurchasedCourses -> removed from cart -> view in MyCoursesScreen -> delete', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    AppService.instance.reset();
    AppService.instance.cartItems.add(Course.allCourses[1]); // Pemrograman Web

    // Checkout with course
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CheckoutScreen(course: Course.allCourses[1]),
      ),
    );

    expect(find.text('Pemrograman Web'), findsOneWidget);

    // Select payment method Bank BCA
    await tester.tap(find.text('Bank BCA'));
    await tester.pumpAndSettle();

    // Pay and start learning
    await tester.tap(find.text('Bayar dan mulai\nbelajar'));
    await tester.pumpAndSettle();

    // Verify payment success screen opened
    expect(find.byType(PaymentSuccessScreen), findsOneWidget);

    // Verify state: course is in myPurchasedCourses, and removed from cartItems
    expect(AppService.instance.cartItems, isEmpty);
    expect(AppService.instance.myPurchasedCourses.length, 1);
    expect(AppService.instance.myPurchasedCourses.first.title, 'Pemrograman Web');

    // Tap "Lihat kursus saya"
    await tester.tap(find.text('Lihat kursus saya'));
    await tester.pumpAndSettle();

    expect(find.byType(MyCoursesScreen), findsOneWidget);
    expect(find.text('Pemrograman Web'), findsOneWidget);

    // Tap delete on the course card
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();

    expect(find.text('Apakah Anda yakin ingin\nmenghapus kursus\n"Pemrograman Web" ?'), findsOneWidget);
    await tester.tap(find.text('Yaa'));
    await tester.pumpAndSettle();

    // Now Kursus Saya is empty!
    expect(AppService.instance.myPurchasedCourses, isEmpty);
    expect(
      find.text(
        'Belum Ada Kursus yang Dibeli.\nSilakan beli kursus terlebih dahulu di Beranda atau Katalog.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('LoginScreen validates email format and password length, and logs in on valid credentials', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // 1. Invalid email format
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LoginScreen(
          key: ValueKey('login-1'),
          initialEmail: 'invalidemail',
          initialPassword: 'password123',
        ),
      ),
    );

    await tester.tap(find.widgetWithText(InkWell, 'Masuk'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Format Email Tidak Valid!\nHarap masukkan alamat email\nyang benar (contoh: tes12@gmail.com)',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    // 2. Password less than 6 characters
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LoginScreen(
          key: ValueKey('login-2'),
          initialEmail: 'tes12@gmail.com',
          initialPassword: '123',
        ),
      ),
    );

    await tester.tap(find.widgetWithText(InkWell, 'Masuk'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Password Minimal 6 Karakter!\nHarap masukkan kata sandi\nminimal 6 karakter.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    // 3. Valid credentials -> navigates to MainNavigationScreen
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LoginScreen(
          key: ValueKey('login-3'),
          initialEmail: 'tes12@gmail.com',
          initialPassword: 'password123',
        ),
      ),
    );

    await tester.tap(find.widgetWithText(InkWell, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.byType(MainNavigationScreen), findsOneWidget);
  });

  testWidgets('RegisterScreen validates email format, password length, and confirm password matching', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // 1. Invalid email format
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RegisterScreen(
          key: ValueKey('reg-1'),
          initialNama: 'Budi Santoso',
          initialNim: '12345678',
          initialFakultas: 'Ilmu Komputer',
          initialJurusan: 'Sistem Informasi',
          initialEmail: 'user123',
          initialPassword: 'password123',
          initialConfirmPassword: 'password123',
        ),
      ),
    );

    await tester.tap(find.widgetWithText(InkWell, 'Daftar'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Format Email Tidak Valid!\nHarap masukkan alamat email\nyang benar (contoh: tes12@gmail.com)',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    // 2. Password less than 6 characters
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RegisterScreen(
          key: ValueKey('reg-2'),
          initialNama: 'Budi Santoso',
          initialNim: '12345678',
          initialFakultas: 'Ilmu Komputer',
          initialJurusan: 'Sistem Informasi',
          initialEmail: 'tes12@gmail.com',
          initialPassword: '123',
          initialConfirmPassword: '123',
        ),
      ),
    );

    await tester.tap(find.widgetWithText(InkWell, 'Daftar'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Password Minimal 6 Karakter!\nHarap masukkan kata sandi\nminimal 6 karakter.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    // 3. Confirm password mismatch
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RegisterScreen(
          key: ValueKey('reg-3'),
          initialNama: 'Budi Santoso',
          initialNim: '12345678',
          initialFakultas: 'Ilmu Komputer',
          initialJurusan: 'Sistem Informasi',
          initialEmail: 'tes12@gmail.com',
          initialPassword: 'password123',
          initialConfirmPassword: 'differentpassword',
        ),
      ),
    );

    await tester.tap(find.widgetWithText(InkWell, 'Daftar'));
    await tester.pumpAndSettle();

    expect(
      find.text('Konfirmasi Password Tidak Sama!'),
      findsOneWidget,
    );
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();
  });

  testWidgets('UserSession shared state connects RegisterScreen, LoginScreen, and ProfileScreen dynamically', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    UserSession.instance.reset();

    // 1. Pendaftaran mahasiswa di RegisterScreen
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RegisterScreen(
          initialNama: 'Rizky Pratama',
          initialNim: '21010123',
          initialFakultas: 'Teknik',
          initialJurusan: 'Teknik Informatika',
          initialEmail: 'rizky@eduvia.com',
          initialPassword: 'secretpassword',
          initialConfirmPassword: 'secretpassword',
        ),
      ),
    );

    await tester.tap(find.widgetWithText(InkWell, 'Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('Pendaftaran sukses'), findsOneWidget);
    await tester.tap(find.text('oke'));
    await tester.pumpAndSettle();

    // Pastikan terdaftar di UserSession
    expect(UserSession.instance.registeredUser?.namaMahasiswa, 'Rizky Pratama');
    expect(UserSession.instance.registeredUser?.nim, '21010123');

    // 2. Login dengan email terdaftar di LoginScreen
    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LoginScreen(
          initialEmail: 'rizky@eduvia.com',
          initialPassword: 'secretpassword',
        ),
      ),
    );

    await tester.tap(find.widgetWithText(InkWell, 'Masuk'));
    await tester.pumpAndSettle();

    // Pastikan UserSession aktif menggunakan data mahasiswa terdaftar
    expect(UserSession.instance.currentUser.namaMahasiswa, 'Rizky Pratama');
    expect(UserSession.instance.currentUser.nim, '21010123');
    expect(UserSession.instance.currentUser.email, 'rizky@eduvia.com');

    // 3. Pindah ke tab Profile dan periksa ke-4 elemen dinamis
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    // Avatar harus menampilkan huruf kapital pertama 'R'
    expect(find.text('R'), findsOneWidget);
    // Nama profil di bawah avatar
    expect(find.text('Rizky Pratama'), findsOneWidget);
    // Baris email
    expect(find.text('rizky@eduvia.com'), findsOneWidget);
    // Baris NIM menggantikan nomor telepon
    expect(find.text('21010123'), findsOneWidget);
    expect(find.byIcon(Icons.badge_outlined), findsOneWidget);

    // 4. Perbarui kata sandi
    await tester.tap(find.text('Perbarui kata sandi'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Masukkan sandi lama'), 'secretpassword');
    await tester.enterText(find.widgetWithText(TextField, 'Masukkan sandi Baru'), 'newsecretpassword');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();

    expect(find.text('Kata Sandi Sukses\nDiperbaruhi harap Login\nakun anda kembali'), findsOneWidget);
    expect(UserSession.instance.currentUser.password, 'newsecretpassword');

    // Tap Oke pada dialog sukses sandi
    await tester.tap(find.text('Oke'));
    await tester.pumpAndSettle();
  });

  testWidgets('CheckoutScreen displays E-Wallet option alongside VA and QRIS and supports selection', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: CheckoutScreen(),
      ),
    );

    final ewalletFinder = find.text('E-Wallet (GoPay / DANA)');
    await tester.ensureVisible(ewalletFinder);
    expect(ewalletFinder, findsOneWidget);
    await tester.tap(ewalletFinder);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bayar dan mulai\nbelajar'));
    await tester.pumpAndSettle();

    expect(find.byType(PaymentSuccessScreen), findsOneWidget);
  });

  testWidgets('StudentVideoPlayerScreen and MidtransSnapWebViewScreen render cleanly in-app', (
    WidgetTester tester,
  ) async {
    expect(
      YouTubeUrlHelper.extractVideoId('https://www.youtube.com/watch?v=1ukSR1GRtMU'),
      '1ukSR1GRtMU',
    );
    expect(
      YouTubeUrlHelper.embedUrl('https://youtu.be/1ukSR1GRtMU'),
      'https://www.youtube.com/embed/1ukSR1GRtMU?playsinline=1&rel=0',
    );

    const lesson1 = StudentLessonItem(
      id: 11,
      courseId: 1,
      title: 'Pengenalan Flutter & Dart',
      description: 'Tutorial awal widget Flutter.',
      type: 'video',
      fileUrl: 'https://www.youtube.com/watch?v=1ukSR1GRtMU',
      durationLabel: '20 menit',
      durationSeconds: 1200,
    );
    const lesson2 = StudentLessonItem(
      id: 12,
      courseId: 1,
      title: 'State Management Dasar',
      type: 'video',
      fileUrl: 'https://youtu.be/UB1O30fR-EE',
      durationLabel: '15 menit',
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: StudentVideoPlayerScreen(
          courseTitle: 'Pemrograman Mobile',
          initialLesson: lesson1,
          allVideoLessons: [lesson1, lesson2],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pemrograman Mobile'), findsOneWidget);
    expect(find.text('Pengenalan Flutter & Dart'), findsWidgets);
    expect(find.text('Tandai Selesai'), findsOneWidget);
    expect(find.text('Daftar Video di Kelas Ini'), findsOneWidget);
    expect(find.text('State Management Dasar'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: MidtransSnapWebViewScreen(
          snap: MidtransSnapResult(
            isSandboxMock: false,
            snapToken: 'SNAP-123',
            redirectUrl: 'https://app.sandbox.midtrans.com/snap/v2/vtweb/SNAP-123',
            order: StudentOrderResult(
              id: 99,
              orderCode: 'EDV-TEST-099',
              totalAmount: 199000,
              status: 'pending',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pembayaran Midtrans'), findsOneWidget);
    expect(find.text('EDV-TEST-099'), findsOneWidget);
    expect(find.text('QRIS • VA Bank • E-Wallet'), findsOneWidget);
    expect(find.text('Cek Status Bayar'), findsOneWidget);
  });
}
