import 'package:flutter/material.dart';

import '../../domain/models/difficulty_tier.dart';
import '../theme/theme.dart';

/// Reusable icon badge and color resolver for the 3 difficulty tiers.
class DifficultyBadge extends StatelessWidget {
  final DifficultyTier tier;
  final double size;

  const DifficultyBadge({super.key, required this.tier, this.size = 38});

  static Color primaryColorFor(DifficultyTier tier) {
    switch (tier) {
      case DifficultyTier.easy:
        return AppColors.easyGreen;
      case DifficultyTier.medium:
        return AppColors.mediumAmber;
      case DifficultyTier.hard:
        return AppColors.hardRuby;
    }
  }

  static Color backgroundColorFor(DifficultyTier tier) {
    switch (tier) {
      case DifficultyTier.easy:
        return AppColors.easyGreenBg;
      case DifficultyTier.medium:
        return AppColors.mediumAmberBg;
      case DifficultyTier.hard:
        return AppColors.hardRubyBg;
    }
  }

  static Color borderColorFor(DifficultyTier tier) {
    switch (tier) {
      case DifficultyTier.easy:
        return AppColors.easyGreenBorder;
      case DifficultyTier.medium:
        return AppColors.mediumAmberBorder;
      case DifficultyTier.hard:
        return AppColors.hardRubyBorder;
    }
  }

  static IconData iconFor(DifficultyTier tier) {
    switch (tier) {
      case DifficultyTier.easy:
        return Icons.eco_rounded;
      case DifficultyTier.medium:
        return Icons.adjust_rounded;
      case DifficultyTier.hard:
        return Icons.diamond_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = primaryColorFor(tier);
    final bg = backgroundColorFor(tier);
    final border = borderColorFor(tier);
    final icon = iconFor(tier);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: Border.all(color: border, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: primary, size: size * 0.58),
    );
  }
}
