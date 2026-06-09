// lib/screens/payments_router_screen.dart
//
// Single entry point for the Payments tab.
// Reads userRole from authProvider and renders the correct screen.
// Replaces the old PaymentsRouter widget entirely.

import '../../config/app_config.dart';
import 'student_payments_screen.dart';
import 'teacher_payments_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../../services/payment_service.dart';

import 'admin_payments_screen.dart';

// ── PaymentService provider ───────────────────────────────────────────────────
// Scoped to the auth token — rebuilds automatically on login/logout.

final paymentServiceProvider = Provider<PaymentService>((ref) {
  final token = ref.watch(authProvider).token ?? '';
  final baseUrl = AppConfig.laravelUrl;
  return PaymentService(
    baseUrl: baseUrl, // ← replace with your base URL / env config
    token: token,
  );
});

// ── PaymentsRouterScreen ──────────────────────────────────────────────────────

class PaymentsRouterScreen extends ConsumerWidget {
  const PaymentsRouterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role    = ref.watch(authProvider).userRole; // 'student' | 'teacher' | 'admin'
    print(role);
    // final role    = 'admin'; // 'student' | 'teacher' | 'admin'
    final service = ref.watch(paymentServiceProvider);

    return switch (role) {
      'teacher' => TeacherPaymentsScreen(service: service),
      'admin'   => AdminPaymentsScreen(service: service),
      _         => StudentPaymentsScreen(service: service), // default → student
    };
  }
}