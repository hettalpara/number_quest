import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/domain/domain.dart';

/// Independent reference evaluator that performs mathematical arithmetic
/// using standard language operators without relying on [evalStrip].
class IndependentReferenceEvaluator {
  static bool evaluate(int a, String op, int b, int c) {
    final cleanOp = op.trim();
    if (cleanOp == '+') {
      return (a + b) == c;
    } else if (cleanOp == '-' || cleanOp == '−') {
      return (a - b) == c;
    } else if (cleanOp == 'x' || cleanOp == 'X' || cleanOp == '*' || cleanOp == '×') {
      return (a * b) == c;
    } else if (cleanOp == '/' || cleanOp == '÷') {
      if (b == 0) return false;
      if (a % b != 0) return false;
      return (a ~/ b) == c;
    }
    return false;
  }
}

void main() {
  group('Phase 3: Independent Arithmetic Engine Verification', () {
    group('1. Addition (+)', () {
      test('Standard and boundary additions', () {
        const testCases = [
          [2, 3, 5, true],
          [0, 0, 0, true],
          [0, 15, 15, true],
          [14, 18, 32, true],
          [99, 1, 100, true],
          [2, 3, 6, false],
          [14, 18, 30, false],
          [0, 5, 0, false],
        ];

        for (final tc in testCases) {
          final a = tc[0] as int;
          final b = tc[1] as int;
          final c = tc[2] as int;
          final expected = tc[3] as bool;

          expect(evalStrip(a, '+', b, c), equals(expected));
          expect(IndependentReferenceEvaluator.evaluate(a, '+', b, c), equals(expected));
        }
      });
    });

    group('2. Subtraction (-) and Negative Values', () {
      test('Standard subtraction and unicode minus glyphs', () {
        expect(evalStrip(10, '-', 4, 6), isTrue);
        expect(evalStrip(14, '-', 14, 0), isTrue);
        expect(evalStrip(32, '−', 18, 14), isTrue); // Unicode minus
        expect(evalStrip(100, '-', 25, 75), isTrue);
      });

      test('Subtraction producing negative results vs target', () {
        // 5 - 11 = -6 mathematically
        expect(evalStrip(5, '-', 11, -6), isTrue);
        expect(IndependentReferenceEvaluator.evaluate(5, '-', 11, -6), isTrue);

        // Reproduction of Easy Level 4 user question:
        // 5 - 11 = 16 MUST be strictly false under ordinary subtraction rules
        expect(evalStrip(5, '-', 11, 16), isFalse);
        expect(IndependentReferenceEvaluator.evaluate(5, '-', 11, 16), isFalse);

        // Correct intended arrangement: 16 - 11 = 5 MUST be true
        expect(evalStrip(16, '-', 11, 5), isTrue);
        expect(IndependentReferenceEvaluator.evaluate(16, '-', 11, 5), isTrue);
      });

      test('Rejects invalid subtractions', () {
        expect(evalStrip(10, '-', 4, 5), isFalse);
        expect(evalStrip(14, '-', 14, 1), isFalse);
        expect(evalStrip(5, '-', 10, 5), isFalse);
      });
    });

    group('3. Multiplication (x, X, *, ×)', () {
      test('Valid multiplications across glyph variants', () {
        expect(evalStrip(2, 'x', 14, 28), isTrue);
        expect(evalStrip(7, 'X', 8, 56), isTrue);
        expect(evalStrip(6, '*', 7, 42), isTrue);
        expect(evalStrip(9, '×', 9, 81), isTrue);
        expect(evalStrip(0, 'x', 50, 0), isTrue);
        expect(evalStrip(50, 'x', 0, 0), isTrue);
      });

      test('Rejects invalid multiplications', () {
        expect(evalStrip(2, 'x', 14, 27), isFalse);
        expect(evalStrip(7, '*', 8, 54), isFalse);
        expect(evalStrip(0, 'x', 5, 5), isFalse);
      });
    });

    group('4. Division (/, ÷) - Exactness and Division by Zero', () {
      test('Exact division with zero remainder', () {
        expect(evalStrip(28, '/', 14, 2), isTrue);
        expect(evalStrip(32, '÷', 8, 4), isTrue);
        expect(evalStrip(100, '/', 10, 10), isTrue);
        expect(evalStrip(0, '/', 5, 0), isTrue);
      });

      test('Division by zero is strictly prohibited and returns false', () {
        expect(evalStrip(10, '/', 0, 0), isFalse);
        expect(evalStrip(0, '/', 0, 0), isFalse);
        expect(evalStrip(100, '÷', 0, 100), isFalse);
        expect(evalStrip(5, '/', 0, 5), isFalse);
        expect(IndependentReferenceEvaluator.evaluate(10, '/', 0, 0), isFalse);
      });

      test('Non-exact division (remainders) is strictly rejected', () {
        // In truncated integer division 10 ~/ 3 is 3, but 10 % 3 != 0
        expect(evalStrip(10, '/', 3, 3), isFalse);
        expect(evalStrip(7, '/', 2, 3), isFalse);
        expect(evalStrip(14, '/', 4, 3), isFalse);
        expect(evalStrip(25, '÷', 4, 6), isFalse);
        expect(IndependentReferenceEvaluator.evaluate(10, '/', 3, 3), isFalse);
      });

      test('Rejects incorrect exact quotients', () {
        expect(evalStrip(28, '/', 14, 3), isFalse);
        expect(evalStrip(32, '÷', 8, 5), isFalse);
      });
    });

    group('5. Strip State & Incomplete Equations', () {
      Level buildSingleStripLevel({int? a, int? b, int? c, String op = '+'}) {
        final grid = [
          [
            Cell.number(value: 10, isBlank: true, placed: a),
            Cell.op(op),
            Cell.number(value: 5, isBlank: true, placed: b),
            Cell.equals(),
            Cell.number(value: 15, isBlank: true, placed: c),
          ],
        ];
        final strip = Strip([
          const Pos(0, 0),
          const Pos(0, 1),
          const Pos(0, 2),
          const Pos(0, 3),
          const Pos(0, 4),
        ]);
        return Level(
          id: 1,
          difficulty: 'Easy',
          rows: 1,
          cols: 5,
          grid: grid,
          strips: [strip],
          tray: [10, 5, 15],
        );
      }

      test('Returns incomplete when 1, 2, or all 3 number cells are empty', () {
        // None placed
        expect(stripState(buildSingleStripLevel(), buildSingleStripLevel().strips.first), equals(StripState.incomplete));
        // Only a placed
        expect(stripState(buildSingleStripLevel(a: 10), buildSingleStripLevel().strips.first), equals(StripState.incomplete));
        // a and b placed, c missing
        expect(stripState(buildSingleStripLevel(a: 10, b: 5), buildSingleStripLevel().strips.first), equals(StripState.incomplete));
        // a and c placed, b missing
        expect(stripState(buildSingleStripLevel(a: 10, c: 15), buildSingleStripLevel().strips.first), equals(StripState.incomplete));
      });

      test('Returns correct when all numbers form a true equation', () {
        final level = buildSingleStripLevel(a: 10, b: 5, c: 15);
        expect(stripState(level, level.strips.first), equals(StripState.correct));
        expect(isWon(level), isTrue);
      });

      test('Returns wrong when all numbers are placed but equation is false', () {
        final level = buildSingleStripLevel(a: 10, b: 5, c: 20); // 10 + 5 != 20
        expect(stripState(level, level.strips.first), equals(StripState.wrong));
        expect(isWon(level), isFalse);
      });
    });

    group('6. Intersecting Equations & Shared Number Cells', () {
      Level buildIntersectingLevel({int? sharedPlaced, int? hTargetPlaced, int? vTargetPlaced}) {
        // H: [10] + [shared: 5] = [hTarget: 15] at row 1 (cols 0..4)
        // V: [shared: 5] x 2 = [vTarget: 10] at col 2 (rows 1..5)
        final rows = 6;
        final cols = 5;
        final grid = List.generate(rows, (_) => List.generate(cols, (_) => Cell.empty()));

        // H strip: (1,0) + (1,2) = (1,4)
        grid[1][0] = Cell.number(value: 10, isBlank: false);
        grid[1][1] = Cell.op('+');
        grid[1][2] = Cell.number(value: 5, isBlank: true, placed: sharedPlaced); // shared cell
        grid[1][3] = Cell.equals();
        grid[1][4] = Cell.number(value: 15, isBlank: true, placed: hTargetPlaced);

        // V strip: (1,2) x (3,2) = (5,2)
        grid[2][2] = Cell.op('x');
        grid[3][2] = Cell.number(value: 2, isBlank: false);
        grid[4][2] = Cell.equals();
        grid[5][2] = Cell.number(value: 10, isBlank: true, placed: vTargetPlaced);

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
          id: 1,
          difficulty: 'Easy',
          rows: rows,
          cols: cols,
          grid: grid,
          strips: [hStrip, vStrip],
          tray: [5, 15, 10],
        );
      }

      test('Both strips are incomplete when shared cell is unfilled', () {
        final level = buildIntersectingLevel(sharedPlaced: null, hTargetPlaced: 15, vTargetPlaced: 10);
        expect(stripState(level, level.strips[0]), equals(StripState.incomplete));
        expect(stripState(level, level.strips[1]), equals(StripState.incomplete));
        expect(isWon(level), isFalse);
      });

      test('One strip correct and one wrong when shared cell satisfies only one equation', () {
        // If shared is placed as 3 instead of 5:
        // H: 10 + 3 = 15 (False -> wrong)
        // V: 3 x 2 = 10 (False -> wrong)
        // Let's test shared=5, hTarget=15, vTarget=99 (V is wrong, H is correct):
        final level = buildIntersectingLevel(sharedPlaced: 5, hTargetPlaced: 15, vTargetPlaced: 99);
        expect(stripState(level, level.strips[0]), equals(StripState.correct)); // 10 + 5 = 15
        expect(stripState(level, level.strips[1]), equals(StripState.wrong));   // 5 x 2 != 99
        expect(isWon(level), isFalse); // Puzzle not won if any strip is wrong
      });

      test('Both strips correct when shared cell satisfies both equations simultaneously', () {
        final level = buildIntersectingLevel(sharedPlaced: 5, hTargetPlaced: 15, vTargetPlaced: 10);
        expect(stripState(level, level.strips[0]), equals(StripState.correct)); // 10 + 5 = 15
        expect(stripState(level, level.strips[1]), equals(StripState.correct)); // 5 x 2 = 10
        expect(isWon(level), isTrue); // Full victory
      });
    });
  });
}
