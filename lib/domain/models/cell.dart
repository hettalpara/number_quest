import 'cell_type.dart';

/// Represents a single cell in the crossword arithmetic puzzle grid.
class Cell {
  final CellType type;

  /// Arithmetic operator symbol (+, -, x, /) when [type] == [CellType.op].
  final String op;

  /// Target / solved value when [type] == [CellType.number].
  final int value;

  /// True if this cell starts blank and requires player input from the tray.
  final bool isBlank;

  /// Current number placed by the player into a blank cell.
  int? placed;

  Cell({
    required this.type,
    this.op = '',
    this.value = 0,
    this.isBlank = false,
    this.placed,
  });

  /// Factory for an unused grid cell.
  factory Cell.empty() => Cell(type: CellType.empty);

  /// Factory for a fixed or blank number cell.
  factory Cell.number({
    required int value,
    bool isBlank = false,
    int? placed,
  }) => Cell(
    type: CellType.number,
    value: value,
    isBlank: isBlank,
    placed: placed,
  );

  /// Factory for an operator cell (+, -, x, /).
  factory Cell.op(String operatorSymbol) =>
      Cell(type: CellType.op, op: operatorSymbol);

  /// Factory for an equals sign cell (=).
  factory Cell.equals() => Cell(type: CellType.equals);

  /// Currently visible value on the board.
  ///
  /// For fixed number cells, returns the fixed [value].
  /// For blank cells, returns [placed] (or null if currently empty).
  /// For non-number cells, returns null.
  int? get shown {
    if (type != CellType.number) return null;
    return isBlank ? placed : value;
  }

  /// Creates a copy of this cell with updated fields.
  Cell copyWith({
    CellType? type,
    String? op,
    int? value,
    bool? isBlank,
    int? placed,
    bool clearPlaced = false,
  }) {
    return Cell(
      type: type ?? this.type,
      op: op ?? this.op,
      value: value ?? this.value,
      isBlank: isBlank ?? this.isBlank,
      placed: clearPlaced ? null : (placed ?? this.placed),
    );
  }

  @override
  String toString() {
    switch (type) {
      case CellType.empty:
        return 'Cell.empty';
      case CellType.number:
        return isBlank
            ? 'Cell.blank(target: $value, placed: $placed)'
            : 'Cell.fixed($value)';
      case CellType.op:
        return 'Cell.op($op)';
      case CellType.equals:
        return 'Cell.equals';
    }
  }
}
