import '../models/cell_type.dart';
import '../models/level.dart';
import '../models/strip.dart';

/// Validation status of an equation strip.
enum StripState {
  /// At least one number cell in the strip is empty/unfilled.
  incomplete,

  /// All 3 number cells are filled and form a true arithmetic equation.
  correct,

  /// All 3 number cells are filled but do not form a true arithmetic equation.
  wrong,
}

/// Normalizes user-facing or alternative operator glyphs into canonical internal tokens:
/// `'+'`, `'-'`, `'x'`, `'/'`.
///
/// Returns null if the operator is unrecognized.
String? normalizeOperator(String op) {
  final trimmed = op.trim();
  switch (trimmed) {
    case '+':
      return '+';
    case '-':
    case '−':
      return '-';
    case 'x':
    case 'X':
    case '*':
    case '×':
      return 'x';
    case '/':
    case '÷':
      return '/';
    default:
      return null;
  }
}

/// Evaluates a single arithmetic equation strip: `a op b = c`.
///
/// Rules:
/// - Addition (+): `a + b == c`
/// - Subtraction (-): `a - b == c`
/// - Multiplication (x): `a * b == c`
/// - Division (/): `b != 0 && a % b == 0 && a ~/ b == c` (division must be exact, no remainders, non-zero divisor).
///
/// Unknown operators or invalid arithmetic operations return false.
bool evalStrip(int a, String op, int b, int c) {
  final canonicalOp = normalizeOperator(op);
  if (canonicalOp == null) return false;

  switch (canonicalOp) {
    case '+':
      return a + b == c;
    case '-':
      return a - b == c;
    case 'x':
      return a * b == c;
    case '/':
      if (b == 0) return false; // Division by zero is prohibited
      if (a % b != 0) return false; // Division must be exact (no remainders)
      return a ~/ b == c;
    default:
      return false;
  }
}

/// Determines the validation state of an equation [strip] in the given [level].
///
/// Returns:
/// - [StripState.incomplete] if any of the 3 number cells (a, b, c) is currently empty (null).
/// - [StripState.correct] if all 3 number cells are filled and `a op b = c` is mathematically true.
/// - [StripState.wrong] if all 3 number cells are filled and the equation is false, or if cell roles are structurally invalid.
StripState stripState(Level level, Strip strip) {
  // Validate strip structure in the level grid
  final cellA = level.cellAt(strip.cells[0]);
  final cellOp = level.cellAt(strip.cells[1]);
  final cellB = level.cellAt(strip.cells[2]);
  final cellEq = level.cellAt(strip.cells[3]);
  final cellC = level.cellAt(strip.cells[4]);

  if (cellA == null ||
      cellOp == null ||
      cellB == null ||
      cellEq == null ||
      cellC == null) {
    return StripState.wrong;
  }

  // Ensure cell types match the required equation structure
  if (cellA.type != CellType.number ||
      cellOp.type != CellType.op ||
      cellB.type != CellType.number ||
      cellEq.type != CellType.equals ||
      cellC.type != CellType.number) {
    return StripState.wrong;
  }

  final a = cellA.shown;
  final b = cellB.shown;
  final c = cellC.shown;

  // If any number is not yet placed, strip is incomplete
  if (a == null || b == null || c == null) {
    return StripState.incomplete;
  }

  final isTrue = evalStrip(a, cellOp.op, b, c);
  return isTrue ? StripState.correct : StripState.wrong;
}

/// Evaluates whether the [level] is won.
///
/// A puzzle is won if and only if:
/// 1. The level contains at least one strip (`level.strips.isNotEmpty`).
/// 2. Every strip evaluates to [StripState.correct].
bool isWon(Level level) {
  if (level.strips.isEmpty) return false;
  return level.strips.every((s) => stripState(level, s) == StripState.correct);
}
