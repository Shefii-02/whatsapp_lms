// lib/screens/home_shell.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'chat/chats_screen.dart';

// ── Stub screens (replace with real ones when ready) ──────────────────────────
class UpdatesScreen extends StatelessWidget {
  const UpdatesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg2,
        title: Text('Updates', style: TextStyle(color: c.text, fontWeight: FontWeight.bold)),
      ),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('📢', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text('Updates coming soon', style: TextStyle(color: c.text2, fontSize: 16)),
        ]),
      ),
    );
  }
}

class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg2,
        title: Text('Payments', style: TextStyle(color: c.text, fontWeight: FontWeight.bold)),
      ),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('💳', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text('Payments coming soon', style: TextStyle(color: c.text2, fontSize: 16)),
        ]),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg2,
        title: Text('Settings', style: TextStyle(color: c.text, fontWeight: FontWeight.bold)),
      ),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('⚙️', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text('Settings coming soon', style: TextStyle(color: c.text2, fontSize: 16)),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  HomeShell  –  bottom-nav host
// ─────────────────────────────────────────────────────────────────────────────
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  static const _screens = [
    ChatsScreen(),
    UpdatesScreen(),
    PaymentsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Scaffold(
      backgroundColor: c.bg,
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: WABottomNav(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}
