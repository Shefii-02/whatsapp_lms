// lib/router/app_router.dart

import 'package:nexus/screens/student_alert_screen.dart';

import '../models/class_alert.dart';
import '../screens/active_call_screen.dart';
import '../screens/chat/chats_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/announcement.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';

import '../screens/announcement_detail_screen.dart';
import '../screens/courses/course_detail_screen.dart';
import '../screens/courses/courses_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/welcome_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/otp_screen.dart';
import '../screens/auth/profile_setup_screen.dart';

import '../screens/home_shell.dart';
import '../screens/chat/chat_screen.dart';
import '../screens/updates_screen.dart';
import '../services/callkit_service.dart';


final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',

    // Rebuild router when auth state changes
    refreshListenable: RouterRefreshNotifier(ref),

    redirect: (context, state) {
      final authState = ref.read(authProvider);

      // Wait until SharedPreferences load completes
      if (!authState.isInitialized) {
        return state.matchedLocation == '/splash'
            ? null
            : '/splash';
      }

      final isAuthenticated =
          authState.isAuthenticated;

      final isAuthRoute = {
        '/splash',
        '/welcome',
        '/register',
        '/otp',
        '/profile-setup',
      }.contains(state.matchedLocation);

      // User not logged in
      if (!isAuthenticated) {
        return isAuthRoute
            ? null
            : '/welcome';
      }

      // Logged in user should not see auth screens
      if (isAuthRoute &&
          state.matchedLocation !=
              '/profile-setup') {
        return '/home';
      }

      return null;
    },
    navigatorKey: rootNavigatorKey,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) =>
        const SplashScreen(),
      ),

      GoRoute(
        path: '/welcome',
        builder: (context, state) =>
        const WelcomeScreen(),
      ),

      GoRoute(
        path: '/register',
        builder: (context, state) =>
        const RegisterScreen(),
      ),

      GoRoute(
        path: '/otp',
        builder: (context, state) {
          final data =
              state.extra
              as Map<String, dynamic>? ??
                  {};

          return OtpScreen(
            phone:
            data['phone'] as String? ?? '',
            countryFlag:
            data['flag'] as String? ?? '',
          );
        },
      ),

      GoRoute(
        path: '/profile-setup',
        builder: (context, state) =>
        const ProfileSetupScreen(),
      ),

      GoRoute(
        path: '/chats',
        builder: (context, state) =>
        const ChatsScreen(),
      ),
      // GoRoute(
      //   path: '/home',
      //   builder: (context, state) =>
      //   const HomeShell(),
      // ),

      GoRoute(
        path: '/home',
        builder: (context, state) {
          // ✅ Flush any CallKit navigation that fired before router was ready
          WidgetsBinding.instance.addPostFrameCallback((_) {
            CallKitService.flushPendingNavigation(context);
          });
          return const HomeShell();
        },
      ),

      GoRoute(
        path: '/chat',
        builder: (context, state) => ChatScreen(
          conversation: state.extra as Conversation,
        ),
      ),

      GoRoute(
        path: '/announcements',
        builder: (context, state) =>
        const UpdatesScreen(),
      ),

      GoRoute(
        path: '/announcement/:id',
        builder: (context, state) {
          return AnnouncementDetailScreen(
            announcementId: int.parse(
              state.pathParameters['id']!,
            ),
          );
        },
      ),

      GoRoute(
        path: '/active-call',
        builder: (context, state) {
          // ✅ Safe fromArgs — never crashes even if args is null
          return ActiveCallScreen.fromArgs(state.extra);
        },
      ),

      GoRoute(
        path: '/student-alert',
        builder: (context, state) {
          // Support both GoRouter `extra` (in-app nav) and
          // Navigator `arguments` (from PushNotificationService static context)
          final alert = (state.extra as ClassAlert?)
              ?? (ModalRoute.of(context)?.settings.arguments as ClassAlert?);

          if (alert == null) {
            // Fallback: pop back if no alert data (shouldn't happen in production)
            return const Scaffold(
              body: Center(child: Text('No alert data')),
            );
          }

          return StudentAlertScreen(alert: alert);
        },
      ),

      GoRoute(
        path: '/my-courses',
        builder: (context, state) =>
        const CoursesScreen(),
      ),

      GoRoute(
        path: '/courses-details',
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>;

          return CourseDetailScreen(
            courseId: data['courseId'],
            courseName: data['courseName'],
          );
        },
      ),

      GoRoute(
        path: '/register',
        builder: (context, state) =>
        const RegisterScreen(),
      ),
    ],
  );
});

class RouterRefreshNotifier
    extends ChangeNotifier {
  RouterRefreshNotifier(Ref ref) {
    ref.listen<AuthState>(
      authProvider,
          (_, __) => notifyListeners(),
    );
  }
}