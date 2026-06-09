// lib/theme/app_theme.dart
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  AppColors — supports BOTH:
//    • AppColors.of(context)  for theme-aware screens (welcome, register, otp…)
//    • AppColors.green        static constants for non-widget code
// ─────────────────────────────────────────────────────────────────────────────
class AppColors extends ThemeExtension<AppColors> {
  final Color bg;
  final Color bg2;
  final Color bg3;
  final Color bg4;
  final Color msgOut;
  final Color msgIn;
  final Color text;
  final Color text2;
  final Color text3;
  final Color green;
  final Color greenDark;
  final Color greenL;
  final Color red;
  final Color blue;
  final Color divider;
  final Color reactionBg;

  const AppColors({
    required this.bg,
    required this.bg2,
    required this.bg3,
    required this.bg4,
    required this.msgOut,
    required this.msgIn,
    required this.text,
    required this.text2,
    required this.text3,
    required this.green,
    required this.greenDark,
    required this.greenL,
    required this.red,
    required this.blue,
    required this.divider,
    required this.reactionBg,
  });

  // ── Convenience accessor ──────────────────────────────────────────────────
  static AppColors of(BuildContext context) {
    return Theme.of(context).extension<AppColors>()!;
  }

  // ── Static constants (dark palette) — keep for non-widget code ────────────
  static const Color staticBg       = Color(0xFF0B141A);
  static const Color staticBg2      = Color(0xFF1F2C34);
  static const Color staticBg3      = Color(0xFF2A3942);
  static const Color staticBg4      = Color(0xFF182229);
  static const Color staticMsgOut   = Color(0xFF005C4B);
  static const Color staticMsgIn    = Color(0xFF1F2C34);
  static const Color staticText     = Color(0xFFE9EDEF);
  static const Color staticText2    = Color(0xFF8696A0);
  static const Color staticText3    = Color(0xFF667781);

  // These match the static names used by widgets.dart / chat_screen.dart
  // e.g. AppColors.green, AppColors.bg, AppColors.text2, etc.
  static const Color bg_s         = Color(0xFF0B141A);
  static const Color bg2_s        = Color(0xFF1F2C34);
  static const Color bg3_s        = Color(0xFF2A3942);
  static const Color bg4_s        = Color(0xFF182229);
  static const Color msgOut_s     = Color(0xFF005C4B);
  static const Color msgIn_s      = Color(0xFF1F2C34);
  static const Color text_s       = Color(0xFFE9EDEF);
  static const Color text2_s      = Color(0xFF8696A0);
  static const Color text3_s      = Color(0xFF667781);
  static const Color green_s      = Color(0xFF00A884);
  static const Color greenDark_s  = Color(0xFF075E54);
  static const Color greenL_s       = Color(0xFF06CF9C);
  static const Color red_s          = Color(0xFFFF3B30);
  static const Color blue_s     = Color(0xFF53BDEB);
  static const Color divider_s    = Color(0xFF2A3942);
  static const Color reactionBg_s = Color(0xFF233138);

  // ── Dark theme instance ───────────────────────────────────────────────────
  static const AppColors dark = AppColors(
    bg:         Color(0xFF0B141A),
    bg2:        Color(0xFF1F2C34),
    bg3:        Color(0xFF2A3942),
    bg4:        Color(0xFF182229),
    msgOut:     Color(0xFF005C4B),
    msgIn:      Color(0xFF1F2C34),
    text:       Color(0xFFE9EDEF),
    text2:      Color(0xFF8696A0),
    text3:      Color(0xFF667781),
    green:      Color(0xFF00A884),
    greenDark:  Color(0xFF075E54),
    greenL:     Color(0xFF06CF9C),
    red:        Color(0xFFFF3B30),
    blue:       Color(0xFF53BDEB),
    divider:    Color(0xFF2A3942),
    reactionBg: Color(0xFF233138),
  );

  // ── Light theme instance ──────────────────────────────────────────────────
  static const AppColors light = AppColors(
    bg:         Color(0xFFFFFFFF),
    bg2:        Color(0xFFF0F2F5),
    bg3:        Color(0xFFE9EDEF),
    bg4:        Color(0xFFD1D7DB),
    msgOut:     Color(0xFFD9FDD3),
    msgIn:      Color(0xFFFFFFFF),
    text:       Color(0xFF111B21),
    text2:      Color(0xFF54656F),
    text3:      Color(0xFF8696A0),
    green:      Color(0xFF00A884),
    greenDark:  Color(0xFF075E54),
    greenL:     Color(0xFF06CF9C),
    red:        Color(0xFFFF3B30),
    blue:       Color(0xFF53BDEB),
    divider:    Color(0xFFE9EDEF),
    reactionBg: Color(0xFFFFFFFF),
  );

  @override
  AppColors copyWith({
    Color? bg, Color? bg2, Color? bg3, Color? bg4,
    Color? msgOut, Color? msgIn,
    Color? text, Color? text2, Color? text3,
    Color? green, Color? greenDark, Color? greenL,
    Color? red, Color? blue, Color? divider, Color? reactionBg,
  }) {
    return AppColors(
      bg:         bg         ?? this.bg,
      bg2:        bg2        ?? this.bg2,
      bg3:        bg3        ?? this.bg3,
      bg4:        bg4        ?? this.bg4,
      msgOut:     msgOut     ?? this.msgOut,
      msgIn:      msgIn      ?? this.msgIn,
      text:       text       ?? this.text,
      text2:      text2      ?? this.text2,
      text3:      text3      ?? this.text3,
      green:      green      ?? this.green,
      greenDark:  greenDark  ?? this.greenDark,
      greenL:     greenL     ?? this.greenL,
      red:        red        ?? this.red,
      blue:       blue       ?? this.blue,
      divider:    divider    ?? this.divider,
      reactionBg: reactionBg ?? this.reactionBg,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      bg:         Color.lerp(bg,         other.bg,         t)!,
      bg2:        Color.lerp(bg2,        other.bg2,        t)!,
      bg3:        Color.lerp(bg3,        other.bg3,        t)!,
      bg4:        Color.lerp(bg4,        other.bg4,        t)!,
      msgOut:     Color.lerp(msgOut,     other.msgOut,     t)!,
      msgIn:      Color.lerp(msgIn,      other.msgIn,      t)!,
      text:       Color.lerp(text,       other.text,       t)!,
      text2:      Color.lerp(text2,      other.text2,      t)!,
      text3:      Color.lerp(text3,      other.text3,      t)!,
      green:      Color.lerp(green,      other.green,      t)!,
      greenDark:  Color.lerp(greenDark,  other.greenDark,  t)!,
      greenL:     Color.lerp(greenL,     other.greenL,     t)!,
      red:        Color.lerp(red,        other.red,        t)!,
      blue:       Color.lerp(blue,       other.blue,       t)!,
      divider:    Color.lerp(divider,    other.divider,    t)!,
      reactionBg: Color.lerp(reactionBg, other.reactionBg, t)!,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  AppTheme
// ─────────────────────────────────────────────────────────────────────────────
class AppTheme {
  AppTheme._();

  static const String appName = 'Nexus App';

  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0B141A),
    colorScheme: const ColorScheme.dark(
      primary:   Color(0xFF00A884),
      secondary: Color(0xFF06CF9C),
      surface:   Color(0xFF1F2C34),
      error:     Color(0xFFFF3B30),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF1F2C34),
      elevation: 0,
      iconTheme: IconThemeData(color: Color(0xFF8696A0)),
      titleTextStyle: TextStyle(
        color: Color(0xFFE9EDEF),
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    dividerColor: const Color(0xFF2A3942),
    fontFamily: 'Roboto',
    extensions: const [AppColors.dark],
  );

  static ThemeData get light => ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFFFFFFF),
    colorScheme: const ColorScheme.light(
      primary:   Color(0xFF00A884),
      secondary: Color(0xFF06CF9C),
      surface:   Color(0xFFF0F2F5),
      error:     Color(0xFFFF3B30),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFF0F2F5),
      elevation: 0,
      iconTheme: IconThemeData(color: Color(0xFF54656F)),
      titleTextStyle: TextStyle(
        color: Color(0xFF111B21),
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    dividerColor: const Color(0xFFE9EDEF),
    fontFamily: 'Roboto',
    extensions: const [AppColors.light],
  );
}
