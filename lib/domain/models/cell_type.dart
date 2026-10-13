/// Logical role of a cell on the crossword puzzle board.
enum CellType {
  /// Unused space outside equation strips (rendered transparent).
  empty,

  /// Number cell holding fixed or player-placed values.
  number,

  /// Operator cell holding arithmetic operations (+, -, x, /).
  op,

  /// Equals cell holding the '=' relationship.
  equals,
}
