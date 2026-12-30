import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'services/fcm_service.dart';
import 'features/auth/screens/splash_screen.dart';
import 'features/auth/screens/role_selection_screen.dart';
import 'features/auth/screens/onboarding_screen.dart';
import 'features/auth/screens/welcome_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/auth/screens/register_success_screen.dart';
import 'features/auth/screens/forgot_password_screen.dart';
import 'features/auth/screens/verify_otp_screen.dart';
import 'features/auth/screens/new_password_screen.dart';
import 'features/home/screens/main_navigation_screen.dart';
import 'features/home/screens/dashboard_screen.dart';
import 'features/home/screens/schedule_screen.dart';
import 'features/home/screens/messages_screen.dart';
import 'features/wallet/screens/wallet_screen.dart';
import 'features/notification/screens/notification_screen.dart';
import 'features/course/screens/my_courses_screen.dart';
import 'features/course/screens/search_course_screen.dart';
import 'features/course/screens/empty_course_screen.dart';
import 'features/course/screens/create_course_step1_screen.dart';
import 'features/course/screens/create_course_step2_screen.dart';
import 'features/course/screens/course_publish_success_screen.dart';
import 'features/course/screens/course_detail_screen.dart';
import 'features/course/screens/edit_course_screen.dart';
import 'features/course/screens/add_video_material_screen.dart';
import 'features/course/screens/add_pdf_material_screen.dart';
import 'features/course/screens/video_player_preview_screen.dart';
import 'features/course/screens/quiz_management_screen.dart';
import 'features/course/screens/create_quiz_screen.dart';
import 'features/course/screens/quiz_statistics_screen.dart';
import 'features/course/screens/student_quiz_scores_screen.dart';
import 'features/course/screens/course_discussions_screen.dart';
import 'features/course/screens/discussion_detail_screen.dart';
import 'features/course/screens/reply_discussion_screen.dart';
import 'features/course/screens/discussion_solved_screen.dart';
import 'features/course/screens/enrolled_students_screen.dart';
import 'features/course/screens/student_detail_screen.dart';
import 'features/course/screens/grade_assignment_screen.dart';
import 'features/course/screens/student_certificate_screen.dart';
import 'features/wallet/screens/income_statistics_screen.dart';
import 'features/wallet/screens/income_history_screen.dart';
import 'features/wallet/screens/withdrawal_history_screen.dart';
import 'features/wallet/screens/withdraw_balance_screen.dart';
import 'features/wallet/screens/payout_confirmation_screen.dart';
import 'features/wallet/screens/payout_success_screen.dart';
import 'features/profile/screens/instructor_profile_screen.dart';
import 'features/profile/screens/edit_profile_screen.dart';
import 'features/profile/screens/bank_wallet_list_screen.dart';
import 'features/profile/screens/add_bank_account_screen.dart';
import 'features/profile/screens/account_verified_success_screen.dart';
import 'features/profile/screens/change_password_screen.dart';
import 'features/profile/screens/help_center_screen.dart';
import 'features/profile/screens/help_withdrawal_screen.dart';
import 'features/profile/screens/help_video_format_screen.dart';
import 'features/profile/screens/help_certificate_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    if (Firebase.apps.isNotEmpty) {
      FirebaseMessaging.onBackgroundMessage(
        firebaseMessagingBackgroundHandler,
      );
      await FcmService.instance.initialize(
        navigatorKey: EduviaDosenApp.navigatorKey,
      );
    }
  } catch (e) {
    debugPrint('Firebase initialization warning: $e');
  }

  // Kunci orientasi khusus Smartphone Mobile Portrait (Android & iOS)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const EduviaDosenApp());
}

/// Root Application EDUVIA - Mitra Pengajar / Dosen
class EduviaDosenApp extends StatelessWidget {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  const EduviaDosenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'EduVia Mitra Pengajar',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/role_selection': (context) => const RoleSelectionScreen(),
        '/onboarding': (context) => const OnboardingScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/register_success': (context) => const RegisterSuccessScreen(),
        '/forgot_password': (context) => const ForgotPasswordScreen(),
        '/verify_otp': (context) => const VerifyOtpScreen(),
        '/new_password': (context) => const NewPasswordScreen(),
        '/main': (context) => const MainNavigationScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/my_courses': (context) => const MyCoursesScreen(showBackButton: true),
        '/empty_courses': (context) => const EmptyCourseScreen(),
        '/create_course_step1': (context) => const CreateCourseStep1Screen(),
        '/create_course_step2': (context) => const CreateCourseStep2Screen(),
        '/course_publish_success': (context) => const CoursePublishSuccessScreen(),
        '/course_detail': (context) => const CourseDetailScreen(),
        '/edit_course': (context) => const EditCourseScreen(),
        '/add_video': (context) => const AddVideoMaterialScreen(),
        '/add_pdf': (context) => const AddPdfMaterialScreen(),
        '/video_preview': (context) => const VideoPlayerPreviewScreen(),
        '/quiz_management': (context) => const QuizManagementScreen(),
        '/create_quiz': (context) => const CreateQuizScreen(),
        '/quiz_statistics': (context) => const QuizStatisticsScreen(),
        '/student_quiz_scores': (context) => const StudentQuizScoresScreen(),
        '/course_discussions': (context) => const CourseDiscussionsScreen(),
        '/discussion_detail': (context) => const DiscussionDetailScreen(),
        '/reply_discussion': (context) => const ReplyDiscussionScreen(),
        '/discussion_solved': (context) => const DiscussionSolvedScreen(),
        '/enrolled_students': (context) => const EnrolledStudentsScreen(),
        '/student_detail': (context) => const StudentDetailScreen(),
        '/grade_assignment': (context) => const GradeAssignmentScreen(),
        '/student_certificate': (context) => const StudentCertificateScreen(),
        '/income_statistics': (context) => const IncomeStatisticsScreen(),
        '/income_history': (context) => const IncomeHistoryScreen(),
        '/withdrawal_history': (context) => const WithdrawalHistoryScreen(),
        '/withdraw_balance': (context) => const WithdrawBalanceScreen(),
        '/payout_confirmation': (context) => const PayoutConfirmationScreen(),
        '/payout_success': (context) => const PayoutSuccessScreen(),
        '/search_courses': (context) => const SearchCourseScreen(),
        '/notifications': (context) => const NotificationScreen(),
        '/schedule': (context) => const ScheduleScreen(),
        '/messages': (context) => const MessagesScreen(),
        '/wallet': (context) => const WalletScreen(),
        '/profile': (context) => const InstructorProfileScreen(),
        '/edit_profile': (context) => const EditProfileScreen(),
        '/bank_wallet_list': (context) => const BankWalletListScreen(),
        '/add_bank_account': (context) => const AddBankAccountScreen(),
        '/account_verified_success': (context) => const AccountVerifiedSuccessScreen(),
        '/change_password': (context) => const ChangePasswordScreen(),
        '/help_center': (context) => const HelpCenterScreen(),
        '/help_withdrawal': (context) => const HelpWithdrawalScreen(),
        '/help_video_format': (context) => const HelpVideoFormatScreen(),
        '/help_certificate': (context) => const HelpCertificateScreen(),
      },
    );
  }
}
