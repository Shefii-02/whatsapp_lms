// lib/screens/settings/app_details_screen.dart

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/app_theme.dart';

// ── App constants — edit once here ────────────────────────────────────────────
class _AppInfo {
  static const name           = 'YourApp';
  static const version        = '2.25.10';
  static const buildNumber    = '80';
  static const initialRelease = 'January 2024';
  static const developedBy    = 'Your Company Pvt. Ltd.';
  static const copyright      = '© 2024 Your Company Pvt. Ltd. All rights reserved.';
  static const updateUrl      = 'https://play.google.com/store/apps/details?id=com.yourapp';

  static const privacyPolicy = '''Privacy Policy

Last updated: January 2024

1. Information We Collect
We collect information you provide directly to us, such as when you create an account, make a payment, or contact support. This includes your name, phone number, email address, and usage data.

2. How We Use Your Information
We use the information we collect to provide, maintain, and improve our services, process transactions, send notifications, and respond to your requests.

3. Information Sharing
We do not sell, trade, or rent your personal information to third parties. We may share your information with trusted service providers who assist us in operating our platform.

4. Data Security
We implement industry-standard security measures to protect your personal information against unauthorized access, alteration, disclosure, or destruction.

5. Data Retention
We retain your personal information for as long as your account is active or as needed to provide you services. You may request deletion of your data at any time.

6. Your Rights
You have the right to access, correct, or delete your personal information. You may also opt out of certain communications at any time.

7. Contact Us
If you have questions about this privacy policy, please contact us at privacy@yourapp.com.''';

  static const termsAndConditions = '''Terms & Conditions

Last updated: January 2024

1. Acceptance of Terms
By accessing or using our application, you agree to be bound by these Terms and Conditions. If you do not agree, please do not use our services.

2. Use of Services
You may use our services only for lawful purposes and in accordance with these Terms. You agree not to use our services in any way that violates applicable laws or regulations.

3. Account Registration
You must provide accurate, complete, and current information when creating an account. You are responsible for maintaining the confidentiality of your account credentials.

4. Course Enrollment
Enrollment in courses is subject to availability and payment of applicable fees. Course access is granted for the duration specified at the time of enrollment.

5. Payments
All payments are processed securely. Fees are non-refundable unless otherwise stated. We reserve the right to modify pricing with reasonable notice.

6. Intellectual Property
All content on our platform is protected by intellectual property laws. You may not reproduce or distribute any content without permission.

7. Limitation of Liability
We shall not be liable for any indirect, incidental, or consequential damages arising from your use of our services.

8. Governing Law
These Terms are governed by the laws of India. Disputes shall be resolved in the courts of [Your City].

9. Contact
For questions about these Terms, contact us at legal@yourapp.com.''';
}

// ─────────────────────────────────────────────────────────────────────────────
// AppDetailsScreen
// ─────────────────────────────────────────────────────────────────────────────

class AppDetailsScreen extends StatelessWidget {
  const AppDetailsScreen({super.key});

  // ── Static helpers called directly from SettingsScreen ───────────────────

  static void showPrivacySheet(BuildContext context, AppColors c) =>
      _TextSheet.show(context, c,
          title:   'Privacy Policy',
          icon:    Icons.privacy_tip_outlined,
          content: _AppInfo.privacyPolicy);

  static void showTermsSheet(BuildContext context, AppColors c) =>
      _TextSheet.show(context, c,
          title:   'Terms & Conditions',
          icon:    Icons.article_outlined,
          content: _AppInfo.termsAndConditions);

  // ─────────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg2,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: c.text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('App Details',
            style: TextStyle(
                color: c.text, fontWeight: FontWeight.w700, fontSize: 18)),
      ),
      body: ListView(
        children: [

          // ── App icon + name ───────────────────────────────────────────────
          Container(
            color: c.bg2,
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Column(children: [
              Container(
                width: 76, height: 76,
                decoration: BoxDecoration(
                    color: c.green.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color: c.green.withOpacity(0.2), width: 1)),
                child: Icon(Icons.school_rounded, color: c.green, size: 40),
              ),
              const SizedBox(height: 12),
              Text(_AppInfo.name,
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: c.text)),
              const SizedBox(height: 4),
              Text('v${_AppInfo.version} (${_AppInfo.buildNumber})',
                  style: TextStyle(fontSize: 13, color: c.text3)),
            ]),
          ),

          const SizedBox(height: 8),

          // ── Version info ──────────────────────────────────────────────────
          _sectionLabel('VERSION INFO', c),
          Container(
            color: c.bg2,
            child: Column(children: [
              _infoRow(c, 'Version',         _AppInfo.version),
              _divider(c),
              _infoRow(c, 'Build Number',    _AppInfo.buildNumber),
              _divider(c),
              _infoRow(c, 'Initial Release', _AppInfo.initialRelease),
              _divider(c),
              _infoRow(c, 'Developed By',    _AppInfo.developedBy),
            ]),
          ),

          const SizedBox(height: 8),

          // ── Legal ─────────────────────────────────────────────────────────
          _sectionLabel('LEGAL', c),
          Container(
            color: c.bg2,
            child: Column(children: [
              _tapRow(context, c,
                  icon:  Icons.privacy_tip_outlined,
                  label: 'Privacy Policy',
                  onTap: () => showPrivacySheet(context, c)),
              _divider(c),
              _tapRow(context, c,
                  icon:  Icons.article_outlined,
                  label: 'Terms & Conditions',
                  onTap: () => showTermsSheet(context, c)),
            ]),
          ),

          const SizedBox(height: 8),

          // ── Updates ───────────────────────────────────────────────────────
          _sectionLabel('UPDATES', c),
          Container(
            color: c.bg2,
            child: _tapRow(context, c,
                icon:  Icons.system_update_outlined,
                label: 'Check for Updates',
                onTap: () => _showUpdateSheet(context, c)),
          ),

          const SizedBox(height: 32),

          // ── Copyright ─────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Text(_AppInfo.copyright,
                style: TextStyle(
                    fontSize: 11, color: c.text3, height: 1.6),
                textAlign: TextAlign.center),
          ),
          const SizedBox(height: 28),
        ],
      ),
    );
  }

  // ── Row widgets ───────────────────────────────────────────────────────────

  Widget _infoRow(AppColors c, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
    child: Row(children: [
      Expanded(child: Text(label,
          style: TextStyle(fontSize: 14, color: c.text2))),
      Text(value,
          style: TextStyle(
              fontSize: 14, color: c.text, fontWeight: FontWeight.w500)),
    ]),
  );

  Widget _tapRow(
      BuildContext context,
      AppColors c, {
        required IconData    icon,
        required String      label,
        required VoidCallback onTap,
      }) =>
      InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Row(children: [
            Icon(icon, color: c.green, size: 20),
            const SizedBox(width: 14),
            Expanded(child: Text(label,
                style: TextStyle(
                    fontSize: 14,
                    color: c.text,
                    fontWeight: FontWeight.w500))),
            Icon(Icons.chevron_right, color: c.text3, size: 18),
          ]),
        ),
      );

  Widget _sectionLabel(String label, AppColors c) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
    child: Text(label,
        style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: c.text3)),
  );

  Widget _divider(AppColors c) =>
      Divider(height: 1, color: c.divider, indent: 20);

  // ── Update sheet ──────────────────────────────────────────────────────────

  void _showUpdateSheet(BuildContext context, AppColors c) {
    showModalBottomSheet(
      context: context,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Center(child: _sheetHandle(c)),
          const SizedBox(height: 22),
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(
                color: c.green.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(Icons.system_update_outlined,
                color: c.green, size: 32),
          ),
          const SizedBox(height: 14),
          Text('Check for Updates',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: c.text)),
          const SizedBox(height: 6),
          Text('Current: v${_AppInfo.version} (${_AppInfo.buildNumber})',
              style: TextStyle(fontSize: 13, color: c.text3)),
          const SizedBox(height: 4),
          Text('Visit the store to check for the latest version.',
              style: TextStyle(fontSize: 13, color: c.text3),
              textAlign: TextAlign.center),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: const Text('Open Store',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15)),
              onPressed: () async {
                Navigator.pop(context);
                final uri = Uri.parse(_AppInfo.updateUrl);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri,
                      mode: LaunchMode.externalApplication);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: c.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel',
                  style: TextStyle(color: c.text2, fontSize: 15)),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _TextSheet  — reusable scrollable text bottom sheet
// ─────────────────────────────────────────────────────────────────────────────

class _TextSheet extends StatelessWidget {
  final String   title;
  final IconData icon;
  final String   content;
  final AppColors c;

  const _TextSheet({
    required this.title,
    required this.icon,
    required this.content,
    required this.c,
  });

  static void show(
      BuildContext context,
      AppColors c, {
        required String   title,
        required IconData icon,
        required String   content,
      }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: c.bg2,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _TextSheet(
          title: title, icon: icon, content: content, c: c),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize:     0.95,
      minChildSize:     0.5,
      expand: false,
      builder: (ctx, sc) => Column(children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 12, 0),
          child: Column(children: [
            Center(child: _sheetHandle(c)),
            const SizedBox(height: 16),
            Row(children: [
              Icon(icon, color: c.green, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title,
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: c.text)),
              ),
              IconButton(
                icon: Icon(Icons.close, color: c.text3, size: 20),
                onPressed: () => Navigator.pop(ctx),
              ),
            ]),
            Divider(color: c.divider),
          ]),
        ),
        // Scrollable content
        Expanded(
          child: ListView(
            controller: sc,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(content,
                  style: TextStyle(
                      fontSize: 13,
                      color: c.text2,
                      height: 1.75)),
            ],
          ),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────────────────────────

Widget _sheetHandle(AppColors c) => Container(
  width: 36, height: 4,
  decoration: BoxDecoration(
      color: c.bg4, borderRadius: BorderRadius.circular(2)),
);