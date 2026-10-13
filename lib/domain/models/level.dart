import 'cell.dart';
import 'cell_type.dart';
import 'pos.dart';
import 'strip.dart';

/// Represents a crossword arithmetic puzzle level board and tray.
class Level {
  final int id;
  final String difficulty;
  final int rows;
  final int cols;
  final List<List<Cell>> grid;
  final List<Strip> strips;
  final List<int> tray;

  Level({
    required this.id,
    required this.difficulty,
    required this.rows,
    required this.cols,
    required this.grid,
    required this.strips,
    required this.tray,
  }) {
    if (rows <= 0 || cols <= 0) {
      throw ArgumentError(
        'Grid dimensions must be positive (rows: $rows, cols: $cols).',
      );
    }
    if (grid.length != rows) {
      throw ArgumentError(
        'Grid row count (${grid.length}) must match rows ($rows).',
      );
    }
    for (var r = 0; r < rows; r++) {
      if (grid[r].length != cols) {
        throw ArgumentError(
          'Grid column count at row $r (${grid[r].length}) must match cols ($cols).',
        );
      }
    }
    // Validate strip coordinates and structure
    for (final strip in strips) {
      for (var i = 0; i < 5; i++) {
        final pos = strip.cells[i];
        if (pos.r < 0 || pos.r >= rows || pos.c < 0 || pos.c >= cols) {
          throw ArgumentError(
            'Strip cell at position $pos is out of grid bounds (rows: $rows, cols: $cols).',
          );
        }
      }
    }
  }

  /// Safe lookup for a cell at [pos]. Returns null if [pos] is out of bounds.
  Cell? cellAt(Pos pos) {
    if (pos.r < 0 || pos.r >= rows || pos.c < 0 || pos.c >= cols) {
      return null;
    }
    return grid[pos.r][pos.c];
  }

  /// Returns all positions where cells are marked as blank.
  List<Pos> get blankPositions {
    final blanks = <Pos>[];
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        if (grid[r][c].isBlank) {
          blanks.add(Pos(r, c));
        }
      }
    }
    return blanks;
  }

  /// Total count of blank cells that need to be filled.
  int get blankCount => blankPositions.length;

  /// Creates a deep clone of this level with independent cell copies,
  /// preserving placed values and tray items for immutable state tracking.
  Level clone() {
    final clonedGrid = List<List<Cell>>.generate(
      rows,
      (r) => List<Cell>.generate(cols, (c) => grid[r][c].copyWith()),
    );

    return Level(
      id: id,
      difficulty: difficulty,
      rows: rows,
      cols: cols,
      grid: clonedGrid,
      strips: strips, // Strip positions are immutable
      tray: List<int>.from(tray),
    );
  }

  /// Returns a normalized canonical string representation of this level
  /// for duplicate detection. Accounts for dimensions, cells, operators, blanks, strips, and tray.
  String get canonicalKey {
    final cellEntries = <String>[];
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final cell = grid[r][c];
        if (cell.type != CellType.empty) {
          cellEntries.add(
            '$r,$c:${cell.type.name}:${cell.op}:${cell.value}:${cell.isBlank}',
          );
        }
      }
    }
    final stripEntries = strips.map((s) {
      return s.cells.map((p) => '${p.r},${p.c}').join('->');
    }).toList()..sort();

    final sortedTray = List<int>.from(tray)..sort();

    return '${rows}x$cols|${cellEntries.join(';')}|${stripEntries.join(';')}|${sortedTray.join(',')}';
  }
}
