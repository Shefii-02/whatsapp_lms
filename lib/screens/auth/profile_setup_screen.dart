import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../providers/auth_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  ProfileSetupScreen  –  After successful OTP, user sets name + photo
// ─────────────────────────────────────────────────────────────────────────────
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _parentCtrl = TextEditingController();


  bool _loading = false;
  bool _obscurePassword = true;

  // Avatar emoji picker (simplified; replace with image_picker in production)
  String _avatar = '🦸‍♂️';
  static const _avatars = [
    '🦸‍♂️',
    '🦸‍♀️',
    '🧑‍💻',
    '👨‍🎨',
    '👩‍🎨',
    '🧔',
    '👱‍♀️',
    '👨‍🔬',
    '👩‍🔬',
    '🧑‍🚀',
  ];

  bool get _canContinue =>
      _nameCtrl.text.trim().isNotEmpty &&
          _emailCtrl.text.trim().isNotEmpty &&
          _passwordCtrl.text.trim().length >= 6 &&
          _parentCtrl.text.trim().isNotEmpty;

  Future<void> _finish() async {
    if (!_canContinue) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    final success = await ref.read(authProvider.notifier).setupProfile(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      parentName: _parentCtrl.text.trim(),
      password: _passwordCtrl.text.trim(),
      avatar: _avatar,
    );
    if (!mounted) return;
    setState(() => _loading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Account created! Welcome!'),
        ),
      );
      context.go('/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to save profile. Please check details.'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _parentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: c.bg2,
      appBar: AppBar(
        backgroundColor: c.bg2,
        elevation: 0,
        title: Text(
          'Profile info',
          style: TextStyle(
            color: isDark ? c.text : c.greenDark,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const SizedBox(height: 24),

              Text(
                'Please provide your name and an optional profile photo',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: c.text2, height: 1.5),
              ),
              const SizedBox(height: 36),

              // ── Avatar picker ──────────────────────────────────────────────
              GestureDetector(
                onTap: () => _pickAvatar(context, c),
                child: Stack(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: c.bg3,
                        shape: BoxShape.circle,
                        border: Border.all(color: c.green, width: 3),
                      ),
                      alignment: Alignment.center,
                      child: Text(_avatar, style: TextStyle(fontSize: 46)),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: c.green,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.bg2, width: 2),
                        ),
                        child: Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),

              // ── Name field ─────────────────────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.green, width: 2)),
                ),
                child:
                Column(
                  children: [
                    // ── Name ─────────────────────────────
                    _buildField(
                      controller: _nameCtrl,
                      hint: 'Your name',
                      icon: Icons.person_outline,
                      c: c,
                    ),

                    const SizedBox(height: 18),

                    // ── Email ────────────────────────────
                    _buildField(
                      controller: _emailCtrl,
                      hint: 'Email address',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      c: c,
                    ),

                    const SizedBox(height: 18),

                    // ── Parent Name ──────────────────────
                    _buildField(
                      controller: _parentCtrl,
                      hint: 'Parent name',
                      icon: Icons.family_restroom_outlined,
                      c: c,
                    ),

                    const SizedBox(height: 18),

                    // ── Password ─────────────────────────
                    Container(
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: c.green, width: 2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _passwordCtrl,
                              obscureText: _obscurePassword,
                              onChanged: (_) => setState(() {}),
                              style: TextStyle(
                                fontSize: 17,
                                color: c.text,
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Password',
                                hintStyle: TextStyle(
                                  color: c.text3,
                                  fontSize: 17,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),

                          IconButton(
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: c.text3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${_nameCtrl.text.length}/25',
                  style: TextStyle(fontSize: 12, color: c.text3),
                ),
              ),

              const Spacer(),

              // ── Next button ────────────────────────────────────────────────
              AnimatedOpacity(
                opacity: _canContinue ? 1.0 : 0.45,
                duration: const Duration(milliseconds: 200),
                child: SizedBox(
                  width: 200,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _canContinue ? _finish : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.green,
                      disabledBackgroundColor: c.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      elevation: 0,
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : Text(
                            'NEXT',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: 1,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  void _pickAvatar(BuildContext context, AppColors c) {
    showModalBottomSheet(
      context: context,
      backgroundColor: c.bg2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose avatar',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _avatars
                  .map(
                    (emoji) => GestureDetector(
                      onTap: () {
                        setState(() => _avatar = emoji);
                        Navigator.pop(context);
                      },
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: _avatar == emoji
                              ? c.green.withOpacity(0.15)
                              : c.bg3,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _avatar == emoji
                                ? c.green
                                : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(emoji, style: TextStyle(fontSize: 28)),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.photo_camera_outlined),
                label: Text('Take photo / Choose from gallery'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: c.green,
                  side: BorderSide(color: c.green),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required AppColors c,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: c.green, width: 2),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              onChanged: (_) => setState(() {}),
              style: TextStyle(
                fontSize: 17,
                color: c.text,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  color: c.text3,
                  fontSize: 17,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 12,
                ),
              ),
            ),
          ),

          Icon(
            icon,
            color: c.text3,
            size: 22,
          ),
        ],
      ),
    );
  }
}

