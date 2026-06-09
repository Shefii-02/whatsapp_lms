// lib/screens/my_profile_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../providers/auth_provider.dart';

class MyProfileScreen extends ConsumerWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c    = AppColors.of(context);
    final auth = ref.watch(authProvider);

    final name   = auth.user?['name']   as String? ?? 'User';
    final about  = auth.user?['about']  as String? ?? 'Hey there!';
    final phone  = auth.user?['phone']  as String? ?? '—';
    final avatar = auth.user?['avatar'] as String? ?? '🦸‍♂️';

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: c.bg2,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: c.text),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.edit_outlined, color: c.green),
            onPressed: () => _editSheet(context, ref, c, 'Name', name,
                field: 'name'),
          ),
        ],
      ),
      body: ListView(
        children: [
          // ── Avatar section ─────────────────────────────────────────────────
          Container(
            color: c.bg2,
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Column(
              children: [
                Stack(
                  children: [
                    WAAvatar(
                      name: avatar,
                      size: 100,
                      showRing: true,
                      ringColor: c.green,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () => _pickAvatar(context, ref, c),
                        child: Container(
                          width: 30, height: 30,
                          decoration: BoxDecoration(
                              color: c.green, shape: BoxShape.circle),
                          child: const Icon(Icons.camera_alt,
                              color: Colors.white, size: 16),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(name,
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: c.text)),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                        width: 10, height: 10,
                        decoration: BoxDecoration(
                            color: c.green, shape: BoxShape.circle)),
                    const SizedBox(width: 6),
                    Text('online',
                        style: TextStyle(fontSize: 14, color: c.green)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // ── About ──────────────────────────────────────────────────────────
          _editableField(
            context, c,
            label: 'About',
            value: about,
            onEdit: () => _editSheet(context, ref, c, 'About', about,
                field: 'about'),
          ),
          const SizedBox(height: 8),

          // ── Name ───────────────────────────────────────────────────────────
          _editableField(
            context, c,
            label: 'Name',
            value: name,
            onEdit: () => _editSheet(context, ref, c, 'Name', name,
                field: 'name'),
          ),
          const SizedBox(height: 8),

          // ── Phone (read-only) ──────────────────────────────────────────────
          _editableField(
            context, c,
            label: 'Phone',
            value: phone,
          ),
          const SizedBox(height: 8),

          // ── Media strip ────────────────────────────────────────────────────
          Container(
            color: c.bg2,
            child: Column(
              children: [
                const SectionLabel('MEDIA, LINKS AND DOCS'),
                SizedBox(
                  height: 110,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: ['🏙️', '⚡', '🚗']
                        .map((e) => Container(
                              width: 100, height: 100,
                              margin: const EdgeInsets.only(right: 4),
                              decoration: BoxDecoration(
                                color: c.bg3,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: Text(e,
                                  style: const TextStyle(fontSize: 36)),
                            ))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Editable field tile ────────────────────────────────────────────────────

  Widget _editableField(
    BuildContext context,
    AppColors c, {
    required String label,
    required String value,
    VoidCallback? onEdit,
  }) {
    return Container(
      color: c.bg2,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 13,
                        color: c.green,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(value,
                    style: TextStyle(fontSize: 16, color: c.text)),
              ],
            ),
          ),
          if (onEdit != null)
            IconButton(
              icon: Icon(Icons.edit_outlined, color: c.text3, size: 20),
              onPressed: onEdit,
            ),
        ],
      ),
    );
  }

  // ── Edit field bottom sheet ────────────────────────────────────────────────

  void _editSheet(
    BuildContext context,
    WidgetRef ref,
    AppColors c,
    String label,
    String current, {
    required String field, // 'name' | 'about'
  }) {
    final ctrl = TextEditingController(text: current);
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
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20, right: 20, top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36, height: 4,
                  decoration: BoxDecoration(
                      color: c.bg4, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              Text('Edit $label',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: c.text)),
              const SizedBox(height: 16),
              TextField(
                controller: ctrl,
                autofocus: true,
                maxLines: field == 'about' ? 3 : 1,
                style: TextStyle(color: c.text, fontSize: 16),
                decoration: InputDecoration(
                  border: UnderlineInputBorder(
                      borderSide: BorderSide(color: c.green)),
                  focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: c.green, width: 2)),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text('Cancel',
                        style: TextStyle(color: c.text2)),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: saving
                        ? null
                        : () async {
                            setBS(() => saving = true);
                            try {
                              await ref
                                  .read(authProvider.notifier)
                                  .updateProfile(
                                    name:  field == 'name'  ? ctrl.text.trim() : null,
                                    about: field == 'about' ? ctrl.text.trim() : null,
                                  );
                              if (ctx.mounted) Navigator.pop(ctx);
                            } catch (e) {
                              if (ctx.mounted) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(content: Text('Error: $e')));
                              }
                            } finally {
                              setBS(() => saving = false);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: c.green,
                        foregroundColor: Colors.white),
                    child: saving
                        ? const SizedBox(
                            width: 16, height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Text('Save'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  // ── Avatar emoji picker ────────────────────────────────────────────────────

  void _pickAvatar(BuildContext context, WidgetRef ref, AppColors c) {
    const emojis = [
      '🦸‍♂️','🦸‍♀️','🧑‍💻','👨‍🎓','👩‍🎓','🧑‍🏫','👨‍🔬','👩‍🔬',
      '🧑‍🎨','👨‍🍳','👩‍🍳','🧑‍🚀','🦊','🐼','🦁','🐯',
      '🦋','🌟','🔥','⚡','🌈','🎯','🎸','🏆',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                  width: 36, height: 4,
                  decoration: BoxDecoration(
                      color: c.bg4,
                      borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 14),
            Text('Choose Avatar',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: c.text)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: emojis.map((emoji) => GestureDetector(
                onTap: () async {
                  Navigator.pop(context);
                  try {
                    await ref
                        .read(authProvider.notifier)
                        .updateProfile(avatar: emoji);
                  } catch (_) {}
                },
                child: Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                      color: c.bg3,
                      borderRadius: BorderRadius.circular(12)),
                  alignment: Alignment.center,
                  child: Text(emoji,
                      style: const TextStyle(fontSize: 28)),
                ),
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
