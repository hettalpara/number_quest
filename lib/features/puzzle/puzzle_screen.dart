import 'package:flutter/material.dart';

import '../../app/game_services.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/app_coin_pill.dart';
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
      await GameServices.progress.saveActivePuzzle(
        controller.toActiveSession(),
      );
    } else if (controller.state.won && !_hasNavigatedToVictory) {
      _hasNavigatedToVictory = true;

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
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Column(
              children: [
                // Header Bar matching reference
                _buildHeader(state),

                // Subtitle Instruction card (Preserving test identifier)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spacingMd,
                    vertical: 2,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softMint.withAlpha(90),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: AppColors.primaryTeal,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Row(
                            children: const [
                              Text(
                                'Playable Arithmetic Crossword',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  '— Tap blank, then select tile below.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Crossword Board
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.spacingMd,
                            vertical: AppDimensions.spacingSm,
                          ),
                          child: _buildBoard(state),
                        ),
                      ),
                    ),
                  ),
                ),

                // Number Tray
                _buildNumberTray(state),

                // Action Controls Bar
                _buildControlBar(state),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(PuzzleState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingSm,
        vertical: AppDimensions.spacingXs,
      ),
      child: Row(
        children: [
          IconButton(
            key: const Key('puzzle_back_button'),
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 20,
              color: AppColors.textPrimary,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${widget.difficulty.displayName} • Level ${widget.levelNumber}',
                  style: AppTypography.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Star progress display
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (index) {
              final isEarned = index < state.starsEarned;
              return Icon(
                isEarned ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 20,
                color: isEarned ? AppColors.accentGold : AppColors.border,
              );
            }),
          ),
          const SizedBox(width: 8),
          AppCoinPill(coins: GameServices.progress.coins),
        ],
      ),
    );
  }

  Widget _buildBoard(PuzzleState state) {
    final level = state.level;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacingMd),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 16,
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
      // Fixed Number Cell (Warm cream, rounded tile with soft border)
      return Container(
        key: Key('cell_${pos.r}_${pos.c}'),
        width: AppDimensions.defaultCellSize,
        height: AppDimensions.defaultCellSize,
        decoration: BoxDecoration(
          color: AppColors.tileFixed,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFEADFC9), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 2,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          '${cell.value}',
          style: AppTypography.tileNumber.copyWith(
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
      );
    }

    // Blank Cell
    final isSelected = state.selectedPos == pos;
    final isFilled = cell.placed != null;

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
      fillColor = const Color(0xFFFFEBEE);
    } else if (isFilled) {
      borderColor = AppColors.primaryTeal;
      borderWidth = 2.0;
      fillColor = AppColors.softMint;
    } else {
      borderColor = const Color(0xFFBCE3DC);
      borderWidth = 1.5;
      fillColor = AppColors.tileBlankMint;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('cell_${pos.r}_${pos.c}'),
        onTap: () => _controller?.selectCell(pos),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: AppDimensions.defaultCellSize,
          height: AppDimensions.defaultCellSize,
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: borderWidth),
            boxShadow: [
              if (isSelected)
                BoxShadow(
                  color: AppColors.accentGold.withAlpha(60),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                )
              else
                BoxShadow(
                  color: Colors.black.withAlpha(6),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            isFilled ? '${cell.placed}' : '?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: isFilled
                  ? (anyWrong ? AppColors.wrongRed : AppColors.primaryTeal)
                  : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOperatorCell(PuzzleState state, Pos pos, String symbol) {
    final strip = state.level.strips
        .where((s) => s.cells.contains(pos))
        .firstOrNull;
    final status = strip != null ? state.stripStates[strip] : null;

    Color borderColor = const Color(0xFFE5DDD0);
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
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      alignment: Alignment.center,
      child: Text(
        symbol,
        style: AppTypography.tileOperator.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildNumberTray(PuzzleState state) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingMd,
        vertical: 4,
      ),
      padding: const EdgeInsets.all(AppDimensions.spacingSm),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Number Tray',
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                state.selectedPos != null
                    ? 'Tap tile to place'
                    : 'Select a blank cell first',
                style: AppTypography.caption.copyWith(
                  color: state.selectedPos != null
                      ? AppColors.primaryTeal
                      : AppColors.textMuted,
                  fontWeight: state.selectedPos != null
                      ? FontWeight.w700
                      : FontWeight.normal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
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

    return Material(
      color: Colors.transparent,
      child: InkWell(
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
        borderRadius: BorderRadius.circular(12),
        child: Opacity(
          opacity: isAvailable ? 1.0 : 0.28,
          child: Container(
            width: AppDimensions.defaultTrayChipSize,
            height: AppDimensions.defaultTrayChipSize,
            decoration: BoxDecoration(
              color: isAvailable ? AppColors.surface : AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isAvailable
                    ? AppColors.primaryTeal.withAlpha(160)
                    : AppColors.border,
                width: 1.5,
              ),
              boxShadow: isAvailable
                  ? [
                      BoxShadow(
                        color: Colors.black.withAlpha(6),
                        blurRadius: 3,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              '${tile.value}',
              style: AppTypography.tileNumber.copyWith(
                color: isAvailable
                    ? AppColors.primaryTeal
                    : AppColors.textMuted,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControlBar(PuzzleState state) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingLg,
        vertical: AppDimensions.spacingSm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // Undo
          _buildActionCircle(
            key: const Key('puzzle_undo_button'),
            icon: Icons.undo_rounded,
            label: 'Undo',
            isEnabled: state.canUndo,
            isProminent: false,
            onPressed: () => _controller?.undo(),
          ),

          // Hint
          _buildActionCircle(
            key: const Key('puzzle_hint_button'),
            icon: Icons.lightbulb_outline_rounded,
            label: 'Hint',
            isEnabled: true,
            isProminent: false,
            badgeNumber: state.starsEarned > 1
                ? '${state.starsEarned - 1} left'
                : null,
            onPressed: () {
              final ok = _controller?.useHint() ?? false;
              if (ok) {
                _showNotice('Hint applied! (-1 Star)');
              } else {
                _showNotice('All blank cells are already filled!');
              }
            },
          ),

          // Check (prominent teal action)
          _buildActionCircle(
            key: const Key('puzzle_check_button'),
            icon: Icons.check_rounded,
            label: 'Check',
            isEnabled: true,
            isProminent: true,
            onPressed: () {
              final correctCount = state.stripStates.values
                  .where((s) => s == StripState.correct)
                  .length;
              final wrongCount = state.stripStates.values
                  .where((s) => s == StripState.wrong)
                  .length;
              final total = state.level.strips.length;
              if (wrongCount > 0) {
                _showNotice('$wrongCount equation(s) incorrect. Keep trying!');
              } else if (correctCount == total) {
                _showNotice('All equations correct! Great job!');
              } else {
                _showNotice('$correctCount of $total equations completed.');
              }
            },
          ),

          // Restart
          _buildActionCircle(
            key: const Key('puzzle_restart_button'),
            icon: Icons.refresh_rounded,
            label: 'Restart',
            isEnabled: true,
            isProminent: false,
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

  Widget _buildActionCircle({
    required Key key,
    required IconData icon,
    required String label,
    required bool isEnabled,
    required bool isProminent,
    String? badgeNumber,
    required VoidCallback onPressed,
  }) {
    final bgColor = isProminent ? AppColors.primaryTeal : AppColors.surface;
    final iconColor = isProminent
        ? Colors.white
        : (isEnabled ? AppColors.textPrimary : AppColors.lockedGrey);
    final borderColor = isProminent
        ? AppColors.primaryTeal
        : (isEnabled ? AppColors.border : AppColors.border.withAlpha(100));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                key: key,
                onTap: isEnabled ? onPressed : null,
                borderRadius: BorderRadius.circular(25),
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: bgColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: borderColor, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: isProminent
                            ? AppColors.primaryTeal.withAlpha(60)
                            : Colors.black.withAlpha(8),
                        blurRadius: isProminent ? 8 : 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 24, color: iconColor),
                ),
              ),
            ),
            if (badgeNumber != null)
              Positioned(
                top: -4,
                right: -6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentGold,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badgeNumber,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontWeight: isProminent ? FontWeight.w700 : FontWeight.w600,
            color: isProminent
                ? AppColors.primaryTeal
                : AppColors.textSecondary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
