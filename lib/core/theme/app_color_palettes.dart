import 'package:flutter/material.dart';

/// Базовый класс для цветовой палитры темы
abstract class AppColorPalette {
  // Основные цвета
  Color get primary;
  Color get secondary;
  Color get error;

  // Фоны
  Color get scaffoldBackground;
  Color get surface;
  Color get cardBackground;

  // Текст
  Color get textPrimary;
  Color get textSecondary;
  Color get textDisabled;

  // UI элементы
  Color get inputBackground;
  Color get divider;
  Color get iconColor;

  // Brightness
  Brightness get brightness;
}

/// ═══════════════════════════════════════════════════════════════
/// СВЕТЛАЯ ТЕМА
/// ═══════════════════════════════════════════════════════════════
class LightPalette extends AppColorPalette {
  @override
  Color get primary => Colors.blue.shade600;

  @override
  Color get secondary => Colors.blueAccent.shade200;

  @override
  Color get error => Colors.red.shade600;

  @override
  Color get scaffoldBackground => Colors.white;

  @override
  Color get surface => Colors.white;

  @override
  Color get cardBackground => Colors.white;

  @override
  Color get textPrimary => Colors.black87;

  @override
  Color get textSecondary => Colors.grey.shade600;

  @override
  Color get textDisabled => Colors.grey.shade400;

  @override
  Color get inputBackground => Colors.grey.shade100;

  @override
  Color get divider => Colors.grey.shade300;

  @override
  Color get iconColor => Colors.grey.shade700;

  @override
  Brightness get brightness => Brightness.light;
}

/// ═══════════════════════════════════════════════════════════════
/// ТЁМНАЯ ТЕМА
/// ═══════════════════════════════════════════════════════════════
class DarkPalette extends AppColorPalette {
  @override
  Color get primary => Colors.blue.shade400;

  @override
  Color get secondary => Colors.blueAccent.shade200;

  @override
  Color get error => Colors.red.shade400;

  @override
  Color get scaffoldBackground => const Color(0xFF121212);

  @override
  Color get surface => const Color(0xFF1E1E1E);

  @override
  Color get cardBackground => const Color(0xFF1E1E1E);

  @override
  Color get textPrimary => Colors.white;

  @override
  Color get textSecondary => Colors.grey.shade400;

  @override
  Color get textDisabled => Colors.grey.shade600;

  @override
  Color get inputBackground => const Color(0xFF2C2C2C);

  @override
  Color get divider => const Color(0xFF2C2C2C);

  @override
  Color get iconColor => Colors.white70;

  @override
  Brightness get brightness => Brightness.dark;
}

/// ═══════════════════════════════════════════════════════════════
/// ЗИМНЯЯ ТЕМА
/// ═══════════════════════════════════════════════════════════════
class WinterPalette extends AppColorPalette {
  @override
  Color get primary => const Color(0xFF0288D1); // Голубой для акцентов

  @override
  Color get secondary => const Color(0xFF4DD0E1); // Светло-голубой

  @override
  Color get error => Colors.red.shade400;

  @override
  Color get scaffoldBackground => const Color(0xFFC6E8E8); // Светло-бирюзовый фон

  @override
  Color get surface => const Color(0xFFE0F7FA); // Очень светлый голубой для карточек

  @override
  Color get cardBackground => const Color(0xFFE0F7FA);

  @override
  Color get textPrimary => const Color(0xFF004D40); // Тёмно-бирюзовый текст

  @override
  Color get textSecondary => const Color(0xFF00695C); // Средне-бирюзовый

  @override
  Color get textDisabled => const Color(0xFF80CBC4); // Светлый для disabled

  @override
  Color get inputBackground => const Color(0xFFB2EBF2); // Светло-голубой для inputs

  @override
  Color get divider => const Color(0xFF80DEEA);

  @override
  Color get iconColor => const Color(0xFF0097A7); // Яркий бирюзовый

  @override
  Brightness get brightness => Brightness.light; // Светлая тема!
}

/// ═══════════════════════════════════════════════════════════════
/// ВЕСЕННЯЯ ТЕМА
/// ═══════════════════════════════════════════════════════════════
class SpringPalette extends AppColorPalette {
  @override
  Color get primary => Colors.green.shade500;

  @override
  Color get secondary => Colors.lightGreen.shade400;

  @override
  Color get error => Colors.red.shade600;

  @override
  Color get scaffoldBackground => const Color(0xFFF1F8E9); // Нежно-зелёный

  @override
  Color get surface => Colors.white;

  @override
  Color get cardBackground => Colors.white;

  @override
  Color get textPrimary => Colors.black87;

  @override
  Color get textSecondary => Colors.green.shade800;

  @override
  Color get textDisabled => Colors.grey.shade400;

  @override
  Color get inputBackground => Colors.green.shade50;

  @override
  Color get divider => Colors.green.shade200;

  @override
  Color get iconColor => Colors.green.shade700;

  @override
  Brightness get brightness => Brightness.light;
}

/// ═══════════════════════════════════════════════════════════════
/// ЛЕТНЯЯ ТЕМА
/// ═══════════════════════════════════════════════════════════════
class SummerPalette extends AppColorPalette {
  @override
  Color get primary => Colors.orange.shade600;

  @override
  Color get secondary => Colors.amber.shade500;

  @override
  Color get error => Colors.red.shade600;

  @override
  Color get scaffoldBackground => const Color(0xFFFFF8E1); // Солнечный желтый

  @override
  Color get surface => Colors.white;

  @override
  Color get cardBackground => Colors.white;

  @override
  Color get textPrimary => Colors.black87;

  @override
  Color get textSecondary => Colors.orange.shade900;

  @override
  Color get textDisabled => Colors.grey.shade400;

  @override
  Color get inputBackground => Colors.orange.shade50;

  @override
  Color get divider => Colors.orange.shade200;

  @override
  Color get iconColor => Colors.orange.shade800;

  @override
  Brightness get brightness => Brightness.light;
}

/// ═══════════════════════════════════════════════════════════════
/// ОСЕННЯЯ ТЕМА
/// ═══════════════════════════════════════════════════════════════
class AutumnPalette extends AppColorPalette {
  @override
  Color get primary => Colors.deepOrange.shade700;

  @override
  Color get secondary => Colors.brown.shade500;

  @override
  Color get error => Colors.red.shade600;

  @override
  Color get scaffoldBackground => const Color(0xFFEFEBE9); // Тёплый бежевый

  @override
  Color get surface => Colors.white;

  @override
  Color get cardBackground => Colors.white;

  @override
  Color get textPrimary => Colors.black87;

  @override
  Color get textSecondary => Colors.brown.shade800;

  @override
  Color get textDisabled => Colors.grey.shade400;

  @override
  Color get inputBackground => Colors.brown.shade50;

  @override
  Color get divider => Colors.brown.shade200;

  @override
  Color get iconColor => Colors.brown.shade700;

  @override
  Brightness get brightness => Brightness.light;
}