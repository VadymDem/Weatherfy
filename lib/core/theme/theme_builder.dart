import 'package:flutter/material.dart';
import 'app_color_palettes.dart';

class ThemeBuilder {
  static ThemeData buildTheme(AppColorPalette palette) {
    return ThemeData(
      useMaterial3: true,
      brightness: palette.brightness,

      colorScheme: ColorScheme(
        brightness: palette.brightness,
        primary: palette.primary,
        onPrimary: palette.brightness == Brightness.dark ? Colors.white : Colors.white,
        secondary: palette.secondary,
        onSecondary: palette.brightness == Brightness.dark ? Colors.white : Colors.white,
        error: palette.error,
        onError: Colors.white,
        background: palette.scaffoldBackground,
        onBackground: palette.textPrimary,
        surface: palette.surface,
        onSurface: palette.textPrimary,
      ),

      scaffoldBackgroundColor: palette.scaffoldBackground,

      appBarTheme: AppBarTheme(
        backgroundColor: palette.surface,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: palette.textPrimary),
        titleTextStyle: TextStyle(
          color: palette.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),

      cardTheme: CardThemeData(
        color: palette.cardBackground,
        elevation: palette.brightness == Brightness.dark ? 2 : 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
      ),

      listTileTheme: ListTileThemeData(
        textColor: palette.textPrimary,
        iconColor: palette.iconColor,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.inputBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.primary, width: 2),
        ),
        hintStyle: TextStyle(color: palette.textDisabled),
        labelStyle: TextStyle(color: palette.textSecondary),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.primary,
        foregroundColor: Colors.white,
        elevation: 4,
      ),

      iconTheme: IconThemeData(
        color: palette.iconColor,
      ),

      textTheme: TextTheme(
        displayLarge: TextStyle(color: palette.textPrimary),
        displayMedium: TextStyle(color: palette.textPrimary),
        displaySmall: TextStyle(color: palette.textPrimary),
        headlineLarge: TextStyle(color: palette.textPrimary),
        headlineMedium: TextStyle(color: palette.textPrimary),
        headlineSmall: TextStyle(color: palette.textPrimary),
        titleLarge: TextStyle(color: palette.textPrimary),
        titleMedium: TextStyle(color: palette.textPrimary),
        titleSmall: TextStyle(color: palette.textPrimary),
        bodyLarge: TextStyle(color: palette.textPrimary),
        bodyMedium: TextStyle(color: palette.textPrimary),
        bodySmall: TextStyle(color: palette.textSecondary),
        labelLarge: TextStyle(color: palette.textPrimary),
        labelMedium: TextStyle(color: palette.textPrimary),
        labelSmall: TextStyle(color: palette.textSecondary),
      ),

      dividerTheme: DividerThemeData(
        color: palette.divider,
        thickness: 1,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.inputBackground,
        contentTextStyle: TextStyle(color: palette.textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        behavior: SnackBarBehavior.floating,
      ),

      chipTheme: ChipThemeData(
        backgroundColor: palette.inputBackground,
        selectedColor: palette.primary.withOpacity(0.2),
        labelStyle: TextStyle(color: palette.textPrimary),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return palette.primary;
          }
          return palette.textDisabled;
        }),
        trackColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return palette.primary.withOpacity(0.5);
          }
          return palette.divider;
        }),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return palette.primary;
          }
          return null;
        }),
      ),

      radioTheme: RadioThemeData(
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return palette.primary;
          }
          return null;
        }),
      ),
    );
  }
}