import 'package:flutter/material.dart';

/// App color palette for Number Quest — Soft Pop Minimalism Design System.
///
/// Designed with a warm ivory background, deep navy typography,
/// vibrant teal primary actions, soft mint surfaces, and golden achievement accents.
abstract final class AppColors {
  // Backgrounds & Surfaces
  static const Color background = Color(0xFFFAF8F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF3EFEA);
  static const Color surfaceWarm = Color(0xFFF7F3ED);
  static const Color softMint = Color(0xFFDCEFEB);
  static const Color softMintLight = Color(0xFFEDF8F5);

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

  // Tier-Specific Accents (Aligned with Reference)
  static const Color easyGreen = Color(0xFF2E7D32);
  static const Color easyGreenBg = Color(0xFFE8F5E9);
  static const Color easyGreenBorder = Color(0xFFC8E6C9);

  static const Color mediumAmber = Color(0xFFE65100);
  static const Color mediumAmberBg = Color(0xFFFFF3E0);
  static const Color mediumAmberBorder = Color(0xFFFFE0B2);

  static const Color hardRuby = Color(0xFFC62828);
  static const Color hardRubyBg = Color(0xFFFFEBEE);
  static const Color hardRubyBorder = Color(0xFFFFCDD2);

  // Board & Tile Tokens (Tactile Soft Pop Style)
  static const Color tileFixed = Color(
    0xFFFFF8E7,
  ); // Warm cream for fixed numbers
  static const Color tileBlank = Color(0xFFFFFFFF); // White for blank cells
  static const Color tileBlankMint = Color(
    0xFFEBF7F5,
  ); // Mint tint for interactive blanks
  static const Color tileSelected = Color(
    0xFFFFF1CE,
  ); // Warm gold highlight when active
  static const Color tileOperator = Color(
    0xFFF2ECE4,
  ); // Warm neutral for operators
  static const Color tilePlaced = Color(
    0xFFE2F4EE,
  ); // Soft teal tint for placed numbers

  // Status & Validation
  static const Color correctGreen = Color(0xFF2D9C5E);
  static const Color wrongRed = Color(0xFFD34545);
  static const Color lockedGrey = Color(0xFFB0B7C3);

  // Borders & Dividers
  static const Color border = Color(0xFFE5DFD7);
  static const Color borderLight = Color(0xFFEFEBE6);
  static const Color borderFocus = Color(0xFF0E8388);

  // Victory Screen Deep Backdrop
  static const Color victoryDarkBg = Color(0xFF132B45);

  // Prototype Badge
  static const Color prototypeBadge = Color(0xFFE07A5F);
  static const Color prototypeBadgeBg = Color(0xFFFDF0ED);
}
