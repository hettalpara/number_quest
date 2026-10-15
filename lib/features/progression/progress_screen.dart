import 'package:flutter/material.dart';

import '../../app/game_services.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/app_bottom_nav.dart';
import '../../core/widgets/app_coin_pill.dart';
import '../../core/widgets/app_progress_bar.dart';
import '../../core/widgets/difficulty_badge.dart';
import '../../domain/models/difficulty_tier.dart';
import '../settings/settings_screen.dart';

/// Progress screen displaying authentic player statistics and level completion overview.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final completedTotal = GameServices.progress.totalCompletedCount;
    final starsTotal = GameServices.progress.totalStarsEarned;
    final totalCoins = GameServices.progress.coins;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Column(
              children: [
                // Top Header Bar
                _buildHeader(context, totalCoins),

                // Main Scrollable Content
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spacingMd,
                      vertical: AppDimensions.spacingXs,
                    ),
                    children: [
                      // Banner Card matching reference Column 6
                      _buildBannerCard(),
                      const SizedBox(height: 16),

                      // Difficulty Breakdown Cards
                      ...DifficultyTier.values.map(
                        (tier) => _buildTierCard(tier),
                      ),
                      const SizedBox(height: 20),

                      // Bottom Stats Summary Row (Best Stars, Total Coins, Levels Completed)
                      _buildStatsRow(starsTotal, totalCoins, completedTotal),
                    ],
                  ),
                ),

                // Bottom Navigation
                AppBottomNav(
                  currentIndex: 1,
                  onIndexSelected: (index) {
                    if (index == 0) {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    } else if (index == 2) {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (context) => const SettingsScreen(),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int coins) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingSm,
        vertical: AppDimensions.spacingXs,
      ),
      child: Row(
        children: [
          IconButton(
            key: const Key('progress_back_button'),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 20,
              color: AppColors.textPrimary,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 4),
          const Expanded(
            child: Text(
              'Player Progress',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ),
          AppCoinPill(coins: coins),
        ],
      ),
    );
  }

  Widget _buildBannerCard() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: const BoxDecoration(
              color: AppColors.softMint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              color: AppColors.primaryTeal,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Progress',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Player Achievements & Progression',
                  style: AppTypography.caption.copyWith(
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

  Widget _buildTierCard(DifficultyTier tier) {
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

    Color accentColor;
    switch (tier) {
      case DifficultyTier.easy:
        accentColor = AppColors.easyGreen;
        break;
      case DifficultyTier.medium:
        accentColor = AppColors.mediumAmber;
        break;
      case DifficultyTier.hard:
        accentColor = AppColors.hardRuby;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          DifficultyBadge(tier: tier, size: 40),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tier.displayName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '$tierCompleted/${tier.totalLevels}',
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                AppProgressBar(
                  progress: ratio,
                  height: 8,
                  fillColor: accentColor,
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Text(
            '$percentage%',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(int stars, int coins, int completed) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.star_rounded,
            iconColor: AppColors.accentGold,
            label: 'Best Stars',
            value: '$stars',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            icon: Icons.monetization_on_rounded,
            iconColor: AppColors.accentGold,
            label: 'Total Coins',
            value: '$coins',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatCard(
            icon: Icons.emoji_events_rounded,
            iconColor: AppColors.easyGreen,
            label: 'Levels Completed',
            value: '$completed',
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppTypography.caption.copyWith(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
