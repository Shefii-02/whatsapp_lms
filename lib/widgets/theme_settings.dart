import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ThemeMode.system;
  }

  void setTheme(ThemeMode mode) {
    state = mode;
  }

  void toggleTheme() {
    switch (state) {
      case ThemeMode.dark:
        state = ThemeMode.light;
        break;

      case ThemeMode.light:
        state = ThemeMode.dark;
        break;

      case ThemeMode.system:
        state = ThemeMode.dark;
        break;
    }
  }
}

final themeModeProvider =
NotifierProvider<ThemeNotifier, ThemeMode>(
  ThemeNotifier.new,
);