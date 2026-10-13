import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/data/models/level_parser.dart';
import 'package:number_quest/domain/domain.dart';
import 'package:number_quest/features/puzzle/sample_level.dart';

void main() {
  group('PuzzleSolver - Backtracking & Uniqueness Validation', () {
    test('confirms sample level has exactly 1 unique solution', () {
      final sample = createSamplePuzzleLevel();
      final solutionCount = PuzzleSolver.countSolutions(sample, limit: 2);

      expect(solutionCount, equals(1));
      expect(PuzzleSolver.isUniquelySolvable(sample), isTrue);
    });

    test('detects impossible puzzle with 0 solutions', () {
      final impossible = Level(
        id: 2,
        difficulty: 'Easy',
        rows: 6,
        cols: 5,
        grid: createSamplePuzzleLevel().grid,
        strips: createSamplePuzzleLevel().strips,
        tray: [7, 21, 5, 9], // Missing solution 14
      );

      final count = PuzzleSolver.countSolutions(impossible, limit: 2);
      expect(count, equals(0));
      expect(PuzzleSolver.isUniquelySolvable(impossible), isFalse);
    });

    test(
      'detects ambiguous puzzle with multiple solutions and stops at limit',
      () {
        // Equation: [?] + [?] = 10 with tray [4, 6, 2, 8]
        // Solutions: 4+6, 6+4, 2+8, 8+2 (total 4 solutions)
        final ambiguousJson = {
          'schemaVersion': 1,
          'id': 3,
          'difficulty': 'Easy',
          'rows': 3,
          'cols': 5,
          'cells': [
            {'r': 1, 'c': 0, 't': 'n', 'v': 4, 'blank': true},
            {'r': 1, 'c': 1, 't': 'o', 'op': '+'},
            {'r': 1, 'c': 2, 't': 'n', 'v': 6, 'blank': true},
            {'r': 1, 'c': 3, 't': 'e'},
            {'r': 1, 'c': 4, 't': 'n', 'v': 10, 'blank': false},
          ],
          'strips': [
            [
              [1, 0],
              [1, 1],
              [1, 2],
              [1, 3],
              [1, 4],
            ],
          ],
          'tray': [4, 6, 2, 8],
        };

        final ambiguousLevel = LevelParser.fromJson(ambiguousJson);

        // Default limit 2 stops search once >= 2 solutions are found
        expect(
          PuzzleSolver.countSolutions(ambiguousLevel, limit: 2),
          equals(2),
        );
        expect(PuzzleSolver.isUniquelySolvable(ambiguousLevel), isFalse);

        // Setting higher limit finds all 4 solutions
        expect(
          PuzzleSolver.countSolutions(ambiguousLevel, limit: 5),
          equals(4),
        );
      },
    );

    test(
      'correctly handles duplicate tray numbers as separate tile instances',
      () {
        // Equation 1: [?] + [?] = 28
        // Cells: [0,0]=blank(14) + [0,2]=blank(14) = [0,4]=fixed(28)
        // Tray has two 14s: [14, 14, 99]
        final duplicateJson = {
          'schemaVersion': 1,
          'id': 5,
          'difficulty': 'Medium',
          'rows': 1,
          'cols': 5,
          'cells': [
            {'r': 0, 'c': 0, 't': 'n', 'v': 14, 'blank': true},
            {'r': 0, 'c': 1, 't': 'o', 'op': '+'},
            {'r': 0, 'c': 2, 't': 'n', 'v': 14, 'blank': true},
            {'r': 0, 'c': 3, 't': 'e'},
            {'r': 0, 'c': 4, 't': 'n', 'v': 28, 'blank': false},
          ],
          'strips': [
            [
              [0, 0],
              [0, 1],
              [0, 2],
              [0, 3],
              [0, 4],
            ],
          ],
          'tray': [14, 14, 99],
        };

        final dupLevel = LevelParser.fromJson(duplicateJson);
        // Because tray has exactly two 14s, 14+14=28 is uniquely solvable!
        expect(PuzzleSolver.countSolutions(dupLevel, limit: 2), equals(1));
      },
    );

    test(
      'enforces exact division and prohibits division by zero during search',
      () {
        // Equation: [?] / [?] = 3
        // Tray: [10, 3, 0]
        // 10 / 3 has remainder (10 % 3 != 0) -> invalid!
        // 10 / 0 or 3 / 0 -> division by zero -> invalid!
        final divisionJson = {
          'schemaVersion': 1,
          'id': 6,
          'difficulty': 'Hard',
          'rows': 1,
          'cols': 5,
          'cells': [
            {'r': 0, 'c': 0, 't': 'n', 'v': 10, 'blank': true},
            {'r': 0, 'c': 1, 't': 'o', 'op': '/'},
            {'r': 0, 'c': 2, 't': 'n', 'v': 3, 'blank': true},
            {'r': 0, 'c': 3, 't': 'e'},
            {'r': 0, 'c': 4, 't': 'n', 'v': 3, 'blank': false},
          ],
          'strips': [
            [
              [0, 0],
              [0, 1],
              [0, 2],
              [0, 3],
              [0, 4],
            ],
          ],
          'tray': [10, 3, 0],
        };

        final divLevel = LevelParser.fromJson(divisionJson);
        // No legal placement because 10 / 3 is not exact integer division
        expect(PuzzleSolver.countSolutions(divLevel, limit: 2), equals(0));
      },
    );

    test('solving does NOT mutate the original level grid or tray', () {
      final sample = createSamplePuzzleLevel();
      expect(sample.grid[1][2].placed, isNull);

      PuzzleSolver.countSolutions(sample, limit: 2);

      // Level remains untouched and pristine
      expect(sample.grid[1][2].placed, isNull);
      expect(sample.tray, equals([14, 7, 21, 5]));
    });
  });
}
