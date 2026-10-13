import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/prototype_badge.dart';
import '../../domain/models/difficulty_tier.dart';

/// Progress screen displaying player statistics and level completion overview.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Player Progress'),
        leading: IconButton(
          key: const Key('progress_back_button'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppDimensions.spacingMd),
            child: PrototypeBadge(label: 'DEMO STATS'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.spacingMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PrototypeNoticeCard(
                title: 'Progress Tracking Prototype',
                description:
                    'All figures shown below are placeholder demonstration values. '
                    'Local persistence and actual completion recording will be added in Phase 5.',
              ),
              const SizedBox(height: AppDimensions.spacingLg),

              // Overview Stats Cards
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      icon: Icons.check_circle_outline_rounded,
                      iconColor: AppColors.primaryTeal,
                      title: 'Completed',
                      value: '0 / 225',
                      subtitle: 'Puzzles',
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingSm),
                  Expanded(
                    child: _buildSummaryCard(
                      icon: Icons.star_outline_rounded,
                      iconColor: AppColors.accentGold,
                      title: 'Stars',
                      value: '0 / 675',
                      subtitle: 'Earned',
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingSm),
                  Expanded(
                    child: _buildSummaryCard(
                      icon: Icons.local_fire_department_outlined,
                      iconColor: AppColors.prototypeBadge,
                      title: 'Streak',
                      value: '0 Days',
                      subtitle: 'Daily Play',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingXl),

              const Text(
                'Progress by Difficulty',
                style: AppTypography.titleLarge,
              ),
              const SizedBox(height: AppDimensions.spacingSm),

              // Difficulty Completion Breakdown
              ...DifficultyTier.values.map(
                (tier) => _buildTierProgressItem(tier),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingSm,
        vertical: AppDimensions.spacingMd,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.borderRadiusMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(title, style: AppTypography.caption),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTypography.titleMedium.copyWith(fontSize: 15),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              subtitle,
              style: AppTypography.caption.copyWith(fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTierProgressItem(DifficultyTier tier) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.borderRadiusMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(tier.displayName, style: AppTypography.titleMedium),
              Text(
                '0 / ${tier.totalLevels} (0%)',
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: AppDimensions.borderRadiusPill,
            child: const LinearProgressIndicator(
              value: 0.0,
              minHeight: 8,
              backgroundColor: AppColors.surfaceSubtle,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
            ),
          ),
        ],
      ),
    );
  }
}
