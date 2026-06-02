import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  AppColors
//  Usage:  final c = AppColors.of(context);
//          Container(color: c.bg2)
//          Text('hi', style: TextStyle(color: c.text))
// ─────────────────────────────────────────────────────────────────────────────
class AppColors {
  AppColors._();

  // ── Dark palette ─────────────────────────────────────────────────────────────
  static const _dBg        = Color(0xFF111B21);
  static const _dBg2       = Color(0xFF1F2C34);
  static const _dBg3       = Color(0xFF2A3942);
  static const _dBg4       = Color(0xFF3B4A54);
  static const _dGreen     = Color(0xFF00A884);
  static const _dGreenDark = Color(0xFF025144);
  static const _dText      = Color(0xFFE9EDEF);
  static const _dText2     = Color(0xFF8696A0);
  static const _dText3     = Color(0xFF667781);
  static const _dMsgOut    = Color(0xFF005C4B);
  static const _dMsgIn     = Color(0xFF1F2C34);
  static const _dRed       = Color(0xFFF15C6D);
  static const _dBlue      = Color(0xFF53BDEB);
  static const _dYellow    = Color(0xFFFFD279);
  static const _dDivider   = Color(0xFF2A3942);
  static const _dInputFill = Color(0xFF2A3942);
  static const _dAvatarBg  = Color(0xFF2A3942);

  // ── Light palette ─────────────────────────────────────────────────────────────
  static const _lBg        = Color(0xFFF0F2F5);
  static const _lBg2       = Color(0xFFFFFFFF);
  static const _lBg3       = Color(0xFFF0F2F5);
  static const _lBg4       = Color(0xFFE9EDEF);
  static const _lGreen     = Color(0xFF00A884);
  static const _lGreenDark = Color(0xFF06CF9C);
  static const _lText      = Color(0xFF111B21);
  static const _lText2     = Color(0xFF54656F);
  static const _lText3     = Color(0xFF8696A0);
  static const _lMsgOut    = Color(0xFFD9FDD3);
  static const _lMsgIn     = Color(0xFFFFFFFF);
  static const _lRed       = Color(0xFFEA0038);
  static const _lBlue      = Color(0xFF027EB5);
  static const _lYellow    = Color(0xFFFFC107);
  static const _lDivider   = Color(0xFFE9EDEF);
  static const _lInputFill = Color(0xFFFFFFFF);
  static const _lAvatarBg  = Color(0xFFDFE5E7);

  // ── Shared (same in both themes) ─────────────────────────────────────────────
  static const green  = Color(0xFF00A884); // always-green for things like FAB borders
  static const red    = Color(0xFFF15C6D); // legacy static ref safety net

  // ── Factory: returns the right palette for the current theme ─────────────────
  static _AppColors of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const _AppColors._dark() : const _AppColors._light();
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  _AppColors — value object returned by AppColors.of(context)
// ─────────────────────────────────────────────────────────────────────────────
class _AppColors {
  final Color bg;
  final Color bg2;
  final Color bg3;
  final Color bg4;
  final Color green;
  final Color greenDark;
  final Color text;
  final Color text2;
  final Color text3;
  final Color msgOut;
  final Color msgIn;
  final Color red;
  final Color blue;
  final Color yellow;
  final Color divider;
  final Color inputFill;
  final Color avatarBg;

  const _AppColors._dark()
      : bg        = AppColors._dBg,
        bg2       = AppColors._dBg2,
        bg3       = AppColors._dBg3,
        bg4       = AppColors._dBg4,
        green     = AppColors._dGreen,
        greenDark = AppColors._dGreenDark,
        text      = AppColors._dText,
        text2     = AppColors._dText2,
        text3     = AppColors._dText3,
        msgOut    = AppColors._dMsgOut,
        msgIn     = AppColors._dMsgIn,
        red       = AppColors._dRed,
        blue      = AppColors._dBlue,
        yellow    = AppColors._dYellow,
        divider   = AppColors._dDivider,
        inputFill = AppColors._dInputFill,
        avatarBg  = AppColors._dAvatarBg;

  const _AppColors._light()
      : bg        = AppColors._lBg,
        bg2       = AppColors._lBg2,
        bg3       = AppColors._lBg3,
        bg4       = AppColors._lBg4,
        green     = AppColors._lGreen,
        greenDark = AppColors._lGreenDark,
        text      = AppColors._lText,
        text2     = AppColors._lText2,
        text3     = AppColors._lText3,
        msgOut    = AppColors._lMsgOut,
        msgIn     = AppColors._lMsgIn,
        red       = AppColors._lRed,
        blue      = AppColors._lBlue,
        yellow    = AppColors._lYellow,
        divider   = AppColors._lDivider,
        inputFill = AppColors._lInputFill,
        avatarBg  = AppColors._lAvatarBg;
}

// ─────────────────────────────────────────────────────────────────────────────
//  AppTheme — ThemeData factory
//  Usage in main.dart:
//    theme:      AppTheme.light,
//    darkTheme:  AppTheme.dark,
//    themeMode:  isDark ? ThemeMode.dark : ThemeMode.light,
// ─────────────────────────────────────────────────────────────────────────────
class AppTheme {
  AppTheme._();

  static const appName = 'Nexus App';

  static ThemeData get dark  => _build(Brightness.dark,  _d);
  static ThemeData get light => _build(Brightness.light, _l);

  // shorthand refs
  static const _d = _AppColors._dark();
  static const _l = _AppColors._light();

  static ThemeData _build(Brightness brightness, _AppColors c) {
    return ThemeData(
      brightness:              brightness,
      scaffoldBackgroundColor: c.bg,
      primaryColor:            c.green,
      cardColor:               c.bg2,
      dividerColor:            c.divider,
      fontFamily:              'SF Pro Text',
      iconTheme:               IconThemeData(color: c.text2),

      colorScheme: ColorScheme(
        brightness:  brightness,
        primary:     c.green,
        onPrimary:   Colors.white,
        secondary:   c.greenDark,
        onSecondary: Colors.white,
        surface:     c.bg2,
        onSurface:   c.text,
        error:       c.red,
        onError:     Colors.white,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: c.bg2,
        foregroundColor: c.text,
        elevation:       0,
        iconTheme:       IconThemeData(color: c.text2),
        titleTextStyle:  TextStyle(
          color:      c.text,
          fontSize:   20,
          fontWeight: FontWeight.w600,
          fontFamily: 'SF Pro Text',
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled:    true,
        fillColor: c.inputFill,
        hintStyle: TextStyle(color: c.text3),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide:   BorderSide.none,
        ),
      ),

      listTileTheme: ListTileThemeData(
        iconColor: c.text2,
        textColor: c.text,
        tileColor: c.bg2,
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected) ? c.green : c.text3,
        ),
        trackColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected)
              ? c.green.withOpacity(0.4)
              : c.bg4,
        ),
      ),

      textTheme: TextTheme(
        displayLarge:   TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: c.text),
        displayMedium:  TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: c.text),
        displaySmall:   TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: c.text),
        headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: c.text),
        headlineSmall:  TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: c.text),
        titleLarge:     TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: c.text),
        titleMedium:    TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: c.text),
        titleSmall:     TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.text),
        bodyLarge:      TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: c.text),
        bodyMedium:     TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: c.text),
        bodySmall:      TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: c.text),
        labelLarge:     TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.text),
        labelSmall:     TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: c.text),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  AppTextTheme — backward compat
// ─────────────────────────────────────────────────────────────────────────────
class AppTextTheme {
  static const TextTheme textTheme = TextTheme(
    bodyLarge:  TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
    bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
    bodySmall:  TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
  );
}