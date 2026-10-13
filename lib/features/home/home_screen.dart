import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/prototype_badge.dart';
import '../../domain/models/difficulty_tier.dart';
import '../level_selection/level_selection_screen.dart';
import '../progression/progress_screen.dart';
import '../settings/settings_screen.dart';

/// The Home screen for Number Quest.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingLg,
            vertical: AppDimensions.spacingMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Bar: Prototype Status & Coin Balance
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const PrototypeBadge(label: 'FOUNDATION V1'),
                  _buildCoinPill(context),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingXl),

              // Hero Title Section
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppDimensions.spacingMd),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTealLight,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primaryTeal.withAlpha(50),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.calculate_rounded,
                        size: 40,
                        color: AppColors.primaryTeal,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingSm),
                    const Text(
                      'Number Quest',
                      style: AppTypography.displayLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppDimensions.spacingXxs),
                    const Text(
                      'Original Arithmetic Crossword Puzzle',
                      style: AppTypography.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spacingXl),

              // Prominent Play Button
              ElevatedButton(
                key: const Key('home_play_button'),
                onPressed: () {
                  // Direct shortcut to Easy level selection
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const LevelSelectionScreen(
                        difficulty: DifficultyTier.easy,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.spacingMd,
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.play_arrow_rounded, size: 26),
                    SizedBox(width: AppDimensions.spacingXs),
                    Text('Play Number Quest', style: AppTypography.labelLarge),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spacingXl),

              // Difficulty Section Header
              const Row(
                children: [
                  Text(
                    'Difficulty Categories',
                    style: AppTypography.titleLarge,
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingSm),

              // 5 Difficulty Cards
              ...DifficultyTier.values.map(
                (tier) => _buildDifficultyCard(context, tier),
              ),
              const SizedBox(height: AppDimensions.spacingMd),

              // Bottom Actions: Progress & Settings
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('home_progress_button'),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => const ProgressScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.insights_rounded, size: 20),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Progress'),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingMd),
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const Key('home_settings_button'),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => const SettingsScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.settings_rounded, size: 20),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Settings'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingMd),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCoinPill(BuildContext context) {
    return Tooltip(
      message: 'Demo Coin Balance (Persistence arriving in Phase 5)',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingMd,
          vertical: AppDimensions.spacingXs,
        ),
        decoration: BoxDecoration(
          color: AppColors.goldLight,
          borderRadius: AppDimensions.borderRadiusPill,
          border: Border.all(
            color: AppColors.accentGold.withAlpha(160),
            width: 1.5,
          ),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.monetization_on_rounded,
              color: AppColors.accentGold,
              size: 20,
            ),
            SizedBox(width: 6),
            Text(
              '100',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.goldDark,
              ),
            ),
            SizedBox(width: 4),
            Text(
              '(Demo)',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDifficultyCard(BuildContext context, DifficultyTier tier) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
      child: InkWell(
        key: Key('difficulty_card_${tier.name}'),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) => LevelSelectionScreen(difficulty: tier),
            ),
          );
        },
        borderRadius: AppDimensions.borderRadiusLg,
        child: Ink(
          padding: const EdgeInsets.all(AppDimensions.spacingMd),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppDimensions.borderRadiusLg,
            border: Border.all(color: AppColors.border, width: 1.2),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.surfaceWarm,
                  borderRadius: AppDimensions.borderRadiusMd,
                  border: Border.all(color: AppColors.border),
                ),
                alignment: Alignment.center,
                child: Text(
                  tier.operatorsSummary,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryTeal,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          tier.displayName,
                          style: AppTypography.titleMedium,
                        ),
                        const SizedBox(width: AppDimensions.spacingXs),
                        Flexible(
                          child: Text(
                            '(${tier.totalLevels} levels)',
                            style: AppTypography.caption,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tier.description,
                      style: AppTypography.bodyMedium.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
