import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import 'profile_setup_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  OtpScreen  –  4-digit OTP entry + resend timer + auto-verify
// ─────────────────────────────────────────────────────────────────────────────
class OtpScreen extends ConsumerStatefulWidget {
  final String phone;
  final String countryFlag;
  const OtpScreen({super.key, required this.phone, required this.countryFlag});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> with TickerProviderStateMixin {
  final List<TextEditingController> _ctrls = List.generate(
    4,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _nodes = List.generate(4, (_) => FocusNode());

  int _resendSecs = 30;
  Timer? _timer;
  bool _verifying = false;
  bool _verified = false;
  bool _error = false;

  late AnimationController _successCtrl;
  late Animation<double> _successScale;
  late AnimationController _shakeCtrl;
  late Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();

    _successCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _successScale = CurvedAnimation(
      parent: _successCtrl,
      curve: Curves.elasticOut,
    ).drive(Tween(begin: 0.0, end: 1.0));

    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 12.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 12.0, end: -12.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -12.0, end: 8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: -8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 0.0), weight: 1),
    ]).animate(_shakeCtrl);

    _startResendTimer();
    // Auto-focus first box
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _nodes[0].requestFocus();
    });
  }

  void _startResendTimer() {
    _timer?.cancel();
    setState(() => _resendSecs = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        if (_resendSecs > 0) {
          _resendSecs--;
        } else {
          t.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    for (final c in _ctrls) c.dispose();
    for (final n in _nodes) n.dispose();
    _timer?.cancel();
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    super.dispose();
  }

  String get _otp => _ctrls.map((c) => c.text).join();
  bool get _complete => _otp.length == 4;

  void _onDigitInput(int index, String value) {
    if (value.length == 4) {
      // Paste / auto-fill
      for (int i = 0; i < 4; i++) {
        _ctrls[i].text = value[i];
      }
      _nodes[3].requestFocus();
      setState(() {});
      _verify();
      return;
    }
    if (value.isNotEmpty && index < 3) {
      _nodes[index + 1].requestFocus();
    }
    setState(() {});
    if (_complete) _verify();
  }

  void _onBackspace(int index) {
    if (_ctrls[index].text.isEmpty && index > 0) {
      _ctrls[index - 1].clear();
      _nodes[index - 1].requestFocus();
      setState(() {});
    }
  }

  Future<void> _verify() async {
    if (!_complete || _verifying) return;
    setState(() {
      _verifying = true;
      _error = false;
    });

    final success = await ref.read(authProvider.notifier).verifyOtp(widget.phone, _otp);
    if (!mounted) return;

    if (!success) {
      setState(() {
        _verifying = false;
        _error = true;
      });
      _shakeCtrl.forward(from: 0);
      for (final c in _ctrls) c.clear();
      _nodes[0].requestFocus();
    } else {
      setState(() {
        _verifying = false;
        _verified = true;
      });
      _successCtrl.forward();
      await Future.delayed(const Duration(milliseconds: 1000));
      if (mounted) {
        context.go('/profile-setup');
      }
    }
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
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? c.text : c.greenDark),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () {},
            child: Text(
              'Help',
              style: TextStyle(
                color: isDark ? c.green : c.greenDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 32),
              // Title
              Text(
                'Verifying your number',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
              const SizedBox(height: 12),

              // Subtitle
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(fontSize: 14, color: c.text2, height: 1.6),
                  children: [
                    TextSpan(text: 'We have sent an SMS with a code to\n'),
                    TextSpan(
                      text: '${widget.countryFlag}  ${widget.phone}',
                      style: TextStyle(
                        color: c.text,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // ── OTP boxes ─────────────────────────────────────────────────
              if (_verified)
                Expanded(
                  child: Center(
                    child: ScaleTransition(
                      scale: _successScale,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: c.green.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.check_circle_rounded,
                              color: c.green,
                              size: 48,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Verified!',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: c.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                AnimatedBuilder(
                  animation: _shakeAnim,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(_shakeAnim.value, 0),
                    child: child,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(
                      4,
                      (i) => _OtpBox(
                        controller: _ctrls[i],
                        focusNode: _nodes[i],
                        hasError: _error,
                        colors: c,
                        onChanged: (v) => _onDigitInput(i, v),
                        onBackspace: () => _onBackspace(i),
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              // Error text
              if (_error)
                Text(
                  'Wrong code. Try again.',
                  style: TextStyle(
                    color: c.red,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),

              // Verifying indicator
              if (_verifying)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: c.green,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Verifying…',
                        style: TextStyle(color: c.text2, fontSize: 14),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 32),

              // ── Resend section ────────────────────────────────────────────
              if (!_verified && !_verifying) ...[
                Text(
                  'Didn\'t receive the code?',
                  style: TextStyle(fontSize: 14, color: c.text2),
                ),
                const SizedBox(height: 8),

                _resendSecs > 0
                    ? Text(
                        'Resend in ${_resendSecs}s',
                        style: TextStyle(fontSize: 14, color: c.text3),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _ResendBtn(
                            icon: Icons.message_outlined,
                            label: 'Resend SMS',
                            color: c.green,
                            onTap: () {
                              _startResendTimer();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('OTP resent via SMS'),
                                  backgroundColor: c.green,
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 16),
                          _ResendBtn(
                            icon: Icons.call_outlined,
                            label: 'Call me',
                            color: c.green,
                            onTap: () {
                              _startResendTimer();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Calling your number…'),
                                  backgroundColor: c.green,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
              ],

              const Spacer(),

              // ── Enter code manually button ────────────────────────────────
              if (!_verified) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _complete && !_verifying ? _verify : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.green,
                        disabledBackgroundColor: c.green.withOpacity(0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'VERIFY',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _complete && !_verifying
                              ? Colors.white
                              : Colors.white60,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Single OTP digit box
// ─────────────────────────────────────────────────────────────────────────────
class _OtpBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError;
  final AppColors colors;
  final ValueChanged<String> onChanged;
  final VoidCallback onBackspace;

  const _OtpBox({
    required this.controller,
    required this.focusNode,
    required this.hasError,
    required this.colors,
    required this.onChanged,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    final isFocused = focusNode.hasFocus;
    final hasValue = controller.text.isNotEmpty;
    final c = colors;

    Color borderColor;
    if (hasError)
      borderColor = c.red;
    else if (isFocused)
      borderColor = c.green;
    else if (hasValue)
      borderColor = c.text3;
    else
      borderColor = c.bg4;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: c.bg3,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: borderColor, width: isFocused ? 2 : 1.5),
      ),
      child: RawKeyboardListener(
        focusNode: FocusNode(),
        onKey: (e) {
          if (e is RawKeyDownEvent &&
              e.logicalKey == LogicalKeyboardKey.backspace &&
              controller.text.isEmpty) {
            onBackspace();
          }
        },
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          maxLength: 4, // allow paste of 6 digits at once
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: hasError ? c.red : c.text,
          ),
          decoration: InputDecoration(
            counterText: '',
            border: InputBorder.none,
            isDense: true,
          ),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Resend option button
// ─────────────────────────────────────────────────────────────────────────────
class _ResendBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ResendBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
