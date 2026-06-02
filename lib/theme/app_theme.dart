import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  AppColors — semantic tokens, resolved per brightness
// ─────────────────────────────────────────────────────────────────────────────
class AppColors {
  final Color bg;
  final Color bg2;
  final Color bg3;
  final Color bg4;
  final Color text;
  final Color text2;
  final Color text3;
  final Color msgOut;
  final Color msgIn;
  final Color divider;
  final Color inputBg;
  final Color headerBg;
  final Color green;
  final Color greenDark;
  final Color blue;
  final Color red;
  final Color yellow;

  const AppColors._({
    required this.bg,
    required this.bg2,
    required this.bg3,
    required this.bg4,
    required this.text,
    required this.text2,
    required this.text3,
    required this.msgOut,
    required this.msgIn,
    required this.divider,
    required this.inputBg,
    required this.headerBg,
    required this.green,
    required this.greenDark,
    required this.blue,
    required this.red,
    required this.yellow,
  });

  // ── Dark (default WhatsApp dark) ────────────────────────────────────────────
  static const dark = AppColors._(
    bg: Color(0xFF111B21),
    bg2: Color(0xFF1F2C34),
    bg3: Color(0xFF2A3942),
    bg4: Color(0xFF3B4A54),
    text: Color(0xFFE9EDEF),
    text2: Color(0xFF8696A0),
    text3: Color(0xFF667781),
    msgOut: Color(0xFF005C4B),
    msgIn: Color(0xFF1F2C34),
    divider: Color(0xFF2A3942),
    inputBg: Color(0xFF2A3942),
    headerBg: Color(0xFF1F2C34),
    green: Color(0xFF00A884),
    greenDark: Color(0xFF025144),
    blue: Color(0xFF53BDEB),
    red: Color(0xFFF15C6D),
    yellow: Color(0xFFFFD279),
  );

  // ── Light ────────────────────────────────────────────────────────────────────
  static const light = AppColors._(
    bg: Color(0xFFECE5DD), // WhatsApp light chat wallpaper
    bg2: Color(0xFFFFFFFF),
    bg3: Color(0xFFF0F2F5),
    bg4: Color(0xFFDDE1E7),
    text: Color(0xFF111B21),
    text2: Color(0xFF54656F),
    text3: Color(0xFF8696A0),
    msgOut: Color(0xFFDCF8C6),
    msgIn: Color(0xFFFFFFFF),
    divider: Color(0xFFE9EDEF),
    inputBg: Color(0xFFF0F2F5),
    headerBg: Color(0xFF008069), // WhatsApp green header in light
    green: Color(0xFF25D366),
    greenDark: Color(0xFF075E54),
    blue: Color(0xFF34B7F1),
    red: Color(0xFFEB4D4D),
    yellow: Color(0xFFFFD279),
  );

  static AppColors of(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? dark : light;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  ThemeData factory
// ─────────────────────────────────────────────────────────────────────────────
class AppTheme {
  static const appName = 'Nexus App';

  static ThemeData dark() => _build(Brightness.dark, AppColors.dark);
  static ThemeData light() => _build(Brightness.light, AppColors.light);

  static ThemeData _build(Brightness brightness, AppColors c) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: false,
      brightness: brightness,
      scaffoldBackgroundColor: c.bg,
      primaryColor: c.green,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.green,
        onPrimary: Colors.white,
        secondary: c.blue,
        onSecondary: Colors.white,
        error: c.red,
        onError: Colors.white,
        surface: c.bg2,
        onSurface: c.text,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? c.bg2 : c.headerBg,
        foregroundColor: Colors.white,
        elevation: 0,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.light,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
      ),
      dividerColor: c.divider,
      fontFamily: 'SF Pro Text',
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: TextStyle(color: c.text3, fontSize: 15),
        border: InputBorder.none,
        isDense: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.green,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          textStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: isDark ? c.bg2 : c.bg2,
        selectedItemColor: c.green,
        unselectedItemColor: c.text3,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? c.green : c.bg4,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  ThemeNotifier — holds user preference
// ─────────────────────────────────────────────────────────────────────────────
class ThemeNotifier extends ChangeNotifier {
  // null = follow system, true = dark, false = light
  bool? _forceDark;

  ThemeMode get themeMode {
    if (_forceDark == null) return ThemeMode.system;
    return _forceDark! ? ThemeMode.dark : ThemeMode.light;
  }

  bool? get forceDark => _forceDark;

  void setSystem() {
    _forceDark = null;
    notifyListeners();
  }

  void setDark() {
    _forceDark = true;
    notifyListeners();
  }

  void setLight() {
    _forceDark = false;
    notifyListeners();
  }

  void toggle(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    _forceDark = !isDark;
    notifyListeners();
  }

  String get label {
    if (_forceDark == null) return 'System default';
    return _forceDark! ? 'Dark' : 'Light';
  }
}
