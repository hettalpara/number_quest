import 'package:flutter/material.dart';

import '../../app/game_services.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/prototype_badge.dart';
import '../../domain/domain.dart';
import '../victory/victory_screen.dart';
import 'puzzle_controller.dart';
import 'sample_level.dart';

/// Playable puzzle screen for Number Quest.
class PuzzleScreen extends StatefulWidget {
  final DifficultyTier difficulty;
  final int levelNumber;
  final Level? customLevel;

  const PuzzleScreen({
    super.key,
    required this.difficulty,
    required this.levelNumber,
    this.customLevel,
  });

  @override
  State<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends State<PuzzleScreen> {
  PuzzleController? _controller;
  bool _isLoading = true;
  bool _hasNavigatedToVictory = false;

  @override
  void initState() {
    super.initState();
    if (widget.customLevel != null) {
      _setupController(widget.customLevel!);
    } else if (widget.difficulty == DifficultyTier.easy &&
        widget.levelNumber == 1) {
      // Instant synchronous initialization for Easy Level 1
      _setupController(
        createSamplePuzzleLevel(
          difficulty: widget.difficulty,
          levelNumber: widget.levelNumber,
        ),
      );
    } else {
      _loadLevelAsync();
    }
  }

  void _setupController(Level level) {
    final controller = PuzzleController(level);

    // Restore any active unfinished session
    final savedSession = GameServices.progress.getActivePuzzle();
    if (savedSession != null &&
        savedSession.levelId == widget.levelNumber &&
        savedSession.difficulty.toLowerCase() ==
            widget.difficulty.displayName.toLowerCase()) {
      controller.restoreSession(savedSession);
    }

    controller.addListener(_handleStateChange);
    _controller = controller;
    _isLoading = false;
  }

  Future<void> _loadLevelAsync() async {
    Level? level;
    try {
      level = await GameServices.levels.loadDifficultyLevel(
        widget.difficulty.displayName,
        widget.levelNumber,
      );
    } catch (_) {}

    level ??= createSamplePuzzleLevel(
      difficulty: widget.difficulty,
      levelNumber: widget.levelNumber,
    );

    if (!mounted) return;
    setState(() {
      _setupController(level!);
    });
  }

  @override
  void dispose() {
    _controller?.removeListener(_handleStateChange);
    _controller?.dispose();
    super.dispose();
  }

  void _handleStateChange() async {
    if (!mounted || _controller == null) return;
    setState(() {});

    final controller = _controller!;
    if (!controller.state.won) {
      // Auto-save unfinished state for resume recovery
      await GameServices.progress.saveActivePuzzle(
        controller.toActiveSession(),
      );
    } else if (controller.state.won && !_hasNavigatedToVictory) {
      _hasNavigatedToVictory = true;

      // Claim reward idempotently
      final reward = await GameServices.progress.claimVictoryReward(
        difficulty: widget.difficulty.displayName,
        levelId: widget.levelNumber,
        stars: controller.state.starsEarned,
      );

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context)
            .push(
              MaterialPageRoute<void>(
                builder: (context) => VictoryScreen(
                  difficulty: widget.difficulty,
                  levelNumber: widget.levelNumber,
                  rewardResult: reward,
                ),
              ),
            )
            .then((_) {
              // Reset navigation guard if user navigates back
              if (mounted) {
                _hasNavigatedToVictory = false;
              }
            });
      });
    }
  }

  void _showNotice(String message) {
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
    if (_isLoading || _controller == null) {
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
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.primaryTeal),
        ),
      );
    }

    final state = _controller!.state;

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
            child: PrototypeBadge(label: 'PLAYABLE MVP'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Status and Instructions Banner
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingMd,
                vertical: AppDimensions.spacingXs,
              ),
              child: PrototypeNoticeCard(
                title: 'Playable Arithmetic Crossword',
                description:
                    'Tap the blank cell to select it, then tap a tray tile to place. '
                    'Tapping a placed number returns it to the tray.',
              ),
            ),

            // Dynamic Crossword Board
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(AppDimensions.spacingMd),
                      child: _buildBoard(state),
                    ),
                  ),
                ),
              ),
            ),

            // Number Tray
            _buildNumberTray(state),

            // Action Control Bar
            _buildControlBar(state),
          ],
        ),
      ),
    );
  }

  /// Builds the 2D crossword board from the controller's level grid.
  Widget _buildBoard(PuzzleState state) {
    final level = state.level;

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
        children: List.generate(level.rows, (r) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(level.cols, (c) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _buildGridCell(state, Pos(r, c)),
                );
              }),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildGridCell(PuzzleState state, Pos pos) {
    final cell = state.level.cellAt(pos);
    if (cell == null || cell.type == CellType.empty) {
      return const SizedBox(
        width: AppDimensions.defaultCellSize,
        height: AppDimensions.defaultCellSize,
      );
    }

    switch (cell.type) {
      case CellType.empty:
        return const SizedBox(
          width: AppDimensions.defaultCellSize,
          height: AppDimensions.defaultCellSize,
        );

      case CellType.number:
        return _buildNumberCell(state, pos, cell);

      case CellType.op:
        return _buildOperatorCell(state, pos, cell.op);

      case CellType.equals:
        return _buildOperatorCell(state, pos, '=');
    }
  }

  Widget _buildNumberCell(PuzzleState state, Pos pos, Cell cell) {
    if (!cell.isBlank) {
      // Fixed Number Cell (Pale yellow background, dark bold text)
      return Container(
        key: Key('cell_${pos.r}_${pos.c}'),
        width: AppDimensions.defaultCellSize,
        height: AppDimensions.defaultCellSize,
        decoration: BoxDecoration(
          color: AppColors.tileFixed,
          borderRadius: AppDimensions.borderRadiusSm,
          border: Border.all(
            color: AppColors.accentGold.withAlpha(120),
            width: 1.2,
          ),
        ),
        alignment: Alignment.center,
        child: Text('${cell.value}', style: AppTypography.tileNumber),
      );
    }

    // Blank Cell
    final isSelected = state.selectedPos == pos;
    final isFilled = cell.placed != null;

    // Check validation states of strips intersecting this cell
    final intersectingStrips = state.level.strips
        .where((s) => s.cells.contains(pos))
        .toList();
    final allCorrect =
        intersectingStrips.isNotEmpty &&
        intersectingStrips.every(
          (s) => state.stripStates[s] == StripState.correct,
        );
    final anyWrong = intersectingStrips.any(
      (s) => state.stripStates[s] == StripState.wrong,
    );

    // Border and fill styling
    Color borderColor;
    double borderWidth;
    Color fillColor;

    if (isSelected) {
      borderColor = AppColors.accentGold;
      borderWidth = 2.5;
      fillColor = AppColors.tileSelected;
    } else if (allCorrect) {
      borderColor = AppColors.correctGreen;
      borderWidth = 2.0;
      fillColor = AppColors.tilePlaced;
    } else if (anyWrong) {
      borderColor = AppColors.wrongRed;
      borderWidth = 2.0;
      fillColor = AppColors.prototypeBadgeBg;
    } else {
      borderColor = isFilled ? AppColors.primaryTeal : AppColors.border;
      borderWidth = 1.5;
      fillColor = isFilled ? AppColors.tilePlaced : AppColors.tileBlank;
    }

    return InkWell(
      key: Key('cell_${pos.r}_${pos.c}'),
      onTap: () => _controller?.selectCell(pos),
      borderRadius: AppDimensions.borderRadiusSm,
      child: Container(
        width: AppDimensions.defaultCellSize,
        height: AppDimensions.defaultCellSize,
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: AppDimensions.borderRadiusSm,
          border: Border.all(color: borderColor, width: borderWidth),
        ),
        alignment: Alignment.center,
        child: Text(
          isFilled ? '${cell.placed}' : '?',
          style: TextStyle(
            fontSize: isFilled ? 20 : 18,
            fontWeight: FontWeight.w800,
            color: isFilled
                ? (anyWrong ? AppColors.wrongRed : AppColors.primaryTeal)
                : (isSelected ? AppColors.accentGold : AppColors.textMuted),
          ),
        ),
      ),
    );
  }

  Widget _buildOperatorCell(PuzzleState state, Pos pos, String symbol) {
    // Determine if strip containing this operator is correct or wrong
    final strip = state.level.strips
        .where((s) => s.cells.contains(pos))
        .firstOrNull;
    final status = strip != null ? state.stripStates[strip] : null;

    Color borderColor = AppColors.border;
    if (status == StripState.correct) {
      borderColor = AppColors.correctGreen.withAlpha(140);
    } else if (status == StripState.wrong) {
      borderColor = AppColors.wrongRed.withAlpha(140);
    }

    return Container(
      key: Key('cell_${pos.r}_${pos.c}'),
      width: AppDimensions.defaultCellSize,
      height: AppDimensions.defaultCellSize,
      decoration: BoxDecoration(
        color: AppColors.tileOperator,
        borderRadius: AppDimensions.borderRadiusSm,
        border: Border.all(color: borderColor, width: 1.2),
      ),
      alignment: Alignment.center,
      child: Text(symbol, style: AppTypography.tileOperator),
    );
  }

  Widget _buildNumberTray(PuzzleState state) {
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
                  'Number Tray',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppDimensions.spacingXs),
              Flexible(
                child: Text(
                  state.selectedPos != null
                      ? 'Tap tile to place'
                      : 'Select a blank cell first',
                  style: AppTypography.caption.copyWith(
                    color: state.selectedPos != null
                        ? AppColors.primaryTeal
                        : AppColors.textMuted,
                    fontWeight: state.selectedPos != null
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spacingXs),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: state.trayTiles.map((tile) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _buildTrayTile(tile, state.selectedPos != null),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrayTile(TrayTile tile, bool hasSelection) {
    final isAvailable = !tile.isPlaced;

    return InkWell(
      key: Key('tray_tile_${tile.id}'),
      onTap: isAvailable
          ? () {
              if (hasSelection) {
                _controller?.placeTile(tile);
              } else {
                _showNotice('Please tap a blank cell on the board first.');
              }
            }
          : null,
      borderRadius: AppDimensions.borderRadiusMd,
      child: Opacity(
        opacity: isAvailable ? 1.0 : 0.28,
        child: Container(
          width: AppDimensions.defaultTrayChipSize,
          height: AppDimensions.defaultTrayChipSize,
          decoration: BoxDecoration(
            color: isAvailable
                ? AppColors.surfaceWarm
                : AppColors.surfaceSubtle,
            borderRadius: AppDimensions.borderRadiusMd,
            border: Border.all(
              color: isAvailable
                  ? AppColors.primaryTeal.withAlpha(160)
                  : AppColors.border,
              width: 1.5,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            '${tile.value}',
            style: AppTypography.tileNumber.copyWith(
              color: isAvailable ? AppColors.primaryTeal : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControlBar(PuzzleState state) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingMd,
        vertical: AppDimensions.spacingSm,
      ),
      color: AppColors.surface,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildControlButton(
            key: const Key('puzzle_undo_button'),
            icon: Icons.undo_rounded,
            label: 'Undo',
            isEnabled: state.canUndo,
            onPressed: () => _controller?.undo(),
          ),
          _buildControlButton(
            key: const Key('puzzle_hint_button'),
            icon: Icons.lightbulb_outline_rounded,
            label: 'Hint',
            isEnabled: true,
            onPressed: () =>
                _showNotice('Hints will reveal a correct number in Phase 5.'),
          ),
          _buildControlButton(
            key: const Key('puzzle_check_button'),
            icon: Icons.check_circle_outline_rounded,
            label: 'Check',
            isEnabled: true,
            onPressed: () {
              final correctCount = state.stripStates.values
                  .where((s) => s == StripState.correct)
                  .length;
              final wrongCount = state.stripStates.values
                  .where((s) => s == StripState.wrong)
                  .length;
              _showNotice(
                'Validation: $correctCount correct, $wrongCount wrong. Equations validate automatically.',
              );
            },
          ),
          _buildControlButton(
            key: const Key('puzzle_restart_button'),
            icon: Icons.refresh_rounded,
            label: 'Restart',
            isEnabled: true,
            onPressed: () {
              _controller?.restart();
              GameServices.progress.clearActivePuzzle();
              _hasNavigatedToVictory = false;
              _showNotice('Puzzle restarted.');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required Key key,
    required IconData icon,
    required String label,
    required bool isEnabled,
    required VoidCallback onPressed,
  }) {
    final color = isEnabled ? AppColors.textPrimary : AppColors.lockedGrey;

    return InkWell(
      key: key,
      onTap: isEnabled ? onPressed : null,
      borderRadius: AppDimensions.borderRadiusSm,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingXs,
          vertical: AppDimensions.spacingXxs,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 2),
            Text(label, style: AppTypography.caption.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
