import 'package:flutter/material.dart';

import '../../app/game_services.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import '../../domain/models/difficulty_tier.dart';
import '../puzzle/puzzle_screen.dart';

/// Level Selection screen matching Column 3 of the reference UI.
class LevelSelectionScreen extends StatefulWidget {
  final DifficultyTier difficulty;

  const LevelSelectionScreen({super.key, required this.difficulty});

  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final coins = GameServices.progress.coins;
    final highestUnlocked = GameServices.progress.getHighestUnlockedLevel(
      widget.difficulty.displayName,
    );
    final totalLevels = widget.difficulty.totalLevels;
    final primaryColor = DifficultyBadge.primaryColorFor(widget.difficulty);

    var completedCount = 0;
    var totalStarsInTier = 0;
    for (var id = 1; id <= totalLevels; id++) {
      if (GameServices.progress.isLevelCompleted(
        widget.difficulty.displayName,
        id,
      )) {
        completedCount++;
        totalStarsInTier += GameServices.progress.getStars(
          widget.difficulty.displayName,
          id,
        );
      }
    }
    final progress = totalLevels > 0 ? (completedCount / totalLevels) : 0.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          key: const Key('level_selection_back_button'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DifficultyBadge(tier: widget.difficulty, size: 28),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '${widget.difficulty.displayName} Levels',
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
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
            child: Column(
              children: [
                // Header Information Card
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingLg,
                    vertical: AppDimensions.spacingSm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Progressive Level Unlocks',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryTeal,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.difficulty.description,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '$completedCount/$totalLevels',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: primaryColor,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: AppColors.accentGold,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '$totalStarsInTier / ${totalLevels * 3}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      AppProgressBar(
                        progress: progress,
                        fillColor: primaryColor,
                        height: 6,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),

                // 5-Column Grid of Level Tiles
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spacingLg,
                      vertical: AppDimensions.spacingSm,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.90,
                        ),
                    itemCount: totalLevels,
                    itemBuilder: (context, index) {
                      final levelNumber = index + 1;
                      final isUnlocked = levelNumber <= highestUnlocked;
                      final isCurrentPlayable =
                          levelNumber == highestUnlocked &&
                          !GameServices.progress.isLevelCompleted(
                            widget.difficulty.displayName,
                            levelNumber,
                          );
                      final isCompleted = GameServices.progress
                          .isLevelCompleted(
                            widget.difficulty.displayName,
                            levelNumber,
                          );
                      final stars = GameServices.progress.getStars(
                        widget.difficulty.displayName,
                        levelNumber,
                      );

                      return _buildLevelTile(
                        context,
                        levelNumber,
                        isUnlocked: isUnlocked,
                        isCurrentPlayable: isCurrentPlayable,
                        isCompleted: isCompleted,
                        stars: stars,
                      );
                    },
                  ),
                ),

                // Bottom Encouragement Card
                Container(
                  margin: const EdgeInsets.all(AppDimensions.spacingMd),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.goldLight,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.accentGold.withAlpha(80),
                          ),
                        ),
                        child: const Icon(
                          Icons.emoji_events_rounded,
                          size: 20,
                          color: AppColors.accentGold,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Complete levels to earn stars and unlock new challenges!',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelTile(
    BuildContext context,
    int levelNumber, {
    required bool isUnlocked,
    required bool isCurrentPlayable,
    required bool isCompleted,
    required int stars,
  }) {
    Color bgColor;
    Color textColor;
    Border? border;

    if (isCurrentPlayable) {
      // Highlighted active playable level
      bgColor = AppColors.primaryTeal;
      textColor = Colors.white;
      border = Border.all(color: AppColors.primaryTealDark, width: 1.5);
    } else if (isCompleted) {
      // Completed level
      bgColor = AppColors.surface;
      textColor = AppColors.textPrimary;
      border = Border.all(color: AppColors.border, width: 1.2);
    } else if (isUnlocked) {
      // Unlocked level
      bgColor = AppColors.surfaceWarm;
      textColor = AppColors.textPrimary;
      border = Border.all(color: AppColors.border, width: 1.2);
    } else {
      // Locked level
      bgColor = AppColors.surfaceSubtle.withAlpha(160);
      textColor = AppColors.lockedGrey;
      border = Border.all(color: AppColors.borderLight, width: 1);
    }

    return InkWell(
      key: Key('level_tile_$levelNumber'),
      onTap: () {
        if (!isUnlocked) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Level $levelNumber is locked. Complete Level ${levelNumber - 1} first!',
              ),
              duration: const Duration(seconds: 2),
              backgroundColor: AppColors.textPrimary,
            ),
          );
          return;
        }

        Navigator.of(context)
            .push(
              MaterialPageRoute<void>(
                builder: (context) => PuzzleScreen(
                  difficulty: widget.difficulty,
                  levelNumber: levelNumber,
                ),
              ),
            )
            .then((_) => _refresh());
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: border,
          boxShadow: isCurrentPlayable
              ? [
                  BoxShadow(
                    color: AppColors.primaryTeal.withAlpha(40),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!isUnlocked) ...[
              const Icon(
                Icons.lock_rounded,
                size: 18,
                color: AppColors.lockedGrey,
              ),
              const SizedBox(height: 2),
              Text(
                '$levelNumber',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.lockedGrey,
                ),
              ),
            ] else ...[
              Text(
                '$levelNumber',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 2),
              // Stars display
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (starIdx) {
                  final isEarned = starIdx < stars;
                  return Icon(
                    Icons.star_rounded,
                    size: 11,
                    color: isEarned
                        ? (isCurrentPlayable
                              ? Colors.white
                              : AppColors.accentGold)
                        : (isCurrentPlayable
                              ? Colors.white.withAlpha(60)
                              : AppColors.borderLight),
                  );
                }),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
