// lib/screens/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _scale;
  late Animation<double>   _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 800),
    );
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut)
        .drive(Tween(begin: 0.6, end: 1.0));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn)
        .drive(Tween(begin: 0.0, end: 1.0));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    // Watch auth state — once initialized, decide where to go
    ref.listen<AuthState>(authProvider, (prev, next) async {
      if (!next.isInitialized) return;
      //
      if (next.isAuthenticated) {
      //   // Init WebSocket + load conversations before navigating
        await ref.read(chatProvider.notifier).init();
        if (context.mounted) context.go('/home');
      } else {
        if (context.mounted) context.go('/welcome');
      }
    });

    return Scaffold(
      backgroundColor: c.bg,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width:  96,
                  height: 96,
                  decoration: BoxDecoration(
                    color:        c.green.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Center(
                    child: Text('💬', style: TextStyle(fontSize: 52)),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  AppTheme.appName,
                  style: TextStyle(
                    color:      c.text,
                    fontSize:   28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 48),
                SizedBox(
                  width:  24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color:       c.green,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
