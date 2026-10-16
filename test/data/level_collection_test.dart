import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:number_quest/data/data.dart';
import 'package:number_quest/domain/domain.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Bundled 500-Level Collection Integrity & Uniqueness', () {
    late AssetLevelRepository repository;

    setUp(() {
      repository = AssetLevelRepository();
    });

    test(
      'Strictly 3 difficulty tiers exist (Easy: 200, Medium: 225, Hard: 125)',
      () {
        expect(DifficultyTier.values.length, 3);
        expect(DifficultyTier.values.map((t) => t.name), [
          'easy',
          'medium',
          'hard',
        ]);
        expect(DifficultyTier.easy.totalLevels, 200);
        expect(DifficultyTier.medium.totalLevels, 225);
        expect(DifficultyTier.hard.totalLevels, 125);
      },
    );

    test('All 550 bundled playable level files exist on disk in assets/levels/<tier>/', () {
      final assetsDir = Directory('assets/levels');
      expect(assetsDir.existsSync(), isTrue);

      var totalFound = 0;
      for (final tier in DifficultyTier.values) {
        final tierDir = Directory('assets/levels/${tier.name}');
        expect(tierDir.existsSync(), isTrue);

        for (var id = 1; id <= tier.totalLevels; id++) {
          final padded = id.toString().padLeft(3, '0');
          final file = File('${tierDir.path}/level_$padded.json');
          expect(
            file.existsSync(),
            isTrue,
            reason: 'Expected ${file.path} to exist',
          );
          totalFound++;
        }
      }
      expect(totalFound, 550);
    });

    test('Every bundled level file parses correctly, has valid metadata and tray data', () async {
      for (final tier in DifficultyTier.values) {
        for (var id = 1; id <= tier.totalLevels; id++) {
          final level = await repository.loadDifficultyLevel(
            tier.displayName,
            id,
          );

          expect(
            level,
            isNotNull,
            reason: 'Failed to load level $id for tier ${tier.displayName}',
          );
          expect(level!.id, equals(id));
          expect(
            level.difficulty.toLowerCase(),
            equals(tier.displayName.toLowerCase()),
          );
          expect(level.strips, isNotEmpty);
          expect(level.blankCount, greaterThanOrEqualTo(1));
          expect(level.tray.length, greaterThanOrEqualTo(level.blankCount));

          // Verify every strip cell is within grid bounds
          for (final strip in level.strips) {
            expect(strip.cells.length, 5);
            for (final pos in strip.cells) {
              expect(pos.r, inInclusiveRange(0, level.rows - 1));
              expect(pos.c, inInclusiveRange(0, level.cols - 1));
              expect(level.cellAt(pos), isNotNull);
            }
          }
        }
      }
    });

    test('Canonical puzzle representations are 100% unique across all 550 levels (0 duplicates)', () async {
      final seenCanonicalKeys = <String>{};

      for (final tier in DifficultyTier.values) {
        for (var id = 1; id <= tier.totalLevels; id++) {
          final level = (await repository.loadDifficultyLevel(
            tier.displayName,
            id,
          ))!;

          final key = level.canonicalKey;
          expect(
            seenCanonicalKeys.contains(key),
            isFalse,
            reason:
                'Duplicate puzzle detected at ${tier.displayName} Level $id',
          );
          seenCanonicalKeys.add(key);
        }
      }

      expect(seenCanonicalKeys.length, 550);
    });

    test('Sample set across all 3 tiers has strictly 1 unique solution according to PuzzleSolver', () async {
      // Test key indices across all three tiers
      for (final tier in DifficultyTier.values) {
        final sampleIds = [1, 2, 5, 10, 25, 50, tier.totalLevels];
        for (final id in sampleIds) {
          final level = (await repository.loadDifficultyLevel(
            tier.displayName,
            id,
          ))!;

          final solutionCount = PuzzleSolver.countSolutions(level, limit: 2);
          expect(
            solutionCount,
            equals(1),
            reason:
                'Level $id of ${tier.displayName} must have strictly 1 solution, but found $solutionCount',
          );
          expect(PuzzleSolver.isUniquelySolvable(level), isTrue);
        }
      }
    });

    test(
      'Non-existent level IDs and legacy tiers return null safely',
      () async {
        // Past tier bounds
        final missingEasy = await repository.loadDifficultyLevel('Easy', 201);
        expect(missingEasy, isNull);

        final missingMedium = await repository.loadDifficultyLevel(
          'Medium',
          226,
        );
        expect(missingMedium, isNull);

        final missingHard = await repository.loadDifficultyLevel('Hard', 126);
        expect(missingHard, isNull);

        // Legacy tiers completely rejected
        final expertLevel = await repository.loadDifficultyLevel('Expert', 1);
        expect(expertLevel, isNull);

        final extraLevel = await repository.loadDifficultyLevel('Extra', 1);
        expect(extraLevel, isNull);
      },
    );

    test(
      'Existing test fixtures are preserved and not mixed into playable levels',
      () async {
        expect(
          File('assets/levels/valid_unique_level.json').existsSync(),
          isTrue,
        );
        expect(
          File('assets/levels/impossible_level.json').existsSync(),
          isTrue,
        );
        expect(File('assets/levels/ambiguous_level.json').existsSync(), isTrue);
        expect(File('assets/levels/malformed_level.json').existsSync(), isTrue);

        // Easy 1 matches valid_unique_level.json
        final easy1 = (await repository.loadDifficultyLevel('Easy', 1))!;
        final fixture = await repository.loadLevel(
          'assets/levels/valid_unique_level.json',
        );

        expect(easy1.id, equals(fixture.id));
        expect(easy1.strips.length, equals(fixture.strips.length));
        expect(easy1.tray, equals(fixture.tray));
      },
    );
  });
}
