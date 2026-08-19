import 'package:flutter/material.dart';

/// Centralized color palette for FleetPulse.
/// One strong accent (deep indigo/blue) on a clean light-gray/white surface.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF3B5BFD);       // strong accent
  static const Color primaryDark = Color(0xFF2A41C9);
  static const Color primaryLight = Color(0xFFE8ECFF);

  // Neutrals
  static const Color background = Color(0xFFF6F7FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFF0F2F7);
  static const Color border = Color(0xFFE6E8F0);

  static const Color textPrimary = Color(0xFF1A1D29);
  static const Color textSecondary = Color(0xFF6B7080);
  static const Color textTertiary = Color(0xFF9CA0AE);

  // Status
  static const Color success = Color(0xFF16B364);
  static const Color successBg = Color(0xFFE7F9EF);

  static const Color warning = Color(0xFFF6A609);
  static const Color warningBg = Color(0xFFFFF4E0);

  static const Color danger = Color(0xFFE5484D);
  static const Color dangerBg = Color(0xFFFDEBEC);

  static const Color info = Color(0xFF3B82F6);
  static const Color infoBg = Color(0xFFE9F1FF);

  static const Color neutralBg = Color(0xFFEEF0F4);
  static const Color neutralText = Color(0xFF5B6072);

  // Chart palette (muted, professional)
  static const List<Color> chartPalette = [
    Color(0xFF3B5BFD),
    Color(0xFF16B364),
    Color(0xFFF6A609),
    Color(0xFFE5484D),
    Color(0xFF8B5CF6),
    Color(0xFF06B6D4),
  ];

  static const Color shadow = Color(0x141A1D29);
}