import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../providers/auth_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  RegisterScreen  –  Phone number entry
//  Shows country code picker + phone field, then goes to OTP
// ─────────────────────────────────────────────────────────────────────────────
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _phoneCtrl = TextEditingController();
  final _focusNode = FocusNode();
  bool _loading = false;

  String _countryCode = '+91';
  String _countryFlag = '🇮🇳';
  String _countryName = 'India';

  static const _countries = [
    {'code': '+91', 'flag': '🇮🇳', 'name': 'India'},
    {'code': '+1', 'flag': '🇺🇸', 'name': 'United States'},
    {'code': '+44', 'flag': '🇬🇧', 'name': 'United Kingdom'},
    {'code': '+971', 'flag': '🇦🇪', 'name': 'UAE'},
    {'code': '+966', 'flag': '🇸🇦', 'name': 'Saudi Arabia'},
    {'code': '+60', 'flag': '🇲🇾', 'name': 'Malaysia'},
    {'code': '+65', 'flag': '🇸🇬', 'name': 'Singapore'},
    {'code': '+61', 'flag': '🇦🇺', 'name': 'Australia'},
    {'code': '+49', 'flag': '🇩🇪', 'name': 'Germany'},
    {'code': '+33', 'flag': '🇫🇷', 'name': 'France'},
    {'code': '+81', 'flag': '🇯🇵', 'name': 'Japan'},
    {'code': '+86', 'flag': '🇨🇳', 'name': 'China'},
    {'code': '+55', 'flag': '🇧🇷', 'name': 'Brazil'},
    {'code': '+27', 'flag': '🇿🇦', 'name': 'South Africa'},
    {'code': '+234', 'flag': '🇳🇬', 'name': 'Nigeria'},
  ];

  bool get _canProceed => _phoneCtrl.text.trim().length >= 8;

  void _pickCountry() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.of(context).bg2,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CountryPickerSheet(
        countries: _countries,
        selected: _countryCode,
        onSelect: (c) {
          setState(() {
            _countryCode = c['code']!;
            _countryFlag = c['flag']!;
            _countryName = c['name']!;
          });
          context.pop();
        },
      ),
    );
  }

  Future<void> _sendOtp() async {
    if (!_canProceed) return;

    final authNotifier = ref.read(authProvider.notifier);

    setState(() => _loading = true);
    final fullNumber = '$_countryCode ${_phoneCtrl.text.trim()}';
    final flag = _countryFlag;

    try {
      final success = await authNotifier.sendOtp(fullNumber);

      debugPrint('OTP RESULT = $success');

      if (!mounted) return;

      setState(() => _loading = false);

      if (success) {
        context.push(
          '/otp',
          extra: {
            'phone': fullNumber,
            'flag': flag,
          },
        );
      }
    } catch (e) {
      debugPrint(e.toString());

      if (!mounted) return;

      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _focusNode.dispose();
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
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? c.text : c.greenDark),
          onPressed: () => context.pop(),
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
            children: [
              const SizedBox(height: 32),

              // ── Title ──────────────────────────────────────────────────────
              Text(
                'Enter your phone number',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "${AppTheme.appName} will send to Whatsapp message to verify your phone number.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: c.text2, height: 1.5),
              ),
              const SizedBox(height: 36),

              // ── Country picker row ─────────────────────────────────────────
              GestureDetector(
                onTap: _pickCountry,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: c.green, width: 2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(_countryFlag, style: TextStyle(fontSize: 22)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _countryName,
                          style: TextStyle(
                            fontSize: 16,
                            color: c.text,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Icon(Icons.arrow_drop_down, color: c.green),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ── Phone field ────────────────────────────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Code
                  GestureDetector(
                    onTap: _pickCountry,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: c.green, width: 2),
                        ),
                      ),
                      child: Text(
                        _countryCode,
                        style: TextStyle(
                          fontSize: 16,
                          color: c.text,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Number
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: c.green, width: 2),
                        ),
                      ),
                      child: TextField(
                        controller: _phoneCtrl,
                        focusNode: _focusNode,
                        autofocus: true,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(12),
                        ],
                        style: TextStyle(
                          fontSize: 18,
                          color: c.text,
                          letterSpacing: 2,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Phone number',
                          hintStyle: TextStyle(
                            color: c.text3,
                            fontSize: 16,
                            letterSpacing: 0,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                        ),
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) => _sendOtp(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.center,
                child: Text(
                  'Carrier charges may apply',
                  style: TextStyle(fontSize: 12, color: c.text3),
                ),
              ),

              const Spacer(),

              // ── Next button ────────────────────────────────────────────────
              AnimatedOpacity(
                opacity: _canProceed ? 1.0 : 0.45,
                duration: const Duration(milliseconds: 200),
                child: SizedBox(
                  width: 200,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _loading
                        ? null
                        : (_canProceed ? _sendOtp : null),
                    // onPressed: _canProceed ? _sendOtp : null,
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
}

// ─────────────────────────────────────────────────────────────────────────────
//  Country picker bottom sheet
// ─────────────────────────────────────────────────────────────────────────────
class _CountryPickerSheet extends StatefulWidget {
  final List<Map<String, String>> countries;
  final String selected;
  final ValueChanged<Map<String, String>> onSelect;
  const _CountryPickerSheet({
    required this.countries,
    required this.selected,
    required this.onSelect,
  });

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  String _query = '';

  List<Map<String, String>> get _filtered => widget.countries
      .where(
        (c) =>
            c['name']!.toLowerCase().contains(_query.toLowerCase()) ||
            c['code']!.contains(_query),
      )
      .toList();

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      expand: false,
      builder: (_, sc) => Column(
        children: [
          const SizedBox(height: 8),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: c.bg4,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Select Country',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Search
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: c.bg3,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Icon(Icons.search, size: 18, color: Colors.grey),
                  ),
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _query = v),
                      style: TextStyle(color: c.text, fontSize: 15),
                      decoration: InputDecoration(
                        hintText: 'Search country',
                        hintStyle: TextStyle(color: c.text3, fontSize: 15),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              controller: sc,
              itemCount: _filtered.length,
              itemBuilder: (_, i) {
                final country = _filtered[i];
                final isSelected = country['code'] == widget.selected;
                return InkWell(
                  onTap: () => widget.onSelect(country),
                  child: Container(
                    color: isSelected ? c.green.withOpacity(0.1) : null,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Text(country['flag']!, style: TextStyle(fontSize: 24)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            country['name']!,
                            style: TextStyle(fontSize: 16, color: c.text),
                          ),
                        ),
                        Text(
                          country['code']!,
                          style: TextStyle(
                            fontSize: 15,
                            color: c.text2,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (isSelected) ...[
                          const SizedBox(width: 8),
                          Icon(Icons.check, color: c.green, size: 18),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Confirm number dialog
// ─────────────────────────────────────────────────────────────────────────────
class _ConfirmDialog extends StatelessWidget {
  final String number;
  final AppColors colors;
  const _ConfirmDialog({required this.number, required this.colors});

  @override
  Widget build(BuildContext context) {
    final c = colors;
    return AlertDialog(
      backgroundColor: c.bg2,
      title: Text(
        'Is this your number?',
        style: TextStyle(color: c.text, fontWeight: FontWeight.w700),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            "${AppTheme.appName} will send to Whatsapp message to verify your phone number.",
            style: TextStyle(fontSize: 14, color: c.text2, height: 1.5),
          ),
          const SizedBox(height: 12),
          Text(
            number,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: c.text,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => context.pop(false),
          child: Text(
            'Edit',
            style: TextStyle(color: c.green, fontWeight: FontWeight.w600),
          ),
        ),
        ElevatedButton(
          onPressed: () => context.pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: c.green,
            foregroundColor: Colors.white,
          ),
          child: Text('OK'),
        ),
      ],
    );
  }
}
