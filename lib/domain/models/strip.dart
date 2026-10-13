import 'pos.dart';

/// A 5-cell arithmetic equation strip running horizontally or vertically:
/// `[a, op, b, =, c]`
class Strip {
  /// The 5 ordered positions of this equation strip:
  /// Index 0: First operand number (a)
  /// Index 1: Operator symbol (op)
  /// Index 2: Second operand number (b)
  /// Index 3: Equals symbol (=)
  /// Index 4: Result number (c)
  final List<Pos> cells;

  Strip(List<Pos> positions) : cells = List.unmodifiable(positions) {
    if (cells.length != 5) {
      throw ArgumentError.value(
        cells.length,
        'positions',
        'An equation strip must contain exactly 5 cells: [a, op, b, =, c].',
      );
    }
  }

  Pos get aPos => cells[0];
  Pos get opPos => cells[1];
  Pos get bPos => cells[2];
  Pos get eqPos => cells[3];
  Pos get cPos => cells[4];

  /// Positions of the 3 number cells (a, b, c) that may be shared or blank.
  List<Pos> get numberPositions => [cells[0], cells[2], cells[4]];

  /// True if all 5 cells are on the same row.
  bool get isHorizontal =>
      cells[0].r == cells[1].r &&
      cells[1].r == cells[2].r &&
      cells[2].r == cells[3].r &&
      cells[3].r == cells[4].r;

  /// True if all 5 cells are in the same column.
  bool get isVertical =>
      cells[0].c == cells[1].c &&
      cells[1].c == cells[2].c &&
      cells[2].c == cells[3].c &&
      cells[3].c == cells[4].c;

  /// Checks if this strip shares any cell position with [other].
  bool sharesCellWith(Strip other) {
    final otherSet = other.cells.toSet();
    return cells.any(otherSet.contains);
  }

  /// Finds all shared positions intersecting with [other].
  List<Pos> sharedPositionsWith(Strip other) {
    final otherSet = other.cells.toSet();
    return cells.where(otherSet.contains).toList();
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Strip &&
          runtimeType == other.runtimeType &&
          cells.length == other.cells.length &&
          Iterable.generate(
            5,
            (i) => cells[i] == other.cells[i],
          ).every((b) => b);

  @override
  int get hashCode => Object.hashAll(cells);

  @override
  String toString() =>
      'Strip([${cells.map((p) => '(${p.r},${p.c})').join(', ')}])';
}
