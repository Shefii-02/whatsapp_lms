// lib/screens/home_shell.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../providers/service_providers.dart';
import '../services/api_service.dart';
import '../services/fcm_service.dart';
import '../services/permission_service.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../providers/auth_provider.dart';
import '../services/call_service.dart';
import '../services/update_service.dart';

import 'chat/chats_screen.dart';
import 'payments/payments_router.dart';
import 'settings_screen.dart';
import 'updates_screen.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _currentIndex = 0;
  bool _fcmInitialized = false;

  static const _screens = [
    ChatsScreen(),
    UpdatesScreen(),
    PaymentsRouterScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();

    _requestPermissions();
    _registerDevice();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _registerCallHandlers();
      _checkUpdate();
    });
  }

  Future<void> _requestPermissions() async {
    await PermissionService.requestCallPermissions(context);
  }

  Future<void> _registerDevice() async {
    await ApiService().registerDevice();
    await ApiService().saveUsage();
  }

  // ── Register call accept/decline/end handlers ──────────────────────────────
  void _registerCallHandlers() {
    CallService.registerHandlers(
      onAccept: (callId) async {
        // Navigate to your call screen
        // GoRouter.of(context).push('/call/$callId');
        debugPrint('[Shell] Call accepted: $callId');
      },
      onDecline: (callId) async {
        debugPrint('[Shell] Call declined: $callId');
        // Optionally notify backend
      },
      onEnd: (callId) async {
        debugPrint('[Shell] Call ended: $callId');
      },
    );
  }

  // ── Check Play Store / App Store for updates ──────────────────────────────
  Future<void> _checkUpdate() async {
    await UpdateService.checkForUpdate(context);
  }

  Future<void> _initFcm() async {
    if (_fcmInitialized) return;
    _fcmInitialized = true;
    await FCMService.init(api: ref.read(apiServiceProvider));
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Scaffold(
      backgroundColor: c.bg,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        color: c.bg2,
        child: SafeArea(
            child: WABottomNav(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
        )),
      ),
    );
  }
}
