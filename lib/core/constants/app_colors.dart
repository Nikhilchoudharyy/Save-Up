import 'package:flutter/material.dart';

class AppColors {
  // Monochrome backgrounds
  static const bg = Color(0xFF000000);
  static const surface = Color(0xFF141414);
  static const surfaceLight = Color(0xFF1C1C1E);
  static const border = Color(0xFF2A2A2C);
  static const borderLight = Color(0xFF3A3A3C);

  // Text
  static const text = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFA0A0A0);
  static const textMuted = Color(0xFF666666);

  // Primary accent = white (buttons, highlights)
  static const primary = Color(0xFFFFFFFF);
  static const onPrimary = Color(0xFF000000);

  // Semantic (used sparingly)
  static const danger = Color(0xFFFF453A);
  static const warning = Color(0xFFFF9F0A);
  static const success = Color(0xFF30D158);

  // Category colors — ONLY place color appears
  static const categoryColors = [
    Color(0xFFFF453A), // Food — red
    Color(0xFFFF9F0A), // Transport — orange
    Color(0xFFFFD60A), // Shopping — yellow
    Color(0xFF30D158), // Bills — green
    Color(0xFF0A84FF), // Entertainment — blue
    Color(0xFFBF5AF2), // Health — purple
    Color(0xFF64D2FF), // Other — cyan
  ];
}