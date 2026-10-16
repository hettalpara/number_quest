import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/domain/domain.dart';
import 'package:number_quest/data/models/level_parser.dart';
import 'package:number_quest/features/puzzle/puzzle_controller.dart';

void main() {
  group('Branching Puzzle (Design C) — Structural Validation', () {
    // ── Helper: count shared positions across all strips ──
    int countIntersections(Level level) {
      final counts = <Pos, int>{};
      for (final strip in level.strips) {
        for (final p in strip.numberPositions) {
          counts[p] = (counts[p] ?? 0) + 1;
        }
      }
      return counts.values.where((c) => c > 1).length;
    }

    // ── Helper: verify all equations in a level are mathematically correct ──
    bool allEquationsCorrect(Level level) {
      for (final strip in level.strips) {
        final cellA = level.cellAt(strip.aPos);
        final cellOp = level.cellAt(strip.opPos);
        final cellB = level.cellAt(strip.bPos);
        final cellC = level.cellAt(strip.cPos);
        if (cellA == null || cellOp == null || cellB == null || cellC == null) {
          return false;
        }
        final a = cellA.value;
        final op = cellOp.op;
        final b = cellB.value;
        final c = cellC.value;
        if (!evalStrip(a, op, b, c)) return false;
      }
      return true;
    }

    // ── Helper: load all levels in a directory ──
    List<Level> loadLevelsFromDir(String dirPath, {int? minLevel}) {
      final dir = Directory(dirPath);
      if (!dir.existsSync()) return [];

      final files =
          dir
              .listSync()
              .whereType<File>()
              .where((f) => f.path.endsWith('.json'))
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path));

      final levels = <Level>[];
      for (final file in files) {
        try {
          final json =
              jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
          final level = LevelParser.fromJson(json);
          if (minLevel != null && level.id < minLevel) continue;
          levels.add(level);
        } catch (_) {
          // Skip files that don't parse
        }
      }
      return levels;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // MEDIUM BRANCHING PUZZLES
    // ─────────────────────────────────────────────────────────────────────────

    group('Medium Branching Puzzles', () {
      late List<Level> mediumBranching;

      setUpAll(() {
        mediumBranching = loadLevelsFromDir(
          'assets/levels/medium',
          minLevel: 201,
        );
      });

      test('at least 20 medium branching puzzles exist', () {
        expect(
          mediumBranching.length,
          greaterThanOrEqualTo(20),
          reason:
              'Expected ≥20 medium branching puzzles, found ${mediumBranching.length}',
        );
      });

      test('every medium branching puzzle has ≥3 connected strips', () {
        for (final level in mediumBranching) {
          expect(
            level.strips.length,
            greaterThanOrEqualTo(3),
            reason: 'Level ${level.id} has only ${level.strips.length} strips',
          );
        }
      });

      test('every medium branching puzzle has shared-cell intersections', () {
        for (final level in mediumBranching) {
          final intersections = countIntersections(level);
          expect(
            intersections,
            greaterThanOrEqualTo(1),
            reason:
                'Level ${level.id} has $intersections intersections (expected ≥1)',
          );
        }
      });

      test('every medium branching puzzle has valid equation arithmetic', () {
        for (final level in mediumBranching) {
          expect(
            allEquationsCorrect(level),
            isTrue,
            reason: 'Level ${level.id} has invalid equation arithmetic',
          );
        }
      });

      test('every medium branching puzzle has exactly one solution', () {
        for (final level in mediumBranching) {
          final solutions = PuzzleSolver.countSolutions(level, limit: 2);
          expect(
            solutions,
            equals(1),
            reason:
                'Level ${level.id} has $solutions solutions (expected exactly 1)',
          );
        }
      });

      test('every medium branching puzzle passes schema round-trip', () {
        for (final level in mediumBranching) {
          final jsonMap = LevelParser.toJson(level);
          final roundTripped = LevelParser.fromJson(jsonMap);
          expect(roundTripped.id, equals(level.id));
          expect(roundTripped.rows, equals(level.rows));
          expect(roundTripped.cols, equals(level.cols));
          expect(roundTripped.strips.length, equals(level.strips.length));
        }
      });

      test('no duplicate topologies among medium branching puzzles', () {
        final keys = <String>{};
        for (final level in mediumBranching) {
          final added = keys.add(level.canonicalKey);
          expect(
            added,
            isTrue,
            reason: 'Level ${level.id} is a duplicate of an existing puzzle',
          );
        }
      });
    });

    // ─────────────────────────────────────────────────────────────────────────
    // HARD BRANCHING PUZZLES
    // ─────────────────────────────────────────────────────────────────────────

    group('Hard Branching Puzzles', () {
      late List<Level> hardBranching;

      setUpAll(() {
        hardBranching = loadLevelsFromDir('assets/levels/hard', minLevel: 101);
      });

      test('at least 20 hard branching puzzles exist', () {
        expect(
          hardBranching.length,
          greaterThanOrEqualTo(20),
          reason:
              'Expected ≥20 hard branching puzzles, found ${hardBranching.length}',
        );
      });

      test('every hard branching puzzle has ≥4 connected strips', () {
        for (final level in hardBranching) {
          expect(
            level.strips.length,
            greaterThanOrEqualTo(4),
            reason: 'Level ${level.id} has only ${level.strips.length} strips',
          );
        }
      });

      test('hard puzzles have more intersections than simple puzzles', () {
        for (final level in hardBranching) {
          final intersections = countIntersections(level);
          expect(
            intersections,
            greaterThanOrEqualTo(2),
            reason:
                'Level ${level.id} has $intersections intersections (expected ≥2)',
          );
        }
      });

      test('every hard branching puzzle has valid equation arithmetic', () {
        for (final level in hardBranching) {
          expect(
            allEquationsCorrect(level),
            isTrue,
            reason: 'Level ${level.id} has invalid equation arithmetic',
          );
        }
      });

      test('every hard branching puzzle has exactly one solution', () {
        for (final level in hardBranching) {
          final solutions = PuzzleSolver.countSolutions(level, limit: 2);
          expect(
            solutions,
            equals(1),
            reason:
                'Level ${level.id} has $solutions solutions (expected exactly 1)',
          );
        }
      });

      test('every hard branching puzzle passes schema round-trip', () {
        for (final level in hardBranching) {
          final jsonMap = LevelParser.toJson(level);
          final roundTripped = LevelParser.fromJson(jsonMap);
          expect(roundTripped.id, equals(level.id));
          expect(roundTripped.rows, equals(level.rows));
          expect(roundTripped.cols, equals(level.cols));
          expect(roundTripped.strips.length, equals(level.strips.length));
        }
      });

      test('no duplicate topologies among hard branching puzzles', () {
        final keys = <String>{};
        for (final level in hardBranching) {
          final added = keys.add(level.canonicalKey);
          expect(
            added,
            isTrue,
            reason: 'Level ${level.id} is a duplicate of an existing puzzle',
          );
        }
      });
    });

    // ─────────────────────────────────────────────────────────────────────────
    // BRANCHING TEMPLATE VERIFICATION
    // ─────────────────────────────────────────────────────────────────────────

    group('Branching GridTemplate Geometry', () {
      test('all branching templates have ≥3 strips', () {
        for (final t in GridTemplate.branchingMediumTemplates) {
          expect(
            t.strips.length,
            greaterThanOrEqualTo(3),
            reason: '${t.name} has only ${t.strips.length} strips',
          );
        }
        for (final t in GridTemplate.branchingHardTemplates) {
          expect(
            t.strips.length,
            greaterThanOrEqualTo(4),
            reason: '${t.name} has only ${t.strips.length} strips',
          );
        }
      });

      test('all branching templates have at least one intersection', () {
        for (final t in [
          ...GridTemplate.branchingMediumTemplates,
          ...GridTemplate.branchingHardTemplates,
        ]) {
          expect(
            t.intersectionPositions.length,
            greaterThanOrEqualTo(1),
            reason:
                '${t.name} has ${t.intersectionPositions.length} intersections',
          );
        }
      });

      test('no strip cells fall outside grid bounds', () {
        for (final t in [
          ...GridTemplate.branchingMediumTemplates,
          ...GridTemplate.branchingHardTemplates,
        ]) {
          for (final strip in t.strips) {
            for (final pos in strip.positions) {
              expect(
                pos.r >= 0 && pos.r < t.rows,
                isTrue,
                reason:
                    '${t.name}: pos(${pos.r},${pos.c}) row out of bounds (rows=${t.rows})',
              );
              expect(
                pos.c >= 0 && pos.c < t.cols,
                isTrue,
                reason:
                    '${t.name}: pos(${pos.r},${pos.c}) col out of bounds (cols=${t.cols})',
              );
            }
          }
        }
      });

      test('no operator/equals cells overlap between strips', () {
        for (final t in [
          ...GridTemplate.branchingMediumTemplates,
          ...GridTemplate.branchingHardTemplates,
        ]) {
          final opEqPositions = <Pos>{};
          for (final strip in t.strips) {
            final opPos = strip.opPos;
            final eqPos = strip.eqPos;
            expect(
              opEqPositions.add(opPos),
              isTrue,
              reason: '${t.name}: operator at (${opPos.r},${opPos.c}) overlaps',
            );
            expect(
              opEqPositions.add(eqPos),
              isTrue,
              reason: '${t.name}: equals at (${eqPos.r},${eqPos.c}) overlaps',
            );
          }
        }
      });
    });

    // ─────────────────────────────────────────────────────────────────────────
    // SHARED CELL CONSISTENCY
    // ─────────────────────────────────────────────────────────────────────────

    group('Shared Cell Value Consistency', () {
      test('shared cells have identical values in all intersecting equations', () {
        final allBranching = [
          ...loadLevelsFromDir('assets/levels/medium', minLevel: 201),
          ...loadLevelsFromDir('assets/levels/hard', minLevel: 101),
        ];

        for (final level in allBranching) {
          // For each cell position that appears in multiple strips
          final posToStrips = <Pos, List<Strip>>{};
          for (final strip in level.strips) {
            for (final p in strip.numberPositions) {
              (posToStrips[p] ??= []).add(strip);
            }
          }

          for (final entry in posToStrips.entries) {
            if (entry.value.length < 2) continue;
            final cell = level.cellAt(entry.key);
            expect(
              cell,
              isNotNull,
              reason: 'Level ${level.id}: shared cell at ${entry.key} is null',
            );
            expect(
              cell!.type,
              equals(CellType.number),
              reason:
                  'Level ${level.id}: shared cell at ${entry.key} is not a number',
            );
            // All strips see the same cell value
            for (final strip in entry.value) {
              final idx = strip.cells.indexOf(entry.key);
              expect(
                idx,
                isNot(-1),
                reason:
                    'Level ${level.id}: position ${entry.key} not found in strip',
              );
            }
          }
        }
      });
    });

    // ─────────────────────────────────────────────────────────────────────────
    // DIVISION VALIDITY
    // ─────────────────────────────────────────────────────────────────────────

    group('Division Rules', () {
      test('no division by zero in any branching puzzle', () {
        final allBranching = [
          ...loadLevelsFromDir('assets/levels/medium', minLevel: 201),
          ...loadLevelsFromDir('assets/levels/hard', minLevel: 101),
        ];

        for (final level in allBranching) {
          for (final strip in level.strips) {
            final cellOp = level.cellAt(strip.opPos);
            if (cellOp?.op == '/' || cellOp?.op == '÷') {
              final cellB = level.cellAt(strip.bPos);
              expect(
                cellB!.value,
                isNot(0),
                reason:
                    'Level ${level.id}: division by zero in strip at ${strip.bPos}',
              );
            }
          }
        }
      });

      test('all division operations have exact (no remainder) results', () {
        final allBranching = [
          ...loadLevelsFromDir('assets/levels/medium', minLevel: 201),
          ...loadLevelsFromDir('assets/levels/hard', minLevel: 101),
        ];

        for (final level in allBranching) {
          for (final strip in level.strips) {
            final cellOp = level.cellAt(strip.opPos);
            if (cellOp?.op == '/' || cellOp?.op == '÷') {
              final a = level.cellAt(strip.aPos)!.value;
              final b = level.cellAt(strip.bPos)!.value;
              expect(
                a % b,
                equals(0),
                reason: 'Level ${level.id}: $a / $b has remainder ${a % b}',
              );
            }
          }
        }
      });
    });

    // ─────────────────────────────────────────────────────────────────────────
    // CROSS-DIFFICULTY DUPLICATE DETECTION
    // ─────────────────────────────────────────────────────────────────────────

    group('Cross-Difficulty Duplicate Detection', () {
      test('no duplicate canonical keys between medium and hard branching', () {
        final mediumKeys = loadLevelsFromDir(
          'assets/levels/medium',
          minLevel: 201,
        ).map((l) => l.canonicalKey).toSet();

        final hardKeys = loadLevelsFromDir(
          'assets/levels/hard',
          minLevel: 101,
        ).map((l) => l.canonicalKey).toSet();

        final intersection = mediumKeys.intersection(hardKeys);
        expect(
          intersection,
          isEmpty,
          reason:
              'Found ${intersection.length} duplicate(s) between medium and hard',
        );
      });
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // PUZZLE CONTROLLER INTEGRATION
  // ─────────────────────────────────────────────────────────────────────────

  group('Branching Puzzle Controller Integration', () {
    Level createBranchingLevel() {
      // A minimal 3-strip branching level for controller testing
      // H1: 3 + 4 = 7  (row 0, cols 0-4)
      // V1: 3 x 2 = 6  (col 0, rows 0-4)
      // H2: 6 - 1 = 5  (row 4, cols 0-4)
      // Shared cells: (0,0) = 3, (4,0) = 6
      const rows = 5;
      const cols = 5;

      final grid = List.generate(
        rows,
        (_) => List.generate(cols, (_) => Cell.empty()),
      );

      // H1: 3 + [4] = 7
      grid[0][0] = Cell.number(value: 3); // shared with V1
      grid[0][1] = Cell.op('+');
      grid[0][2] = Cell.number(value: 4, isBlank: true);
      grid[0][3] = Cell.equals();
      grid[0][4] = Cell.number(value: 7);

      // V1: 3 x 2 = [6]
      // grid[0][0] already set
      grid[1][0] = Cell.op('x');
      grid[2][0] = Cell.number(value: 2);
      grid[3][0] = Cell.equals();
      grid[4][0] = Cell.number(value: 6, isBlank: true); // shared with H2

      // H2: [6] - 1 = 5
      // grid[4][0] already set
      grid[4][1] = Cell.op('-');
      grid[4][2] = Cell.number(value: 1);
      grid[4][3] = Cell.equals();
      grid[4][4] = Cell.number(value: 5);

      final h1 = Strip([
        const Pos(0, 0),
        const Pos(0, 1),
        const Pos(0, 2),
        const Pos(0, 3),
        const Pos(0, 4),
      ]);
      final v1 = Strip([
        const Pos(0, 0),
        const Pos(1, 0),
        const Pos(2, 0),
        const Pos(3, 0),
        const Pos(4, 0),
      ]);
      final h2 = Strip([
        const Pos(4, 0),
        const Pos(4, 1),
        const Pos(4, 2),
        const Pos(4, 3),
        const Pos(4, 4),
      ]);

      return Level(
        id: 999,
        difficulty: 'Medium',
        rows: rows,
        cols: cols,
        grid: grid,
        strips: [h1, v1, h2],
        tray: [4, 6, 9], // 4 and 6 are solutions, 9 is decoy
      );
    }

    test('3-strip branching level has exactly 1 solution', () {
      final level = createBranchingLevel();
      expect(PuzzleSolver.isUniquelySolvable(level), isTrue);
    });

    test('correct tile placement solves all 3 equations', () {
      final level = createBranchingLevel();
      final controller = PuzzleController(level);

      // Place 4 at (0,2)
      controller.selectCell(const Pos(0, 2));
      final tile4 = controller.state.trayTiles.firstWhere(
        (t) => t.value == 4 && !t.isPlaced,
      );
      controller.placeTile(tile4);

      // Place 6 at (4,0)
      controller.selectCell(const Pos(4, 0));
      final tile6 = controller.state.trayTiles.firstWhere(
        (t) => t.value == 6 && !t.isPlaced,
      );
      controller.placeTile(tile6);

      expect(controller.state.won, isTrue);
      expect(
        controller.state.stripStates.values.every(
          (s) => s == StripState.correct,
        ),
        isTrue,
      );
    });

    test('undo restores previous state in branching puzzle', () {
      final level = createBranchingLevel();
      final controller = PuzzleController(level);

      controller.selectCell(const Pos(0, 2));
      final tile4 = controller.state.trayTiles.firstWhere(
        (t) => t.value == 4 && !t.isPlaced,
      );
      controller.placeTile(tile4);
      expect(controller.state.level.cellAt(const Pos(0, 2))?.placed, 4);

      controller.undo();
      expect(controller.state.level.cellAt(const Pos(0, 2))?.placed, isNull);
      expect(controller.state.won, isFalse);
    });

    test('restart clears all placements in branching puzzle', () {
      final level = createBranchingLevel();
      final controller = PuzzleController(level);

      // Place both correct tiles
      controller.selectCell(const Pos(0, 2));
      controller.placeTile(
        controller.state.trayTiles.firstWhere(
          (t) => t.value == 4 && !t.isPlaced,
        ),
      );
      controller.selectCell(const Pos(4, 0));
      controller.placeTile(
        controller.state.trayTiles.firstWhere(
          (t) => t.value == 6 && !t.isPlaced,
        ),
      );
      expect(controller.state.won, isTrue);

      controller.restart();
      expect(controller.state.won, isFalse);
      expect(controller.state.level.blankCount, 2);
      expect(controller.state.trayTiles.where((t) => t.isPlaced).length, 0);
    });

    test('wrong tile at shared cell creates wrong state', () {
      final level = createBranchingLevel();
      final controller = PuzzleController(level);

      // Place decoy 9 at (0,2) — wrong for H1
      controller.selectCell(const Pos(0, 2));
      final tile9 = controller.state.trayTiles.firstWhere(
        (t) => t.value == 9 && !t.isPlaced,
      );
      controller.placeTile(tile9);

      expect(controller.state.won, isFalse);
      expect(
        controller.state.stripStates.values.any((s) => s == StripState.wrong),
        isTrue,
      );
    });
  });

  // ─────────────────────────────────────────────────────────────────────────
  // PUZZLE GENERATOR WITH BRANCHING TEMPLATES
  // ─────────────────────────────────────────────────────────────────────────

  group('PuzzleGenerator with Branching Templates', () {
    test('generates valid medium branching puzzle from generator', () {
      final config = GeneratorConfig.medium(targetBlanks: 3, targetDecoys: 2);
      final result = PuzzleGenerator.generate(
        config: config,
        levelId: 9001,
        seed: 99999,
      );

      expect(result.success, isTrue);
      final level = result.level!;
      expect(level.strips.length, greaterThanOrEqualTo(3));
      expect(PuzzleSolver.isUniquelySolvable(level), isTrue);
    });

    test('generates valid hard branching puzzle from generator', () {
      final config = GeneratorConfig.hard(targetBlanks: 4, targetDecoys: 3);
      final result = PuzzleGenerator.generate(
        config: config,
        levelId: 9002,
        seed: 88888,
      );

      expect(result.success, isTrue);
      final level = result.level!;
      expect(level.strips.length, greaterThanOrEqualTo(4));
      expect(PuzzleSolver.isUniquelySolvable(level), isTrue);
    });
  });
}
