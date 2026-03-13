import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ── Light Palette (all screens) ───────────────────────────────
class AppColors {
  // Backgrounds
  static const bg = Color(0xFFF4F7FF); // light blue-white page bg
  static const surface = Color(0xFFFFFFFF); // white card surface
  static const surface2 = Color(0xFFEBF2FF); // soft blue chip bg

  // Borders
  static const border = Color(0xFFD0E0FF); // light blue border

  // Status
  static const green = Color(0xFF16A34A); // rich green
  static const red = Color(0xFFDC2626); // vivid red
  static const amber = Color(0xFFD97706); // warm amber

  // Primary accent
  static const blue = Color(0xFF2D8EFF); // electric blue

  // Typography
  static const textPrimary = Color(0xFF0F172A); // near-black
  static const textSecondary = Color(0xFF4B6A9B); // blue-grey
  static const textMuted = Color(0xFFAFC4E0); // very light blue-grey

  static const List<Color> avatarPalette = [
    Color(0xFF1D6FEB),
    Color(0xFF0EA5E9),
    Color(0xFF6366F1),
    Color(0xFF8B5CF6),
    Color(0xFF06B6D4),
    Color(0xFF3B82F6),
  ];
}

// ── HomeColors alias — same as AppColors (light) ─────────────
typedef HomeColors = AppColors;

// ── Theme ─────────────────────────────────────────────────────
ThemeData buildTheme() {
  return ThemeData(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.light(
      background: AppColors.bg,
      surface: AppColors.surface,
      primary: AppColors.blue,
    ),
    textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    ),
    dividerColor: AppColors.border,
    cardColor: AppColors.surface,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      iconTheme: IconThemeData(color: AppColors.textPrimary),
    ),
  );
}
