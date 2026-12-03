import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/engine/engine.dart';

void main() {
  group('Phase 1: Arithmetic Engine (evaluate)', () {
    test('1. Normal mathematical precedence: 8 - 3 * 2 = 2', () {
      final result = evaluate([8, '-', 3, '*', 2]);
      expect(result, equals(2));

      // String expression format as well
      expect(evaluate('8 - 3 * 2'), equals(2));
    });

    test('2. Equal precedence left-to-right: 12 / 4 * 3 = 9', () {
      final result = evaluate([12, '/', 4, '*', 3]);
      expect(result, equals(9));

      expect(evaluate('12 / 4 * 3'), equals(9));
    });

    test('3. Inexact division is invalid: 7 / 2', () {
      expect(evaluate([7, '/', 2]), isNull);
      expect(evaluate('7 / 2'), isNull);
    });

    test('4. Division by zero is invalid: 5 / 0', () {
      expect(evaluate([5, '/', 0]), isNull);
      expect(evaluate('5 / 0'), isNull);
    });

    test('5. Negative result is invalid: 3 - 5', () {
      expect(evaluate([3, '-', 5]), isNull);
      expect(evaluate('3 - 5'), isNull);
    });

    test('6. Intermediate value greater than 999 is invalid: 40 * 30 * 5', () {
      // 40 * 30 = 1200 (> 999), so must be rejected immediately
      expect(evaluate([40, '*', 30, '*', 5]), isNull);
      expect(evaluate('40 * 30 * 5'), isNull);
    });

    test('7. Intermediate or final value greater than 999 is invalid', () {
      expect(evaluate([500, '+', 500]), isNull); // 1000 > 999
      expect(evaluate([999, '+', 1]), isNull); // 1000 > 999
      expect(evaluate([50, '*', 25]), isNull); // 1250 > 999
      expect(evaluate([999]), equals(999)); // Boundary max is valid
      expect(evaluate([1]), equals(1)); // Boundary min is valid
    });

    test('8. Zero and negative initial values are invalid', () {
      expect(evaluate([0, '+', 5]), isNull);
      expect(evaluate([5, '+', 0]), isNull);
      expect(evaluate([0]), isNull);
      expect(evaluate([-5, '+', 10]), isNull);
      expect(evaluate([10, '+', -5]), isNull);
      expect(evaluate([-3]), isNull);
    });

    test('9. Zero intermediate or final results are invalid (whole numbers 1..999 only)', () {
      expect(evaluate([5, '-', 5]), isNull); // result 0 is rejected
      expect(evaluate([10, '-', 10, '+', 2]), isNull); // intermediate 0 is rejected
    });
  });

  group('Phase 1: Puzzle Validator Rules', () {
    // Helper to generate a basic valid cross puzzle
    Map<String, dynamic> createBasePuzzle({
      required String difficulty,
      required String op1,
      required String op2,
      int vA = 10,
      int vB = 5,
      int vC = 15,
      int vD = 2,
      int vE = 13,
      List<int>? tray,
    }) {
      return {
        'id': 1,
        'difficulty': difficulty,
        'rows': 6,
        'cols': 5,
        'cells': [
          {'r': 1, 'c': 0, 't': 'n', 'v': vA, 'blank': false},
          {'r': 1, 'c': 1, 't': 'o', 'op': op1},
          {'r': 1, 'c': 2, 't': 'n', 'v': vB, 'blank': false},
          {'r': 1, 'c': 3, 't': 'e'},
          {'r': 1, 'c': 4, 't': 'n', 'v': vC, 'blank': true}, // blank 1
          {'r': 2, 'c': 4, 't': 'o', 'op': op2},
          {'r': 3, 'c': 4, 't': 'n', 'v': vD, 'blank': false},
          {'r': 4, 'c': 4, 't': 'e'},
          {'r': 5, 'c': 4, 't': 'n', 'v': vE, 'blank': true}, // blank 2
        ],
        'strips': [
          [[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]],
          [[1, 4], [2, 4], [3, 4], [4, 4], [5, 4]],
        ],
        'tray': tray ?? [vC, vE],
      };
    }

    test('10. Easy difficulty: accepts + and -, rejects * and /', () {
      // Valid Easy with + and -
      final validEasy = createBasePuzzle(
        difficulty: 'Easy',
        op1: '+', // 10 + 5 = 15
        op2: '-', // 15 - 2 = 13
        vA: 10, vB: 5, vC: 15, vD: 2, vE: 13,
      );
      final report1 = PuzzleValidator.validateJson(validEasy);
      expect(report1.isValid, isTrue, reason: report1.errors.join('; '));

      // Easy rejecting multiplication
      final easyWithMul = createBasePuzzle(
        difficulty: 'Easy',
        op1: '*', // 10 * 5 = 50
        op2: '-', // 50 - 2 = 48
        vA: 10, vB: 5, vC: 50, vD: 2, vE: 48,
      );
      final report2 = PuzzleValidator.validateJson(easyWithMul);
      expect(report2.isValid, isFalse);
      expect(report2.errors.any((e) => e.contains('Easy difficulty rejects multiplication')), isTrue);

      // Easy rejecting division
      final easyWithDiv = createBasePuzzle(
        difficulty: 'Easy',
        op1: '/', // 10 / 5 = 2
        op2: '+', // 2 + 2 = 4
        vA: 10, vB: 5, vC: 2, vD: 2, vE: 4,
      );
      final report3 = PuzzleValidator.validateJson(easyWithDiv);
      expect(report3.isValid, isFalse);
      expect(report3.errors.any((e) => e.contains('Easy difficulty rejects multiplication and division')), isTrue);
    });

    test('11. Medium difficulty: requires multiplication, rejects division', () {
      // Valid Medium: has at least one '*' and no '/'
      final validMedium = createBasePuzzle(
        difficulty: 'Medium',
        op1: '*', // 4 * 5 = 20
        op2: '-', // 20 - 3 = 17
        vA: 4, vB: 5, vC: 20, vD: 3, vE: 17,
      );
      final report1 = PuzzleValidator.validateJson(validMedium);
      expect(report1.isValid, isTrue, reason: report1.errors.join('; '));

      // Medium missing required '*'
      final mediumNoMul = createBasePuzzle(
        difficulty: 'Medium',
        op1: '+', // 4 + 5 = 9
        op2: '-', // 9 - 3 = 6
        vA: 4, vB: 5, vC: 9, vD: 3, vE: 6,
      );
      final report2 = PuzzleValidator.validateJson(mediumNoMul);
      expect(report2.isValid, isFalse);
      expect(report2.errors.any((e) => e.contains('Medium difficulty requires at least one multiplication')), isTrue);

      // Medium rejecting division
      final mediumWithDiv = createBasePuzzle(
        difficulty: 'Medium',
        op1: '*', // 4 * 6 = 24
        op2: '/', // 24 / 3 = 8
        vA: 4, vB: 6, vC: 24, vD: 3, vE: 8,
      );
      final report3 = PuzzleValidator.validateJson(mediumWithDiv);
      expect(report3.isValid, isFalse);
      expect(report3.errors.any((e) => e.contains('Medium difficulty rejects division')), isTrue);
    });

    test('12. Hard difficulty: requires division', () {
      // Valid Hard: has at least one '/'
      final validHard = createBasePuzzle(
        difficulty: 'Hard',
        op1: '/', // 20 / 4 = 5
        op2: '*', // 5 * 3 = 15
        vA: 20, vB: 4, vC: 5, vD: 3, vE: 15,
      );
      final report1 = PuzzleValidator.validateJson(validHard);
      expect(report1.isValid, isTrue, reason: report1.errors.join('; '));

      // Hard missing required '/'
      final hardNoDiv = createBasePuzzle(
        difficulty: 'Hard',
        op1: '*', // 4 * 5 = 20
        op2: '+', // 20 + 3 = 23
        vA: 4, vB: 5, vC: 20, vD: 3, vE: 23,
      );
      final report2 = PuzzleValidator.validateJson(hardNoDiv);
      expect(report2.isValid, isFalse);
      expect(report2.errors.any((e) => e.contains('Hard difficulty requires at least one division')), isTrue);
    });

    test('13. Shared-cell conflicts are rejected', () {
      final conflictPuzzle = {
        'id': 2,
        'difficulty': 'Easy',
        'rows': 5,
        'cols': 5,
        'cells': [
          {'r': 1, 'c': 0, 't': 'n', 'v': 10, 'blank': false},
          {'r': 1, 'c': 1, 't': 'o', 'op': '+'},
          {'r': 1, 'c': 2, 't': 'n', 'v': 5, 'blank': false},
          {'r': 1, 'c': 3, 't': 'e'},
          {'r': 1, 'c': 4, 't': 'n', 'v': 15, 'blank': true}, // Intersection cell says 15
          {'r': 2, 'c': 4, 't': 'o', 'op': '-'},
          {'r': 3, 'c': 4, 't': 'n', 'v': 2, 'blank': false},
          {'r': 4, 'c': 4, 't': 'e'},
          {'r': 5, 'c': 4, 't': 'n', 'v': 13, 'blank': true},
        ],
        'strips': [
          [[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]], // 10 + 5 = 15
          [[1, 4], [2, 4], [3, 4], [4, 4], [5, 4]], // Strip 2 expects (1, 4) to be 15, but let's test a duplicate conflicting cell definition
        ],
        'tray': [15, 13],
      };

      // Add conflicting cell definition at (1, 4) with value 99
      conflictPuzzle['cells'] = [
        ...conflictPuzzle['cells'] as List,
        {'r': 1, 'c': 4, 't': 'n', 'v': 99, 'blank': false},
      ];

      final report = PuzzleValidator.validateJson(conflictPuzzle);
      expect(report.isValid, isFalse);
      expect(report.errors.any((e) => e.contains('Duplicate cell coordinate') || e.contains('conflict')), isTrue);
    });

    test('14. Invalid tray counts and multiset mismatches are rejected', () {
      // Tray length less than blank count
      final puzzleWrongTrayLen = createBasePuzzle(
        difficulty: 'Easy',
        op1: '+',
        op2: '-',
        vA: 10, vB: 5, vC: 15, vD: 2, vE: 13,
        tray: [15], // Only 1 tile, but there are 2 blanks!
      );
      final report1 = PuzzleValidator.validateJson(puzzleWrongTrayLen);
      expect(report1.isValid, isFalse);
      expect(report1.errors.any((e) => e.contains('Tray size')), isTrue);

      // Tray values do not match blank solutions
      final puzzleWrongTrayValues = createBasePuzzle(
        difficulty: 'Easy',
        op1: '+',
        op2: '-',
        vA: 10, vB: 5, vC: 15, vD: 2, vE: 13,
        tray: [15, 99], // 99 instead of 13
      );
      final report2 = PuzzleValidator.validateJson(puzzleWrongTrayValues);
      expect(report2.isValid, isFalse);
      expect(report2.errors.any((e) => e.contains('Tray tiles')), isTrue);
    });

    test('15. Disconnected layouts are rejected', () {
      // Two separate strips that do not share any number cells
      final disconnectedPuzzle = {
        'id': 3,
        'difficulty': 'Easy',
        'rows': 5,
        'cols': 5,
        'cells': [
          {'r': 0, 'c': 0, 't': 'n', 'v': 2, 'blank': false},
          {'r': 0, 'c': 1, 't': 'o', 'op': '+'},
          {'r': 0, 'c': 2, 't': 'n', 'v': 3, 'blank': false},
          {'r': 0, 'c': 3, 't': 'e'},
          {'r': 0, 'c': 4, 't': 'n', 'v': 5, 'blank': true},

          {'r': 3, 'c': 0, 't': 'n', 'v': 4, 'blank': false},
          {'r': 3, 'c': 1, 't': 'o', 'op': '+'},
          {'r': 3, 'c': 2, 't': 'n', 'v': 6, 'blank': false},
          {'r': 3, 'c': 3, 't': 'e'},
          {'r': 3, 'c': 4, 't': 'n', 'v': 10, 'blank': true},
        ],
        'strips': [
          [[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]],
          [[3, 0], [3, 1], [3, 2], [3, 3], [3, 4]],
        ],
        'tray': [5, 10],
      };

      final report = PuzzleValidator.validateJson(disconnectedPuzzle);
      expect(report.isValid, isFalse);
      expect(report.errors.any((e) => e.contains('disconnected')), isTrue);
    });

    test('16. Strictly one solution required (rejects multiple solutions)', () {
      // A strip with two commutative blanks and duplicate tiles allows multiple solutions:
      // [ ] + [ ] = 6 with tray [2, 4] -> both 2 + 4 = 6 and 4 + 2 = 6
      final ambiguousPuzzle = {
        'id': 4,
        'difficulty': 'Easy',
        'rows': 3,
        'cols': 5,
        'cells': [
          {'r': 1, 'c': 0, 't': 'n', 'v': 2, 'blank': true},
          {'r': 1, 'c': 1, 't': 'o', 'op': '+'},
          {'r': 1, 'c': 2, 't': 'n', 'v': 4, 'blank': true},
          {'r': 1, 'c': 3, 't': 'e'},
          {'r': 1, 'c': 4, 't': 'n', 'v': 6, 'blank': false},
        ],
        'strips': [
          [[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]],
        ],
        'tray': [2, 4],
      };

      final report = PuzzleValidator.validateJson(ambiguousPuzzle);
      expect(report.isValid, isFalse);
      expect(report.errors.any((e) => e.contains('multiple solutions')), isTrue);
    });
  });
}
