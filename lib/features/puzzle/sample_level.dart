import '../../domain/domain.dart';

/// Provides verified sample puzzle levels for each difficulty tier.
Level createSamplePuzzleLevel({
  DifficultyTier difficulty = DifficultyTier.easy,
  int levelNumber = 1,
}) {
  switch (difficulty) {
    case DifficultyTier.easy:
      return _createEasySampleLevel(levelNumber);
    case DifficultyTier.medium:
      return _createMediumSampleLevel(levelNumber);
    case DifficultyTier.hard:
      return _createHardSampleLevel(levelNumber);
  }
}

/// Verified Phase 1/Phase 3 sample puzzle level for Easy tier.
///
/// Mathematical verification:
/// - Horizontal Strip: 2 × [14] = 28
///   2 * 14 = 28 (Valid)
/// - Vertical Strip: [14] + 18 = 32
///   14 + 18 = 32 (Valid)
/// - Shared cell at Pos(1, 2) has target value 14 in both equations.
/// - Tray contains the solution tile 14 and decoys [7, 21, 5].
Level _createEasySampleLevel(int levelNumber) {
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
    difficulty: DifficultyTier.easy.displayName,
    rows: rows,
    cols: cols,
    grid: grid,
    strips: [hStrip, vStrip],
    tray: [14, 7, 21, 5],
  );
}

/// Verified sample puzzle level for Medium tier (4 connected strips in a window layout).
Level _createMediumSampleLevel(int levelNumber) {
  const rows = 5;
  const cols = 5;

  final grid = List.generate(
    rows,
    (_) => List.generate(cols, (_) => Cell.empty()),
  );

  // H1: [6] + 4 = 10 (row 0, cols 0..4)
  grid[0][0] = Cell.number(value: 6, isBlank: true);
  grid[0][1] = Cell.op('+');
  grid[0][2] = Cell.number(value: 4);
  grid[0][3] = Cell.equals();
  grid[0][4] = Cell.number(value: 10);

  // H2: 3 + [5] = 8 (row 4, cols 0..4)
  grid[4][0] = Cell.number(value: 3);
  grid[4][1] = Cell.op('+');
  grid[4][2] = Cell.number(value: 5, isBlank: true);
  grid[4][3] = Cell.equals();
  grid[4][4] = Cell.number(value: 8);

  // V1: [6] - 3 = 3 (col 0, rows 0..4)
  grid[1][0] = Cell.op('-');
  grid[2][0] = Cell.number(value: 3);
  grid[3][0] = Cell.equals();

  // V2: 10 - 2 = 8 (col 4, rows 0..4)
  grid[1][4] = Cell.op('-');
  grid[2][4] = Cell.number(value: 2, isBlank: true);
  grid[3][4] = Cell.equals();

  final strips = [
    Strip([const Pos(0, 0), const Pos(0, 1), const Pos(0, 2), const Pos(0, 3), const Pos(0, 4)]),
    Strip([const Pos(4, 0), const Pos(4, 1), const Pos(4, 2), const Pos(4, 3), const Pos(4, 4)]),
    Strip([const Pos(0, 0), const Pos(1, 0), const Pos(2, 0), const Pos(3, 0), const Pos(4, 0)]),
    Strip([const Pos(0, 4), const Pos(1, 4), const Pos(2, 4), const Pos(3, 4), const Pos(4, 4)]),
  ];

  return Level(
    id: levelNumber,
    difficulty: DifficultyTier.medium.displayName,
    rows: rows,
    cols: cols,
    grid: grid,
    strips: strips,
    tray: [6, 5, 2, 9, 12],
  );
}

/// Verified interconnected Hard sample puzzle level (6 connected strips).
///
/// Mathematical verification:
/// 1. (1,0) [10] + (1,2) 9 = (1,4) [19]  (10 + 9 = 19)
/// 2. (3,2) [2] + (3,4) [1] = (3,6) 3    (2 + 1 = 3)
/// 3. (5,0) 7 + (5,2) [11] = (5,4) [18]  (7 + 11 = 18)
/// 4. (1,0) [10] - (3,0) 3 = (5,0) 7     (10 - 3 = 7)
/// 5. (1,2) 9 + (3,2) [2] = (5,2) [11]   (9 + 2 = 11)
/// 6. (1,4) [19] - (3,4) [1] = (5,4) [18](19 - 1 = 18)
Level _createHardSampleLevel(int levelNumber) {
  const rows = 7;
  const cols = 7;

  final grid = List.generate(
    rows,
    (_) => List.generate(cols, (_) => Cell.empty()),
  );

  // Numbers & blanks
  grid[1][0] = Cell.number(value: 10, isBlank: true);
  grid[1][1] = Cell.op('+');
  grid[1][2] = Cell.number(value: 9);
  grid[1][3] = Cell.equals();
  grid[1][4] = Cell.number(value: 19, isBlank: true);

  grid[2][0] = Cell.op('-');
  grid[2][2] = Cell.op('+');
  grid[2][4] = Cell.op('-');

  grid[3][0] = Cell.number(value: 3);
  grid[3][2] = Cell.number(value: 2, isBlank: true);
  grid[3][3] = Cell.op('+');
  grid[3][4] = Cell.number(value: 1, isBlank: true);
  grid[3][5] = Cell.equals();
  grid[3][6] = Cell.number(value: 3);

  grid[4][0] = Cell.equals();
  grid[4][2] = Cell.equals();
  grid[4][4] = Cell.equals();

  grid[5][0] = Cell.number(value: 7);
  grid[5][1] = Cell.op('+');
  grid[5][2] = Cell.number(value: 11, isBlank: true);
  grid[5][3] = Cell.equals();
  grid[5][4] = Cell.number(value: 18, isBlank: true);

  final strips = [
    Strip([const Pos(1, 0), const Pos(1, 1), const Pos(1, 2), const Pos(1, 3), const Pos(1, 4)]),
    Strip([const Pos(3, 2), const Pos(3, 3), const Pos(3, 4), const Pos(3, 5), const Pos(3, 6)]),
    Strip([const Pos(5, 0), const Pos(5, 1), const Pos(5, 2), const Pos(5, 3), const Pos(5, 4)]),
    Strip([const Pos(1, 0), const Pos(2, 0), const Pos(3, 0), const Pos(4, 0), const Pos(5, 0)]),
    Strip([const Pos(1, 2), const Pos(2, 2), const Pos(3, 2), const Pos(4, 2), const Pos(5, 2)]),
    Strip([const Pos(1, 4), const Pos(2, 4), const Pos(3, 4), const Pos(4, 4), const Pos(5, 4)]),
  ];

  return Level(
    id: levelNumber,
    difficulty: DifficultyTier.hard.displayName,
    rows: rows,
    cols: cols,
    grid: grid,
    strips: strips,
    tray: [19, 17, 18, 11, 2, 1, 10],
  );
}
