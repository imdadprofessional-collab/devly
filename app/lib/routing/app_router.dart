import 'package:go_router/go_router.dart';
import '../features/onboarding/track_picker_screen.dart';
import '../features/onboarding/goal_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/lesson/lesson_screen.dart';
import '../features/paywall/paywall_screen.dart';
import '../features/certificate/certificate_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/track',
  routes: [
    GoRoute(path: '/track', builder: (context, state) => const TrackPickerScreen()),
    GoRoute(path: '/goal', builder: (context, state) => const GoalScreen()),
    GoRoute(path: '/home', builder: (context, state) => const AppShell()),
    GoRoute(
      path: '/lesson/:lessonId',
      builder: (context, state) =>
          LessonScreen(lessonId: state.pathParameters['lessonId']!),
    ),
    GoRoute(path: '/paywall', builder: (context, state) => const PaywallScreen()),
    GoRoute(
      path: '/certificate/:lessonId',
      builder: (context, state) =>
          CertificateScreen(lessonId: state.pathParameters['lessonId']!),
    ),
  ],
);
