import 'dart:math';

import '../../data/models/level_parser.dart';
import '../models/models.dart';
import '../rules/rules.dart';
import '../solver/puzzle_solver.dart';
import 'generator_config.dart';
import 'grid_template.dart';

/// Result object encapsulating the outcome of a level generation attempt.
class GenerationResult {
  final bool success;
  final Level? level;
  final int attempts;
  final int candidatesRejected;
  final String? errorMessage;

  const GenerationResult._({
    required this.success,
    this.level,
    required this.attempts,
    required this.candidatesRejected,
    this.errorMessage,
  });

  factory GenerationResult.success({
    required Level level,
    required int attempts,
    required int candidatesRejected,
  }) {
    return GenerationResult._(
      success: true,
      level: level,
      attempts: attempts,
      candidatesRejected: candidatesRejected,
    );
  }

  factory GenerationResult.failure({
    required int attempts,
    required int candidatesRejected,
    required String errorMessage,
  }) {
    return GenerationResult._(
      success: false,
      attempts: attempts,
      candidatesRejected: candidatesRejected,
      errorMessage: errorMessage,
    );
  }
}

/// Deterministic, testable puzzle generator that produces verified uniquely solvable
/// arithmetic-crossword puzzle levels matching the Number Quest schema.
class PuzzleGenerator {
  /// Generates a uniquely solvable [Level] according to [config].
  ///
  /// If [seed] is supplied, generation is 100% deterministic and reproducible.
  static GenerationResult generate({
    required GeneratorConfig config,
    int levelId = 1,
    int? seed,
    Set<String>? existingKeys,
  }) {
    final random = Random(seed);
    var attempts = 0;
    var candidatesRejected = 0;

    while (attempts < config.maxAttempts) {
      attempts++;

      // 1. Pick a grid template for this tier
      final template =
          config.templates[random.nextInt(config.templates.length)];

      // 2. Solve arithmetic values on the template
      final solution = _solveTemplate(template, config, random);
      if (solution == null) {
        candidatesRejected++;
        continue;
      }

      // 3. Choose blank cells (prioritizing shared intersections)
      final allNumbers = template.numberPositions;
      final intersections = template.intersectionPositions;
      final targetBlanks = config.targetBlanks.clamp(1, allNumbers.length - 1);

      final candidateBlanks = <Pos>[];
      final shuffledIntersections = List<Pos>.from(intersections)
        ..shuffle(random);
      for (final p in shuffledIntersections) {
        if (candidateBlanks.length < targetBlanks) {
          candidateBlanks.add(p);
        }
      }

      final nonIntersections =
          allNumbers.where((p) => !candidateBlanks.contains(p)).toList()
            ..shuffle(random);
      for (final p in nonIntersections) {
        if (candidateBlanks.length < targetBlanks) {
          candidateBlanks.add(p);
        }
      }

      // 4. Build tray: removed values + decoys
      final tray = <int>[];
      for (final blankPos in candidateBlanks) {
        tray.add(solution.numberValues[blankPos]!);
      }

      for (var d = 0; d < config.targetDecoys; d++) {
        final decoyVal = _generateDecoy(config, tray, random);
        tray.add(decoyVal);
      }
      tray.shuffle(random);

      // 5. Construct Level grid
      final grid = List.generate(
        template.rows,
        (_) => List.generate(template.cols, (_) => Cell.empty()),
      );

      // Populate numbers
      for (final entry in solution.numberValues.entries) {
        final pos = entry.key;
        final val = entry.value;
        final isBlank = candidateBlanks.contains(pos);
        grid[pos.r][pos.c] = Cell.number(value: val, isBlank: isBlank);
      }

      // Populate operators
      for (final entry in solution.opValues.entries) {
        final pos = entry.key;
        final op = entry.value;
        grid[pos.r][pos.c] = Cell.op(op);
      }

      // Populate equals
      for (final strip in template.strips) {
        grid[strip.eqPos.r][strip.eqPos.c] = Cell.equals();
      }

      // Convert template strips to Level Strip models
      final strips = template.strips.map((s) => Strip(s.positions)).toList();

      final candidateLevel = Level(
        id: levelId,
        difficulty: config.tier.displayName,
        rows: template.rows,
        cols: template.cols,
        grid: grid,
        strips: strips,
        tray: tray,
      );

      // 6. Check canonical board deduplication
      if (existingKeys != null &&
          existingKeys.contains(candidateLevel.canonicalKey)) {
        candidatesRejected++;
        continue;
      }

      // 7. Validate with LevelParser schema round-trip
      try {
        final jsonMap = LevelParser.toJson(candidateLevel);
        LevelParser.fromJson(jsonMap);
      } catch (_) {
        candidatesRejected++;
        continue;
      }

      // 8. Verify uniqueness with PuzzleSolver (must have exactly 1 solution)
      final solutionCount = PuzzleSolver.countSolutions(
        candidateLevel,
        limit: 2,
      );
      if (solutionCount == 1) {
        return GenerationResult.success(
          level: candidateLevel,
          attempts: attempts,
          candidatesRejected: candidatesRejected,
        );
      } else {
        candidatesRejected++;
      }
    }

    return GenerationResult.failure(
      attempts: attempts,
      candidatesRejected: candidatesRejected,
      errorMessage:
          'Could not generate a uniquely solvable puzzle for tier "${config.tier.displayName}" within ${config.maxAttempts} attempts.',
    );
  }

  static int _generateDecoy(
    GeneratorConfig config,
    List<int> existingTray,
    Random random,
  ) {
    for (var i = 0; i < 20; i++) {
      final candidate =
          config.minOperand +
          random.nextInt(config.maxOperand - config.minOperand + 1);
      if (candidate > 0 && !existingTray.contains(candidate)) {
        return candidate;
      }
    }
    // Fallback: slight delta from an existing tray value
    final base = existingTray[random.nextInt(existingTray.length)];
    final delta = (random.nextBool() ? 1 : -1) * (random.nextInt(4) + 1);
    final val = base + delta;
    return val > 0 ? val : base + 2;
  }

  static _SolvedTemplate? _solveTemplate(
    GridTemplate template,
    GeneratorConfig config,
    Random random,
  ) {
    final numberValues = <Pos, int>{};
    final opValues = <Pos, String>{};

    bool backtrack(int stripIndex) {
      if (stripIndex >= template.strips.length) {
        return true;
      }

      final strip = template.strips[stripIndex];
      final assignedA = numberValues[strip.aPos];
      final assignedB = numberValues[strip.bPos];
      final assignedC = numberValues[strip.cPos];

      final candidateEquations = _findCandidateEquations(
        assignedA: assignedA,
        assignedB: assignedB,
        assignedC: assignedC,
        config: config,
        random: random,
      );

      for (final eq in candidateEquations) {
        numberValues[strip.aPos] = eq.a;
        numberValues[strip.bPos] = eq.b;
        numberValues[strip.cPos] = eq.c;
        opValues[strip.opPos] = eq.op;

        if (backtrack(stripIndex + 1)) {
          return true;
        }

        // Revert assignments that were made in this step
        if (assignedA == null) numberValues.remove(strip.aPos);
        if (assignedB == null) numberValues.remove(strip.bPos);
        if (assignedC == null) numberValues.remove(strip.cPos);
        opValues.remove(strip.opPos);
      }

      return false;
    }

    if (backtrack(0)) {
      return _SolvedTemplate(numberValues, opValues);
    }
    return null;
  }

  static List<_Equation> _findCandidateEquations({
    required int? assignedA,
    required int? assignedB,
    required int? assignedC,
    required GeneratorConfig config,
    required Random random,
  }) {
    final results = <_Equation>[];
    final shuffledOps = List<String>.from(config.allowedOperators)
      ..shuffle(random);

    for (final op in shuffledOps) {
      if (assignedA != null && assignedB != null && assignedC != null) {
        if (evalStrip(assignedA, op, assignedB, assignedC)) {
          results.add(_Equation(assignedA, op, assignedB, assignedC));
        }
      } else if (assignedA != null && assignedB != null) {
        final c = _evalResult(assignedA, op, assignedB);
        if (c != null && c > 0 && c <= config.maxResult) {
          results.add(_Equation(assignedA, op, assignedB, c));
        }
      } else if (assignedA != null && assignedC != null) {
        final b = _solveForB(assignedA, op, assignedC);
        if (b != null && b > 0 && b <= config.maxOperand) {
          results.add(_Equation(assignedA, op, b, assignedC));
        }
      } else if (assignedB != null && assignedC != null) {
        final a = _solveForA(op, assignedB, assignedC);
        if (a != null && a > 0 && a <= config.maxResult) {
          results.add(_Equation(a, op, assignedB, assignedC));
        }
      } else if (assignedA != null) {
        results.addAll(_generateWithGivenA(assignedA, op, config, random));
      } else if (assignedB != null) {
        results.addAll(_generateWithGivenB(assignedB, op, config, random));
      } else if (assignedC != null) {
        results.addAll(_generateWithGivenC(assignedC, op, config, random));
      } else {
        results.addAll(_generateFresh(op, config, random));
      }

      if (results.length >= 8) break; // Keep search branching bounded
    }

    results.shuffle(random);
    return results;
  }

  static int? _evalResult(int a, String op, int b) {
    switch (op) {
      case '+':
        return a + b;
      case '-':
        return a > b ? a - b : null;
      case 'x':
      case '×':
        return a * b;
      case '/':
      case '÷':
        return (b > 0 && a % b == 0) ? a ~/ b : null;
      default:
        return null;
    }
  }

  static int? _solveForB(int a, String op, int c) {
    switch (op) {
      case '+':
        return c > a ? c - a : null;
      case '-':
        return a > c ? a - c : null;
      case 'x':
      case '×':
        return (a > 0 && c % a == 0 && c ~/ a >= 2) ? c ~/ a : null;
      case '/':
      case '÷':
        return (c > 0 && a % c == 0 && a ~/ c >= 2) ? a ~/ c : null;
      default:
        return null;
    }
  }

  static int? _solveForA(String op, int b, int c) {
    switch (op) {
      case '+':
        return c > b ? c - b : null;
      case '-':
        return b + c;
      case 'x':
      case '×':
        return (b > 0 && c % b == 0 && c ~/ b >= 2) ? c ~/ b : null;
      case '/':
      case '÷':
        return b * c;
      default:
        return null;
    }
  }

  static List<_Equation> _generateFresh(
    String op,
    GeneratorConfig config,
    Random random,
  ) {
    final list = <_Equation>[];
    for (var i = 0; i < 4; i++) {
      if (op == '+') {
        final a =
            config.minOperand +
            random.nextInt(config.maxOperand - config.minOperand + 1);
        final b =
            config.minOperand +
            random.nextInt(config.maxOperand - config.minOperand + 1);
        final c = a + b;
        if (c <= config.maxResult) list.add(_Equation(a, op, b, c));
      } else if (op == '-') {
        final b =
            config.minOperand +
            random.nextInt(config.maxOperand - config.minOperand + 1);
        final c =
            config.minOperand +
            random.nextInt(config.maxOperand - config.minOperand + 1);
        final a = b + c;
        if (a <= config.maxResult) list.add(_Equation(a, op, b, c));
      } else if (op == 'x' || op == '×') {
        final maxF = config.tier == DifficultyTier.medium ? 6 : 10;
        final a = 2 + random.nextInt(maxF - 1);
        final b = 2 + random.nextInt(maxF - 1);
        final c = a * b;
        if (c <= config.maxResult) list.add(_Equation(a, op, b, c));
      } else if (op == '/' || op == '÷') {
        final b = 2 + random.nextInt(10);
        final c = 2 + random.nextInt(10);
        final a = b * c;
        if (a <= config.maxResult) list.add(_Equation(a, op, b, c));
      }
    }
    return list;
  }

  static List<_Equation> _generateWithGivenA(
    int a,
    String op,
    GeneratorConfig config,
    Random random,
  ) {
    final list = <_Equation>[];
    for (var i = 0; i < 4; i++) {
      if (op == '+') {
        final b =
            config.minOperand +
            random.nextInt(config.maxOperand - config.minOperand + 1);
        final c = a + b;
        if (c <= config.maxResult) list.add(_Equation(a, op, b, c));
      } else if (op == '-') {
        if (a > 1) {
          final b = 1 + random.nextInt(a - 1);
          final c = a - b;
          list.add(_Equation(a, op, b, c));
        }
      } else if (op == 'x' || op == '×') {
        if (a >= 2) {
          final b = 2 + random.nextInt(8);
          final c = a * b;
          if (c <= config.maxResult) list.add(_Equation(a, op, b, c));
        }
      } else if (op == '/' || op == '÷') {
        final divisors = <int>[];
        for (var d = 2; d <= 12; d++) {
          if (a % d == 0) divisors.add(d);
        }
        if (divisors.isNotEmpty) {
          final b = divisors[random.nextInt(divisors.length)];
          list.add(_Equation(a, op, b, a ~/ b));
        }
      }
    }
    return list;
  }

  static List<_Equation> _generateWithGivenB(
    int b,
    String op,
    GeneratorConfig config,
    Random random,
  ) {
    final list = <_Equation>[];
    for (var i = 0; i < 4; i++) {
      if (op == '+') {
        final a =
            config.minOperand +
            random.nextInt(config.maxOperand - config.minOperand + 1);
        final c = a + b;
        if (c <= config.maxResult) list.add(_Equation(a, op, b, c));
      } else if (op == '-') {
        final c =
            config.minOperand +
            random.nextInt(config.maxOperand - config.minOperand + 1);
        final a = b + c;
        if (a <= config.maxResult) list.add(_Equation(a, op, b, c));
      } else if (op == 'x' || op == '×') {
        if (b >= 2) {
          final a = 2 + random.nextInt(8);
          final c = a * b;
          if (c <= config.maxResult) list.add(_Equation(a, op, b, c));
        }
      } else if (op == '/' || op == '÷') {
        if (b >= 2) {
          final c = 2 + random.nextInt(10);
          final a = b * c;
          if (a <= config.maxResult) list.add(_Equation(a, op, b, c));
        }
      }
    }
    return list;
  }

  static List<_Equation> _generateWithGivenC(
    int c,
    String op,
    GeneratorConfig config,
    Random random,
  ) {
    final list = <_Equation>[];
    for (var i = 0; i < 4; i++) {
      if (op == '+') {
        if (c > 2) {
          final a = 1 + random.nextInt(c - 1);
          final b = c - a;
          list.add(_Equation(a, op, b, c));
        }
      } else if (op == '-') {
        final b =
            config.minOperand +
            random.nextInt(config.maxOperand - config.minOperand + 1);
        final a = c + b;
        if (a <= config.maxResult) list.add(_Equation(a, op, b, c));
      } else if (op == 'x' || op == '×') {
        final factors = <int>[];
        for (var f = 2; f * f <= c; f++) {
          if (c % f == 0) factors.add(f);
        }
        if (factors.isNotEmpty) {
          final a = factors[random.nextInt(factors.length)];
          final b = c ~/ a;
          list.add(_Equation(a, op, b, c));
        }
      } else if (op == '/' || op == '÷') {
        final b = 2 + random.nextInt(10);
        final a = c * b;
        if (a <= config.maxResult) list.add(_Equation(a, op, b, c));
      }
    }
    return list;
  }
}

class _SolvedTemplate {
  final Map<Pos, int> numberValues;
  final Map<Pos, String> opValues;
  _SolvedTemplate(this.numberValues, this.opValues);
}

class _Equation {
  final int a;
  final String op;
  final int b;
  final int c;
  _Equation(this.a, this.op, this.b, this.c);
}
