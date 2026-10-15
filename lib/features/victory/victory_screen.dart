import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/landscape_backdrop.dart';
import '../../data/persistence/progress_repository.dart';
import '../../domain/models/difficulty_tier.dart';
import '../puzzle/puzzle_screen.dart';

/// Victory screen displayed upon authentic puzzle completion with celebratory visual design.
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
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coins = rewardResult?.coinsEarned ?? 0;
    final isFirst = rewardResult?.isFirstCompletion ?? false;
    final stars = rewardResult?.starsEarned ?? 3;

    return Scaffold(
      backgroundColor: AppColors.victoryDarkBg,
      body: Stack(
        children: [
          // Subtle bottom landscape silhouette in victory colors
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 140,
            child: Opacity(
              opacity: 0.15,
              child: CustomPaint(painter: LandscapeBackdropPainter()),
            ),
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingXl,
                    vertical: AppDimensions.spacingLg,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Subtitle Tag / Badge
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(25),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withAlpha(40),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            isFirst ? 'LEVEL CLEARED' : 'LEVEL REPLAYED',
                            style: const TextStyle(
                              color: AppColors.softMint,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Three Radiant Stars matching reference Column 5
                      _buildStarsRow(stars),
                      const SizedBox(height: 20),

                      // Title
                      const Text(
                        'Level Completed!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${difficulty.displayName} • Level $levelNumber',
                        style: TextStyle(
                          color: Colors.white.withAlpha(190),
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 28),

                      // White Reward Card matching reference
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 20,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(25),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Left reward: Coins
                            Expanded(
                              child: _buildRewardColumn(
                                icon: Icons.monetization_on_rounded,
                                iconColor: AppColors.accentGold,
                                value: isFirst ? '+$coins' : '+0',
                                label: 'Coins',
                                subLabel: isFirst
                                    ? 'Coins Earned'
                                    : 'Replay (0)',
                              ),
                            ),
                            Container(
                              height: 50,
                              width: 1,
                              color: AppColors.border,
                            ),
                            // Right reward: Stars
                            Expanded(
                              child: _buildRewardColumn(
                                icon: Icons.star_rounded,
                                iconColor: AppColors.accentGold,
                                value: '$stars/3',
                                label: 'Stars',
                                subLabel: '$stars Earned',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Next Level Button (Primary Teal Pill)
                      SizedBox(
                        height: 54,
                        child: ElevatedButton(
                          key: const Key('victory_next_button'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryTeal,
                            foregroundColor: Colors.white,
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          onPressed: () {
                            final nextLevelNum = levelNumber + 1;
                            if (nextLevelNum > difficulty.totalLevels) {
                              _showNotice(
                                context,
                                'You completed all levels in this category!',
                              );
                              return;
                            }

                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute<void>(
                                builder: (context) => PuzzleScreen(
                                  difficulty: difficulty,
                                  levelNumber: nextLevelNum,
                                ),
                              ),
                            );
                          },
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Next Level',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 20),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Replay Button (White pill / subtle button)
                      SizedBox(
                        height: 50,
                        child: OutlinedButton(
                          key: const Key('victory_replay_button'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withAlpha(60),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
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
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.replay_rounded, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'Replay',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Home Button
                      SizedBox(
                        height: 48,
                        child: TextButton(
                          key: const Key('victory_home_button'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white.withAlpha(180),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          onPressed: () {
                            Navigator.of(context)
                                .popUntil((route) => route.isFirst);
                          },
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.home_rounded, size: 20),
                              SizedBox(width: 6),
                              Text(
                                'Home',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStarsRow(int earnedStars) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Left Star
        _buildStarIcon(isEarned: earnedStars >= 2, size: 42, offsetY: 8),
        const SizedBox(width: 12),
        // Middle Star (Elevated and larger)
        _buildStarIcon(isEarned: earnedStars >= 1, size: 56, offsetY: 0),
        const SizedBox(width: 12),
        // Right Star
        _buildStarIcon(isEarned: earnedStars >= 3, size: 42, offsetY: 8),
      ],
    );
  }

  Widget _buildStarIcon({
    required bool isEarned,
    required double size,
    required double offsetY,
  }) {
    return Transform.translate(
      offset: Offset(0, offsetY),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: isEarned
              ? [
                  BoxShadow(
                    color: AppColors.accentGold.withAlpha(120),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Icon(
          isEarned ? Icons.star_rounded : Icons.star_outline_rounded,
          size: size,
          color: isEarned ? AppColors.accentGold : Colors.white.withAlpha(50),
        ),
      ),
    );
  }

  Widget _buildRewardColumn({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
    required String subLabel,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: iconColor.withAlpha(30),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 26),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTypography.displayMedium.copyWith(
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
