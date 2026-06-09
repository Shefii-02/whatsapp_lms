// lib/screens/settings/devices_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/settings_service.dart';
import 'simple_settings_page.dart';

class DevicesScreen extends ConsumerStatefulWidget {
  const DevicesScreen({super.key});

  @override
  ConsumerState<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends ConsumerState<DevicesScreen> {
  late Future<List<DeviceSession>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final token = ref.read(authProvider).token ?? '';
    final svc = SettingsService(
      baseUrl:     'https://yourapi.com',   // ← replace with your base URL / inject via provider
      tokenGetter: () => token,
    );
    setState(() => _future = svc.getDevices());
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    return SimpleSettingsPage(
      title: 'Logged Devices',
      children: [
        FutureBuilder<List<DeviceSession>>(
          future: _future,
          builder: (ctx, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator()));
            }
            if (snap.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline, color: c.text3, size: 40),
                    const SizedBox(height: 8),
                    Text('Could not load devices',
                        style: TextStyle(color: c.text3)),
                    const SizedBox(height: 12),
                    TextButton(onPressed: _load, child: const Text('Retry')),
                  ],
                ),
              );
            }

            final devices = snap.data!;
            if (devices.isEmpty) {
              return Center(
                  child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text('No devices found',
                          style: TextStyle(color: c.text3))));
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${devices.length} device${devices.length == 1 ? '' : 's'} logged in',
                    style: TextStyle(fontSize: 13, color: c.text3),
                  ),
                ),
                ...devices.map((d) => _DeviceTile(
                      device: d,
                      onRevoke: d.isCurrent
                          ? null // can't revoke current session here
                          : () => _revokeDevice(context, c, d),
                    )),
              ],
            );
          },
        ),
      ],
    );
  }

  Future<void> _revokeDevice(
      BuildContext context, AppColors c, DeviceSession device) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: c.bg2,
        title: Text('Remove Device?',
            style: TextStyle(color: c.text, fontWeight: FontWeight.w700)),
        content: Text(
          'Log out "${device.name}" from your account?',
          style: TextStyle(color: c.text2),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: c.text2)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final token = ref.read(authProvider).token ?? '';
      final svc = SettingsService(
        baseUrl:     'https://yourapi.com',
        tokenGetter: () => token,
      );
      await svc.revokeDevice(device.id);
      _load(); // refresh list
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Device removed')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}

// ── Device tile ────────────────────────────────────────────────────────────────

class _DeviceTile extends StatelessWidget {
  final DeviceSession device;
  final VoidCallback? onRevoke;

  const _DeviceTile({required this.device, this.onRevoke});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);

    final lastUsed = device.lastUsedAt != null
        ? _relativeTime(device.lastUsedAt!)
        : 'Unknown';

    final bool isPhone = device.name.toLowerCase().contains('pixel') ||
        device.name.toLowerCase().contains('iphone') ||
        device.name.toLowerCase().contains('android') ||
        device.name.toLowerCase().contains('samsung');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.bg3,
        borderRadius: BorderRadius.circular(12),
        border: device.isCurrent
            ? Border.all(color: c.green.withOpacity(0.5), width: 1.5)
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: device.isCurrent
                  ? c.green.withOpacity(0.12)
                  : c.bg4,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isPhone ? Icons.phone_android_outlined : Icons.laptop_mac_outlined,
              color: device.isCurrent ? c.green : c.text3,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        device.name,
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: c.text),
                      ),
                    ),
                    if (device.isCurrent)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: c.green.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('This device',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: c.green)),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  device.isCurrent ? 'Active now' : 'Last active $lastUsed',
                  style: TextStyle(
                      fontSize: 12,
                      color: device.isCurrent ? c.green : c.text3),
                ),
              ],
            ),
          ),
          if (onRevoke != null) ...[
            const SizedBox(width: 8),
            IconButton(
              icon: Icon(Icons.logout, color: Colors.red, size: 20),
              tooltip: 'Remove device',
              onPressed: onRevoke,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
          ],
        ],
      ),
    );
  }

  String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('d MMM yyyy').format(dt);
  }
}
