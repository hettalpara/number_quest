import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/data/models/level_parser.dart';
import 'package:number_quest/domain/models/models.dart';
import 'package:number_quest/domain/rules/rules.dart';
import 'package:number_quest/domain/solver/puzzle_solver.dart';

void main() {
  group('Cross-Platform Arithmetic & Solver Consistency (Flutter vs Python)', () {
    test('1. Basic arithmetic operations agree across engines', () {
      expect(evalStrip(7, '+', 8, 15), isTrue);
      expect(evalStrip(20, '-', 6, 14), isTrue);
      expect(evalStrip(4, 'x', 7, 28), isTrue);
      expect(evalStrip(4, '*', 7, 28), isTrue);
      expect(evalStrip(36, '/', 6, 6), isTrue);

      // Inexact division must be rejected
      expect(evalStrip(7, '/', 2, 3), isFalse);
      expect(evalStrip(10, '/', 3, 3), isFalse);

      // Division by zero must be rejected
      expect(evalStrip(10, '/', 0, 0), isFalse);
    });

    test('2. Easy Level 12 problem reproduction: rejects 4 - 10 = 1', () {
      // Horizontal: 11 + 4 = 15 (true)
      expect(evalStrip(11, '+', 4, 15), isTrue);

      // Vertical: 4 - 10 = 1 (FALSE / Contradictory)
      expect(evalStrip(4, '-', 10, 1), isFalse);
    });

    test('3. Shared-cell consistency and victory evaluation', () {
      // Construct Cross-2: 4 + 11 = 15 (H) and 11 - 10 = 1 (V)
      final grid = List.generate(
        6,
        (_) => List.generate(5, (_) => Cell.empty()),
      );

      // Horizontal: (1, 0) + (1, 2) = (1, 4)
      grid[1][0] = Cell.number(value: 4, isBlank: false);
      grid[1][1] = Cell.op('+');
      grid[1][2] = Cell.number(value: 11, isBlank: true); // shared blank
      grid[1][3] = Cell.equals();
      grid[1][4] = Cell.number(value: 15, isBlank: true);

      // Vertical: (1, 2) - (3, 2) = (5, 2)
      grid[2][2] = Cell.op('-');
      grid[3][2] = Cell.number(value: 10, isBlank: false);
      grid[4][2] = Cell.equals();
      grid[5][2] = Cell.number(value: 1, isBlank: false);

      final strips = [
        Strip([Pos(1, 0), Pos(1, 1), Pos(1, 2), Pos(1, 3), Pos(1, 4)]),
        Strip([Pos(1, 2), Pos(2, 2), Pos(3, 2), Pos(4, 2), Pos(5, 2)]),
      ];

      final level = Level(
        id: 12,
        difficulty: 'Easy',
        rows: 6,
        cols: 5,
        grid: grid,
        strips: strips,
        tray: [11, 15],
      );

      // Uniquely solvable: exactly 1 solution
      expect(PuzzleSolver.countSolutions(level, limit: 2), equals(1));
    });

    test('4. Easy Level 12 asset JSON loads and validates in Flutter', () {
      const easy12Json = '''{
  "schemaVersion": 1,
  "id": 12,
  "difficulty": "Easy",
  "rows": 6,
  "cols": 5,
  "cells": [
    {"r": 1, "c": 0, "t": "n", "v": 4, "blank": false},
    {"r": 1, "c": 1, "t": "o", "op": "+"},
    {"r": 1, "c": 2, "t": "n", "v": 11, "blank": true},
    {"r": 1, "c": 3, "t": "e"},
    {"r": 1, "c": 4, "t": "n", "v": 15, "blank": true},
    {"r": 2, "c": 2, "t": "o", "op": "-"},
    {"r": 3, "c": 2, "t": "n", "v": 10, "blank": false},
    {"r": 4, "c": 2, "t": "e"},
    {"r": 5, "c": 2, "t": "n", "v": 1, "blank": false}
  ],
  "strips": [
    [[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]],
    [[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]]
  ],
  "tray": [11, 15]
}''';

      final level = LevelParser.fromJson(jsonDecode(easy12Json));
      expect(level.id, equals(12));
      expect(level.difficulty, equals('Easy'));
      expect(level.tray, containsAll([11, 15]));
      expect(PuzzleSolver.countSolutions(level, limit: 2), equals(1));
    });
  });
}
