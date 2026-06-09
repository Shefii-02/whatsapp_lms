// lib/services/update_service.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import 'api_service.dart';

class UpdateService {
  UpdateService._();

  // ── Entry point – call from HomeShell.initState or after login ─────────────
  static Future<void> checkForUpdate(BuildContext context) async {
    if (Platform.isAndroid) {
      await _checkAndroid(context);
    } else if (Platform.isIOS) {
      // await _checkIOS(context);
    }
  }

  // ── Android – Play Store in-app update ────────────────────────────────────
  static Future<void> _checkAndroid(BuildContext context) async {
    try {
      final info = await InAppUpdate.checkForUpdate();

      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        if (info.immediateUpdateAllowed) {
          // Force update – user cannot dismiss
          await InAppUpdate.performImmediateUpdate();
        } else if (info.flexibleUpdateAllowed) {
          // Background download, install on restart
          await _startFlexibleUpdate(context, info);
        }
      }
    } catch (e) {
      // Play Store not available (emulator / sideloaded APK) – silently ignore
      debugPrint('[Update] Android check failed: $e');
    }
  }

  static Future<void> _startFlexibleUpdate(
      BuildContext context,
      AppUpdateInfo info,
      ) async {
    try {
      await InAppUpdate.startFlexibleUpdate();
      // Listen for download completion
      if (context.mounted) {
        _showFlexibleUpdateSnackbar(context);
      }
    } catch (e) {
      debugPrint('[Update] Flexible update failed: $e');
    }
  }

  static void _showFlexibleUpdateSnackbar(BuildContext context) {
    ScaffoldMessenger.of(context).showMaterialBanner(
      MaterialBanner(
        content: const Text(
          'An update has been downloaded. Restart to apply it.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).hideCurrentMaterialBanner();
              InAppUpdate.completeFlexibleUpdate();
            },
            child: const Text('RESTART'),
          ),
          TextButton(
            onPressed: () =>
                ScaffoldMessenger.of(context).hideCurrentMaterialBanner(),
            child: const Text('LATER'),
          ),
        ],
      ),
    );
  }

  // ── iOS – version check against backend ───────────────────────────────────
  // static Future<void> _checkIOS(BuildContext context) async {
  //   try {
  //     final pkgInfo     = await PackageInfo.fromPlatform();
  //     final currentVer  = pkgInfo.version;           // e.g. "2.1.0"
  //
  //     // Your backend returns { "ios_min_version": "2.0.0",
  //     //                        "ios_latest_version": "2.1.0",
  //     //                        "store_url": "https://apps.apple.com/..." }
  //     // Adjust to your API shape.
  //     final resp = await ApiService.instance.get(AppConfig.versionCheckEndpoint);
  //     final minVer    = resp.data['ios_min_version']    as String? ?? '0.0.0';
  //     final latestVer = resp.data['ios_latest_version'] as String? ?? '0.0.0';
  //     final storeUrl  = resp.data['store_url']          as String? ?? '';
  //
  //     if (!context.mounted) return;
  //
  //     if (_isLower(currentVer, minVer)) {
  //       // Force update – non-dismissible dialog
  //       await _showUpdateDialog(
  //         context,
  //         storeUrl:    storeUrl,
  //         title:       'Update Required',
  //         message:     'Please update the app to continue.',
  //         canDismiss:  false,
  //       );
  //     } else if (_isLower(currentVer, latestVer)) {
  //       // Optional update
  //       await _showUpdateDialog(
  //         context,
  //         storeUrl:    storeUrl,
  //         title:       'Update Available',
  //         message:     'A new version is available. Update now?',
  //         canDismiss:  true,
  //       );
  //     }
  //   } catch (e) {
  //     debugPrint('[Update] iOS check failed: $e');
  //   }
  // }

  static Future<void> _showUpdateDialog(
      BuildContext context, {
        required String storeUrl,
        required String title,
        required String message,
        required bool   canDismiss,
      }) {
    return showDialog(
      context:    context,
      barrierDismissible: canDismiss,
      builder:    (_) => PopScope(
        canPop: canDismiss,
        child: AlertDialog(
          title:   Text(title),
          content: Text(message),
          actions: [
            if (canDismiss)
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Later'),
              ),
            TextButton(
              onPressed: () async {
                final uri = Uri.tryParse(storeUrl);
                if (uri != null && await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  // ── Semver comparison helper ───────────────────────────────────────────────
  /// Returns true if [a] is strictly lower than [b].
  static bool _isLower(String a, String b) {
    final av = a.split('.').map(int.tryParse).toList();
    final bv = b.split('.').map(int.tryParse).toList();
    for (var i = 0; i < 3; i++) {
      final ai = (i < av.length ? av[i] : 0) ?? 0;
      final bi = (i < bv.length ? bv[i] : 0) ?? 0;
      if (ai < bi) return true;
      if (ai > bi) return false;
    }
    return false;
  }
}