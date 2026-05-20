import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'go_router_refresh.dart';
import '../../features/academic/academic_screens.dart';
import '../../features/admin/admin_screen.dart';
import '../../features/attendance/attendance_screens.dart';
import '../../features/auth/auth_screens.dart';
import '../../features/home/home_screen.dart';
import '../../features/inbox/notifications_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/payments/payments_screen.dart';
import '../../features/profile/profile_edit_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/quiz/quiz_screens.dart';
import '../../features/risk/risk_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../models/question_model.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = GoRouterRefreshStream(FirebaseAuth.instance.authStateChanges());
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final loc = state.uri.path;
      final user = FirebaseAuth.instance.currentUser;
      final public = loc.startsWith('/onboarding') ||
          loc.startsWith('/auth') ||
          loc == '/splash';
      if (user == null && !public) {
        return '/auth/welcome';
      }
      if (user != null && public && loc.startsWith('/auth')) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/auth/welcome',
        builder: (context, state) => const WelcomeAuthScreen(),
      ),
      GoRoute(
        path: '/auth/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => const ProfileEditScreen(),
      ),
      GoRoute(
        path: '/attendance/scan',
        builder: (context, state) => const QrScanScreen(),
      ),
      GoRoute(
        path: '/attendance/generate',
        builder: (context, state) => const QrGenerateScreen(),
      ),
      GoRoute(
        path: '/quiz',
        builder: (context, state) => const QuizHubScreen(),
        routes: [
          GoRoute(
            path: ':subjectId/play',
            builder: (context, state) => QuizPlayScreen(
              subjectId: state.pathParameters['subjectId']!,
            ),
          ),
          GoRoute(
            path: ':subjectId/result/:attemptId',
            builder: (context, state) => QuizResultScreen(
              subjectId: state.pathParameters['subjectId']!,
              attemptId: state.pathParameters['attemptId']!,
              score: double.tryParse(state.uri.queryParameters['score'] ?? '0') ?? 0,
              fromDifficulty: difficultyFromString(state.uri.queryParameters['from']),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/risk',
        builder: (context, state) => const RiskDashboardScreen(),
      ),
      GoRoute(
        path: '/academic/subjects',
        builder: (context, state) => const SubjectsScreen(),
      ),
      GoRoute(
        path: '/academic/schedule',
        builder: (context, state) => const ScheduleScreen(),
      ),
      GoRoute(
        path: '/academic/grades',
        builder: (context, state) => const GradesScreen(),
      ),
      GoRoute(
        path: '/academic/attendance',
        builder: (context, state) => const AttendanceHistoryScreen(),
      ),
      GoRoute(
        path: '/payments',
        builder: (context, state) => const PaymentsScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminConsoleScreen(),
      ),
    ],
  );
});
