import 'package:flutter/material.dart';

/// App color palette for Number Quest.
///
/// Designed with a warm ivory background, deep navy typography,
/// teal primary actions, and gold accents for highlights and rewards.
abstract final class AppColors {
  // Backgrounds & Surfaces
  static const Color background = Color(0xFFFAF8F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF3EFEA);
  static const Color surfaceWarm = Color(0xFFF7F3ED);

  // Typography & Content
  static const Color textPrimary = Color(0xFF1B2A4A);
  static const Color textSecondary = Color(0xFF5A6B82);
  static const Color textMuted = Color(0xFF8D9BAE);
  static const Color textLight = Color(0xFFFFFFFF);

  // Brand Accents
  static const Color primaryTeal = Color(0xFF0E8388);
  static const Color primaryTealDark = Color(0xFF0B666A);
  static const Color primaryTealLight = Color(0xFFE4F4F4);

  static const Color accentGold = Color(0xFFE5A93C);
  static const Color goldLight = Color(0xFFFEF7EA);
  static const Color goldDark = Color(0xFFC48825);

  // Board & Tile Tokens (Crossmath Blueprint Alignment)
  static const Color tileFixed = Color(
    0xFFFBF4DC,
  ); // Pale yellow for fixed numbers
  static const Color tileBlank = Color(0xFFFFFFFF); // White for blank cells
  static const Color tileSelected = Color(
    0xFFFFF7E2,
  ); // Warm gold tint when active
  static const Color tileOperator = Color(
    0xFFEDE8E0,
  ); // Slightly darker for operators
  static const Color tilePlaced = Color(
    0xFFE8F5E9,
  ); // Soft tint for placed numbers

  // Status & Validation
  static const Color correctGreen = Color(0xFF2D9C5E);
  static const Color wrongRed = Color(0xFFD34545);
  static const Color lockedGrey = Color(0xFFB0B7C3);

  // Borders & Dividers
  static const Color border = Color(0xFFE5DFD7);
  static const Color borderLight = Color(0xFFEFEBE6);
  static const Color borderFocus = Color(0xFF0E8388);

  // Prototype Badge
  static const Color prototypeBadge = Color(0xFFE07A5F);
  static const Color prototypeBadgeBg = Color(0xFFFDF0ED);
}
