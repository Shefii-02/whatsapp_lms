import 'package:flutter/material.dart';
import '../theme/app_theme_2.dart';
import '../widgets/widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // Messages
  bool _msgNotif = true;
  bool _msgVibrate = true;
  // Groups
  bool _grpNotif = true;
  bool _grpVibrate = false;
  // Calls
  bool _callVibrate = true;
  // System
  bool _delivery = true;
  bool _dnd = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.of(context).bg,
      appBar: AppBar(
        title: Text('Notifications'),
        backgroundColor: AppColors.of(context).bg2,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.of(context).text),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        children: [
          // ── Messages section
          const SectionLabel('MESSAGES'),
          _section([
            _toggleRow(
              icon: Icons.chat_bubble_outline,
              iconBg: AppColors.of(context).green.withOpacity(0.15),
              title: 'Notifications',
              subtitle: 'Show notifications',
              value: _msgNotif,
              onChanged: (v) => setState(() => _msgNotif = v),
            ),
            _divider(),
            _navRow(
              icon: Icons.notifications_active_outlined,
              iconBg: const Color(0xFF53BDEB).withOpacity(0.15),
              title: 'Ringtone',
              subtitle: 'Default (Bamboo)',
              onTap: () => _ringtonePicker(context, 'Message Ringtone'),
            ),
            _divider(),
            _navRow(
              icon: Icons.preview_outlined,
              iconBg: AppColors.of(context).yellow.withOpacity(0.15),
              title: 'Preview',
              subtitle: 'When unlocked',
              onTap: () => _optionsPicker(context, 'Preview', [
                'Always',
                'When unlocked',
                'Never',
              ]),
            ),
            _divider(),
            _toggleRow(
              icon: Icons.vibration_outlined,
              iconBg: const Color(0xFFFF6EB4).withOpacity(0.15),
              title: 'Vibration',
              subtitle: 'Default',
              value: _msgVibrate,
              onChanged: (v) => setState(() => _msgVibrate = v),
            ),
          ]),
          const SizedBox(height: 8),

          // ── Groups section
          const SectionLabel('GROUPS'),
          _section([
            _toggleRow(
              icon: Icons.group_outlined,
              iconBg: AppColors.of(context).green.withOpacity(0.15),
              title: 'Notifications',
              subtitle: 'Show notifications',
              value: _grpNotif,
              onChanged: (v) => setState(() => _grpNotif = v),
            ),
            _divider(),
            _navRow(
              icon: Icons.music_note_outlined,
              iconBg: const Color(0xFF53BDEB).withOpacity(0.15),
              title: 'Ringtone',
              subtitle: 'Default (Bamboo)',
              onTap: () => _ringtonePicker(context, 'Group Ringtone'),
            ),
            _divider(),
            _toggleRow(
              icon: Icons.vibration_outlined,
              iconBg: AppColors.of(context).yellow.withOpacity(0.15),
              title: 'Vibration',
              subtitle: 'Default',
              value: _grpVibrate,
              onChanged: (v) => setState(() => _grpVibrate = v),
            ),
          ]),
          const SizedBox(height: 8),

          // ── Calls section
          const SectionLabel('CALLS'),
          _section([
            _navRow(
              icon: Icons.call_outlined,
              iconBg: AppColors.of(context).green.withOpacity(0.15),
              title: 'Ringtone',
              subtitle: 'Default',
              onTap: () => _ringtonePicker(context, 'Call Ringtone'),
            ),
            _divider(),
            _toggleRow(
              icon: Icons.vibration_outlined,
              iconBg: const Color(0xFFFF6EB4).withOpacity(0.15),
              title: 'Vibration',
              subtitle: 'Always vibrate',
              value: _callVibrate,
              onChanged: (v) => setState(() => _callVibrate = v),
            ),
          ]),
          const SizedBox(height: 8),

          // ── System section
          const SectionLabel('SYSTEM'),
          _section([
            _toggleRow(
              icon: Icons.receipt_outlined,
              iconBg: const Color(0xFF53BDEB).withOpacity(0.15),
              title: 'Delivery Receipts',
              subtitle: 'Show on lock screen',
              value: _delivery,
              onChanged: (v) => setState(() => _delivery = v),
            ),
            _divider(),
            _toggleRow(
              icon: Icons.bedtime_outlined,
              iconBg: AppColors.of(context).green.withOpacity(0.15),
              title: 'Do Not Disturb',
              subtitle: 'Off',
              value: _dnd,
              onChanged: (v) => setState(() => _dnd = v),
            ),
          ]),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _section(List<Widget> rows) => Container(
    color: AppColors.of(context).bg2,
    child: Column(children: rows),
  );
  Widget _divider() =>
      Divider(height: 0.5, color: AppColors.of(context).divider, indent: 70);

  Widget _toggleRow({
    required IconData icon,
    required Color iconBg,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SettingsRow(
      leading: SettingsIcon(icon, bg: iconBg),
      title: title,
      subtitle: subtitle,
      trailing: WAToggle(value: value, onChanged: onChanged),
    );
  }

  Widget _navRow({
    required IconData icon,
    required Color iconBg,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return SettingsRow(
      leading: SettingsIcon(icon, bg: iconBg),
      title: title,
      subtitle: subtitle,
      onTap: onTap,
    );
  }

  void _ringtonePicker(BuildContext context, String title) {
    const tones = [
      'Default (Bamboo)',
      'Note',
      'Tri-tone',
      'Chime',
      'Glass',
      'None',
    ];
    _showPicker(context, title, tones);
  }

  void _optionsPicker(
    BuildContext context,
    String title,
    List<String> options,
  ) {
    _showPicker(context, title, options);
  }

  void _showPicker(BuildContext context, String title, List<String> options) {
    int selected = 0;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.of(context).bg2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.of(context).bg4,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.of(context).text,
                ),
              ),
            ),
            ...options.asMap().entries.map(
              (e) => InkWell(
                onTap: () {
                  setS(() => selected = e.key);
                  Navigator.pop(context);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          e.value,
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.of(context).text,
                          ),
                        ),
                      ),
                      if (e.key == selected)
                        Icon(
                          Icons.check,
                          color: AppColors.of(context).green,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
