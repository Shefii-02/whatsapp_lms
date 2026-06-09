// lib/screens/settings/account_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import 'simple_settings_page.dart';

class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  @override
  Widget build(BuildContext context) {
    final c    = AppColors.of(context);
    final auth = ref.watch(authProvider);

    final phone = auth.user?['phone'] as String? ?? '—';
    final email = auth.user?['email'] as String? ?? '—';

    return SimpleSettingsPage(
      title: 'Account',
      children: [
        // ── Phone ─────────────────────────────────────────────────────────────
        _tile(
          c,
          icon: Icons.phone,
          title: 'Phone Number',
          subtitle: phone,
          // Phone change is OTP-verified — show info sheet only
          onTap: () => _phoneInfoSheet(context, c, phone),
        ),

        const SizedBox(height: 4),

        // ── Email ─────────────────────────────────────────────────────────────
        _tile(
          c,
          icon: Icons.email_outlined,
          title: 'Email Address',
          subtitle: email.isNotEmpty ? email : 'Not set',
          onTap: () => _editEmailSheet(context, c, email),
        ),

        const SizedBox(height: 24),
        Divider(color: c.divider, height: 1),
        const SizedBox(height: 16),

        // ── Delete account ────────────────────────────────────────────────────
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          leading: Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
          ),
          title: const Text(
            'Delete Account',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
          ),
          subtitle: Text('Permanently remove your account and data',
              style: TextStyle(fontSize: 12, color: c.text3)),
          onTap: () => _confirmDelete(context, c, ref),
        ),
      ],
    );
  }

  // ── Phone info (read-only) ─────────────────────────────────────────────────

  void _phoneInfoSheet(BuildContext context, AppColors c, String phone) {
    showModalBottomSheet(
      context: context,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _handle(c),
            const SizedBox(height: 18),
            Icon(Icons.phone, color: c.green, size: 36),
            const SizedBox(height: 10),
            Text('Phone Number',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 6),
            Text(phone,
                style: TextStyle(fontSize: 16, color: c.text2, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            Text('To change your phone number, contact support.',
                style: TextStyle(fontSize: 13, color: c.text3),
                textAlign: TextAlign.center),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.green,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('OK'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Edit email ─────────────────────────────────────────────────────────────

  void _editEmailSheet(BuildContext context, AppColors c, String current) {
    final ctrl = TextEditingController(text: current == '—' ? '' : current);
    final formKey = GlobalKey<FormState>();
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setBS) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            left: 20, right: 20, top: 16,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _handle(c),
                const SizedBox(height: 16),
                Text('Email Address',
                    style: TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: ctrl,
                  autofocus: true,
                  keyboardType: TextInputType.emailAddress,
                  style: TextStyle(color: c.text, fontSize: 16),
                  decoration: InputDecoration(
                    hintText: 'your@email.com',
                    hintStyle: TextStyle(color: c.text3),
                    border: UnderlineInputBorder(
                        borderSide: BorderSide(color: c.green)),
                    focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: c.green, width: 2)),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Email is required';
                    final re = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                    if (!re.hasMatch(v.trim())) return 'Enter a valid email';
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: saving
                        ? null
                        : () async {
                            if (!formKey.currentState!.validate()) return;
                            setBS(() => saving = true);
                            try {
                              await ref
                                  .read(authProvider.notifier)
                                  .updateEmail(ctrl.text.trim());
                              if (context.mounted) Navigator.pop(context);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Email updated')));
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Error: $e')));
                              }
                            } finally {
                              setBS(() => saving = false);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: saving
                        ? const SizedBox(
                            width: 18, height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Text('Save',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Delete account confirmation ─────────────────────────────────────────────

  void _confirmDelete(BuildContext context, AppColors c, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _handle(c),
            const SizedBox(height: 20),
            Container(
              width: 60, height: 60,
              decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.delete_forever, color: Colors.red, size: 30),
            ),
            const SizedBox(height: 14),
            Text('Delete Account?',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
            const SizedBox(height: 8),
            Text(
              'This will permanently delete your account, messages, and all data. This action cannot be undone.',
              style: TextStyle(fontSize: 14, color: c.text3),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  try {
                    await ref.read(authProvider.notifier).deleteAccount();
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text('Error: $e')));
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Delete My Account',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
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
      ),
    );
  }

  // ── Shared widgets ─────────────────────────────────────────────────────────

  Widget _handle(AppColors c) => Center(
        child: Container(
          width: 36, height: 4,
          decoration: BoxDecoration(
              color: c.bg4, borderRadius: BorderRadius.circular(2)),
        ),
      );

  Widget _tile(
    AppColors c, {
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: c.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: c.green, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: c.text)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: TextStyle(fontSize: 13, color: c.text3)),
                ],
              ),
            ),
            if (onTap != null)
              Icon(Icons.chevron_right, color: c.text3, size: 20),
          ],
        ),
      ),
    );
  }
}
