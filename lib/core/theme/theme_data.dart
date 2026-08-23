import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'app_color_palettes.dart';
import 'theme_builder.dart';

ThemeData getThemeData(AppTheme theme) {
  final palette = _getPaletteForTheme(theme);
  return ThemeBuilder.buildTheme(palette);
}

AppColorPalette _getPaletteForTheme(AppTheme theme) {
  switch (theme) {
    case AppTheme.light:
      return LightPalette();
    case AppTheme.dark:
      return DarkPalette();
    case AppTheme.winter:
      return WinterPalette();
    case AppTheme.spring:
      return SpringPalette();
    case AppTheme.summer:
      return SummerPalette();
    case AppTheme.autumn:
      return AutumnPalette();
  }
}

extension ThemeContextExtension on BuildContext {
  AppColorPalette get palette {
    final brightness = Theme.of(this).brightness;
    return brightness == Brightness.dark ? DarkPalette() : LightPalette();
  }

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}