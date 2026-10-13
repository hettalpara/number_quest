import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// An honest, reusable badge indicating an in-progress or prototype feature.
class PrototypeBadge extends StatelessWidget {
  final String label;

  const PrototypeBadge({super.key, this.label = 'PROTOTYPE'});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingSm,
        vertical: AppDimensions.spacingXxs,
      ),
      decoration: BoxDecoration(
        color: AppColors.prototypeBadgeBg,
        borderRadius: AppDimensions.borderRadiusPill,
        border: Border.all(
          color: AppColors.prototypeBadge.withAlpha(160),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.science_outlined,
            size: 13,
            color: AppColors.prototypeBadge,
          ),
          const SizedBox(width: AppDimensions.spacingXxs),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: AppColors.prototypeBadge,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// An informative card shown in screens explaining current phase limitations.
class PrototypeNoticeCard extends StatelessWidget {
  final String title;
  final String description;

  const PrototypeNoticeCard({
    super.key,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: AppDimensions.borderRadiusMd,
        border: Border.all(
          color: AppColors.accentGold.withAlpha(120),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.accentGold,
            size: 22,
          ),
          const SizedBox(width: AppDimensions.spacingSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.titleMedium.copyWith(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: AppTypography.bodyMedium.copyWith(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
