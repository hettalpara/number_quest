import 'package:flutter/material.dart';

import '../../app/game_services.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/prototype_badge.dart';
import '../../data/persistence/progress_repository.dart';
import '../../domain/models/difficulty_tier.dart';
import '../puzzle/puzzle_screen.dart';

/// Victory screen displayed upon authentic puzzle completion.
class VictoryScreen extends StatelessWidget {
  final DifficultyTier difficulty;
  final int levelNumber;
  final RewardResult? rewardResult;

  const VictoryScreen({
    super.key,
    required this.difficulty,
    required this.levelNumber,
    this.rewardResult,
  });

  void _showNotice(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.textPrimary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coins = rewardResult?.coinsEarned ?? 0;
    final isFirst = rewardResult?.isFirstCompletion ?? false;
    final stars = rewardResult?.starsEarned ?? 3;
    final totalCoins = rewardResult?.totalCoins ?? GameServices.progress.coins;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingXl,
            vertical: AppDimensions.spacingLg,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: PrototypeBadge(
                  label: isFirst ? 'LEVEL CLEARED' : 'LEVEL REPLAYED',
                ),
              ),
              const SizedBox(height: AppDimensions.spacingLg),

              // Trophy / Celebration Icon
              Center(
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: AppColors.goldLight,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accentGold, width: 3),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    color: AppColors.accentGold,
                    size: 52,
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.spacingMd),

              // Heading
              const Text(
                'Level Completed!',
                style: AppTypography.displayMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.spacingXxs),
              Text(
                '${difficulty.displayName} • Level $levelNumber',
                style: AppTypography.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.spacingLg),

              // Reward Summary Card
              Container(
                padding: const EdgeInsets.all(AppDimensions.spacingMd),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppDimensions.borderRadiusLg,
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _RewardStat(
                        icon: Icons.monetization_on_rounded,
                        iconColor: AppColors.accentGold,
                        value: isFirst ? '+$coins' : '+0',
                        label: isFirst ? 'Coins' : 'Replay (0)',
                      ),
                    ),
                    Expanded(
                      child: _RewardStat(
                        icon: Icons.star_rounded,
                        iconColor: AppColors.accentGold,
                        value: '$stars / 3',
                        label: 'Stars',
                      ),
                    ),
                    Expanded(
                      child: _RewardStat(
                        icon: Icons.account_balance_wallet_outlined,
                        iconColor: AppColors.primaryTeal,
                        value: '$totalCoins',
                        label: 'Total Coins',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spacingXl),

              // Next Puzzle Button
              ElevatedButton.icon(
                key: const Key('victory_next_button'),
                onPressed: () {
                  final nextLevelNum = levelNumber + 1;
                  if (nextLevelNum > difficulty.totalLevels) {
                    _showNotice(
                      context,
                      'You completed all levels in this category!',
                    );
                    return;
                  }

                  // If level 2 or next level is supported:
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (context) => PuzzleScreen(
                        difficulty: difficulty,
                        levelNumber: nextLevelNum,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Next Puzzle'),
              ),
              const SizedBox(height: AppDimensions.spacingSm),

              // Replay Button
              OutlinedButton.icon(
                key: const Key('victory_replay_button'),
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (context) => PuzzleScreen(
                        difficulty: difficulty,
                        levelNumber: levelNumber,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Replay Level'),
              ),
              const SizedBox(height: AppDimensions.spacingSm),

              // Return Home Button
              TextButton.icon(
                key: const Key('victory_home_button'),
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                icon: const Icon(Icons.home_rounded),
                label: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RewardStat extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _RewardStat({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: 26),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: AppTypography.titleMedium),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label, style: AppTypography.caption),
        ),
      ],
    );
  }
}
