import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/prototype_badge.dart';
import '../../domain/models/difficulty_tier.dart';
import '../victory/victory_screen.dart';

/// Puzzle screen prototype displaying the board layout, number tray,
/// and gameplay control bar.
class PuzzleScreen extends StatefulWidget {
  final DifficultyTier difficulty;
  final int levelNumber;

  const PuzzleScreen({
    super.key,
    required this.difficulty,
    required this.levelNumber,
  });

  @override
  State<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> {
  // Prototype selection state for demonstrating visual feedback
  int? _selectedCellId = 2; // Default select the blank cell for demo

  void _showPhaseNotice(String featureName, String plannedPhase) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$featureName is planned for $plannedPhase.'),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.textPrimary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          key: const Key('puzzle_back_button'),
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '${widget.difficulty.displayName} • Level ${widget.levelNumber}',
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppDimensions.spacingMd),
            child: PrototypeBadge(label: 'BOARD PROTO'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Informative Prototype Banner
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingMd,
                vertical: AppDimensions.spacingXs,
              ),
              child: PrototypeNoticeCard(
                title: 'Puzzle Engine Prototype',
                description:
                    'Equations below demonstrate the crossword layout (e.g. 2 × 14 = 28 intersecting 14 + 18 = 32). '
                    'Live drag/drop tile placement & validation will arrive in Phases 2 & 3.',
              ),
            ),

            // Main Puzzle Board Area
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(AppDimensions.spacingMd),
                    child: _buildCrosswordBoard(),
                  ),
                ),
              ),
            ),

            // Number Tray Prototype
            _buildNumberTray(),

            // Control Action Bar (Undo, Hint, Check, Restart)
            _buildControlBar(),
          ],
        ),
      ),
    );
  }

  /// Builds a sample 5x5 grid showcasing intersecting equation strips:
  /// Row 1 (horizontal): 2 × [?] = 28
  /// Col 2 (vertical crossing at cell [1,2]): [?] + 18 = 32
  Widget _buildCrosswordBoard() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.borderRadiusXl,
        border: Border.all(color: AppColors.border, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Row 0: Empty except vertical equation top
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildEmptyCell(),
              _buildEmptyCell(),
              _buildEmptyCell(),
              _buildEmptyCell(),
              _buildEmptyCell(),
            ],
          ),
          const SizedBox(height: 6),

          // Row 1: Horizontal Equation: 2 × [14] = 28
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildFixedTile('2'),
              const SizedBox(width: 6),
              _buildOperatorTile('×'),
              const SizedBox(width: 6),
              _buildBlankTile(cellId: 2, placeholderText: '?'),
              const SizedBox(width: 6),
              _buildOperatorTile('='),
              const SizedBox(width: 6),
              _buildFixedTile('28'),
            ],
          ),
          const SizedBox(height: 6),

          // Row 2: Vertical equation operator: +
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildEmptyCell(),
              _buildEmptyCell(),
              _buildOperatorTile('+'),
              _buildEmptyCell(),
              _buildEmptyCell(),
            ],
          ),
          const SizedBox(height: 6),

          // Row 3: Vertical equation number: 18
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildEmptyCell(),
              _buildEmptyCell(),
              _buildFixedTile('18'),
              _buildEmptyCell(),
              _buildEmptyCell(),
            ],
          ),
          const SizedBox(height: 6),

          // Row 4: Vertical equation equals: =
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildEmptyCell(),
              _buildEmptyCell(),
              _buildOperatorTile('='),
              _buildEmptyCell(),
              _buildEmptyCell(),
            ],
          ),
          const SizedBox(height: 6),

          // Row 5: Vertical equation result: 32
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildEmptyCell(),
              _buildEmptyCell(),
              _buildFixedTile('32'),
              _buildEmptyCell(),
              _buildEmptyCell(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCell() {
    return const SizedBox(width: 48, height: 48);
  }

  Widget _buildFixedTile(String value) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.tileFixed,
        borderRadius: AppDimensions.borderRadiusSm,
        border: Border.all(
          color: AppColors.accentGold.withAlpha(120),
          width: 1.2,
        ),
      ),
      alignment: Alignment.center,
      child: Text(value, style: AppTypography.tileNumber),
    );
  }

  Widget _buildOperatorTile(String op) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.tileOperator,
        borderRadius: AppDimensions.borderRadiusSm,
        border: Border.all(color: AppColors.border),
      ),
      alignment: Alignment.center,
      child: Text(op, style: AppTypography.tileOperator),
    );
  }

  Widget _buildBlankTile({
    required int cellId,
    required String placeholderText,
  }) {
    final isSelected = _selectedCellId == cellId;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedCellId = isSelected ? null : cellId;
        });
      },
      borderRadius: AppDimensions.borderRadiusSm,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.tileSelected : AppColors.tileBlank,
          borderRadius: AppDimensions.borderRadiusSm,
          border: Border.all(
            color: isSelected ? AppColors.accentGold : AppColors.primaryTeal,
            width: isSelected ? 2.5 : 1.5,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          placeholderText,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: isSelected ? AppColors.accentGold : AppColors.primaryTeal,
          ),
        ),
      ),
    );
  }

  Widget _buildNumberTray() {
    final trayNumbers = [14, 7, 21, 5];

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingMd,
        vertical: AppDimensions.spacingSm,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Number Tray (Prototype)',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingXs),
              Flexible(
                child: Text(
                  'Tap to test selection',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textMuted,
                  ),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingXs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: trayNumbers.map((number) {
              return InkWell(
                onTap: () => _showPhaseNotice(
                  'Tray number placement',
                  'Phase 3 (Playable Puzzle)',
                ),
                borderRadius: AppDimensions.borderRadiusMd,
                child: Container(
                  width: AppDimensions.defaultTrayChipSize,
                  height: AppDimensions.defaultTrayChipSize,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWarm,
                    borderRadius: AppDimensions.borderRadiusMd,
                    border: Border.all(
                      color: AppColors.primaryTeal.withAlpha(120),
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '$number',
                    style: AppTypography.tileNumber.copyWith(
                      color: AppColors.primaryTeal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildControlBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingMd,
        vertical: AppDimensions.spacingSm,
      ),
      color: AppColors.surface,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildControlButton(
                key: const Key('puzzle_undo_button'),
                icon: Icons.undo_rounded,
                label: 'Undo',
                onPressed: () => _showPhaseNotice('Undo', 'Phase 3'),
              ),
              _buildControlButton(
                key: const Key('puzzle_hint_button'),
                icon: Icons.lightbulb_outline_rounded,
                label: 'Hint',
                onPressed: () => _showPhaseNotice('Hint', 'Phase 3'),
              ),
              _buildControlButton(
                key: const Key('puzzle_check_button'),
                icon: Icons.check_circle_outline_rounded,
                label: 'Check',
                onPressed: () => _showPhaseNotice('Check Answer', 'Phase 3'),
              ),
              _buildControlButton(
                key: const Key('puzzle_restart_button'),
                icon: Icons.refresh_rounded,
                label: 'Restart',
                onPressed: () => _showPhaseNotice('Restart Puzzle', 'Phase 3'),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingXs),
          // Clean preview action for reviewing Victory screen in Phase 1
          TextButton.icon(
            key: const Key('preview_victory_button'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => VictoryScreen(
                    difficulty: widget.difficulty,
                    levelNumber: widget.levelNumber,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.emoji_events_outlined, size: 16),
            label: const Text(
              'Preview Victory Screen Prototype',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required Key key,
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      key: key,
      onTap: onPressed,
      borderRadius: AppDimensions.borderRadiusSm,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingXs,
          vertical: AppDimensions.spacingXxs,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: AppColors.textSecondary),
            const SizedBox(height: 2),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
