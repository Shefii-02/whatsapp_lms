import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_theme_2.dart';
import '../widgets/widgets.dart';
import '../providers/theme_provider.dart';
import '../providers/auth_provider.dart';
import 'my_profile_screen.dart';
import 'notifications_screen.dart';
import 'payments_screen.dart';

import './settings/account_screen.dart';
import './settings/privacy_screen.dart';
import './settings/devices_screen.dart';
import './settings/courses_screen.dart';
import './settings/help_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;


    return Scaffold(
      backgroundColor: AppColors.of(context).bg2,
      body: Column(
        children: [
          // ── Header ──────────────────────────────────────────────────────────
          Container(
            color: AppColors.of(context).bg2,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Settings',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.of(context).text,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          ref.read(themeModeProvider.notifier).toggleTheme(),
                      icon: Icon(
                        isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        color: AppColors.of(context).green,
                      ),
                      tooltip: isDark
                          ? 'Switch to Light'
                          : 'Switch to Dark',
                    ),

                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // ── Profile row ───────────────────────────────────────────────
                InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MyProfileScreen()),
                  ),
                  child: Container(
                    color: AppColors.of(context).bg2,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                         WAAvatar(
                          emoji: '🦸‍♂️',
                          size: 62,
                          showRing: true,
                          ringColor: AppColors.of(context).green,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Vincent Vega',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.of(context).text,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Hey there! I am using WhatsApp 🍔',
                                style: TextStyle(fontSize: 14, color: AppColors.of(context).text3),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.of(context).bg3,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.qr_code, color: AppColors.of(context).text2, size: 20),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // ── Group 2 ───────────────────────────────────────────────────
                _group(context,  [
                  _row(
                    context,
                    Icons.lock_outline,
                    'Account',
                    null,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AccountScreen(),
                      ),
                    ),
                  ),
                  _row(
                    context,
                    Icons.security_outlined,
                    'Privacy',
                    null,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PrivacyScreen(),
                      ),
                    ),
                  ),
                  _row(
                    context,
                    Icons.devices_outlined,
                    'Logged Devices',
                    null,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DevicesScreen(),
                      ),
                    ),
                  ),


                ]),

                const SizedBox(height: 8),

                // ── Group 3 ───────────────────────────────────────────────────
                _group(context,  [
                  _row(
                    context,
                    Icons.video_collection_outlined,
                    "My Courses",
                    null,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CoursesScreen(),
                      ),
                    ),
                  ),
                  _row(
                    context,
                    Icons.payment_outlined,
                    'Payments',
                    null,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PaymentsScreen()),
                    ),
                  ),
                ]),

                const SizedBox(height: 8),

                // ── Group 4 ───────────────────────────────────────────────────
                _group(context, [
                  _row(
                    context,
                    Icons.help_outline,
                    'Help',
                    null,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HelpScreen(),
                      ),
                    ),
                  ),
                  _row(
                    context,
                    Icons.favorite_border,
                    'Tell a Friend',
                    null,
                    trailing: const SizedBox.shrink(),
                  ),
                ]),

                const SizedBox(height: 16),

                // ── Theme toggle + version ─────────────────────────────────────
                Center(
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        'from',
                        style: TextStyle(color: AppColors.of(context).text3, fontSize: 13),
                      ),
                      Text(
                        AppTheme.appName,
                        style: TextStyle(
                          color: AppColors.of(context).text2,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'v2.25.10.80',
                        style: TextStyle(color: AppColors.of(context).text3, fontSize: 12),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────
  Widget _group(BuildContext context, List<Widget> rows) {
    return Container(
      color: AppColors.of(context).bg2,
      child: Column(
        children: rows.asMap().entries.map((e) {
          return Column(
            children: [
              e.value,
              if (e.key < rows.length - 1)
                SizedBox(height: 8,),
                // Divider(height: 0.5, color: AppColors.of(context).divider, indent: 70),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    IconData icon,
    String label,
    String? subtitle, {
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return SettingsRow(
      leading: SettingsIcon(icon),
      title: label,
      subtitle: subtitle,
      trailing: trailing,
      onTap: onTap ?? () {},
    );
  }
}
