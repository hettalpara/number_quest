import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/domain/domain.dart';

void main() {
  group('Crossword Intersections & Multiple Strips', () {
    late Level intersectingLevel;
    late Strip hStrip;
    late Strip vStrip;

    // Sets up a 5x5 grid with two intersecting strips crossing at Pos(1, 2):
    //
    // Horizontal strip at row 1:
    // [1,0]: 2
    // [1,1]: x
    // [1,2]: 14 (shared, blank)
    // [1,3]: =
    // [1,4]: 28
    //
    // Vertical strip at col 2:
    // [0,2]: (empty/unused)
    // [1,2]: 14 (shared, blank)
    // [2,2]: +
    // [3,2]: 18
    // [4,2]: =
    // [5,2]: 32 -> let's make grid 6 rows by 5 cols!
    setUp(() {
      final grid = List.generate(
        6,
        (r) => List.generate(5, (c) => Cell.empty()),
      );

      // Horizontal strip: 2 x [14] = 28
      grid[1][0] = Cell.number(value: 2);
      grid[1][1] = Cell.op('x');
      grid[1][2] = Cell.number(
        value: 14,
        isBlank: true,
      ); // Shared intersecting cell
      grid[1][3] = Cell.equals();
      grid[1][4] = Cell.number(value: 28);

      // Vertical strip: [14] + 18 = 32
      grid[2][2] = Cell.op('+');
      grid[3][2] = Cell.number(value: 18);
      grid[4][2] = Cell.equals();
      grid[5][2] = Cell.number(value: 32);

      hStrip = Strip([
        const Pos(1, 0),
        const Pos(1, 1),
        const Pos(1, 2),
        const Pos(1, 3),
        const Pos(1, 4),
      ]);

      vStrip = Strip([
        const Pos(1, 2),
        const Pos(2, 2),
        const Pos(3, 2),
        const Pos(4, 2),
        const Pos(5, 2),
      ]);

      intersectingLevel = Level(
        id: 10,
        difficulty: 'Medium',
        rows: 6,
        cols: 5,
        grid: grid,
        strips: [hStrip, vStrip],
        tray: [14, 99], // 14 correct, 99 decoy
      );
    });

    test('verifies strips intersect at exactly one shared number cell', () {
      expect(hStrip.sharesCellWith(vStrip), isTrue);
      expect(hStrip.sharedPositionsWith(vStrip), equals([const Pos(1, 2)]));

      // Same shared Cell instance in the grid
      final cellFromH =
          intersectingLevel.grid[hStrip.cells[2].r][hStrip.cells[2].c];
      final cellFromV =
          intersectingLevel.grid[vStrip.cells[0].r][vStrip.cells[0].c];
      expect(identical(cellFromH, cellFromV), isTrue);
    });

    test(
      'both strips evaluate to incomplete when shared blank cell is unfilled',
      () {
        expect(
          stripState(intersectingLevel, hStrip),
          equals(StripState.incomplete),
        );
        expect(
          stripState(intersectingLevel, vStrip),
          equals(StripState.incomplete),
        );
        expect(isWon(intersectingLevel), isFalse);
      },
    );

    test('both strips evaluate to correct and puzzle is won when shared cell is correctly filled', () {
      // Place the correct number 14 into the shared cell
      intersectingLevel.grid[1][2].placed = 14;

      expect(stripState(intersectingLevel, hStrip), equals(StripState.correct));
      expect(stripState(intersectingLevel, vStrip), equals(StripState.correct));
      expect(isWon(intersectingLevel), isTrue);
    });

    test('both strips evaluate to wrong when shared cell is filled with wrong number', () {
      // Place 10 into the shared cell:
      // Horizontal: 2 x 10 = 28 (false!)
      // Vertical: 10 + 18 = 32 (false!)
      intersectingLevel.grid[1][2].placed = 10;

      expect(stripState(intersectingLevel, hStrip), equals(StripState.wrong));
      expect(stripState(intersectingLevel, vStrip), equals(StripState.wrong));
      expect(isWon(intersectingLevel), isFalse);
    });

    test('updating shared cell updates the shown value simultaneously in both strips without mutating original definitions', () {
      final sharedCell = intersectingLevel.grid[1][2];

      sharedCell.placed = 14;
      expect(
        intersectingLevel.grid[hStrip.bPos.r][hStrip.bPos.c].shown,
        equals(14),
      );
      expect(
        intersectingLevel.grid[vStrip.aPos.r][vStrip.aPos.c].shown,
        equals(14),
      );

      sharedCell.placed = null;
      expect(
        intersectingLevel.grid[hStrip.bPos.r][hStrip.bPos.c].shown,
        isNull,
      );
      expect(
        intersectingLevel.grid[vStrip.aPos.r][vStrip.aPos.c].shown,
        isNull,
      );
    });

    test('detects structurally invalid strips', () {
      // Create a level with corrupted strip (e.g. operator cell where equals is expected)
      final corruptedGrid = [
        [
          Cell.number(value: 2),
          Cell.op('x'),
          Cell.number(value: 14),
          Cell.op('+'), // Invalid! Should be Cell.equals()
          Cell.number(value: 28),
        ],
      ];

      final strip = Strip([
        const Pos(0, 0),
        const Pos(0, 1),
        const Pos(0, 2),
        const Pos(0, 3),
        const Pos(0, 4),
      ]);

      final corruptedLevel = Level(
        id: 99,
        difficulty: 'Easy',
        rows: 1,
        cols: 5,
        grid: corruptedGrid,
        strips: [strip],
        tray: [],
      );

      expect(stripState(corruptedLevel, strip), equals(StripState.wrong));
      expect(isWon(corruptedLevel), isFalse);
    });
  });
}
