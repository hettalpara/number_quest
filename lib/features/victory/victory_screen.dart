import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/prototype_badge.dart';
import '../../domain/models/difficulty_tier.dart';

/// Victory screen prototype displayed upon puzzle completion.
class VictoryScreen extends StatelessWidget {
  final DifficultyTier difficulty;
  final int levelNumber;

  const VictoryScreen({
    super.key,
    required this.difficulty,
    required this.levelNumber,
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
              const Center(child: PrototypeBadge(label: 'VICTORY PREVIEW')),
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

              // Prototype Notice
              const PrototypeNoticeCard(
                title: 'Victory Shell Prototype',
                description:
                    'Rewards below are layout placeholders. '
                    'Real coin awards and star calculations are implemented in Phase 5 with idempotency.',
              ),
              const SizedBox(height: AppDimensions.spacingMd),

              // Reward Card Demo
              Container(
                padding: const EdgeInsets.all(AppDimensions.spacingMd),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppDimensions.borderRadiusLg,
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      child: _RewardStat(
                        icon: Icons.monetization_on_rounded,
                        iconColor: AppColors.accentGold,
                        value: '+25',
                        label: 'Coins (Demo)',
                      ),
                    ),
                    Expanded(
                      child: _RewardStat(
                        icon: Icons.star_rounded,
                        iconColor: AppColors.accentGold,
                        value: '3 / 3',
                        label: 'Stars (Demo)',
                      ),
                    ),
                    Expanded(
                      child: _RewardStat(
                        icon: Icons.timer_outlined,
                        iconColor: AppColors.primaryTeal,
                        value: '1:18',
                        label: 'Time (Demo)',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spacingXl),

              // Next Puzzle Button
              ElevatedButton.icon(
                key: const Key('victory_next_button'),
                onPressed: () => _showNotice(
                  context,
                  'Next level loading will be linked in Phase 5.',
                ),
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Next Puzzle'),
              ),
              const SizedBox(height: AppDimensions.spacingSm),

              // Replay Button
              OutlinedButton.icon(
                key: const Key('victory_replay_button'),
                onPressed: () => _showNotice(
                  context,
                  'Replay resets the puzzle board in Phase 3.',
                ),
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Replay Level'),
              ),
              const SizedBox(height: AppDimensions.spacingSm),

              // Return Home Button
              TextButton.icon(
                key: const Key('victory_home_button'),
                onPressed: () {
                  // Navigate all the way back to the Home screen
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
