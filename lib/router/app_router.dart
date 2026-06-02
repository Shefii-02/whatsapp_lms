import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../screens/splash_screen.dart';
import '../screens/auth/welcome_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/otp_screen.dart';
import '../screens/auth/profile_setup_screen.dart';
import '../screens/home_shell.dart';
import '../screens/chat_screen.dart';

// Helper class to trigger GoRouter refreshes on stream changes
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    // redirect: (context, state) {
    //   final authState = ref.watch(authProvider);
    //
    //   // If session is still loading from SharedPreferences, stay on splash
    //   if (!authState.isInitialized && state.matchedLocation == '/splash') {
    //     return '/splash';
    //   }
    //
    //   final isAuthenticated = authState.isAuthenticated;
    //   final goingToAuth = state.matchedLocation == '/welcome' ||
    //       state.matchedLocation == '/register' ||
    //       state.matchedLocation == '/otp' ||
    //       state.matchedLocation == '/profile-setup' ||
    //       state.matchedLocation == '/splash';
    //
    //   if (!isAuthenticated) {
    //     // If not logged in, force route back to welcome
    //     return goingToAuth ? null : '/welcome';
    //   }
    //
    //   // If authenticated and trying to access login/splash, route to Home
    //   if (goingToAuth && authState.isInitialized) {
    //     return '/home';
    //   }
    //
    //   return null;
    // },
    redirect: (context, state) {
      final authState = ref.read(authProvider);

      // Wait for auth initialization
      if (!authState.isInitialized) {
        return state.matchedLocation == '/splash' ? null : '/splash';
      }

      final isAuthenticated = authState.isAuthenticated;

      final isAuthRoute = [
        '/splash',
        '/welcome',
        '/register',
        '/otp',
        '/profile-setup',
      ].contains(state.matchedLocation);

      // Not logged in
      if (!isAuthenticated) {
        return isAuthRoute ? null : '/welcome';
      }

      // Logged in
      if (isAuthRoute) {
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
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // GoRoute(
      //   path: '/otp',
      //   builder: (context, state) {
      //     final extra = state.extra as Map<String, dynamic>? ?? {};
      //     final phone = extra['phone'] as String? ?? '';
      //     final flag = extra['flag'] as String? ?? '';
      //     return OtpScreen(phone: phone, countryFlag: flag);
      //   },
      // ),
      GoRoute(
        path: '/otp',
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>? ?? {};

          return OtpScreen(
            phone: data['phone'] ?? '',
            countryFlag: data['flag'] ?? '',
          );
        },
      ),

      GoRoute(
        path: '/profile-setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomeShell()),
      GoRoute(
        path: '/chat/:chatId',
        builder: (context, state) {
          final chatId = state.pathParameters['chatId']!;
          return ChatScreen(chatId: chatId);
        },
      ),
    ],
  );
});
