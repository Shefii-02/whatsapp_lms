// lib/screens/settings/settings_screen.dart

import 'package:nexus/screens/payments/student_payments_screen.dart';
import 'package:nexus/screens/payments/teacher_payments_screen.dart';

import '../screens/courses/courses_screen.dart';
import '../screens/payments/payments_router.dart';
import '../screens/payments_screen.dart';
import '../screens/settings/app_details_screen.dart';
import '../screens/settings/profile_manage_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../providers/theme_provider.dart';
import '../../providers/auth_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  // ── Community links ───────────────────────────────────────────────────────
  static const _communityLinks = [
    _Link('Telegram Group',   'https://t.me/yourcommunity',          Icons.telegram),
    _Link('WhatsApp Group',   'https://chat.whatsapp.com/xxx',       Icons.chat),
    _Link('YouTube Channel',  'https://youtube.com/@yourchannel',    Icons.play_circle_outline),
    _Link('Instagram',        'https://instagram.com/yourpage',      Icons.camera_alt_outlined),
  ];

  // ── Support links ─────────────────────────────────────────────────────────
  static const _supportLinks = [
    _Link('WhatsApp Support', 'https://wa.me/918086544828',          Icons.support_agent),
    _Link('Email Us',         'mailto:support@yourapp.com',          Icons.email_outlined),
    _Link('Report a Bug',     'mailto:bugs@yourapp.com',             Icons.bug_report_outlined),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(paymentServiceProvider);
    final c      = AppColors.of(context);
    final auth   = ref.watch(authProvider);
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    final name   = auth.user?['name']   as String? ?? 'User';
    final about  = auth.user?['about']  as String? ?? 'Hey there!';
    final avatar = auth.user?['avatar'] as String? ?? '🦸‍♂️';
    final phone  = auth.user?['phone']  as String? ?? '';

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            // ── Title bar ───────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 4),
              child: Row(children: [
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
              ]),
            ),

            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [

                  // ── Profile row ───────────────────────────────────────────
                  InkWell(
                    onTap: () => _push(context, const ProfileManageScreen()),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                      child: Row(children: [
                        WAAvatar(name: avatar, size: 58,
                            showRing: true, ringColor: c.green),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(name,
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: c.text)),
                              const SizedBox(height: 2),
                              Text(about,
                                  style: TextStyle(
                                      fontSize: 13, color: c.text3),
                                  overflow: TextOverflow.ellipsis),
                              if (phone.isNotEmpty) ...[
                                const SizedBox(height: 1),
                                Text(phone,
                                    style: TextStyle(
                                        fontSize: 12, color: c.text3)),
                              ],
                            ],
                          ),
                        ),
                        Icon(Icons.qr_code, color: c.text3, size: 22),
                      ]),
                    ),
                  ),

                  Divider(height: 1, color: c.divider),
                  const SizedBox(height: 6),

                  // ════════════════════════════════════════════════
                  // MY ACCOUNT
                  // ════════════════════════════════════════════════
                  _Tile(
                    icon:     Icons.manage_accounts_outlined,
                    iconBg:   const Color(0xFF1E7E5E),
                    title:    'My Account',
                    subtitle: 'Manage profile and details',
                    onTap: () => _push(context, const ProfileManageScreen()),
                  ),

                  const SizedBox(height: 2),

                  // ════════════════════════════════════════════════
                  // SETTINGS  (appearance + permissions)
                  // ════════════════════════════════════════════════
                  _Tile(
                    icon:     Icons.tune_rounded,
                    iconBg:   const Color(0xFF5856D6),
                    title:    'Settings',
                    subtitle: 'Permissions and appearance',
                    onTap: () => _AppSettingsSheet.show(context, ref, c, isDark),
                  ),

                  const SizedBox(height: 2),

                  // ════════════════════════════════════════════════
                  // MY COURSES
                  // ════════════════════════════════════════════════
                  _Tile(
                    icon:     Icons.video_collection_outlined,
                    iconBg:   const Color(0xFFFF9500),
                    title:    'My Courses',
                    subtitle: 'View your enrolled courses',
                    onTap: () => _push(context, const CoursesScreen()),
                  ),

                  const SizedBox(height: 2),

                  // ════════════════════════════════════════════════
                  // PAYMENTS
                  // ════════════════════════════════════════════════
                  _Tile(
                    icon:     Icons.payment_outlined,
                    iconBg:   const Color(0xFF34C759),
                    title:    'Payments',
                    subtitle: 'Fees, receipts and history',
                    onTap: () => _push(context, const PaymentsRouterScreen()),
                  ),

                  _Tile(
                    icon:     Icons.payment_outlined,
                    iconBg:   const Color(0xFF34C759),
                    title:    'Student Payment Screen',
                    subtitle: 'Fees, receipts and history',
                    onTap: () => _push(context, StudentPaymentsScreen(service: service)),
                  ),
                  _Tile(
                    icon:     Icons.payment_outlined,
                    iconBg:   const Color(0xFF34C759),
                    title:    'Teacher Payment Screen',
                    subtitle: 'Fees, receipts and history',
                    onTap: () => _push(context, TeacherPaymentsScreen(service: service)),
                  ),
                  const SizedBox(height: 8),
                  Divider(height: 1, color: c.divider),
                  const SizedBox(height: 6),

                  // ════════════════════════════════════════════════
                  // JOIN COMMUNITY
                  // ════════════════════════════════════════════════
                  _Tile(
                    icon:     Icons.groups_2_outlined,
                    iconBg:   const Color(0xFF2196F3),
                    title:    'Join Community',
                    subtitle: 'Connect with fellow learners',
                    onTap: () => _LinksSheet.show(
                      context, c,
                      title:  'Join Community',
                      icon:   Icons.groups_2_outlined,
                      color:  const Color(0xFF2196F3),
                      links:  _communityLinks,
                    ),
                  ),

                  const SizedBox(height: 2),

                  // ════════════════════════════════════════════════
                  // CONNECT WITH US
                  // ════════════════════════════════════════════════
                  _Tile(
                    icon:     Icons.headset_mic_outlined,
                    iconBg:   const Color(0xFFFF3B30),
                    title:    'Connect With Us',
                    subtitle: 'Support and feedback',
                    onTap: () => _LinksSheet.show(
                      context, c,
                      title:  'Connect With Us',
                      icon:   Icons.headset_mic_outlined,
                      color:  const Color(0xFFFF3B30),
                      links:  _supportLinks,
                    ),
                  ),

                  const SizedBox(height: 2),

                  // ════════════════════════════════════════════════
                  // PRIVACY POLICY
                  // ════════════════════════════════════════════════
                  _Tile(
                    icon:     Icons.privacy_tip_outlined,
                    iconBg:   const Color(0xFF636366),
                    title:    'Privacy Policy',
                    subtitle: 'How we handle your data',
                    onTap: () => AppDetailsScreen.showPrivacySheet(context, c),
                  ),

                  const SizedBox(height: 2),

                  // ════════════════════════════════════════════════
                  // TERMS & CONDITIONS
                  // ════════════════════════════════════════════════
                  _Tile(
                    icon:     Icons.article_outlined,
                    iconBg:   const Color(0xFF8E8E93),
                    title:    'Terms & Conditions',
                    subtitle: 'Usage terms and policies',
                    onTap: () => AppDetailsScreen.showTermsSheet(context, c),
                  ),

                  const SizedBox(height: 8),
                  Divider(height: 1, color: c.divider),
                  const SizedBox(height: 6),

                  // ════════════════════════════════════════════════
                  // APP DETAILS
                  // ════════════════════════════════════════════════
                  _Tile(
                    icon:     Icons.info_outline_rounded,
                    iconBg:   const Color(0xFF48484A),
                    title:    'App Details',
                    subtitle: 'Version, build info & updates',
                    onTap: () => _push(context, const AppDetailsScreen()),
                  ),

                  const SizedBox(height: 36),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _push(BuildContext context, Widget screen) => Navigator.push(
      context, MaterialPageRoute(builder: (_) => screen));
}

// ─────────────────────────────────────────────────────────────────────────────
// _Tile  — iOS-style coloured icon + title + subtitle + chevron
// ─────────────────────────────────────────────────────────────────────────────

class _Tile extends StatelessWidget {
  final IconData     icon;
  final Color        iconBg;
  final String       title;
  final String       subtitle;
  final VoidCallback onTap;

  const _Tile({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
        child: Row(children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              border: BoxBorder.all(color: Colors.green),
              color: Colors.transparent,
                // color: iconBg,
                borderRadius: BorderRadius.circular(9)),
            child: Icon(icon, color: Colors.green, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: c.text)),
                const SizedBox(height: 1),
                Text(subtitle,
                    style: TextStyle(fontSize: 12, color: c.text3)),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: c.text3, size: 20),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _AppSettingsSheet  — dark/light + notification permission
// ─────────────────────────────────────────────────────────────────────────────

class _AppSettingsSheet extends StatelessWidget {
  final bool      isDark;
  final WidgetRef ref;
  final AppColors c;

  const _AppSettingsSheet({
    required this.isDark,
    required this.ref,
    required this.c,
  });

  static void show(BuildContext context, WidgetRef ref,
      AppColors c, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) =>
          _AppSettingsSheet(isDark: isDark, ref: ref, c: c),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _handle(c),
          const SizedBox(height: 18),
          // Sheet title
          Row(children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                  color: const Color(0xFF5856D6).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.tune_rounded,
                  color: Color(0xFF5856D6), size: 20),
            ),
            const SizedBox(width: 12),
            Text('Settings',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: c.text)),
          ]),
          const SizedBox(height: 20),

          // Dark / light toggle
          Container(
            decoration: BoxDecoration(
                color: c.bg3, borderRadius: BorderRadius.circular(12)),
            child: SwitchListTile(
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 16),
              secondary: Icon(
                isDark
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
                color: isDark ? Colors.indigo : Colors.amber,
              ),
              title: Text(isDark ? 'Dark Mode' : 'Light Mode',
                  style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 15,
                      color: c.text)),
              subtitle: Text('Switch app appearance',
                  style: TextStyle(fontSize: 12, color: c.text3)),
              value: isDark,
              activeColor: c.green,
              onChanged: (_) {
                ref.read(themeModeProvider.notifier).toggleTheme();
                Navigator.pop(context);
              },
            ),
          ),

          const SizedBox(height: 10),

          // Notification permission
          Container(
            decoration: BoxDecoration(
                color: c.bg3, borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 16),
              leading: const Icon(Icons.notifications_outlined),
              title: Text('Notification Permission',
                  style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 15,
                      color: c.text)),
              subtitle: Text('Manage push notification access',
                  style: TextStyle(fontSize: 12, color: c.text3)),
              trailing:
              Icon(Icons.open_in_new_rounded, color: c.text3, size: 18),
              onTap: () {
                Navigator.pop(context);
                // TODO: app_settings package → AppSettings.openAppSettings()
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _LinksSheet  — community / support links list
// ─────────────────────────────────────────────────────────────────────────────

class _LinksSheet extends StatelessWidget {
  final String       title;
  final IconData     icon;
  final Color        color;
  final List<_Link>  links;
  final AppColors    c;

  const _LinksSheet({
    required this.title,
    required this.icon,
    required this.color,
    required this.links,
    required this.c,
  });

  static void show(
      BuildContext context,
      AppColors c, {
        required String      title,
        required IconData    icon,
        required Color       color,
        required List<_Link> links,
      }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _LinksSheet(
          title: title, icon: icon, color: color, links: links, c: c),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(child: _handle(c)),
          const SizedBox(height: 18),
          Row(children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Text(title,
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: c.text)),
          ]),
          const SizedBox(height: 16),
          ...links.map((l) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
                color: c.bg3,
                borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(l.icon, color: color, size: 20),
              ),
              title: Text(l.label,
                  style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                      color: c.text)),
              trailing: Icon(Icons.arrow_forward_ios,
                  size: 13, color: c.text3),
              onTap: () async {
                Navigator.pop(context);
                final uri = Uri.parse(l.url);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri,
                      mode: LaunchMode.externalApplication);
                }
              },
            ),
          )),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Data + helpers
// ─────────────────────────────────────────────────────────────────────────────

class _Link {
  final String   label;
  final String   url;
  final IconData icon;
  const _Link(this.label, this.url, this.icon);
}

Widget _handle(AppColors c) => Container(
  width: 36, height: 4,
  decoration: BoxDecoration(
      color: c.bg4, borderRadius: BorderRadius.circular(2)),
);