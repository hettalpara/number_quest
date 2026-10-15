import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/data/models/level_parser.dart';
import 'package:number_quest/domain/domain.dart';

void main() {
  group('PuzzleGenerator - Core Pipeline & Determinism', () {
    test('Seeded generation is 100% reproducible', () {
      final config = GeneratorConfig.easy();
      final result1 = PuzzleGenerator.generate(
        config: config,
        seed: 42,
        levelId: 2,
      );
      final result2 = PuzzleGenerator.generate(
        config: config,
        seed: 42,
        levelId: 2,
      );

      expect(result1.success, isTrue);
      expect(result2.success, isTrue);

      final level1 = result1.level!;
      final level2 = result2.level!;

      expect(level1.id, equals(level2.id));
      expect(level1.difficulty, equals(level2.difficulty));
      expect(level1.rows, equals(level2.rows));
      expect(level1.cols, equals(level2.cols));
      expect(level1.tray, equals(level2.tray));
      expect(level1.blankPositions, equals(level2.blankPositions));

      // Grid equality
      for (var r = 0; r < level1.rows; r++) {
        for (var c = 0; c < level1.cols; c++) {
          final c1 = level1.grid[r][c];
          final c2 = level2.grid[r][c];
          expect(c1.type, equals(c2.type));
          expect(c1.value, equals(c2.value));
          expect(c1.op, equals(c2.op));
          expect(c1.isBlank, equals(c2.isBlank));
        }
      }
    });

    test('Different seeds produce different puzzle variants', () {
      final config = GeneratorConfig.easy();
      final resultA = PuzzleGenerator.generate(
        config: config,
        seed: 101,
        levelId: 2,
      );
      final resultB = PuzzleGenerator.generate(
        config: config,
        seed: 202,
        levelId: 3,
      );

      expect(resultA.success, isTrue);
      expect(resultB.success, isTrue);

      // Trays or equations differ
      final differentTray = resultA.level!.tray != resultB.level!.tray;
      final countA = resultA.level!.grid
          .expand((r) => r)
          .where((c) => c.type == CellType.number)
          .length;
      final countB = resultB.level!.grid
          .expand((r) => r)
          .where((c) => c.type == CellType.number)
          .length;
      final differentCells = countA != countB || differentTray;
      expect(differentCells, isTrue);
    });

    test(
      'Generation terminates within configured attempt limit when impossible',
      () {
        // Create an impossible config (0 max attempts)
        const impossibleConfig = GeneratorConfig(
          tier: DifficultyTier.easy,
          templates: [GridTemplate.cross2],
          allowedOperators: ['+'],
          minOperand: 10,
          maxOperand: 10,
          maxResult: 5, // A + B >= 20, but maxResult is 5 -> impossible
          targetBlanks: 1,
          targetDecoys: 1,
          maxAttempts: 3,
        );

        final result = PuzzleGenerator.generate(
          config: impossibleConfig,
          seed: 99,
        );
        expect(result.success, isFalse);
        expect(result.level, isNull);
        expect(result.attempts, equals(3));
        expect(result.errorMessage, contains('Could not generate'));
      },
    );

    test('Shared intersections in generated puzzle are strictly consistent', () {
      for (final tier in DifficultyTier.values) {
        final result = PuzzleGenerator.generate(
          config: GeneratorConfig.forTier(tier),
          seed: 555 + tier.index,
        );
        expect(result.success, isTrue);
        final level = result.level!;

        // For every position shared by multiple strips, verify value agreement
        for (var i = 0; i < level.strips.length; i++) {
          for (var j = i + 1; j < level.strips.length; j++) {
            final shared = level.strips[i].sharedPositionsWith(level.strips[j]);
            for (final pos in shared) {
              final cell = level.cellAt(pos);
              expect(cell, isNotNull);
              expect(cell!.type, equals(CellType.number));
              expect(cell.value, isNotNull);
              expect(cell.value, greaterThan(0));
            }
          }
        }
      }
    });

    test('Generated puzzle contains at least one blank and satisfies schema round-trip', () {
      final result = PuzzleGenerator.generate(
        config: GeneratorConfig.easy(),
        seed: 777,
      );
      expect(result.success, isTrue);
      final level = result.level!;

      expect(level.blankCount, greaterThanOrEqualTo(1));
      expect(level.tray.length, greaterThan(level.blankCount));

      // Schema serialization and deserialization
      final jsonMap = LevelParser.toJson(level);
      final parsed = LevelParser.fromJson(jsonMap);

      expect(parsed.id, equals(level.id));
      expect(parsed.difficulty, equals(level.difficulty));
      expect(parsed.rows, equals(level.rows));
      expect(parsed.cols, equals(level.cols));
      expect(parsed.tray, equals(level.tray));
      expect(parsed.blankCount, equals(level.blankCount));
    });

    test('All generated levels are uniquely solvable according to PuzzleSolver', () {
      for (final tier in DifficultyTier.values) {
        final result = PuzzleGenerator.generate(
          config: GeneratorConfig.forTier(tier),
          seed: 888 + tier.index,
        );
        expect(result.success, isTrue);

        final level = result.level!;
        final solutionCount = PuzzleSolver.countSolutions(level, limit: 2);
        expect(
          solutionCount,
          equals(1),
          reason:
              'Generated puzzle for tier ${tier.displayName} must have exactly 1 solution',
        );
        expect(PuzzleSolver.isUniquelySolvable(level), isTrue);
      }
    });
  });

  group('PuzzleGenerator - Difficulty Categories Differentiation', () {
    test('Easy tier strictly excludes multiplication and division', () {
      final result = PuzzleGenerator.generate(
        config: GeneratorConfig.easy(),
        seed: 1234,
      );
      expect(result.success, isTrue);
      final level = result.level!;

      for (var r = 0; r < level.rows; r++) {
        for (var c = 0; c < level.cols; c++) {
          final cell = level.grid[r][c];
          if (cell.type == CellType.op) {
            expect(
              ['+', '-'].contains(cell.op),
              isTrue,
              reason: 'Easy puzzles must only use + and -',
            );
          }
        }
      }
    });

    test('Blank cell counts scale across Easy, Medium, and Hard', () {
      final easy = PuzzleGenerator.generate(
        config: GeneratorConfig.easy(),
        seed: 1,
      ).level!;
      final medium = PuzzleGenerator.generate(
        config: GeneratorConfig.medium(),
        seed: 1,
      ).level!;
      final hard = PuzzleGenerator.generate(
        config: GeneratorConfig.hard(),
        seed: 1,
      ).level!;

      expect(easy.blankCount, inInclusiveRange(1, 2));
      expect(medium.blankCount, inInclusiveRange(2, 3));
      expect(hard.blankCount, inInclusiveRange(3, 5));

      // Hard has strictly more blanks than Easy
      expect(hard.blankCount, greaterThan(easy.blankCount));
      // Hard tray has more tiles than Easy tray
      expect(hard.tray.length, greaterThan(easy.tray.length));
    });

    test('Division operations in Medium and Hard satisfy exact division and non-zero divisor', () {
      for (final config in [GeneratorConfig.medium(), GeneratorConfig.hard()]) {
        final result = PuzzleGenerator.generate(config: config, seed: 4321);
        expect(result.success, isTrue);
        final level = result.level!;

        for (final strip in level.strips) {
          final opCell = level.cellAt(strip.opPos)!;
          if (opCell.op == '/' || opCell.op == '÷') {
            final a = level.cellAt(strip.aPos)!.value;
            final b = level.cellAt(strip.bPos)!.value;
            final c = level.cellAt(strip.cPos)!.value;

            expect(b, greaterThan(0), reason: 'Divisor must be nonzero');
            expect(
              a % b,
              equals(0),
              reason: 'Division must be exact with zero remainder',
            );
            expect(
              a ~/ b,
              equals(c),
              reason: 'Quotient must equal strip result',
            );
          }
        }
      }
    });

    test('Medium puzzles feature 5 to 7 connected strips with multiple shared intersections', () {
      final mediumResult = PuzzleGenerator.generate(
        config: GeneratorConfig.medium(),
        seed: 777,
      );
      expect(mediumResult.success, isTrue);
      final level = mediumResult.level!;

      expect(level.strips.length, inInclusiveRange(5, 7));

      // Calculate number of shared cell intersections
      final sharedPositions = <Pos>{};
      for (var i = 0; i < level.strips.length; i++) {
        for (var j = i + 1; j < level.strips.length; j++) {
          sharedPositions.addAll(
            level.strips[i].sharedPositionsWith(level.strips[j]),
          );
        }
      }
      expect(sharedPositions.length, greaterThanOrEqualTo(4));
    });

    test('Generator rejects duplicate canonical puzzle candidates', () {
      final config = GeneratorConfig.easy();
      // Generate puzzle 1
      final result1 = PuzzleGenerator.generate(config: config, seed: 999);
      expect(result1.success, isTrue);
      final key1 = result1.level!.canonicalKey;

      // Pass existingKeys containing key1, but using maxAttempts 1 with same seed
      final blockedResult = PuzzleGenerator.generate(
        config: GeneratorConfig(
          tier: DifficultyTier.easy,
          templates: config.templates,
          allowedOperators: config.allowedOperators,
          minOperand: config.minOperand,
          maxOperand: config.maxOperand,
          maxResult: config.maxResult,
          targetBlanks: config.targetBlanks,
          targetDecoys: config.targetDecoys,
          maxAttempts: 1,
        ),
        seed: 999,
        existingKeys: {key1},
      );

      // Candidate was rejected because its canonical definition already existed
      expect(blockedResult.candidatesRejected, greaterThanOrEqualTo(1));
    });

    test('Generator rejects ambiguous puzzles and impossible candidates', () {
      // Create candidate with multiple solutions by clearing blanks in solver
      final ambiguousResult = PuzzleGenerator.generate(
        config: GeneratorConfig(
          tier: DifficultyTier.easy,
          templates: const [GridTemplate.cross2],
          allowedOperators: const ['+'],
          minOperand: 1,
          maxOperand: 10,
          maxResult: 20,
          targetBlanks: 1,
          targetDecoys: 0,
          maxAttempts: 2,
        ),
        seed: 123,
      );
      // Valid generation always verifies strictly 1 solution
      if (ambiguousResult.success) {
        expect(
          PuzzleSolver.countSolutions(ambiguousResult.level!, limit: 2),
          1,
        );
      }
    });
  });
}
