import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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

/// Data payload carried during drag-and-drop operations.
@immutable
class DraggedTileData {
  final TrayTile tile;
  final Pos? sourcePos; // null if from tray; non-null if dragging an existing placed tile from the board

  const DraggedTileData({
    required this.tile,
    this.sourcePos,
  });

  bool get isFromBoard => sourcePos != null;
  bool get isFromTray => sourcePos == null;
}

class _PuzzleScreenState extends State<PuzzleScreen> {
  PuzzleController? _controller;
  bool _isLoading = true;
  bool _hasNavigatedToVictory = false;
  DraggedTileData? _draggedTile;
  Pos? _hoveredCellPos;
  bool _isHoveringTray = false;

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

      final hasNext = widget.customLevel != null
          ? false
          : (widget.levelNumber < widget.difficulty.totalLevels);

      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final result = await Navigator.of(context).push<dynamic>(
          MaterialPageRoute<dynamic>(
            builder: (context) => VictoryScreen(
              difficulty: widget.difficulty,
              levelNumber: widget.levelNumber,
              rewardResult: reward,
              hasNextLevel: hasNext,
            ),
          ),
        );

        if (!mounted) return;
        _hasNavigatedToVictory = false;

        if (result == 'next_level') {
          final nextLevel = widget.levelNumber + 1;
          if (nextLevel <= widget.difficulty.totalLevels) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => PuzzleScreen(
                  difficulty: widget.difficulty,
                  levelNumber: nextLevel,
                ),
              ),
            );
          }
        }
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
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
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
                                Text(
                                  '— Tap blank, then select tile below.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textPrimary,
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

                // Crossword Board with Dynamic Responsive Cell Sizing (No scrolling)
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spacingSm,
                        vertical: 4,
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = state.level.cols;
                          final rows = state.level.rows;
                          final cellGap = (constraints.maxWidth < 380 || cols > 7 || rows > 7) ? 4.0 : 6.0;
                          final boardPadding = (constraints.maxWidth < 380 || cols > 7 || rows > 7) ? 10.0 : AppDimensions.spacingMd;

                          // Account for boardPadding, container borders (1.5 * 2 = 3px), and 4px safety buffer
                          const containerBorderWidth = 4.0;
                          final availWidth = constraints.maxWidth - (boardPadding * 2) - containerBorderWidth;
                          final availHeight = constraints.maxHeight - (boardPadding * 2) - containerBorderWidth;

                          final maxCellW = (availWidth - ((cols - 1) * cellGap)) / cols;
                          final maxCellH = (availHeight - ((rows - 1) * cellGap)) / rows;

                          final computedSize = (maxCellW < maxCellH ? maxCellW : maxCellH).floorToDouble();
                          final cellSize = computedSize.clamp(20.0, AppDimensions.defaultCellSize);

                          return _buildBoard(
                            state,
                            cellSize: cellSize,
                            cellGap: cellGap,
                            boardPadding: boardPadding,
                          );
                        },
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

  Widget _buildBoard(
    PuzzleState state, {
    double cellSize = AppDimensions.defaultCellSize,
    double cellGap = 6.0,
    double boardPadding = AppDimensions.spacingMd,
  }) {
    final level = state.level;

    return Container(
      padding: EdgeInsets.all(boardPadding),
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
            padding: EdgeInsets.only(bottom: r < level.rows - 1 ? cellGap : 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(level.cols, (c) {
                return Padding(
                  padding: EdgeInsets.only(right: c < level.cols - 1 ? cellGap : 0),
                  child: _buildGridCell(state, Pos(r, c), cellSize: cellSize),
                );
              }),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildGridCell(
    PuzzleState state,
    Pos pos, {
    double cellSize = AppDimensions.defaultCellSize,
  }) {
    final cell = state.level.cellAt(pos);
    if (cell == null || cell.type == CellType.empty) {
      return SizedBox(
        width: cellSize,
        height: cellSize,
      );
    }

    switch (cell.type) {
      case CellType.empty:
        return SizedBox(
          width: cellSize,
          height: cellSize,
        );
      case CellType.number:
        return _buildNumberCell(state, pos, cell, cellSize: cellSize);
      case CellType.op:
        return _buildOperatorCell(state, pos, cell.op, cellSize: cellSize);
      case CellType.equals:
        return _buildOperatorCell(state, pos, '=', cellSize: cellSize);
    }
  }

  Widget _buildDragFeedback(int value) {
    return Material(
      color: Colors.transparent,
      child: Transform.scale(
        scale: 1.15,
        child: Container(
          width: AppDimensions.defaultCellSize,
          height: AppDimensions.defaultCellSize,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.primaryTeal, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(50),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: AppColors.primaryTeal.withAlpha(40),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            '$value',
            style: AppTypography.tileNumber.copyWith(
              color: AppColors.primaryTeal,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNumberCell(
    PuzzleState state,
    Pos pos,
    Cell cell, {
    double cellSize = AppDimensions.defaultCellSize,
  }) {
    final scale = (cellSize / AppDimensions.defaultCellSize).clamp(0.4, 1.0);
    final borderRadius = (12.0 * scale).clamp(6.0, 12.0);
    final numberFontSize = (20.0 * scale).clamp(11.0, 20.0);

    if (!cell.isBlank) {
      // Fixed Number Cell: rejects drop targets and displays clue
      return DragTarget<DraggedTileData>(
        key: Key('cell_${pos.r}_${pos.c}'),
        onWillAcceptWithDetails: (_) => false,
        builder: (context, candidateData, rejectedData) {
          return Semantics(
            label: 'Fixed clue ${cell.value} at row ${pos.r + 1}, column ${pos.c + 1}',
            child: Container(
              width: cellSize,
              height: cellSize,
              decoration: BoxDecoration(
                color: AppColors.tileFixed,
                borderRadius: BorderRadius.circular(borderRadius),
                border: Border.all(color: const Color(0xFFEADFC9), width: (1.5 * scale).clamp(1.0, 1.5)),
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
                  fontSize: numberFontSize,
                ),
              ),
            ),
          );
        },
      );
    }

    // Blank Cell Logic
    final isSelected = state.selectedPos == pos;
    final isFilled = cell.placed != null;

    if (!isFilled) {
      // Empty Blank Cell: Valid drop target
      final isDraggedSource = _draggedTile?.sourcePos == pos;
      final isDragActive = _draggedTile != null;
      final isHovered = _hoveredCellPos == pos;

      Color borderColor;
      double borderWidth;
      Color fillColor;

      if (isHovered) {
        borderColor = AppColors.accentGold;
        borderWidth = 3.0 * scale;
        fillColor = AppColors.tileSelected;
      } else if (isDragActive && !isDraggedSource) {
        // Highlight valid empty puzzle cells when dragging begins
        borderColor = AppColors.accentGold.withAlpha(200);
        borderWidth = 2.0 * scale;
        fillColor = AppColors.tileBlankMint;
      } else if (isSelected) {
        borderColor = AppColors.accentGold;
        borderWidth = 2.5 * scale;
        fillColor = AppColors.tileSelected;
      } else {
        borderColor = const Color(0xFFBCE3DC);
        borderWidth = 1.5 * scale;
        fillColor = AppColors.tileBlankMint;
      }

      return DragTarget<DraggedTileData>(
        key: Key('cell_${pos.r}_${pos.c}'),
        onWillAcceptWithDetails: (details) {
          return details.data.sourcePos != pos;
        },
        onAcceptWithDetails: (details) {
          setState(() {
            _hoveredCellPos = null;
            _draggedTile = null;
          });
          if (details.data.isFromTray) {
            _controller?.placeTileAt(details.data.tile, pos);
          } else if (details.data.sourcePos != null) {
            _controller?.movePlacedTile(details.data.sourcePos!, pos);
          }
        },
        onMove: (details) {
          if (_hoveredCellPos != pos) {
            setState(() => _hoveredCellPos = pos);
          }
        },
        onLeave: (data) {
          if (_hoveredCellPos == pos) {
            setState(() => _hoveredCellPos = null);
          }
        },
        builder: (context, candidateData, rejectedData) {
          return Semantics(
            label: 'Empty puzzle cell at row ${pos.r + 1}, column ${pos.c + 1}',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _controller?.selectCell(pos),
                borderRadius: BorderRadius.circular(borderRadius),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: cellSize,
                  height: cellSize,
                  decoration: BoxDecoration(
                    color: fillColor,
                    borderRadius: BorderRadius.circular(borderRadius),
                    border: Border.all(color: borderColor, width: borderWidth),
                    boxShadow: [
                      if (isHovered || isSelected)
                        BoxShadow(
                          color: AppColors.accentGold.withAlpha(isHovered ? 120 : 60),
                          blurRadius: isHovered ? 10 : 8,
                          offset: const Offset(0, 2),
                        )
                      else if (isDragActive && !isDraggedSource)
                        BoxShadow(
                          color: AppColors.accentGold.withAlpha(45),
                          blurRadius: 6,
                          offset: const Offset(0, 1),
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
                    '?',
                    style: TextStyle(
                      fontSize: numberFontSize,
                      fontWeight: FontWeight.w800,
                      color: isHovered ? AppColors.accentGold : AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    // Filled Blank Cell: Cannot be overwritten, but can be dragged to another cell or tray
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
      borderWidth = 2.5 * scale;
      fillColor = AppColors.tileSelected;
    } else if (allCorrect) {
      borderColor = AppColors.correctGreen;
      borderWidth = 2.0 * scale;
      fillColor = AppColors.tilePlaced;
    } else if (anyWrong) {
      borderColor = AppColors.wrongRed;
      borderWidth = 2.0 * scale;
      fillColor = const Color(0xFFFFEBEE);
    } else {
      borderColor = AppColors.primaryTeal;
      borderWidth = 2.0 * scale;
      fillColor = AppColors.softMint;
    }

    final placedTileInstance = state.tileAt(pos) ??
        TrayTile(
          id: 'placed_${pos.r}_${pos.c}',
          value: cell.placed!,
          isPlaced: true,
        );
    final dragData = DraggedTileData(tile: placedTileInstance, sourcePos: pos);

    final cellWidget = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _controller?.selectCell(pos),
        borderRadius: BorderRadius.circular(borderRadius),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: cellSize,
          height: cellSize,
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(borderRadius),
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
          child: TweenAnimationBuilder<double>(
            key: ValueKey('placed_${pos.r}_${pos.c}_${cell.placed}'),
            tween: Tween(begin: 0.82, end: 1.0),
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutBack,
            builder: (context, animScale, child) {
              return Transform.scale(
                scale: animScale,
                child: child,
              );
            },
            child: Text(
              '${cell.placed}',
              style: TextStyle(
                fontSize: numberFontSize,
                fontWeight: FontWeight.w800,
                color: anyWrong ? AppColors.wrongRed : AppColors.primaryTeal,
              ),
            ),
          ),
        ),
      ),
    );

    // Occupied cell rejects dropping another tile (preventing overwrites),
    // and supports dragging to move to another blank cell or return to tray.
    return DragTarget<DraggedTileData>(
      key: Key('cell_${pos.r}_${pos.c}'),
      onWillAcceptWithDetails: (_) => false,
      builder: (context, candidateData, rejectedData) {
        return Semantics(
          label: 'Cell row ${pos.r + 1} column ${pos.c + 1}, contains ${cell.placed}. Drag to move or tap to return',
          child: Draggable<DraggedTileData>(
            data: dragData,
            onDragStarted: () {
              HapticFeedback.selectionClick();
              setState(() => _draggedTile = dragData);
            },
            onDragEnd: (_) => setState(() {
              _draggedTile = null;
              _hoveredCellPos = null;
              _isHoveringTray = false;
            }),
            onDraggableCanceled: (_, _) => setState(() {
              _draggedTile = null;
              _hoveredCellPos = null;
              _isHoveringTray = false;
            }),
            feedback: _buildDragFeedback(cell.placed!),
            childWhenDragging: Opacity(
              opacity: 0.35,
              child: Container(
                width: cellSize,
                height: cellSize,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(borderRadius),
                  border: Border.all(color: AppColors.border, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Text('?', style: TextStyle(color: AppColors.textMuted, fontSize: numberFontSize)),
              ),
            ),
            child: cellWidget,
          ),
        );
      },
    );
  }

  Widget _buildOperatorCell(
    PuzzleState state,
    Pos pos,
    String symbol, {
    double cellSize = AppDimensions.defaultCellSize,
  }) {
    final scale = (cellSize / AppDimensions.defaultCellSize).clamp(0.4, 1.0);
    final borderRadius = (12.0 * scale).clamp(6.0, 12.0);
    final operatorFontSize = (20.0 * scale).clamp(11.0, 20.0);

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

    return DragTarget<DraggedTileData>(
      key: Key('cell_${pos.r}_${pos.c}'),
      onWillAcceptWithDetails: (_) => false,
      builder: (context, candidateData, rejectedData) {
        return Semantics(
          label: 'Operator $symbol at row ${pos.r + 1}, column ${pos.c + 1}',
          child: Container(
            width: cellSize,
            height: cellSize,
            decoration: BoxDecoration(
              color: AppColors.tileOperator,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(color: borderColor, width: (1.2 * scale).clamp(0.8, 1.2)),
            ),
            alignment: Alignment.center,
            child: Text(
              symbol,
              style: AppTypography.tileOperator.copyWith(
                fontSize: operatorFontSize,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNumberTray(PuzzleState state) {
    final isHoveredTray = _isHoveringTray && _draggedTile?.isFromBoard == true;

    return DragTarget<DraggedTileData>(
      key: const Key('number_tray'),
      onWillAcceptWithDetails: (details) => details.data.isFromBoard,
      onAcceptWithDetails: (details) {
        if (details.data.sourcePos != null) {
          _controller?.returnTileAt(details.data.sourcePos!);
        }
        setState(() {
          _draggedTile = null;
          _hoveredCellPos = null;
          _isHoveringTray = false;
        });
      },
      onMove: (_) {
        if (!_isHoveringTray) setState(() => _isHoveringTray = true);
      },
      onLeave: (_) {
        if (_isHoveringTray) setState(() => _isHoveringTray = false);
      },
      builder: (context, candidateData, rejectedData) {
        String trayStatusText;
        if (_draggedTile != null) {
          if (_draggedTile!.isFromBoard) {
            trayStatusText = isHoveredTray
                ? 'Drop to return to tray!'
                : 'Drop on tray to return';
          } else {
            trayStatusText = 'Drop on any highlighted cell';
          }
        } else if (state.selectedPos != null) {
          trayStatusText = 'Tap tile or drag to place';
        } else {
          trayStatusText = 'Drag tile or tap blank cell first';
        }

        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingMd,
            vertical: 4,
          ),
          padding: const EdgeInsets.all(AppDimensions.spacingSm),
          decoration: BoxDecoration(
            color: isHoveredTray ? AppColors.softMint : AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isHoveredTray ? AppColors.primaryTeal : AppColors.border,
              width: isHoveredTray ? 2.0 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: isHoveredTray
                    ? AppColors.primaryTeal.withAlpha(30)
                    : Colors.black.withAlpha(6),
                blurRadius: isHoveredTray ? 12 : 8,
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
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      trayStatusText,
                      textAlign: TextAlign.end,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(
                        color: (_draggedTile != null || state.selectedPos != null)
                            ? AppColors.primaryTeal
                            : AppColors.textMuted,
                        fontWeight: (_draggedTile != null || state.selectedPos != null)
                            ? FontWeight.w700
                            : FontWeight.normal,
                      ),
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
      },
    );
  }

  Widget _buildTrayTile(TrayTile tile, bool hasSelection) {
    final isAvailable = !tile.isPlaced;
    final dragData = DraggedTileData(tile: tile);

    final tileBox = Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('tray_tile_${tile.id}'),
        onTap: isAvailable
            ? () {
                if (hasSelection) {
                  _controller?.placeTile(tile);
                } else {
                  _showNotice(
                    'Please tap a blank cell on the board first, or drag this tile directly onto the cell.',
                  );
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

    if (!isAvailable) {
      return Semantics(
        label: 'Number tile ${tile.value}, placed',
        child: tileBox,
      );
    }

    return Semantics(
      label: 'Number tile ${tile.value}, available. Drag to move or tap to place',
      child: Draggable<DraggedTileData>(
        data: dragData,
        onDragStarted: () {
          HapticFeedback.selectionClick();
          setState(() => _draggedTile = dragData);
        },
        onDragEnd: (_) => setState(() {
          _draggedTile = null;
          _hoveredCellPos = null;
          _isHoveringTray = false;
        }),
        onDraggableCanceled: (_, _) => setState(() {
          _draggedTile = null;
          _hoveredCellPos = null;
          _isHoveringTray = false;
        }),
        feedback: _buildDragFeedback(tile.value),
        childWhenDragging: Opacity(
          opacity: 0.25,
          child: Container(
            width: AppDimensions.defaultTrayChipSize,
            height: AppDimensions.defaultTrayChipSize,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            alignment: Alignment.center,
            child: Text(
              '${tile.value}',
              style: AppTypography.tileNumber.copyWith(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ),
        ),
        child: tileBox,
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
