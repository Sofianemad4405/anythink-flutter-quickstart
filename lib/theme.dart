import 'package:flutter/material.dart';

class AppPalette {
  static const canvas = Color(0xFFF6F5F0);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSubtle = Color(0xFFF0EEE6);
  static const border = Color(0xFFE5E2D9);
  static const borderStrong = Color(0xFFD2CEC2);

  static const ink = Color(0xFF131A18);
  static const inkMuted = Color(0xFF5A6562);
  static const inkFaint = Color(0xFF8A9490);

  static const brand = Color(0xFF0C6B53);
  static const brandDeep = Color(0xFF074B3A);
  static const brandSoft = Color(0xFFE6F3EE);
  static const brandBorder = Color(0xFFB5DFD0);

  static const amber = Color(0xFFB45309);
  static const amberSoft = Color(0xFFFEF3C7);

  static const danger = Color(0xFFB91C1C);
  static const dangerSoft = Color(0xFFFEF2F2);
  static const dangerBorder = Color(0xFFFECACA);

  static const success = Color(0xFF047857);
  static const successSoft = Color(0xFFECFDF5);
  static const successBorder = Color(0xFFA7F3D0);
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppPalette.brand,
    brightness: Brightness.light,
    primary: AppPalette.brand,
    onPrimary: Colors.white,
    surface: AppPalette.surface,
    onSurface: AppPalette.ink,
    error: AppPalette.danger,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppPalette.canvas,
    dividerColor: AppPalette.border,
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.9,
        height: 1.15,
        color: AppPalette.ink,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: AppPalette.ink,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: AppPalette.ink,
      ),
      bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: AppPalette.ink),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 1.45,
        color: AppPalette.inkMuted,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: AppPalette.inkMuted,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppPalette.canvas,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      labelStyle: const TextStyle(color: AppPalette.inkMuted, fontSize: 14),
      hintStyle: const TextStyle(color: AppPalette.inkFaint, fontSize: 14),
      prefixIconColor: AppPalette.inkMuted,
      suffixIconColor: AppPalette.inkMuted,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppPalette.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppPalette.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppPalette.brand, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppPalette.danger),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppPalette.brand,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppPalette.brand.withValues(alpha: 0.45),
        disabledForegroundColor: Colors.white.withValues(alpha: 0.9),
        minimumSize: const Size.fromHeight(52),
        elevation: 0,
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.1,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppPalette.ink,
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: AppPalette.borderStrong),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppPalette.ink,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppPalette.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
    ),
  );
}
