import 'package:flutter/foundation.dart';

import '../../data/persistence/progress_repository.dart';
import '../../domain/domain.dart';

/// Represents a distinct tile instance in the player's number tray.
///
/// Each tile instance has a unique [id] so duplicate numeric values
/// (e.g. multiple 14s) are tracked independently without collisions.
@immutable
class TrayTile {
  final String id;
  final int value;
  final bool isPlaced;

  const TrayTile({
    required this.id,
    required this.value,
    this.isPlaced = false,
  });

  TrayTile copyWith({bool? isPlaced}) {
    return TrayTile(id: id, value: value, isPlaced: isPlaced ?? this.isPlaced);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TrayTile && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'TrayTile(id: $id, value: $value, isPlaced: $isPlaced)';
}

/// Represents an undoable move action on the puzzle board.
@immutable
class PuzzleMove {
  final Pos pos;
  final TrayTile placedTile;
  final TrayTile? replacedTile;
  final Pos? fromPos;
  final bool isReturn;

  const PuzzleMove({
    required this.pos,
    required this.placedTile,
    this.replacedTile,
    this.fromPos,
    this.isReturn = false,
  });
}

/// Immutable snapshot of the current puzzle session.
@immutable
class PuzzleState {
  final Level level;
  final Pos? selectedPos;
  final List<TrayTile> trayTiles;
  final List<PuzzleMove> history;
  final Map<Strip, StripState> stripStates;
  final bool won;
  final int mistakesCount;
  final int hintsUsed;
  final Map<Pos, TrayTile> placedTiles;

  const PuzzleState({
    required this.level,
    required this.selectedPos,
    required this.trayTiles,
    required this.history,
    required this.stripStates,
    required this.won,
    this.mistakesCount = 0,
    this.hintsUsed = 0,
    this.placedTiles = const {},
  });

  bool get canUndo => history.isNotEmpty;

  /// Stars earned based on hints and mistakes upon completion.
  int get starsEarned => StarRatingRule.calculate(
    hintsUsed: hintsUsed,
    mistakesCount: mistakesCount,
  );

  /// Returns which tray tile instance is placed at [pos], if any.
  TrayTile? tileAt(Pos pos) => placedTiles[pos];
}

/// Controller managing playable puzzle state, tile placements,
/// undo stack, and real-time equation validation.
class PuzzleController extends ChangeNotifier {
  final Level _initialLevel;
  late Level _currentLevel;
  Pos? _selectedPos;
  late List<TrayTile> _trayTiles;
  final Map<Pos, TrayTile> _placedTiles = {};
  final List<PuzzleMove> _history = [];
  Map<Strip, StripState> _stripStates = {};
  bool _won = false;
  int _mistakesCount = 0;
  int _hintsUsed = 0;

  PuzzleController(Level level) : _initialLevel = level.clone() {
    _resetToInitial();
  }

  PuzzleState get state => PuzzleState(
    level: _currentLevel,
    selectedPos: _selectedPos,
    trayTiles: List.unmodifiable(_trayTiles),
    history: List.unmodifiable(_history),
    stripStates: Map.unmodifiable(_stripStates),
    won: _won,
    mistakesCount: _mistakesCount,
    hintsUsed: _hintsUsed,
    placedTiles: Map.unmodifiable(_placedTiles),
  );

  void _resetToInitial() {
    _currentLevel = _initialLevel.clone();
    _history.clear();
    _placedTiles.clear();
    _mistakesCount = 0;
    _hintsUsed = 0;

    // Map tray ints into distinct TrayTile instances with unique IDs
    _trayTiles = List.generate(
      _initialLevel.tray.length,
      (index) => TrayTile(
        id: 'tile_${index}_${_initialLevel.tray[index]}',
        value: _initialLevel.tray[index],
        isPlaced: false,
      ),
    );

    // Auto-select the first blank cell
    final blanks = _currentLevel.blankPositions;
    _selectedPos = blanks.isNotEmpty ? blanks.first : null;

    _recalculateValidation();
  }

  void _recalculateValidation() {
    final newStates = <Strip, StripState>{};
    for (final strip in _currentLevel.strips) {
      newStates[strip] = stripState(_currentLevel, strip);
    }
    _stripStates = newStates;
    _won = isWon(_currentLevel);
  }

  /// Sets the currently selected position explicitly (e.g. for testing or external selection).
  @visibleForTesting
  void setSelectedPos(Pos? pos) {
    _selectedPos = pos;
    notifyListeners();
  }

  /// Selects a cell at [pos] on the board.
  ///
  /// - Selecting non-blank cells is strictly ignored to prevent accidental placement.
  /// - If the blank cell already contains a placed tile, tapping it returns the tile to the tray
  ///   and leaves the cell selected.
  void selectCell(Pos pos) {
    final cell = _currentLevel.cellAt(pos);
    if (cell == null || cell.type != CellType.number || !cell.isBlank) {
      return;
    }

    if (cell.placed != null) {
      // Pick up placed number and return it to tray
      returnTileAt(pos);
      return;
    }

    _selectedPos = pos;
    notifyListeners();
  }

  /// Places [tile] directly into the empty blank cell at [targetPos].
  ///
  /// Returns `true` if placed successfully, or `false` if [targetPos] is not a valid
  /// empty blank cell or [tile] is already placed. Dropping onto occupied cells,
  /// fixed clues, operators, or equality signs is strictly rejected.
  bool placeTileAt(TrayTile tile, Pos targetPos) {
    if (tile.isPlaced) return false;

    final cell = _currentLevel.cellAt(targetPos);
    if (cell == null || cell.type != CellType.number || !cell.isBlank) {
      return false;
    }
    if (cell.placed != null) {
      return false;
    }

    cell.placed = tile.value;
    final tileIndex = _trayTiles.indexWhere((t) => t.id == tile.id);
    if (tileIndex != -1) {
      final updatedTile = tile.copyWith(isPlaced: true);
      _trayTiles[tileIndex] = updatedTile;
      _placedTiles[targetPos] = updatedTile;
    }

    _history.add(
      PuzzleMove(pos: targetPos, placedTile: tile),
    );

    _selectedPos = targetPos;
    _autoAdvanceSelection(afterPos: targetPos);
    _recalculateValidation();

    if (_stripStates.values.any((s) => s == StripState.wrong)) {
      _mistakesCount++;
    }

    notifyListeners();
    return true;
  }

  /// Moves an already placed tile from [fromPos] to an empty blank cell at [toPos].
  ///
  /// Returns `true` if successfully moved, or `false` if either position is invalid
  /// or [toPos] is already occupied.
  bool movePlacedTile(Pos fromPos, Pos toPos) {
    if (fromPos == toPos) return false;

    final fromCell = _currentLevel.cellAt(fromPos);
    if (fromCell == null || !fromCell.isBlank || fromCell.placed == null) {
      return false;
    }

    final toCell = _currentLevel.cellAt(toPos);
    if (toCell == null ||
        toCell.type != CellType.number ||
        !toCell.isBlank ||
        toCell.placed != null) {
      return false;
    }

    // Identify the tile instance at fromPos
    var tile = _placedTiles[fromPos];
    if (tile == null) {
      final idx = _trayTiles.indexWhere(
        (t) => t.isPlaced && t.value == fromCell.placed,
      );
      if (idx != -1) tile = _trayTiles[idx];
    }
    if (tile == null) return false;

    fromCell.placed = null;
    toCell.placed = tile.value;

    _placedTiles.remove(fromPos);
    _placedTiles[toPos] = tile;

    _history.add(
      PuzzleMove(pos: toPos, placedTile: tile, fromPos: fromPos),
    );

    _selectedPos = toPos;
    _recalculateValidation();

    if (_stripStates.values.any((s) => s == StripState.wrong)) {
      _mistakesCount++;
    }

    notifyListeners();
    return true;
  }

  /// Places [tile] into the currently selected blank cell.
  void placeTile(TrayTile tile) {
    if (tile.isPlaced) return;
    final pos = _selectedPos;
    if (pos == null) return;

    final cell = _currentLevel.cellAt(pos);
    if (cell == null || !cell.isBlank) return;

    // Check if the cell already has a tile placed (replacement scenario)
    TrayTile? replacedTile;
    if (cell.placed != null) {
      final replacedIndex = _trayTiles.indexWhere(
        (t) => t.isPlaced && t.value == cell.placed,
      );
      if (replacedIndex != -1) {
        replacedTile = _trayTiles[replacedIndex];
        _trayTiles[replacedIndex] = replacedTile.copyWith(isPlaced: false);
        _placedTiles.remove(pos);
      }
    }

    // Place the new tile
    cell.placed = tile.value;
    final tileIndex = _trayTiles.indexWhere((t) => t.id == tile.id);
    if (tileIndex != -1) {
      final updatedTile = tile.copyWith(isPlaced: true);
      _trayTiles[tileIndex] = updatedTile;
      _placedTiles[pos] = updatedTile;
    }

    _history.add(
      PuzzleMove(pos: pos, placedTile: tile, replacedTile: replacedTile),
    );

    // Auto-advance selection to the next available empty blank
    _autoAdvanceSelection(afterPos: pos);

    _recalculateValidation();

    // Check if move created an incorrect complete equation
    if (_stripStates.values.any((s) => s == StripState.wrong)) {
      _mistakesCount++;
    }

    notifyListeners();
  }

  /// Returns the placed number at [pos] back to the available tray.
  ///
  /// If [recordMove] is true, records this action in [history] so it can be undone.
  void returnTileAt(Pos pos, {bool recordMove = true}) {
    final cell = _currentLevel.cellAt(pos);
    if (cell == null || !cell.isBlank || cell.placed == null) return;

    // Find the tile instance
    var placedTile = _placedTiles[pos];
    if (placedTile == null) {
      final moveIndex = _history.lastIndexWhere((m) => m.pos == pos);
      if (moveIndex != -1) {
        placedTile = _history[moveIndex].placedTile;
      } else {
        final idx = _trayTiles.indexWhere(
          (t) => t.isPlaced && t.value == cell.placed,
        );
        if (idx != -1) placedTile = _trayTiles[idx];
      }
    }

    if (placedTile != null) {
      final tileIndex = _trayTiles.indexWhere((t) => t.id == placedTile!.id);
      if (tileIndex != -1) {
        _trayTiles[tileIndex] = _trayTiles[tileIndex].copyWith(isPlaced: false);
      }
      _placedTiles.remove(pos);

      if (recordMove) {
        _history.add(PuzzleMove(pos: pos, placedTile: placedTile, isReturn: true));
      }
    }

    cell.placed = null;
    _selectedPos = pos;

    _recalculateValidation();
    notifyListeners();
  }

  void _autoAdvanceSelection({required Pos afterPos}) {
    final blanks = _currentLevel.blankPositions;
    final emptyBlanks = blanks
        .where((p) => _currentLevel.cellAt(p)?.placed == null)
        .toList();

    if (emptyBlanks.isEmpty) {
      _selectedPos = null;
      return;
    }

    // Pick next empty blank after current pos, or wrap around
    final nextBlank = emptyBlanks.firstWhere(
      (p) => p.r > afterPos.r || (p.r == afterPos.r && p.c > afterPos.c),
      orElse: () => emptyBlanks.first,
    );
    _selectedPos = nextBlank;
  }

  /// Reverts the most recent move and restores the board and tray to their exact previous state.
  void undo() {
    if (_history.isEmpty) return;

    final lastMove = _history.removeLast();

    if (lastMove.isReturn) {
      // Undoing a return to tray: restore tile back to the cell
      final cell = _currentLevel.cellAt(lastMove.pos);
      if (cell != null && cell.isBlank) {
        cell.placed = lastMove.placedTile.value;
        final placedIdx = _trayTiles.indexWhere(
          (t) => t.id == lastMove.placedTile.id,
        );
        if (placedIdx != -1) {
          final restored = _trayTiles[placedIdx].copyWith(isPlaced: true);
          _trayTiles[placedIdx] = restored;
          _placedTiles[lastMove.pos] = restored;
        }
        _selectedPos = lastMove.pos;
      }
    } else if (lastMove.fromPos != null) {
      // Undoing a move between cells: move tile back to fromPos
      final currentCell = _currentLevel.cellAt(lastMove.pos);
      final fromCell = _currentLevel.cellAt(lastMove.fromPos!);
      if (currentCell != null && fromCell != null) {
        currentCell.placed = null;
        fromCell.placed = lastMove.placedTile.value;
        _placedTiles.remove(lastMove.pos);
        _placedTiles[lastMove.fromPos!] = lastMove.placedTile;
        _selectedPos = lastMove.fromPos;
      }
    } else {
      // Undoing a placement from tray:
      final cell = _currentLevel.cellAt(lastMove.pos);
      if (cell != null) {
        _placedTiles.remove(lastMove.pos);

        // Unplace the placed tile
        final placedIdx = _trayTiles.indexWhere(
          (t) => t.id == lastMove.placedTile.id,
        );
        if (placedIdx != -1) {
          _trayTiles[placedIdx] = _trayTiles[placedIdx].copyWith(isPlaced: false);
        }

        // Restore any replaced tile
        if (lastMove.replacedTile != null) {
          cell.placed = lastMove.replacedTile!.value;
          final replacedIdx = _trayTiles.indexWhere(
            (t) => t.id == lastMove.replacedTile!.id,
          );
          if (replacedIdx != -1) {
            final restored = _trayTiles[replacedIdx].copyWith(isPlaced: true);
            _trayTiles[replacedIdx] = restored;
            _placedTiles[lastMove.pos] = restored;
          }
        } else {
          cell.placed = null;
        }

        _selectedPos = lastMove.pos;
      }
    }

    _recalculateValidation();
    notifyListeners();
  }

  /// Restores all blanks to their initial empty state, restores the full tray,
  /// clears history, and resets win status.
  void restart() {
    _resetToInitial();
    notifyListeners();
  }

  /// Reveals and places the correct number tile into an unfilled or wrong blank cell.
  bool useHint() {
    if (state.won) return false;

    // Find first unfilled or incorrectly placed blank
    Pos? targetPos;
    for (final pos in _currentLevel.blankPositions) {
      final cell = _currentLevel.cellAt(pos);
      if (cell != null && (cell.placed == null || cell.placed != cell.value)) {
        targetPos = pos;
        break;
      }
    }

    if (targetPos == null) return false;

    final cell = _currentLevel.cellAt(targetPos)!;

    // If cell has a placed tile, return it first (without recording return move)
    if (cell.placed != null) {
      returnTileAt(targetPos, recordMove: false);
    }

    // Find matching available tile in tray
    final tileIndex = _trayTiles.indexWhere(
      (t) => !t.isPlaced && t.value == cell.value,
    );
    if (tileIndex == -1) return false;

    final tile = _trayTiles[tileIndex];
    _selectedPos = targetPos;
    placeTile(tile);

    _hintsUsed++;
    notifyListeners();
    return true;
  }

  /// Exports current in-progress state for local storage persistence.
  ActivePuzzleSession toActiveSession() {
    final placedMap = <Pos, int>{};
    for (var r = 0; r < _currentLevel.rows; r++) {
      for (var c = 0; c < _currentLevel.cols; c++) {
        final cell = _currentLevel.grid[r][c];
        if (cell.isBlank && cell.placed != null) {
          placedMap[Pos(r, c)] = cell.placed!;
        }
      }
    }

    final usedTiles = _trayTiles
        .where((t) => t.isPlaced)
        .map((t) => t.id)
        .toList();

    return ActivePuzzleSession(
      levelId: _currentLevel.id,
      difficulty: _currentLevel.difficulty,
      placedNumbers: placedMap,
      usedTileIds: usedTiles,
      selectedPos: _selectedPos,
      mistakesCount: _mistakesCount,
      hintsUsed: _hintsUsed,
    );
  }

  /// Restores an unfinished puzzle session safely.
  ///
  /// Validates coordinates and tiles before applying. If any restored move is invalid,
  /// it is safely discarded to protect board integrity.
  void restoreSession(ActivePuzzleSession session) {
    if (session.levelId != _initialLevel.id) return;

    _resetToInitial();
    _mistakesCount = session.mistakesCount;
    _hintsUsed = session.hintsUsed;

    for (final entry in session.placedNumbers.entries) {
      final pos = entry.key;
      final val = entry.value;

      final cell = _currentLevel.cellAt(pos);
      if (cell != null && cell.isBlank) {
        // Find an unplaced tray tile with this value
        final tileIndex = _trayTiles.indexWhere(
          (t) => !t.isPlaced && t.value == val,
        );

        if (tileIndex != -1) {
          final tile = _trayTiles[tileIndex];
          cell.placed = val;
          final placedTile = tile.copyWith(isPlaced: true);
          _trayTiles[tileIndex] = placedTile;
          _placedTiles[pos] = placedTile;
          _history.add(PuzzleMove(pos: pos, placedTile: placedTile));
        }
      }
    }

    if (session.selectedPos != null) {
      final cell = _currentLevel.cellAt(session.selectedPos!);
      if (cell != null && cell.isBlank && cell.placed == null) {
        _selectedPos = session.selectedPos;
      } else {
        _autoAdvanceSelection(afterPos: session.selectedPos ?? const Pos(0, 0));
      }
    }

    _recalculateValidation();
    notifyListeners();
  }
}
