import 'package:dummy_app/screens/payments_screen.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme_2.dart';
import '../widgets/widgets.dart';
import 'chats_screen.dart';
import 'calls_screen.dart';
import 'updates_screen.dart';
import 'settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0; // Start on Chats tab

  static const _screens = [
    ChatsScreen(),
    UpdatesScreen(),
    // CallsScreen(),
    PaymentsScreen(),
    // _CommunitiesPlaceholder(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.of(context).bg,
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: WABottomNav(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

// Placeholder for Communities tab
class _CommunitiesPlaceholder extends StatelessWidget {
  const _CommunitiesPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.of(context).bg,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: AppColors.of(context).bg2,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child:  Row(
                children: [
                  Expanded(
                    child: Text(
                      'Communities',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.of(context).text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('👥', style: TextStyle(fontSize: 72)),
                    SizedBox(height: 16),
                    Text(
                      'Stay connected with\nyour communities',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        color: AppColors.of(context).text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Groups make it easy to connect with\npeople you interact with often.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.of(context).text3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
