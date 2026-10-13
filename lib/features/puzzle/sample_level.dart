import '../../domain/domain.dart';

/// Provides the verified Phase 1/Phase 3 sample puzzle level.
///
/// Mathematical verification:
/// - Horizontal Strip: 2 × [14] = 28
///   2 * 14 = 28 (Valid)
/// - Vertical Strip: [14] + 18 = 32
///   14 + 18 = 32 (Valid)
/// - Shared cell at Pos(1, 2) has target value 14 in both equations.
/// - Tray contains the solution tile 14 and decoys [7, 21, 5].
Level createSamplePuzzleLevel({
  DifficultyTier difficulty = DifficultyTier.easy,
  int levelNumber = 1,
}) {
  const rows = 6;
  const cols = 5;

  final grid = List.generate(
    rows,
    (_) => List.generate(cols, (_) => Cell.empty()),
  );

  // Horizontal strip at row 1: 2 × [14] = 28
  grid[1][0] = Cell.number(value: 2);
  grid[1][1] = Cell.op('x');
  grid[1][2] = Cell.number(
    value: 14,
    isBlank: true,
  ); // Shared intersecting cell
  grid[1][3] = Cell.equals();
  grid[1][4] = Cell.number(value: 28);

  // Vertical strip at col 2: [14] + 18 = 32
  grid[2][2] = Cell.op('+');
  grid[3][2] = Cell.number(value: 18);
  grid[4][2] = Cell.equals();
  grid[5][2] = Cell.number(value: 32);

  final hStrip = Strip([
    const Pos(1, 0),
    const Pos(1, 1),
    const Pos(1, 2),
    const Pos(1, 3),
    const Pos(1, 4),
  ]);

  final vStrip = Strip([
    const Pos(1, 2),
    const Pos(2, 2),
    const Pos(3, 2),
    const Pos(4, 2),
    const Pos(5, 2),
  ]);

  return Level(
    id: levelNumber,
    difficulty: difficulty.displayName,
    rows: rows,
    cols: cols,
    grid: grid,
    strips: [hStrip, vStrip],
    tray: [14, 7, 21, 5],
  );
}
