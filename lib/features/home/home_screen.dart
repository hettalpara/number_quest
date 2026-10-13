import 'package:flutter/material.dart';

import '../../app/game_services.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/prototype_badge.dart';
import '../../domain/models/difficulty_tier.dart';
import '../level_selection/level_selection_screen.dart';
import '../progression/progress_screen.dart';
import '../puzzle/puzzle_screen.dart';
import '../settings/settings_screen.dart';

/// The Home screen for Number Quest.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final coins = GameServices.progress.coins;
    final activeSession = GameServices.progress.getActivePuzzle();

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
              // Top Bar: Status Badge & Actual Coin Balance
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const PrototypeBadge(label: 'OFFLINE V1'),
                  _buildCoinPill(coins),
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

              // Prominent Action Button: Resume or Play
              ElevatedButton(
                key: const Key('home_play_button'),
                onPressed: () {
                  if (activeSession != null) {
                    // Resume unfinished puzzle
                    final tier = DifficultyTier.values.firstWhere(
                      (t) =>
                          t.displayName.toLowerCase() ==
                          activeSession.difficulty.toLowerCase(),
                      orElse: () => DifficultyTier.easy,
                    );
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute<void>(
                            builder: (context) => PuzzleScreen(
                              difficulty: tier,
                              levelNumber: activeSession.levelId,
                            ),
                          ),
                        )
                        .then((_) => _refresh());
                  } else {
                    // Start from Easy level selection
                    Navigator.of(context)
                        .push(
                          MaterialPageRoute<void>(
                            builder: (context) => const LevelSelectionScreen(
                              difficulty: DifficultyTier.easy,
                            ),
                          ),
                        )
                        .then((_) => _refresh());
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.spacingMd,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      activeSession != null
                          ? Icons.play_circle_filled_rounded
                          : Icons.play_arrow_rounded,
                      size: 26,
                    ),
                    const SizedBox(width: AppDimensions.spacingXs),
                    Text(
                      activeSession != null
                          ? 'Continue (${activeSession.difficulty} • Level ${activeSession.levelId})'
                          : 'Play Number Quest',
                      style: AppTypography.labelLarge,
                    ),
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

              // 3 Difficulty Cards (Easy, Medium, Hard)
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
                        Navigator.of(context)
                            .push(
                              MaterialPageRoute<void>(
                                builder: (context) => const ProgressScreen(),
                              ),
                            )
                            .then((_) => _refresh());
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
                        Navigator.of(context)
                            .push(
                              MaterialPageRoute<void>(
                                builder: (context) => const SettingsScreen(),
                              ),
                            )
                            .then((_) => _refresh());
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

  Widget _buildCoinPill(int coins) {
    return Container(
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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.monetization_on_rounded,
            color: AppColors.accentGold,
            size: 20,
          ),
          const SizedBox(width: 6),
          Text(
            '$coins',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.goldDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDifficultyCard(BuildContext context, DifficultyTier tier) {
    final highestUnlocked = GameServices.progress.getHighestUnlockedLevel(
      tier.displayName,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spacingSm),
      child: InkWell(
        key: Key('difficulty_card_${tier.name}'),
        onTap: () {
          Navigator.of(context)
              .push(
                MaterialPageRoute<void>(
                  builder: (context) => LevelSelectionScreen(difficulty: tier),
                ),
              )
              .then((_) => _refresh());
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
                            '(Unlocked: $highestUnlocked / ${tier.totalLevels})',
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
