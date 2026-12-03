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

    test('All 550 levels across all 3 tiers have valid ground truth math, connected layout, and strictly 1 unique solution', () async {
      for (final tier in DifficultyTier.values) {
        for (var id = 1; id <= tier.totalLevels; id++) {
          final level = (await repository.loadDifficultyLevel(
            tier.displayName,
            id,
          ))!;

          // 1. Verify ground-truth arithmetic for every strip
          for (var sIdx = 0; sIdx < level.strips.length; sIdx++) {
            final strip = level.strips[sIdx];
            final cellA = level.cellAt(strip.aPos)!;
            final cellOp = level.cellAt(strip.opPos)!;
            final cellB = level.cellAt(strip.bPos)!;
            final cellC = level.cellAt(strip.cPos)!;

            expect(
              evalStrip(cellA.value, cellOp.op, cellB.value, cellC.value),
              isTrue,
              reason:
                  'Ground truth arithmetic failed in ${tier.displayName} Level $id, strip $sIdx: ${cellA.value} ${cellOp.op} ${cellB.value} = ${cellC.value}',
            );
          }

          // 2. Verify all strips are connected
          if (level.strips.length > 1) {
            final adj = <int, Set<int>>{};
            for (var i = 0; i < level.strips.length; i++) {
              adj[i] = <int>{};
            }
            for (var i = 0; i < level.strips.length; i++) {
              final numsI = level.strips[i].numberPositions.toSet();
              for (var j = i + 1; j < level.strips.length; j++) {
                final numsJ = level.strips[j].numberPositions.toSet();
                if (numsI.intersection(numsJ).isNotEmpty) {
                  adj[i]!.add(j);
                  adj[j]!.add(i);
                }
              }
            }
            final visited = <int>{};
            final queue = [0];
            while (queue.isNotEmpty) {
              final curr = queue.removeLast();
              if (visited.add(curr)) {
                queue.addAll(adj[curr]!.difference(visited));
              }
            }
            expect(
              visited.length,
              equals(level.strips.length),
              reason: 'Disconnected strips detected in ${tier.displayName} Level $id',
            );
          }

          // 3. Verify unique solvability (countSolutions == 1)
          final solutionCount = PuzzleSolver.countSolutions(level, limit: 2);
          expect(
            solutionCount,
            equals(1),
            reason:
                'Level $id of ${tier.displayName} must have strictly 1 solution, but found $solutionCount',
          );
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

    test(
      'Hard Level 1 is a verified interconnected puzzle and cannot silently revert to legacy 2-equation layout',
      () async {
        final hard1 = (await repository.loadDifficultyLevel('Hard', 1))!;
        expect(hard1.id, 1);
        expect(hard1.difficulty.toLowerCase(), 'hard');

        // Must have 6-9 connected equation strips, NOT the legacy 2 strips
        expect(
          hard1.strips.length,
          inInclusiveRange(6, 9),
          reason: 'Hard Level 1 must have 6–9 equations, found ${hard1.strips.length}',
        );

        // Must have >= 4 blanks and >= 4 shared number cells
        expect(hard1.blankCount, greaterThanOrEqualTo(4));

        final counts = <Pos, int>{};
        for (final s in hard1.strips) {
          for (final p in s.numberPositions) {
            counts[p] = (counts[p] ?? 0) + 1;
          }
        }
        final sharedCells = counts.values.where((c) => c > 1).length;
        expect(
          sharedCells,
          greaterThanOrEqualTo(4),
          reason: 'Hard Level 1 must have >= 4 shared number cells, found $sharedCells',
        );

        // Regression: Must NOT be the old 2-equation puzzle (27 - 7 = 20, 1 + 19 = 20)
        expect(hard1.strips.length == 2, isFalse,
            reason: 'Hard Level 1 must not be a 2-strip puzzle');

        // Uniquely solvable in solver
        expect(PuzzleSolver.isUniquelySolvable(hard1), isTrue);
      },
    );
  });
}
