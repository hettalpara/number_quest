// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:number_quest/data/models/level_parser.dart';
import 'package:number_quest/domain/domain.dart';

void main() async {
  print('================================================================');
  print('Number Quest — 500 Unique Level Generation & Verification Pipeline');
  print('================================================================');

  final overallStopwatch = Stopwatch()..start();

  final baseDir = Directory('assets/levels');
  if (!baseDir.existsSync()) {
    baseDir.createSync(recursive: true);
  }

  // Ensure 3 difficulty directories exist
  final easyDir = Directory('assets/levels/easy')..createSync(recursive: true);
  final mediumDir = Directory('assets/levels/medium')
    ..createSync(recursive: true);
  final hardDir = Directory('assets/levels/hard')..createSync(recursive: true);

  // Clean up obsolete/unwanted files (Expert, Extra, and legacy root level files)
  final legacyFiles = baseDir.listSync().whereType<File>().where((f) {
    final name = f.uri.pathSegments.last.toLowerCase();
    return name.startsWith('expert_') ||
        name.startsWith('extra_') ||
        name.startsWith('easy_') ||
        name.startsWith('medium_') ||
        name.startsWith('hard_');
  });
  for (final file in legacyFiles) {
    file.deleteSync();
  }

  final seenCanonicalKeys = <String>{};
  var totalGenerated = 0;
  var totalAttempts = 0;
  var totalRejections = 0;

  final tierTargets = {
    DifficultyTier.easy: 200,
    DifficultyTier.medium: 200,
    DifficultyTier.hard: 100,
  };

  final tierStats = <DifficultyTier, Map<String, dynamic>>{};

  for (final tier in DifficultyTier.values) {
    final targetCount = tierTargets[tier]!;
    final tierDir = tier == DifficultyTier.easy
        ? easyDir
        : (tier == DifficultyTier.medium ? mediumDir : hardDir);

    print(
      '\nGenerating $targetCount unique levels for "${tier.displayName}"...',
    );
    final tierStopwatch = Stopwatch()..start();
    var tierAttempts = 0;
    var tierRejections = 0;

    for (var id = 1; id <= targetCount; id++) {
      Level level;

      // Easy Level 1 preserves the canonical sample level from Phases 1–5
      if (tier == DifficultyTier.easy && id == 1) {
        final sampleFixture = File('assets/levels/valid_unique_level.json');
        if (sampleFixture.existsSync()) {
          final decoded = json.decode(
            sampleFixture.readAsStringSync(),
          ) as Map<String, dynamic>;
          level = LevelParser.fromJson(decoded);
          tierAttempts++;
        } else {
          final result = PuzzleGenerator.generate(
            config: GeneratorConfig.forTier(tier),
            levelId: id,
            seed: 10001,
            existingKeys: seenCanonicalKeys,
          );
          level = result.level!;
          tierAttempts += result.attempts;
          tierRejections += result.candidatesRejected;
        }
      } else {
        // Deterministic generation with bounded seed search
        var seedOffset = 0;
        GenerationResult? bestResult;

        while (seedOffset < 50) {
          final seed =
              (tier.index + 1) * 100000 + (id * 101) + (seedOffset * 7919);
          final result = PuzzleGenerator.generate(
            config: GeneratorConfig.forTier(tier),
            levelId: id,
            seed: seed,
            existingKeys: seenCanonicalKeys,
          );

          tierAttempts += result.attempts;
          tierRejections += result.candidatesRejected;

          if (result.success && result.level != null) {
            // Check canonical uniqueness against the whole collection
            if (!seenCanonicalKeys.contains(result.level!.canonicalKey)) {
              bestResult = result;
              break;
            } else {
              tierRejections++;
            }
          }
          seedOffset++;
        }

        if (bestResult == null || bestResult.level == null) {
          stderr.writeln(
            'ERROR: Could not generate unique level $id for tier ${tier.displayName}',
          );
          exit(1);
        }

        level = bestResult.level!;
      }

      // Mandatory validation: verify solution count is strictly 1
      final solutionCount = PuzzleSolver.countSolutions(level, limit: 2);
      if (solutionCount != 1) {
        stderr.writeln(
          'CRITICAL: Generated level $id (${tier.displayName}) has $solutionCount solutions instead of 1!',
        );
        exit(1);
      }

      // Record canonical key
      seenCanonicalKeys.add(level.canonicalKey);

      // Save as assets/levels/<tier>/level_<001>.json
      final paddedId = id.toString().padLeft(3, '0');
      final targetFile = File('${tierDir.path}/level_$paddedId.json');
      final jsonMap = LevelParser.toJson(level);
      const encoder = JsonEncoder.withIndent('  ');
      targetFile.writeAsStringSync(encoder.convert(jsonMap));

      totalGenerated++;

      if (id % 50 == 0 || id == targetCount) {
        print(
          '  ✓ ${tier.displayName}: $id / $targetCount levels generated & validated (${tierStopwatch.elapsedMilliseconds} ms)',
        );
      }
    }

    tierStopwatch.stop();
    totalAttempts += tierAttempts;
    totalRejections += tierRejections;

    tierStats[tier] = {
      'count': targetCount,
      'attempts': tierAttempts,
      'rejections': tierRejections,
      'durationMs': tierStopwatch.elapsedMilliseconds,
    };
  }

  overallStopwatch.stop();

  print('\n================================================================');
  print('Generation & Validation Summary Report');
  print('================================================================');
  tierStats.forEach((tier, stats) {
    print(
      '${tier.displayName.padRight(8)}: ${stats['count']} JSON files | ${stats['attempts']} attempts | ${stats['rejections']} candidates rejected | ${stats['durationMs']} ms',
    );
  });
  print('----------------------------------------------------------------');
  print('Total Accepted JSON Level Files: $totalGenerated');
  print('Total Unique Puzzle Definitions: ${seenCanonicalKeys.length}');
  print('Total Generation Attempts:       $totalAttempts');
  print('Total Candidates Rejected:       $totalRejections');
  print(
    'Total Pipeline Duration:         ${overallStopwatch.elapsedMilliseconds} ms',
  );
  print('================================================================');
}
