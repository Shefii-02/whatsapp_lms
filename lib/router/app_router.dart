// lib/router/app_router.dart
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
import '../screens/chat/chat_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final authState = ref.read(authProvider);

      // Wait for auth to finish loading from SharedPreferences
      if (!authState.isInitialized) {
        return state.matchedLocation == '/splash' ? null : '/splash';
      }

      final isAuthenticated = authState.isAuthenticated;

      final isAuthRoute = {
        '/splash',
        '/welcome',
        '/register',
        '/otp',
        '/profile-setup',
      }.contains(state.matchedLocation);

      if (!isAuthenticated) {
        return isAuthRoute ? null : '/welcome';
      }

      // Logged in — bounce away from auth screens
      if (isAuthRoute && state.matchedLocation != '/profile-setup') {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path:    '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path:    '/welcome',
        builder: (_, __) => const WelcomeScreen(),
      ),
      GoRoute(
        path:    '/register',
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/otp',
        builder: (_, state) {
          final data = state.extra as Map<String, dynamic>? ?? {};
          return OtpScreen(
            phone:       data['phone']  as String? ?? '',
            countryFlag: data['flag']   as String? ?? '',
          );
        },
      ),
      GoRoute(
        path:    '/profile-setup',
        builder: (_, __) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path:    '/home',
        builder: (_, __) => const HomeShell(),
      ),
      // FIX: ChatScreen takes no constructor params — conversation is held
      // in chatProvider.activeConv, opened via chatProvider.openConversation()
      GoRoute(
        path:    '/chat',
        builder: (_, __) => const ChatScreen(),
      ),
    ],
  );
});
