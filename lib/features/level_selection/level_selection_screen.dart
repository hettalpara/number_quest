import 'package:flutter/material.dart';

import '../../app/game_services.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/prototype_badge.dart';
import '../../domain/models/difficulty_tier.dart';
import '../puzzle/puzzle_screen.dart';

/// Level Selection screen displaying levels, completions, and unlock progress.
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
    final highestUnlocked = GameServices.progress.getHighestUnlockedLevel(
      widget.difficulty.displayName,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('${widget.difficulty.displayName} Levels'),
        leading: IconButton(
          key: const Key('level_selection_back_button'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppDimensions.spacingMd),
            child: PrototypeBadge(label: 'OFFLINE MAP'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppDimensions.spacingMd),
              child: PrototypeNoticeCard(
                title: 'Progressive Level Unlocks',
                description:
                    'Level 1 is unlocked for new players. Completing a level permanently unlocks the next level. '
                    'Stars and completions are safely saved offline.',
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingMd,
                  vertical: AppDimensions.spacingSm,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: AppDimensions.spacingSm,
                  mainAxisSpacing: AppDimensions.spacingSm,
                  childAspectRatio: 0.95,
                ),
                itemCount: widget.difficulty.totalLevels,
                itemBuilder: (context, index) {
                  final levelNumber = index + 1;
                  final isUnlocked = levelNumber <= highestUnlocked;
                  final isCompleted = GameServices.progress.isLevelCompleted(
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
                    isCompleted: isCompleted,
                    stars: stars,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelTile(
    BuildContext context,
    int levelNumber, {
    required bool isUnlocked,
    required bool isCompleted,
    required int stars,
  }) {
    return Material(
      color: isUnlocked ? AppColors.surface : AppColors.surfaceSubtle,
      borderRadius: AppDimensions.borderRadiusMd,
      child: InkWell(
        key: Key('level_tile_$levelNumber'),
        onTap: () {
          if (isUnlocked) {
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
          } else {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Level $levelNumber is locked. Complete Level ${levelNumber - 1} to unlock.',
                ),
                duration: const Duration(seconds: 2),
                backgroundColor: AppColors.textPrimary,
              ),
            );
          }
        },
        borderRadius: AppDimensions.borderRadiusMd,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: AppDimensions.borderRadiusMd,
            border: Border.all(
              color: isCompleted
                  ? AppColors.correctGreen
                  : (isUnlocked ? AppColors.primaryTeal : AppColors.border),
              width: isUnlocked ? 1.8 : 1.0,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isUnlocked) ...[
                Text(
                  '$levelNumber',
                  style: AppTypography.titleLarge.copyWith(
                    color: isCompleted
                        ? AppColors.correctGreen
                        : AppColors.primaryTeal,
                  ),
                ),
                const SizedBox(height: 2),
                if (isCompleted && stars > 0)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      stars,
                      (_) => const Icon(
                        Icons.star_rounded,
                        size: 13,
                        color: AppColors.accentGold,
                      ),
                    ),
                  )
                else
                  const Text(
                    'PLAY',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryTeal,
                    ),
                  ),
              ] else ...[
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 20,
                  color: AppColors.lockedGrey,
                ),
                const SizedBox(height: 2),
                Text(
                  '$levelNumber',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
