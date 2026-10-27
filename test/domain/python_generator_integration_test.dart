import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/data/models/level_parser.dart';
import 'package:number_quest/domain/domain.dart';

void main() {
  group('Python Generator Integration with Flutter SumBuddy Engine', () {
    test('Flutter LevelParser parses and PuzzleSolver validates generated Medium collection', () {
      final file = File('generated/medium_collection.json');
      expect(file.existsSync(), isTrue, reason: 'generated/medium_collection.json should exist');

      final jsonContent = file.readAsStringSync();
      final Map<String, dynamic> data = json.decode(jsonContent);

      expect(data['version'], 1);
      expect(data['difficulty'], 'medium');
      final List puzzles = data['puzzles'];
      expect(puzzles.length, greaterThanOrEqualTo(20));

      for (var i = 0; i < puzzles.length; i++) {
        final Map<String, dynamic> puzzleJson = puzzles[i];
        final level = LevelParser.fromJson(puzzleJson);

        expect(level.id, equals(i + 1));
        expect(level.difficulty.toLowerCase(), equals('medium'));
        expect(level.strips.length, inInclusiveRange(4, 6));
        expect(level.blankCount, greaterThanOrEqualTo(3));
        expect(level.tray.length, greaterThanOrEqualTo(level.blankCount));

        // Verify with Flutter's own PuzzleSolver
        final solutionsCount = PuzzleSolver.countSolutions(level, limit: 2);
        expect(
          solutionsCount,
          equals(1),
          reason: 'Level ${level.id} in medium collection must be uniquely solvable in Flutter engine',
        );
      }
    });

    test('Flutter LevelParser parses and PuzzleSolver validates generated Easy collection', () {
      final file = File('generated/easy_collection.json');
      expect(file.existsSync(), isTrue, reason: 'generated/easy_collection.json should exist');

      final jsonContent = file.readAsStringSync();
      final Map<String, dynamic> data = json.decode(jsonContent);

      expect(data['version'], 1);
      expect(data['difficulty'], 'easy');
      final List puzzles = data['puzzles'];
      expect(puzzles.length, greaterThanOrEqualTo(20));

      for (var i = 0; i < puzzles.length; i++) {
        final Map<String, dynamic> puzzleJson = puzzles[i];
        final level = LevelParser.fromJson(puzzleJson);

        expect(level.id, equals(i + 1));
        expect(level.difficulty.toLowerCase(), equals('easy'));
        expect(level.strips.length, inInclusiveRange(2, 4));
        expect(level.blankCount, inInclusiveRange(2, 4));
        expect(level.tray.length, greaterThanOrEqualTo(level.blankCount));

        final solutionsCount = PuzzleSolver.countSolutions(level, limit: 2);
        expect(
          solutionsCount,
          equals(1),
          reason: 'Level ${level.id} in easy collection must be uniquely solvable in Flutter engine',
        );
      }
    });

    test('Flutter LevelParser parses and PuzzleSolver validates generated Hard collection', () {
      final file = File('generated/hard_collection.json');
      expect(file.existsSync(), isTrue, reason: 'generated/hard_collection.json should exist');

      final jsonContent = file.readAsStringSync();
      final Map<String, dynamic> data = json.decode(jsonContent);

      expect(data['version'], 1);
      expect(data['difficulty'], 'hard');
      final List puzzles = data['puzzles'];
      expect(puzzles.length, greaterThanOrEqualTo(20));

      for (var i = 0; i < puzzles.length; i++) {
        final Map<String, dynamic> puzzleJson = puzzles[i];
        final level = LevelParser.fromJson(puzzleJson);

        expect(level.id, equals(i + 1));
        expect(level.difficulty.toLowerCase(), equals('hard'));
        expect(level.strips.length, greaterThanOrEqualTo(6));
        expect(level.blankCount, greaterThanOrEqualTo(4));
        expect(level.tray.length, greaterThanOrEqualTo(level.blankCount));

        // Verify with Flutter's own PuzzleSolver
        final solutionsCount = PuzzleSolver.countSolutions(level, limit: 2);
        expect(
          solutionsCount,
          equals(1),
          reason: 'Level ${level.id} in hard collection must be uniquely solvable in Flutter engine',
        );
      }
    });
  });
}
