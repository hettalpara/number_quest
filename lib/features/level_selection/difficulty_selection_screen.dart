import 'package:flutter/material.dart';

import '../../app/game_services.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import '../../domain/models/difficulty_tier.dart';
import 'level_selection_screen.dart';

/// Screen dedicated to choosing among Easy, Medium, and Hard difficulty modes.
/// Matches Column 2 of the reference UI design.
class DifficultySelectionScreen extends StatefulWidget {
  const DifficultySelectionScreen({super.key});

  @override
  State<DifficultySelectionScreen> createState() =>
      _DifficultySelectionScreenState();
}

class _DifficultySelectionScreenState extends State<DifficultySelectionScreen> {
  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final coins = GameServices.progress.coins;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          key: const Key('difficulty_selection_back_button'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Select Difficulty'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: AppCoinPill(coins: coins),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingLg,
                vertical: AppDimensions.spacingMd,
              ),
              children: [
                const Text(
                  'Choose your challenge level\nand start your number journey!',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingLg),

                ...DifficultyTier.values.map(
                  (tier) => _buildTierCard(context, tier),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTierCard(BuildContext context, DifficultyTier tier) {
    final totalLevels = tier.totalLevels;
    var completedCount = 0;
    for (var id = 1; id <= totalLevels; id++) {
      if (GameServices.progress.isLevelCompleted(tier.displayName, id)) {
        completedCount++;
      }
    }
    final progress = totalLevels > 0 ? (completedCount / totalLevels) : 0.0;
    final primaryColor = DifficultyBadge.primaryColorFor(tier);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spacingMd),
      child: InkWell(
        key: Key('difficulty_selection_card_${tier.name}'),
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
        child: Container(
          padding: const EdgeInsets.all(AppDimensions.spacingMd),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppDimensions.borderRadiusLg,
            border: Border.all(
              color: DifficultyBadge.borderColorFor(tier),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withAlpha(12),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              DifficultyBadge(tier: tier, size: 48),
              const SizedBox(width: AppDimensions.spacingMd),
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
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          '$completedCount/$totalLevels',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tier.description,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    AppProgressBar(
                      progress: progress,
                      fillColor: primaryColor,
                      height: 6,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSm),
              Icon(
                Icons.chevron_right_rounded,
                color: primaryColor.withAlpha(180),
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
