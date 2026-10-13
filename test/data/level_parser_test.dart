import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/data/models/level_parser.dart';
import 'package:number_quest/domain/domain.dart';

void main() {
  group('LevelParser - Parsing & Serialization', () {
    test('successfully parses a valid level JSON', () {
      final jsonMap = {
        'schemaVersion': 1,
        'id': 1,
        'difficulty': 'Easy',
        'rows': 6,
        'cols': 5,
        'cells': [
          {'r': 1, 'c': 0, 't': 'n', 'v': 2, 'blank': false},
          {'r': 1, 'c': 1, 't': 'o', 'op': 'x'},
          {'r': 1, 'c': 2, 't': 'n', 'v': 14, 'blank': true},
          {'r': 1, 'c': 3, 't': 'e'},
          {'r': 1, 'c': 4, 't': 'n', 'v': 28, 'blank': false},
          {'r': 2, 'c': 2, 't': 'o', 'op': '+'},
          {'r': 3, 'c': 2, 't': 'n', 'v': 18, 'blank': false},
          {'r': 4, 'c': 2, 't': 'e'},
          {'r': 5, 'c': 2, 't': 'n', 'v': 32, 'blank': false},
        ],
        'strips': [
          [
            [1, 0],
            [1, 1],
            [1, 2],
            [1, 3],
            [1, 4],
          ],
          [
            [1, 2],
            [2, 2],
            [3, 2],
            [4, 2],
            [5, 2],
          ],
        ],
        'tray': [14, 7, 21, 5],
      };

      final level = LevelParser.fromJson(jsonMap);
      expect(level.id, equals(1));
      expect(level.difficulty, equals('Easy'));
      expect(level.rows, equals(6));
      expect(level.cols, equals(5));
      expect(level.strips.length, equals(2));
      expect(level.blankCount, equals(1));
      expect(level.tray, equals([14, 7, 21, 5]));

      // Test toJson round trip
      final serialized = LevelParser.toJson(level);
      expect(serialized['id'], equals(1));
      expect(serialized['difficulty'], equals('Easy'));
      expect(serialized['strips'].length, equals(2));

      final roundTrip = LevelParser.fromJson(serialized);
      expect(roundTrip.id, equals(level.id));
      expect(roundTrip.blankCount, equals(level.blankCount));
      expect(roundTrip.tray, equals(level.tray));
    });

    test('throws LevelValidationException for missing or invalid id and difficulty', () {
      expect(
        () =>
            LevelParser.fromJson({'difficulty': 'Easy', 'rows': 5, 'cols': 5}),
        throwsA(isA<LevelValidationException>()),
      );

      expect(
        () => LevelParser.fromJson({
          'id': 1,
          'difficulty': '',
          'rows': 5,
          'cols': 5,
        }),
        throwsA(isA<LevelValidationException>()),
      );
    });

    test('throws LevelValidationException for invalid coordinates and out-of-bounds cells', () {
      final invalidCoords = {
        'id': 1,
        'difficulty': 'Easy',
        'rows': 3,
        'cols': 3,
        'cells': [
          {'r': 5, 'c': 0, 't': 'n', 'v': 2}, // r=5 > rows=3
        ],
        'strips': [],
        'tray': [],
      };
      expect(
        () => LevelParser.fromJson(invalidCoords),
        throwsA(isA<LevelValidationException>()),
      );
    });

    test('throws LevelValidationException on duplicate cell definitions', () {
      final duplicateCells = {
        'id': 1,
        'difficulty': 'Easy',
        'rows': 3,
        'cols': 3,
        'cells': [
          {'r': 1, 'c': 1, 't': 'n', 'v': 2},
          {'r': 1, 'c': 1, 't': 'o', 'op': '+'}, // Duplicate pos (1, 1)
        ],
        'strips': [],
        'tray': [],
      };
      expect(
        () => LevelParser.fromJson(duplicateCells),
        throwsA(isA<LevelValidationException>()),
      );
    });

    test('throws LevelValidationException for invalid strip length or wrong cell roles', () {
      final shortStrip = {
        'id': 1,
        'difficulty': 'Easy',
        'rows': 3,
        'cols': 5,
        'cells': [
          {'r': 1, 'c': 0, 't': 'n', 'v': 2},
          {'r': 1, 'c': 1, 't': 'o', 'op': '+'},
          {'r': 1, 'c': 2, 't': 'n', 'v': 3},
          {'r': 1, 'c': 3, 't': 'e'},
        ],
        'strips': [
          // Strip with only 4 cells
          [
            [1, 0],
            [1, 1],
            [1, 2],
            [1, 3],
          ],
        ],
        'tray': [],
      };
      expect(
        () => LevelParser.fromJson(shortStrip),
        throwsA(isA<LevelValidationException>()),
      );
    });

    test('throws LevelValidationException for unsupported operator', () {
      final invalidOp = {
        'id': 1,
        'difficulty': 'Easy',
        'rows': 3,
        'cols': 5,
        'cells': [
          {'r': 1, 'c': 0, 't': 'n', 'v': 2},
          {'r': 1, 'c': 1, 't': 'o', 'op': '%'}, // Unsupported operator %
          {'r': 1, 'c': 2, 't': 'n', 'v': 3},
          {'r': 1, 'c': 3, 't': 'e'},
          {'r': 1, 'c': 4, 't': 'n', 'v': 5},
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
        'tray': [],
      };
      expect(
        () => LevelParser.fromJson(invalidOp),
        throwsA(isA<LevelValidationException>()),
      );
    });

    test('throws LevelValidationException when tray has fewer items than blank cells', () {
      final insufficientTray = {
        'id': 1,
        'difficulty': 'Easy',
        'rows': 3,
        'cols': 5,
        'cells': [
          {'r': 1, 'c': 0, 't': 'n', 'v': 2, 'blank': true},
          {'r': 1, 'c': 1, 't': 'o', 'op': '+'},
          {'r': 1, 'c': 2, 't': 'n', 'v': 3, 'blank': true},
          {'r': 1, 'c': 3, 't': 'e'},
          {'r': 1, 'c': 4, 't': 'n', 'v': 5},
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
        'tray': [2], // 1 item for 2 blanks!
      };
      expect(
        () => LevelParser.fromJson(insufficientTray),
        throwsA(isA<LevelValidationException>()),
      );
    });
  });
}
