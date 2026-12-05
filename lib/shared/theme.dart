import 'package:flutter/material.dart';

const orange = Color(0xFFE95000);
const brightOrange = Color(0xFFFF9B27);
const cream = Color(0xFFFFFCFA);
const peach = Color(0xFFFFF0E4);
const ink = Color(0xFF24232B);
const muted = Color(0xFF67646A);
const line = Color(0xFFEADDD6);
const white = Colors.white;
const gold = Color(0xFFFFA522);
const success = Color(0xFF218054);
const danger = Color(0xFFBB2936);
const night = Color(0xFF201B19);

ThemeData rabixiaTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors = ColorScheme.fromSeed(seedColor: orange, brightness: brightness)
      .copyWith(
        primary: dark ? brightOrange : orange,
        onPrimary: white,
        surface: dark ? night : cream,
        onSurface: dark ? cream : ink,
        onSurfaceVariant: dark ? const Color(0xFFD3BEB0) : muted,
        secondaryContainer: dark ? const Color(0xFF382922) : peach,
        outlineVariant: dark ? const Color(0xFF6C5146) : line,
        error: dark ? const Color(0xFFFF9CA5) : danger,
      );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    fontFamily: 'Inter',
  );
  return base.copyWith(
    scaffoldBackgroundColor: colors.surface,
    textTheme: base.textTheme
        .copyWith(
          headlineLarge: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w800,
          ),
          headlineMedium: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w800,
          ),
          titleLarge: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w700,
          ),
          titleMedium: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
          bodyLarge: const TextStyle(fontSize: 16, height: 1.35),
          bodyMedium: const TextStyle(fontSize: 14, height: 1.35),
          bodySmall: const TextStyle(fontSize: 12, height: 1.35),
          labelLarge: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        )
        .apply(
          bodyColor: colors.onSurface,
          displayColor: colors.onSurface,
          fontFamily: 'Inter',
        ),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      centerTitle: true,
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
    ),
  );
}
