// lib/screens/settings/profile_manage_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';
import '../../providers/auth_provider.dart';

class ProfileManageScreen extends ConsumerWidget {
  const ProfileManageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c          = AppColors.of(context);
    final auth       = ref.watch(authProvider);
    final name       = auth.user?['name']        as String? ?? 'User';
    final email      = auth.user?['email']       as String? ?? '';
    final phone      = auth.user?['phone']       as String? ?? '';
    final about      = auth.user?['about']       as String? ?? '';
    final parentName = auth.user?['parent_name'] as String? ?? '';
    final avatarUrl  = auth.user?['avatar_url']  as String?;  // real image URL from server

    return Scaffold(
      backgroundColor: c.bg,
      appBar: AppBar(
        backgroundColor: c.bg,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: c.text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('My Account',
            style: TextStyle(
                color: c.text, fontWeight: FontWeight.w700, fontSize: 18)),
        actions: [
          // ── Top edit button ──────────────────────────────────────────────
          TextButton(
            onPressed: () => _EditAllSheet.show(
              context, ref, c,
              name:       name,
              email:      email,
              about:      about,
              parentName: parentName,
              avatarUrl:  avatarUrl,
            ),
            child: Text('Edit',
                style: TextStyle(
                    color: c.green,
                    fontWeight: FontWeight.w600,
                    fontSize: 15)),
          ),
        ],
      ),
      body: ListView(
        children: [

          // ── Avatar ──────────────────────────────────────────────────────
          Container(
            color: c.bg,
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: _AvatarWidget(avatarUrl: avatarUrl, c: c),
            ),
          ),

          const SizedBox(height: 4),

          // ── PROFILE GROUP ───────────────────────────────────────────────
          _sectionLabel('PROFILE', c),
          Container(
            color: c.bg,
            child: Column(children: [
              _Row(label: 'Name',               value: name,
                  icon: Icons.person_outline,
                  onTap: () => _EditAllSheet.show(context, ref, c,
                      name: name, email: email, about: about,
                      parentName: parentName, avatarUrl: avatarUrl)),
              _Div(c),
              _Row(label: 'About',
                  value: about.isEmpty ? 'Not set' : about,
                  icon: Icons.info_outline,
                  dim: about.isEmpty,
                  onTap: () => _EditAllSheet.show(context, ref, c,
                      name: name, email: email, about: about,
                      parentName: parentName, avatarUrl: avatarUrl)),
              _Div(c),
              _Row(label: 'Parent / Guardian',
                  value: parentName.isEmpty ? 'Not set' : parentName,
                  icon: Icons.family_restroom_outlined,
                  dim: parentName.isEmpty,
                  onTap: () => _EditAllSheet.show(context, ref, c,
                      name: name, email: email, about: about,
                      parentName: parentName, avatarUrl: avatarUrl)),
            ]),
          ),

          const SizedBox(height: 8),

          // ── CONTACT GROUP ───────────────────────────────────────────────
          _sectionLabel('CONTACT', c),
          Container(
            color: c.bg,
            child: Column(children: [
              _Row(label: 'Email',
                  value: email.isEmpty ? 'Not set' : email,
                  icon: Icons.email_outlined,
                  dim: email.isEmpty,
                  onTap: () => _EditAllSheet.show(context, ref, c,
                      name: name, email: email, about: about,
                      parentName: parentName, avatarUrl: avatarUrl)),
              _Div(c),
              _Row(label: 'Phone',
                  value: phone.isEmpty ? '—' : phone,
                  icon: Icons.phone_outlined,
                  readOnly: true,
                  onTap: () => _phoneSheet(context, c, phone)),
            ]),
          ),

          const SizedBox(height: 32),

          // ── LOG OUT ─────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _Btn(
              label: 'Log Out',
              icon:  Icons.logout_rounded,
              color: c.green,
              onTap: () => _ConfirmSheet.show(context, c,
                icon:  Icons.logout_rounded,
                color: c.green,
                title: 'Log Out?',
                body:  'You will need to verify your phone number again to sign in.',
                confirmLabel: 'Log Out',
                onConfirm: () async {
                  Navigator.pop(context);
                  await ref.read(authProvider.notifier).logout();
                },
              ),
            ),
          ),
          const SizedBox(height: 10),

          // ── DELETE ACCOUNT ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _Btn(
              label: 'Delete Account',
              icon:  Icons.delete_outline_rounded,
              color: c.red,
              onTap: () => _ConfirmSheet.show(context, c,
                icon:  Icons.delete_forever_rounded,
                color: c.red,
                title: 'Delete Account?',
                body:  'This permanently deletes your account, messages, '
                    'course history and all data. This cannot be undone.',
                confirmLabel: 'Delete My Account',
                onConfirm: () async {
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
              ),
            ),
          ),
          const SizedBox(height: 36),
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  static Widget _sectionLabel(String label, AppColors c) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
    child: Text(label,
        style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: c.green)),
  );

  void _phoneSheet(BuildContext context, AppColors c, String phone) {
    showModalBottomSheet(
      context: context,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _handle(c),
          const SizedBox(height: 22),
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
                color: c.green.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(Icons.phone_outlined, color: c.green, size: 28),
          ),
          const SizedBox(height: 14),
          Text('Phone Number',
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w700, color: c.text)),
          const SizedBox(height: 6),
          Text(phone.isEmpty ? '—' : phone,
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w500, color: c.text2)),
          const SizedBox(height: 10),
          Text(
            'To change your phone number,\nplease contact our support team.',
            style: TextStyle(fontSize: 13, color: c.text3, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: c.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('OK',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Avatar widget — shows real image if available, otherwise initials/emoji
// ─────────────────────────────────────────────────────────────────────────────

class _AvatarWidget extends StatelessWidget {
  final String? avatarUrl;
  final AppColors c;
  const _AvatarWidget({this.avatarUrl, required this.c});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88, height: 88,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: c.green, width: 2.5),
        color: c.bg3,
      ),
      child: ClipOval(
        child: avatarUrl != null && avatarUrl!.isNotEmpty
            ? Image.network(
          avatarUrl!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              Icon(Icons.person, size: 48, color: c.text3),
        )
            : Icon(Icons.person, size: 48, color: c.text3),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// _EditAllSheet  — single sheet to edit avatar + name + about + parent + email
// ─────────────────────────────────────────────────────────────────────────────

class _EditAllSheet extends StatefulWidget {
  final String   name;
  final String   email;
  final String   about;
  final String   parentName;
  final String?  avatarUrl;
  final WidgetRef ref;
  final AppColors c;

  const _EditAllSheet({
    required this.name,
    required this.email,
    required this.about,
    required this.parentName,
    required this.avatarUrl,
    required this.ref,
    required this.c,
  });

  static void show(
      BuildContext context,
      WidgetRef ref,
      AppColors c, {
        required String  name,
        required String  email,
        required String  about,
        required String  parentName,
        String?          avatarUrl,
      }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _EditAllSheet(
        name:       name,
        email:      email,
        about:      about,
        parentName: parentName,
        avatarUrl:  avatarUrl,
        ref:        ref,
        c:          c,
      ),
    );
  }

  @override
  State<_EditAllSheet> createState() => _EditAllSheetState();
}

class _EditAllSheetState extends State<_EditAllSheet> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _about;
  late final TextEditingController _parent;

  File?   _pickedImage;   // local file before upload
  bool    _saving = false;

  @override
  void initState() {
    super.initState();
    _name   = TextEditingController(text: widget.name);
    _email  = TextEditingController(text: widget.email);
    _about  = TextEditingController(text: widget.about);
    _parent = TextEditingController(text: widget.parentName);
  }

  @override
  void dispose() {
    _name.dispose(); _email.dispose();
    _about.dispose(); _parent.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
        source: ImageSource.gallery, imageQuality: 85);
    if (picked != null && mounted) {
      setState(() => _pickedImage = File(picked.path));
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      // 1. Upload image if picked
      if (_pickedImage != null) {
        // TODO: upload _pickedImage to your server and get back a URL, then:
        // await widget.ref.read(authProvider.notifier).updateProfile(avatarUrl: url);
      }

      // 2. Update text fields
      await widget.ref.read(authProvider.notifier).updateProfile(
        name:       _name.text.trim(),
        about:      _about.text.trim(),
        parentName: _parent.text.trim(),
      );

      // 3. Update email separately if changed
      if (_email.text.trim() != widget.email) {
        await widget.ref.read(authProvider.notifier).updateEmail(
            _email.text.trim());
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 20, right: 20, top: 14,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Handle
            Center(child: _handle(c)),
            const SizedBox(height: 16),

            // Title
            Text('Edit Profile',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: c.text)),
            const SizedBox(height: 20),

            // ── Avatar picker ──────────────────────────────────────────────
            Center(
              child: GestureDetector(
                onTap: _pickedImage == null && !_saving ? _pickImage : null,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 76, height: 76,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: c.green, width: 2),
                        color: c.bg3,
                      ),
                      child: ClipOval(
                        child: _pickedImage != null
                            ? Image.file(_pickedImage!, fit: BoxFit.cover)
                            : widget.avatarUrl != null &&
                            widget.avatarUrl!.isNotEmpty
                            ? Image.network(widget.avatarUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                                Icons.person,
                                size: 40,
                                color: c.text3))
                            : Icon(Icons.person,
                            size: 40, color: c.text3),
                      ),
                    ),
                    Positioned(
                      bottom: 0, right: -2,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          width: 26, height: 26,
                          decoration: BoxDecoration(
                              color: c.green,
                              shape: BoxShape.circle,
                              border: Border.all(color: c.bg2, width: 2)),
                          child: const Icon(Icons.camera_alt,
                              color: Colors.white, size: 13),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Gallery hint
            const SizedBox(height: 6),
            Center(
              child: Text('Tap to choose from gallery',
                  style: TextStyle(fontSize: 11, color: c.text3)),
            ),

            const SizedBox(height: 20),

            // ── Fields ────────────────────────────────────────────────────
            _label('Name', c),
            _input(_name, c, hint: 'Your full name'),
            const SizedBox(height: 12),

            _label('About', c),
            _input(_about, c, hint: 'Hey there!', maxLines: 3),
            const SizedBox(height: 12),

            _label('Parent / Guardian', c),
            _input(_parent, c, hint: 'Parent or guardian name'),
            const SizedBox(height: 12),

            _label('Email', c),
            _input(_email, c,
                hint:      'your@email.com',
                inputType: TextInputType.emailAddress),

            const SizedBox(height: 20),

            // ── Save button ───────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: _saving
                    ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                    : const Text('Save Changes',
                    style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Field helpers ─────────────────────────────────────────────────────────

  Widget _label(String text, AppColors c) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text,
        style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            color: c.green)),
  );

  Widget _input(
      TextEditingController ctrl,
      AppColors c, {
        required String hint,
        int maxLines = 1,
        TextInputType inputType = TextInputType.text,
      }) =>
      TextField(
        controller:   ctrl,
        maxLines:     maxLines,
        keyboardType: inputType,
        style: TextStyle(color: c.text, fontSize: 15),
        decoration: InputDecoration(
          hintText:  hint,
          hintStyle: TextStyle(color: c.text3),
          filled:    true,
          fillColor: c.bg3,
          contentPadding: const EdgeInsets.symmetric(
              horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: c.green, width: 1.5)),
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared small widgets
// ─────────────────────────────────────────────────────────────────────────────

class _Row extends StatelessWidget {
  final String       label;
  final String       value;
  final IconData     icon;
  final bool         readOnly;
  final bool         dim;
  final VoidCallback onTap;

  const _Row({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.readOnly = false,
    this.dim      = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        child: Row(children: [
          Icon(icon, size: 20, color: c.text3),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                        color: c.green)),
                const SizedBox(height: 3),
                Text(value,
                    style: TextStyle(
                        fontSize: 15,
                        color: dim ? c.text3 : c.text)),
              ],
            ),
          ),
          Icon(
            readOnly ? Icons.lock_outline : Icons.chevron_right,
            color: c.text3,
            size: readOnly ? 15 : 18,
          ),
        ]),
      ),
    );
  }
}

class _Div extends StatelessWidget {
  final AppColors c;
  const _Div(this.c);
  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, color: c.divider, indent: 56);
}

class _Btn extends StatelessWidget {
  final String       label;
  final IconData     icon;
  final Color        color;
  final VoidCallback onTap;
  const _Btn({required this.label, required this.icon,
    required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: OutlinedButton.icon(
      icon:  Icon(icon, size: 18, color: color),
      label: Text(label,
          style: TextStyle(
              color: color, fontWeight: FontWeight.w600, fontSize: 15)),
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side:    BorderSide(color: color.withOpacity(0.4)),
        shape:   RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// _ConfirmSheet
// ─────────────────────────────────────────────────────────────────────────────

class _ConfirmSheet extends StatefulWidget {
  final IconData icon;
  final Color    color;
  final String   title;
  final String   body;
  final String   confirmLabel;
  final Future<void> Function() onConfirm;

  const _ConfirmSheet({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.onConfirm,
  });

  static void show(
      BuildContext context,
      AppColors c, {
        required IconData              icon,
        required Color                 color,
        required String                title,
        required String                body,
        required String                confirmLabel,
        required Future<void> Function() onConfirm,
      }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _ConfirmSheet(
        icon: icon, color: color, title: title,
        body: body, confirmLabel: confirmLabel, onConfirm: onConfirm,
      ),
    );
  }

  @override
  State<_ConfirmSheet> createState() => _ConfirmSheetState();
}

class _ConfirmSheetState extends State<_ConfirmSheet> {
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        _handle(c),
        const SizedBox(height: 22),
        Container(
          width: 64, height: 64,
          decoration: BoxDecoration(
              color: widget.color.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(widget.icon, color: widget.color, size: 32),
        ),
        const SizedBox(height: 14),
        Text(widget.title,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.w700, color: c.text)),
        const SizedBox(height: 8),
        Text(widget.body,
            style: TextStyle(fontSize: 13, color: c.text3, height: 1.5),
            textAlign: TextAlign.center),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _loading
                ? null
                : () async {
              setState(() => _loading = true);
              await widget.onConfirm();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.color,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            child: _loading
                ? const SizedBox(width: 20, height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
                : Text(widget.confirmLabel,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 15)),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: _loading ? null : () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(color: c.text2, fontSize: 15)),
          ),
        ),
      ]),
    );
  }
}

// ── Global helpers ─────────────────────────────────────────────────────────

Widget _handle(AppColors c) => Container(
  width: 36, height: 4,
  decoration: BoxDecoration(
      color: c.bg4, borderRadius: BorderRadius.circular(2)),
);