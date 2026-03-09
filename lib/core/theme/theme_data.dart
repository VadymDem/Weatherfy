import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'app_color_palettes.dart';
import 'theme_builder.dart';

/// Получить ThemeData для указанной темы
ThemeData getThemeData(AppTheme theme) {
  final palette = _getPaletteForTheme(theme);
  return ThemeBuilder.buildTheme(palette);
}

/// Получить палитру для темы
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

/// Вспомогательный метод для получения текущей палитры из BuildContext
extension ThemeContextExtension on BuildContext {
  /// Получить текущую палитру
  AppColorPalette get palette {
    final brightness = Theme.of(this).brightness;
    // Возвращаем палитру по умолчанию в зависимости от brightness
    return brightness == Brightness.dark ? DarkPalette() : LightPalette();
  }

  /// Проверка на тёмную тему
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}