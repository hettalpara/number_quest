import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/domain/domain.dart';

void main() {
  group('Domain Models - Pos', () {
    test('coordinate equality and hashCode work correctly', () {
      const p1 = Pos(2, 3);
      const p2 = Pos(2, 3);
      const p3 = Pos(3, 2);

      expect(p1, equals(p2));
      expect(p1.hashCode, equals(p2.hashCode));
      expect(p1, isNot(equals(p3)));
      expect(p1.toString(), equals('Pos(2, 3)'));
    });
  });

  group('Domain Models - Cell', () {
    test(
      'shown value correctly distinguishes fixed and blank number cells',
      () {
        final fixedCell = Cell.number(value: 42, isBlank: false);
        expect(fixedCell.shown, equals(42));

        final unfilledBlankCell = Cell.number(value: 42, isBlank: true);
        expect(unfilledBlankCell.shown, isNull);

        final filledBlankCell = Cell.number(
          value: 42,
          isBlank: true,
          placed: 15,
        );
        expect(filledBlankCell.shown, equals(15));
      },
    );

    test('non-number cells return null for shown', () {
      final opCell = Cell.op('+');
      expect(opCell.shown, isNull);

      final eqCell = Cell.equals();
      expect(eqCell.shown, isNull);

      final emptyCell = Cell.empty();
      expect(emptyCell.shown, isNull);
    });

    test('copyWith updates placed and other fields correctly', () {
      final cell = Cell.number(value: 10, isBlank: true, placed: 5);
      final updated = cell.copyWith(placed: 8);
      expect(updated.placed, equals(8));
      expect(updated.value, equals(10));
      expect(updated.isBlank, isTrue);

      final cleared = cell.copyWith(clearPlaced: true);
      expect(cleared.placed, isNull);
    });
  });

  group('Domain Models - Strip', () {
    test('enforces exactly 5 cells', () {
      expect(
        () => Strip([
          const Pos(0, 0),
          const Pos(0, 1),
          const Pos(0, 2),
          const Pos(0, 3),
        ]),
        throwsArgumentError,
      );

      expect(
        () => Strip([
          const Pos(0, 0),
          const Pos(0, 1),
          const Pos(0, 2),
          const Pos(0, 3),
          const Pos(0, 4),
          const Pos(0, 5),
        ]),
        throwsArgumentError,
      );

      final validStrip = Strip([
        const Pos(1, 0),
        const Pos(1, 1),
        const Pos(1, 2),
        const Pos(1, 3),
        const Pos(1, 4),
      ]);
      expect(validStrip.cells.length, equals(5));
      expect(validStrip.aPos, equals(const Pos(1, 0)));
      expect(validStrip.opPos, equals(const Pos(1, 1)));
      expect(validStrip.bPos, equals(const Pos(1, 2)));
      expect(validStrip.eqPos, equals(const Pos(1, 3)));
      expect(validStrip.cPos, equals(const Pos(1, 4)));
    });

    test('detects horizontal and vertical orientation', () {
      final hStrip = Strip([
        const Pos(2, 0),
        const Pos(2, 1),
        const Pos(2, 2),
        const Pos(2, 3),
        const Pos(2, 4),
      ]);
      expect(hStrip.isHorizontal, isTrue);
      expect(hStrip.isVertical, isFalse);

      final vStrip = Strip([
        const Pos(0, 3),
        const Pos(1, 3),
        const Pos(2, 3),
        const Pos(3, 3),
        const Pos(4, 3),
      ]);
      expect(vStrip.isVertical, isTrue);
      expect(vStrip.isHorizontal, isFalse);
    });

    test('detects intersections and shared positions', () {
      final s1 = Strip([
        const Pos(2, 0),
        const Pos(2, 1),
        const Pos(2, 2),
        const Pos(2, 3),
        const Pos(2, 4),
      ]);
      final s2 = Strip([
        const Pos(0, 2),
        const Pos(1, 2),
        const Pos(2, 2),
        const Pos(3, 2),
        const Pos(4, 2),
      ]);
      final s3 = Strip([
        const Pos(5, 0),
        const Pos(5, 1),
        const Pos(5, 2),
        const Pos(5, 3),
        const Pos(5, 4),
      ]);

      expect(s1.sharesCellWith(s2), isTrue);
      expect(s1.sharedPositionsWith(s2), equals([const Pos(2, 2)]));
      expect(s1.sharesCellWith(s3), isFalse);
      expect(s1.sharedPositionsWith(s3), isEmpty);
    });
  });

  group('Domain Models - Level', () {
    test('validates dimensions and bounds', () {
      expect(
        () => Level(
          id: 1,
          difficulty: 'Easy',
          rows: 0,
          cols: 5,
          grid: [],
          strips: [],
          tray: [],
        ),
        throwsArgumentError,
      );

      expect(
        () => Level(
          id: 1,
          difficulty: 'Easy',
          rows: 1,
          cols: 5,
          grid: [
            [
              Cell.number(value: 1),
              Cell.op('+'),
              Cell.number(value: 2),
              Cell.equals(),
              Cell.number(value: 3),
            ],
          ],
          strips: [
            Strip([
              const Pos(0, 0),
              const Pos(0, 1),
              const Pos(0, 2),
              const Pos(0, 3),
              const Pos(0, 5), // Out of bounds col index 5 in cols: 5
            ]),
          ],
          tray: [],
        ),
        throwsArgumentError,
      );
    });

    test('deep clone produces independent cells', () {
      final original = Level(
        id: 1,
        difficulty: 'Easy',
        rows: 1,
        cols: 5,
        grid: [
          [
            Cell.number(value: 2, isBlank: true),
            Cell.op('x'),
            Cell.number(value: 14),
            Cell.equals(),
            Cell.number(value: 28),
          ],
        ],
        strips: [
          Strip([
            const Pos(0, 0),
            const Pos(0, 1),
            const Pos(0, 2),
            const Pos(0, 3),
            const Pos(0, 4),
          ]),
        ],
        tray: [2],
      );

      final cloned = original.clone();
      expect(cloned.grid[0][0].placed, isNull);

      // Mutate cloned cell placed value
      cloned.grid[0][0].placed = 2;

      // Original must NOT be mutated!
      expect(original.grid[0][0].placed, isNull);
      expect(cloned.grid[0][0].placed, equals(2));
    });
  });
}
