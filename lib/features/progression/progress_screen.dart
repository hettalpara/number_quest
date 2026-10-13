import 'package:flutter/material.dart';

import '../../app/game_services.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/prototype_badge.dart';
import '../../domain/models/difficulty_tier.dart';

/// Progress screen displaying authentic player statistics and level completion overview.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final completedTotal = GameServices.progress.totalCompletedCount;
    final starsTotal = GameServices.progress.totalStarsEarned;
    final totalLevels = DifficultyTier.values.fold(
      0,
      (sum, t) => sum + t.totalLevels,
    );
    final totalMaxStars = totalLevels * 3;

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
            child: PrototypeBadge(label: 'OFFLINE STATS'),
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
                title: 'Player Achievements & Progression',
                description:
                    'All completions and earned stars are recorded locally. '
                    'Replaying completed puzzles preserves your highest star records.',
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
                      value: '$completedTotal / $totalLevels',
                      subtitle: 'Puzzles',
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingSm),
                  Expanded(
                    child: _buildSummaryCard(
                      icon: Icons.star_outline_rounded,
                      iconColor: AppColors.accentGold,
                      title: 'Stars',
                      value: '$starsTotal / $totalMaxStars',
                      subtitle: 'Earned',
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingSm),
                  Expanded(
                    child: _buildSummaryCard(
                      icon: Icons.account_balance_wallet_outlined,
                      iconColor: AppColors.primaryTeal,
                      title: 'Coins',
                      value: '${GameServices.progress.coins}',
                      subtitle: 'Balance',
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
    var tierCompleted = 0;
    for (var i = 1; i <= tier.totalLevels; i++) {
      if (GameServices.progress.isLevelCompleted(tier.displayName, i)) {
        tierCompleted++;
      }
    }

    final ratio = tier.totalLevels > 0
        ? (tierCompleted / tier.totalLevels)
        : 0.0;
    final percentage = (ratio * 100).toInt();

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
                '$tierCompleted / ${tier.totalLevels} ($percentage%)',
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: AppDimensions.borderRadiusPill,
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AppColors.surfaceSubtle,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primaryTeal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
