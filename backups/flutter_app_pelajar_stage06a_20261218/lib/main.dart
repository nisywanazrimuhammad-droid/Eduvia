import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/home_screen.dart';
import 'screens/explore_catalog_screen.dart';
import 'screens/my_courses_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/course_detail_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/payment_success_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Kunci orientasi khusus Smartphone Mobile Portrait (Android & iOS)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const EduviaApp());
}

/// Root Application EDUVIA
class EduviaApp extends StatelessWidget {
  const EduviaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EDUVIA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFFFAF5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8BE2E5),
          primary: const Color(0xFF8BE2E5),
          secondary: const Color(0xFF4B62DD),
        ),
        fontFamily: 'Roboto',
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/main': (context) => const MainNavigationScreen(),
        '/home': (context) => const HomeScreen(),
        '/explore': (context) => const ExploreCatalogScreen(),
        '/my-courses': (context) => const MyCoursesScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/cart': (context) => const CartScreen(),
        '/checkout': (context) => const CheckoutScreen(),
        '/payment-success': (context) => const PaymentSuccessScreen(),
        '/detail': (context) => const CourseDetailScreen(),
      },
    );
  }
}

/// Alias kompatibilitas
typedef MyApp = EduviaApp;
