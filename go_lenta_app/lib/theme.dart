import 'package:flutter/material.dart';

class AppColors {
  static const navy = Color(0xFF10285A);
  static const navyDeep = Color(0xFF0A1B3D);
  static const gold = Color(0xFFC9A227);
  static const goldLight = Color(0xFFEED99A);
  static const cream = Color(0xFFFBF7F1);
  static const ink = Color(0xFF16233A);
  static const muted = Color(0xFF6E7A8A);
  static const line = Color(0xFFE8E1D6);

  // Тёмная палитра
  static const darkBg = Color(0xFF0F172A);
  static const darkSurface = Color(0xFF1E293B);
  static const darkLine = Color(0xFF334155);
  static const darkInk = Color(0xFFE2E8F0);
  static const darkMuted = Color(0xFF94A3B8);
}

ThemeData buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.navy,
    brightness: brightness,
    primary: AppColors.navy,
    secondary: AppColors.gold,
  ).copyWith(
    surface: isDark ? AppColors.darkSurface : Colors.white,
    onSurface: isDark ? AppColors.darkInk : AppColors.ink,
    outline: isDark ? AppColors.darkLine : AppColors.line,
  );

  final scaffoldBg = isDark ? AppColors.darkBg : AppColors.cream;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: scaffoldBg,
  ).copyWith(
    textTheme: ThemeData(brightness: brightness).textTheme.apply(
          bodyColor: isDark ? AppColors.darkInk : AppColors.ink,
          displayColor: isDark ? AppColors.darkInk : AppColors.ink,
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: scaffoldBg,
      surfaceTintColor: Colors.transparent,
      foregroundColor: isDark ? AppColors.darkInk : AppColors.ink,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: isDark ? AppColors.darkInk : AppColors.ink,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.navy,
        side: const BorderSide(color: AppColors.navy, width: 1.2),
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      surfaceTintColor: isDark ? AppColors.darkSurface : Colors.white,
      indicatorColor: isDark
          ? AppColors.gold.withValues(alpha: 0.18)
          : AppColors.navy.withValues(alpha: 0.08),
      elevation: 3,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: states.contains(WidgetState.selected)
              ? (isDark ? AppColors.goldLight : AppColors.navy)
              : (isDark ? AppColors.darkMuted : AppColors.muted),
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? (isDark ? AppColors.goldLight : AppColors.navy)
              : (isDark ? AppColors.darkMuted : AppColors.muted),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? AppColors.darkSurface : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: isDark ? AppColors.darkLine : AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: isDark ? AppColors.darkLine : AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.navy, width: 1.4),
      ),
      labelStyle: TextStyle(color: isDark ? AppColors.darkMuted : AppColors.muted),
    ),
    dividerTheme: DividerThemeData(
      color: isDark ? AppColors.darkLine : AppColors.line,
      thickness: 1,
    ),
  );
}