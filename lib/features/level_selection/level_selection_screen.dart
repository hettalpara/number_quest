import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/prototype_badge.dart';
import '../../domain/models/difficulty_tier.dart';
import '../puzzle/puzzle_screen.dart';

/// Level Selection screen displaying levels for a selected difficulty tier.
class LevelSelectionScreen extends StatelessWidget {
  final DifficultyTier difficulty;

  const LevelSelectionScreen({super.key, required this.difficulty});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('${difficulty.displayName} Levels'),
        leading: IconButton(
          key: const Key('level_selection_back_button'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppDimensions.spacingMd),
            child: PrototypeBadge(label: 'PHASE 1'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(AppDimensions.spacingMd),
              child: PrototypeNoticeCard(
                title: 'Level Map Prototype',
                description:
                    'Puzzle engine and JSON level loading will be hooked up in Phases 2–4. '
                    'Level 1 is unlocked for board layout preview. Higher levels are locked.',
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
                  childAspectRatio: 1.0,
                ),
                itemCount: 20, // Sample 20 levels for preview
                itemBuilder: (context, index) {
                  final levelNumber = index + 1;
                  final isUnlocked =
                      levelNumber == 1; // Level 1 open for board preview

                  return _buildLevelTile(context, levelNumber, isUnlocked);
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
    int levelNumber,
    bool isUnlocked,
  ) {
    return Material(
      color: isUnlocked ? AppColors.surface : AppColors.surfaceSubtle,
      borderRadius: AppDimensions.borderRadiusMd,
      child: InkWell(
        key: Key('level_tile_$levelNumber'),
        onTap: () {
          if (isUnlocked) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => PuzzleScreen(
                  difficulty: difficulty,
                  levelNumber: levelNumber,
                ),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Level $levelNumber is locked. Complete Level ${levelNumber - 1} when progression is active in Phase 5.',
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
              color: isUnlocked ? AppColors.primaryTeal : AppColors.border,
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
                    color: AppColors.primaryTeal,
                  ),
                ),
                const SizedBox(height: 2),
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
