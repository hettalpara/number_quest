import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/domain/domain.dart';

void main() {
  group('Arithmetic Rules - evalStrip', () {
    group('Addition (+)', () {
      test('validates correct addition equations', () {
        expect(evalStrip(2, '+', 3, 5), isTrue);
        expect(evalStrip(0, '+', 0, 0), isTrue);
        expect(evalStrip(14, '+', 18, 32), isTrue);
        expect(evalStrip(99, '+', 1, 100), isTrue);
      });

      test('rejects incorrect addition equations', () {
        expect(evalStrip(2, '+', 3, 6), isFalse);
        expect(evalStrip(14, '+', 18, 30), isFalse);
        expect(evalStrip(0, '+', 5, 0), isFalse);
      });
    });

    group('Subtraction (-)', () {
      test('validates correct subtraction equations', () {
        expect(evalStrip(10, '-', 4, 6), isTrue);
        expect(evalStrip(14, '-', 14, 0), isTrue);
        expect(evalStrip(32, '-', 18, 14), isTrue);
        expect(evalStrip(100, '−', 25, 75), isTrue); // Unicode minus symbol
      });

      test('rejects incorrect subtraction equations', () {
        expect(evalStrip(10, '-', 4, 5), isFalse);
        expect(evalStrip(14, '-', 14, 1), isFalse);
        expect(evalStrip(5, '-', 10, -4), isFalse);
      });
    });

    group('Multiplication (x)', () {
      test(
        'validates correct multiplication with multiple operator glyphs',
        () {
          expect(evalStrip(2, 'x', 14, 28), isTrue);
          expect(evalStrip(7, 'X', 8, 56), isTrue);
          expect(evalStrip(6, '*', 7, 42), isTrue);
          expect(evalStrip(9, '×', 9, 81), isTrue);
          expect(evalStrip(0, 'x', 50, 0), isTrue);
        },
      );

      test('rejects incorrect multiplication equations', () {
        expect(evalStrip(2, 'x', 14, 27), isFalse);
        expect(evalStrip(7, '*', 8, 54), isFalse);
      });
    });

    group('Division (/)', () {
      test('validates exact division with zero remainder', () {
        expect(evalStrip(28, '/', 14, 2), isTrue);
        expect(evalStrip(32, '÷', 8, 4), isTrue);
        expect(evalStrip(100, '/', 10, 10), isTrue);
        expect(evalStrip(0, '/', 5, 0), isTrue);
      });

      test('strictly rejects division by zero', () {
        expect(evalStrip(10, '/', 0, 0), isFalse);
        expect(evalStrip(0, '/', 0, 0), isFalse);
        expect(evalStrip(100, '÷', 0, 100), isFalse);
      });

      test('strictly rejects division with remainder (non-exact division)', () {
        // In integer arithmetic 10 ~/ 3 is 3, but 10 % 3 != 0 so it must be rejected!
        expect(evalStrip(10, '/', 3, 3), isFalse);
        expect(evalStrip(7, '/', 2, 3), isFalse);
        expect(evalStrip(14, '/', 4, 3), isFalse);
        expect(evalStrip(25, '÷', 4, 6), isFalse);
      });

      test('rejects incorrect exact division quotients', () {
        expect(evalStrip(28, '/', 14, 3), isFalse);
        expect(evalStrip(32, '÷', 8, 5), isFalse);
      });
    });

    group('Unknown or invalid operators', () {
      test('rejects unknown operators safely', () {
        expect(evalStrip(5, '%', 2, 1), isFalse);
        expect(evalStrip(2, '^', 3, 8), isFalse);
        expect(evalStrip(4, '&', 2, 0), isFalse);
        expect(evalStrip(10, 'foo', 2, 5), isFalse);
        expect(evalStrip(10, '', 2, 5), isFalse);
      });
    });
  });

  group('Strip State & Level isWon', () {
    Level createTestLevel({int? aPlaced, int? bPlaced, int? cPlaced}) {
      // 1x5 grid representing: [?] x [14] = [28]
      final grid = [
        [
          Cell.number(value: 2, isBlank: true, placed: aPlaced),
          Cell.op('x'),
          Cell.number(value: 14, isBlank: false, placed: bPlaced),
          Cell.equals(),
          Cell.number(value: 28, isBlank: false, placed: cPlaced),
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
        tray: [2],
      );
    }

    test('returns incomplete when blank cell is unfilled (null)', () {
      final level = createTestLevel(aPlaced: null);
      final strip = level.strips.first;

      expect(stripState(level, strip), equals(StripState.incomplete));
      expect(isWon(level), isFalse);
    });

    test('returns correct and wins when blank cell is correctly filled', () {
      final level = createTestLevel(aPlaced: 2);
      final strip = level.strips.first;

      expect(stripState(level, strip), equals(StripState.correct));
      expect(isWon(level), isTrue);
    });

    test(
      'returns wrong and does not win when blank cell is incorrectly filled',
      () {
        final level = createTestLevel(aPlaced: 3);
        final strip = level.strips.first;

        expect(stripState(level, strip), equals(StripState.wrong));
        expect(isWon(level), isFalse);
      },
    );

    test('isWon returns false for empty strips collection', () {
      final emptyLevel = Level(
        id: 99,
        difficulty: 'Easy',
        rows: 1,
        cols: 1,
        grid: [
          [Cell.empty()],
        ],
        strips: [],
        tray: [],
      );

      // An empty strip collection must not count as solved
      expect(isWon(emptyLevel), isFalse);
    });
  });
}
