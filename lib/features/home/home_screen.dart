import 'package:flutter/material.dart';

import '../../app/game_services.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';
import '../../data/persistence/progress_repository.dart';
import '../../domain/models/difficulty_tier.dart';
import '../level_selection/difficulty_selection_screen.dart';
import '../level_selection/level_selection_screen.dart';
import '../progression/progress_screen.dart';
import '../puzzle/puzzle_screen.dart';
import '../settings/settings_screen.dart';

/// The Redesigned Home screen for Number Quest — Soft Pop Minimalism.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _refresh() {
    if (mounted) setState(() {});
  }

  void _onBottomNavSelected(int index) {
    if (index == 0) return; // Already on Home
    if (index == 1) {
      Navigator.of(context)
          .push(
            MaterialPageRoute<void>(
              builder: (context) => const ProgressScreen(),
            ),
          )
          .then((_) => _refresh());
    } else if (index == 2) {
      Navigator.of(context)
          .push(
            MaterialPageRoute<void>(
              builder: (context) => const SettingsScreen(),
            ),
          )
          .then((_) => _refresh());
    }
  }

  @override
  Widget build(BuildContext context) {
    final coins = GameServices.progress.coins;
    final activeSession = GameServices.progress.getActivePuzzle();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top App Bar: Coins
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [AppCoinPill(coins: coins)],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spacingLg,
                      vertical: AppDimensions.spacingSm,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Brand Hero Logo with Mountain Wave Backdrop
                        const BrandHeader(height: 175),
                        const SizedBox(height: AppDimensions.spacingLg),

                        // Prominent Continue Button (when active session exists or default)
                        _buildContinueButton(activeSession),
                        const SizedBox(height: AppDimensions.spacingSm),

                        // Secondary Action: Play New / Select Difficulty
                        _buildPlayNewButton(),
                        const SizedBox(height: AppDimensions.spacingXl),

                        // Section Title: Choose Difficulty
                        const Text(
                          'Choose Difficulty',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingSm),

                        // 3 Difficulty Cards (Easy, Medium, Hard)
                        _buildDifficultyCardsRow(context),
                        const SizedBox(height: AppDimensions.spacingLg),

                        // Secondary quick entry shortcuts (Preserving test keys)
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                key: const Key('home_progress_button'),
                                onPressed: () {
                                  Navigator.of(context)
                                      .push(
                                        MaterialPageRoute<void>(
                                          builder: (context) =>
                                              const ProgressScreen(),
                                        ),
                                      )
                                      .then((_) => _refresh());
                                },
                                icon: const Icon(
                                  Icons.bar_chart_rounded,
                                  size: 18,
                                ),
                                label: const Text('Progress'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppDimensions.spacingSm),
                            Expanded(
                              child: OutlinedButton.icon(
                                key: const Key('home_settings_button'),
                                onPressed: () {
                                  Navigator.of(context)
                                      .push(
                                        MaterialPageRoute<void>(
                                          builder: (context) =>
                                              const SettingsScreen(),
                                        ),
                                      )
                                      .then((_) => _refresh());
                                },
                                icon: const Icon(
                                  Icons.settings_rounded,
                                  size: 18,
                                ),
                                label: const Text('Settings'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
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
              ),
            ),

            // Bottom Navigation Bar
            AppBottomNav(
              currentIndex: 0,
              onIndexSelected: _onBottomNavSelected,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContinueButton(ActivePuzzleSession? activeSession) {
    return ElevatedButton(
      key: const Key('home_play_button'),
      onPressed: () {
        if (activeSession != null) {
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
        backgroundColor: AppColors.primaryTeal,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 2,
        shadowColor: AppColors.primaryTeal.withAlpha(60),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.play_arrow_rounded, size: 28),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activeSession != null ? 'Continue' : 'Play Number Quest',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
                if (activeSession != null)
                  Text(
                    '${activeSession.difficulty} • Level ${activeSession.levelId}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withAlpha(220),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayNewButton() {
    return OutlinedButton.icon(
      key: const Key('home_play_new_button'),
      onPressed: () {
        Navigator.of(context)
            .push(
              MaterialPageRoute<void>(
                builder: (context) => const DifficultySelectionScreen(),
              ),
            )
            .then((_) => _refresh());
      },
      icon: const Icon(Icons.grid_view_rounded, size: 20),
      label: const Text('Play New'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryTeal,
        side: const BorderSide(color: AppColors.primaryTeal, width: 1.5),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _buildDifficultyCardsRow(BuildContext context) {
    return Row(
      children: DifficultyTier.values.map((tier) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _buildHomeTierCard(context, tier),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildHomeTierCard(BuildContext context, DifficultyTier tier) {
    final totalLevels = tier.totalLevels;
    var completedCount = 0;
    for (var id = 1; id <= totalLevels; id++) {
      if (GameServices.progress.isLevelCompleted(tier.displayName, id)) {
        completedCount++;
      }
    }
    final progress = totalLevels > 0 ? (completedCount / totalLevels) : 0.0;
    final primaryColor = DifficultyBadge.primaryColorFor(tier);

    return InkWell(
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
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: DifficultyBadge.borderColorFor(tier),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withAlpha(12),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            DifficultyBadge(tier: tier, size: 38),
            const SizedBox(height: 6),
            Text(
              tier.displayName,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '$totalLevels levels',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 6),
            AppProgressBar(
              progress: progress,
              fillColor: primaryColor,
              height: 4,
            ),
            const SizedBox(height: 4),
            Text(
              '$completedCount/$totalLevels',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
