// lib/services/permission_service.dart

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PermissionService {
  static const _kPermAsked = 'call_permissions_asked';

  // ── Main entry point ──────────────────────────────────────────────────────
  // Call this once from your home/init screen.
  //
  // Behaviour:
  //   • Already granted           → return true silently (no dialog)
  //   • Never asked before        → show rationale, then ask
  //   • Asked before + granted    → return true silently
  //   • Asked before + denied     → ask again (user may change mind)
  //   • Permanently denied        → show "go to settings" dialog
  //   • Not mandatory (optional)  → pass mandatory: false to skip blocking
  // ─────────────────────────────────────────────────────────────────────────
  static Future<bool> requestCallPermissions(
      BuildContext context, {
        bool mandatory = true,
      }) async {
    // 1. Check if all already granted — skip everything
    if (await _allGranted()) return true;

    // 2. Check if permanently denied — send to settings directly
    if (await _anyPermanentlyDenied()) {
      if (context.mounted) await _showGoToSettingsDialog(context);
      return false;
    }

    // 3. First time OR previously denied (not permanently) — show rationale
    final prefs = await SharedPreferences.getInstance();
    final hasAskedBefore = prefs.getBool(_kPermAsked) ?? false;

    if (context.mounted) {
      // Show rationale only first time; skip dialog on retry
      if (!hasAskedBefore) {
        final proceed = await _showRationaleDialog(context);
        if (!proceed) {
          // User tapped "Not Now" — record that we asked, don't block app
          await prefs.setBool(_kPermAsked, true);
          return !mandatory; // false if mandatory, true if optional
        }
      }
    }

    // 4. Request permissions
    final toRequest = await _permissionsToRequest();
    final results   = await toRequest.request();
    await prefs.setBool(_kPermAsked, true);

    // 5. Re-check for permanent denial after request
    if (await _anyPermanentlyDenied()) {
      if (context.mounted) await _showGoToSettingsDialog(context);
      return false;
    }

    // 6. Microphone is the critical one for CallKit
    final micGranted = results[Permission.microphone]?.isGranted ?? false;
    return micGranted;
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  static Future<bool> _allGranted() async {
    final mic  = await Permission.microphone.isGranted;
    final notif = await Permission.notification.isGranted;
    return mic && notif;
    // Note: Permission.phone is NOT requested — it's for reading call logs,
    // not needed for CallKit incoming calls. Remove if you don't use it.
  }

  static Future<bool> _anyPermanentlyDenied() async {
    return await Permission.microphone.isPermanentlyDenied;
  }

  static Future<List<Permission>> _permissionsToRequest() async {
    final list = <Permission>[];
    if (!await Permission.microphone.isGranted)   list.add(Permission.microphone);
    if (!await Permission.notification.isGranted) list.add(Permission.notification);
    return list;
  }

  // ── Rationale dialog (shown only first time) ──────────────────────────────
  static Future<bool> _showRationaleDialog(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F36),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.mic, color: Colors.blueAccent),
            SizedBox(width: 10),
            Text('Microphone Access',
                style: TextStyle(color: Colors.white, fontSize: 18)),
          ],
        ),
        content: const Text(
          'Nexus Academy needs microphone access to:\n\n'
              '• Receive incoming class calls\n'
              '• Show call screen when teacher starts a class\n'
              '• Keep active call notification visible',
          style: TextStyle(color: Colors.white70, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Not Now',
                style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Allow',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ) ??
        false;
  }

  // ── Permanently denied dialog ─────────────────────────────────────────────
  static Future<void> _showGoToSettingsDialog(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1F36),
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.settings, color: Colors.orange),
            SizedBox(width: 10),
            Text('Permission Required',
                style: TextStyle(color: Colors.white, fontSize: 18)),
          ],
        ),
        content: const Text(
          'Microphone permission was denied.\n\n'
              'Please enable it manually:\n'
              'Settings → Apps → Nexus Academy → Permissions → Microphone',
          style: TextStyle(color: Colors.white70, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings();
            },
            child: const Text('Open Settings',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}