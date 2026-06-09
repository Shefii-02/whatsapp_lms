// lib/screens/settings/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../providers/theme_provider.dart';
import '../../providers/auth_provider.dart';
import 'my_profile_screen.dart';
import '../payments_screen.dart';

import './account_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  // ── URLs — replace with your actual values or load from API ───────────────
  static const _privacyUrl   = 'https://yourapp.com/privacy';
  static const _termsUrl     = 'https://yourapp.com/terms';
  static const _communityUrl = 'https://t.me/yourcommunity';      // Telegram / WhatsApp group
  static const _supportUrl   = 'https://wa.me/yournumber';        // WhatsApp support

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark    = themeMode == ThemeMode.dark;
    final auth      = ref.watch(authProvider);
    final c         = AppColors.of(context);

    final userName  = auth.user?['name']   as String? ?? 'User';
    final userAbout = auth.user?['about']  as String? ?? 'Hey there!';
    final userAvatar= auth.user?['avatar'] as String? ?? '🦸‍♂️';

    return Scaffold(
      backgroundColor: c.bg2,
      body: Column(
        children: [
          // ── Header ──────────────────────────────────────────────────────────
          Container(
            color: c.bg2,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text('Settings',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: c.text)),
                    ),
                    IconButton(
                      onPressed: () =>
                          ref.read(themeModeProvider.notifier).toggleTheme(),
                      icon: Icon(
                        isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                        color: c.green,
                      ),
                      tooltip: isDark ? 'Switch to Light' : 'Switch to Dark',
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
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const MyProfileScreen())),
                  child: Container(
                    color: c.bg2,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        WAAvatar(
                          name: userAvatar,
                          size: 62,
                          showRing: true,
                          ringColor: c.green,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(userName,
                                  style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w600,
                                      color: c.text)),
                              const SizedBox(height: 3),
                              Text(userAbout,
                                  style: TextStyle(fontSize: 14, color: c.text3),
                                  overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: c.bg3,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.qr_code, color: c.text2, size: 20),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // ── Group 1: Account / Privacy / Devices ─────────────────────
                _group(c, [
                  _row(context, c, Icons.lock_outline, 'Account', null,
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const AccountScreen()))),
                  _row(context, c, Icons.security_outlined, 'Privacy', null,
                      onTap: () =>  {}
                          // Navigator.push(context,
                          // MaterialPageRoute(builder: (_) => const PrivacyScreen()))
                  ),
                  _row(context, c, Icons.devices_outlined, 'Logged Devices', null,
                      onTap: () => {}
                          // Navigator.push(context,
                          // MaterialPageRoute(builder: (_) => const DevicesScreen()))
                  ),
                ]),

                const SizedBox(height: 8),

                // ── Group 2: Courses / Payments ──────────────────────────────
                _group(c, [
                  _row(context, c, Icons.video_collection_outlined, 'My Courses', null,
                      onTap: () => {}
                          // Navigator.push(context,
                          // MaterialPageRoute(builder: (_) => const CoursesScreen()))
                  ),
                  _row(context, c, Icons.payment_outlined, 'Payments', null,
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const PaymentsScreen()))),
                ]),

                const SizedBox(height: 8),

                // ── Group 3: Community / Support / Privacy Policy / Terms ────
                _group(c, [
                  _row(context, c, Icons.groups_outlined, 'Community', null,
                      onTap: () => _launch(_communityUrl)),
                  _row(context, c, Icons.headset_mic_outlined, 'Support', null,
                      onTap: () => _launch(_supportUrl)),
                  _row(context, c, Icons.privacy_tip_outlined, 'Privacy Policy', null,
                      onTap: () => _launch(_privacyUrl)),
                  _row(context, c, Icons.article_outlined, 'Terms & Conditions', null,
                      onTap: () => _launch(_termsUrl)),
                ]),

                const SizedBox(height: 8),

                // ── Group 4: Logout ──────────────────────────────────────────
                _group(c, [
                  _row(
                    context, c,
                    Icons.logout,
                    'Log Out',
                    null,
                    textColor: Colors.red,
                    iconColor: Colors.red,
                    onTap: () => _confirmLogout(context, ref),
                  ),
                ]),

                const SizedBox(height: 24),

                // ── Version ──────────────────────────────────────────────────
                Center(
                  child: Column(
                    children: [
                      Text('from',
                          style: TextStyle(color: c.text3, fontSize: 13)),
                      Text(AppTheme.appName,
                          style: TextStyle(
                              color: c.text2,
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text('v2.25.10.80',
                          style: TextStyle(color: c.text3, fontSize: 12)),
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

  // ── Logout confirmation ───────────────────────────────────────────────────

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.of(context).bg2,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _LogoutSheet(
        onLogout: () async {
          Navigator.pop(context);
          await ref.read(authProvider.notifier).logout();
        },
      ),
    );
  }

  // ── Open URL in external browser ─────────────────────────────────────────

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Widget _group(AppColors c, List<Widget> rows) {
    return Container(
      color: c.bg2,
      child: Column(
        children: rows.asMap().entries.map((e) => Column(
          children: [
            e.value,
            if (e.key < rows.length - 1) const SizedBox(height: 8),
          ],
        )).toList(),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    AppColors c,
    IconData icon,
    String label,
    String? subtitle, {
    VoidCallback? onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    return SettingsRow(
      leading: SettingsIcon(icon, color: iconColor),
      title: label,
      titleColor: textColor,
      subtitle: subtitle,
      onTap: onTap ?? () {},
    );
  }
}

// ── Logout bottom sheet ───────────────────────────────────────────────────────

class _LogoutSheet extends StatelessWidget {
  final VoidCallback onLogout;
  const _LogoutSheet({required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36, height: 4,
            decoration: BoxDecoration(
                color: c.bg4, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 20),
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.logout, color: Colors.red, size: 28),
          ),
          const SizedBox(height: 14),
          Text('Log out?',
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
          const SizedBox(height: 6),
          Text('You will need to verify your phone number again to sign in.',
              style: TextStyle(fontSize: 14, color: c.text3),
              textAlign: TextAlign.center),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onLogout,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Log Out',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: TextStyle(color: c.text2, fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}
