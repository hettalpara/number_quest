// ignore_for_file: avoid_print
library;

/// Standalone CLI tool to generate verified branching crossword puzzles
/// for Medium and Hard difficulties using the existing Number Quest engine.
///
/// Usage: dart run tool/generate_branching_puzzles.dart
///
/// Generates branching puzzles (3+ connected equation strips) and writes
/// them as numbered JSON files into assets/levels/medium/ and assets/levels/hard/.
/// Every puzzle is validated for:
///   1. Valid equation arithmetic (evalStrip)
///   2. Schema round-trip (LevelParser)
///   3. Exactly one solution (PuzzleSolver)
///   4. Structural uniqueness (canonicalKey deduplication)
///   5. Minimum strip count for the difficulty tier

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:number_quest/data/models/level_parser.dart';
import 'package:number_quest/domain/domain.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Additional Branching Templates (Design C)
// ─────────────────────────────────────────────────────────────────────────────

/// T-shape: 1 horizontal + 2 vertical dropping from positions along it
const GridTemplate branchT3 = GridTemplate(
  name: 'branch_t_3',
  rows: 6,
  cols: 5,
  strips: [
    TemplateStrip(
      id: 'h1',
      aPos: Pos(0, 0),
      opPos: Pos(0, 1),
      bPos: Pos(0, 2),
      eqPos: Pos(0, 3),
      cPos: Pos(0, 4),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'v1',
      aPos: Pos(0, 0),
      opPos: Pos(1, 0),
      bPos: Pos(2, 0),
      eqPos: Pos(3, 0),
      cPos: Pos(4, 0),
      isHorizontal: false,
    ),
    TemplateStrip(
      id: 'v2',
      aPos: Pos(0, 4),
      opPos: Pos(1, 4),
      bPos: Pos(2, 4),
      eqPos: Pos(3, 4),
      cPos: Pos(4, 4),
      isHorizontal: false,
    ),
  ],
);

/// L-shape offset: H top-left, V from middle of H drops, H2 at bottom connects
const GridTemplate branchL3 = GridTemplate(
  name: 'branch_l_3',
  rows: 6,
  cols: 5,
  strips: [
    TemplateStrip(
      id: 'h1',
      aPos: Pos(0, 0),
      opPos: Pos(0, 1),
      bPos: Pos(0, 2),
      eqPos: Pos(0, 3),
      cPos: Pos(0, 4),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'v1',
      aPos: Pos(0, 2),
      opPos: Pos(1, 2),
      bPos: Pos(2, 2),
      eqPos: Pos(3, 2),
      cPos: Pos(4, 2),
      isHorizontal: false,
    ),
    TemplateStrip(
      id: 'h2',
      aPos: Pos(4, 0),
      opPos: Pos(4, 1),
      bPos: Pos(4, 2),
      eqPos: Pos(4, 3),
      cPos: Pos(4, 4),
      isHorizontal: true,
    ),
  ],
);

/// Z-shape stagger: H at top-left, V at right side of H drops, H2 at bottom offset right
const GridTemplate branchZ3 = GridTemplate(
  name: 'branch_z_3',
  rows: 6,
  cols: 7,
  strips: [
    TemplateStrip(
      id: 'h1',
      aPos: Pos(0, 0),
      opPos: Pos(0, 1),
      bPos: Pos(0, 2),
      eqPos: Pos(0, 3),
      cPos: Pos(0, 4),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'v1',
      aPos: Pos(0, 2),
      opPos: Pos(1, 2),
      bPos: Pos(2, 2),
      eqPos: Pos(3, 2),
      cPos: Pos(4, 2),
      isHorizontal: false,
    ),
    TemplateStrip(
      id: 'h2',
      aPos: Pos(2, 2),
      opPos: Pos(2, 3),
      bPos: Pos(2, 4),
      eqPos: Pos(2, 5),
      cPos: Pos(2, 6),
      isHorizontal: true,
    ),
  ],
);

/// Plus/cross shape: center H, 1 V crossing from middle position
/// Plus an additional V from another position of H
const GridTemplate branchPlus3 = GridTemplate(
  name: 'branch_plus_3',
  rows: 7,
  cols: 5,
  strips: [
    TemplateStrip(
      id: 'h1',
      aPos: Pos(2, 0),
      opPos: Pos(2, 1),
      bPos: Pos(2, 2),
      eqPos: Pos(2, 3),
      cPos: Pos(2, 4),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'v1',
      aPos: Pos(0, 0),
      opPos: Pos(1, 0),
      bPos: Pos(2, 0),
      eqPos: Pos(3, 0),
      cPos: Pos(4, 0),
      isHorizontal: false,
    ),
    TemplateStrip(
      id: 'v2',
      aPos: Pos(2, 2),
      opPos: Pos(3, 2),
      bPos: Pos(4, 2),
      eqPos: Pos(5, 2),
      cPos: Pos(6, 2),
      isHorizontal: false,
    ),
  ],
);

/// T-top with central hub: 1H across top, 1V from center of H drops down,
/// 1H across the bottom of V
const GridTemplate branchHub3 = GridTemplate(
  name: 'branch_hub_3',
  rows: 5,
  cols: 5,
  strips: [
    TemplateStrip(
      id: 'h1',
      aPos: Pos(0, 0),
      opPos: Pos(0, 1),
      bPos: Pos(0, 2),
      eqPos: Pos(0, 3),
      cPos: Pos(0, 4),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'v1',
      aPos: Pos(0, 4),
      opPos: Pos(1, 4),
      bPos: Pos(2, 4),
      eqPos: Pos(3, 4),
      cPos: Pos(4, 4),
      isHorizontal: false,
    ),
    TemplateStrip(
      id: 'h2',
      aPos: Pos(4, 0),
      opPos: Pos(4, 1),
      bPos: Pos(4, 2),
      eqPos: Pos(4, 3),
      cPos: Pos(4, 4),
      isHorizontal: true,
    ),
  ],
);

/// 4-strip window: 2H + 2V forming a rectangle
const GridTemplate branchWindow4 = GridTemplate(
  name: 'branch_window_4',
  rows: 5,
  cols: 5,
  strips: [
    TemplateStrip(
      id: 'h1',
      aPos: Pos(0, 0),
      opPos: Pos(0, 1),
      bPos: Pos(0, 2),
      eqPos: Pos(0, 3),
      cPos: Pos(0, 4),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'h2',
      aPos: Pos(4, 0),
      opPos: Pos(4, 1),
      bPos: Pos(4, 2),
      eqPos: Pos(4, 3),
      cPos: Pos(4, 4),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'v1',
      aPos: Pos(0, 0),
      opPos: Pos(1, 0),
      bPos: Pos(2, 0),
      eqPos: Pos(3, 0),
      cPos: Pos(4, 0),
      isHorizontal: false,
    ),
    TemplateStrip(
      id: 'v2',
      aPos: Pos(0, 4),
      opPos: Pos(1, 4),
      bPos: Pos(2, 4),
      eqPos: Pos(3, 4),
      cPos: Pos(4, 4),
      isHorizontal: false,
    ),
  ],
);

/// 4-strip T-spine: 1H top, 1V center-drop, 2H at mid and bottom
const GridTemplate branchTSpine4 = GridTemplate(
  name: 'branch_t_spine_4',
  rows: 5,
  cols: 7,
  strips: [
    TemplateStrip(
      id: 'h1',
      aPos: Pos(0, 0),
      opPos: Pos(0, 1),
      bPos: Pos(0, 2),
      eqPos: Pos(0, 3),
      cPos: Pos(0, 4),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'v1',
      aPos: Pos(0, 2),
      opPos: Pos(1, 2),
      bPos: Pos(2, 2),
      eqPos: Pos(3, 2),
      cPos: Pos(4, 2),
      isHorizontal: false,
    ),
    TemplateStrip(
      id: 'h2',
      aPos: Pos(2, 2),
      opPos: Pos(2, 3),
      bPos: Pos(2, 4),
      eqPos: Pos(2, 5),
      cPos: Pos(2, 6),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'h3',
      aPos: Pos(4, 0),
      opPos: Pos(4, 1),
      bPos: Pos(4, 2),
      eqPos: Pos(4, 3),
      cPos: Pos(4, 4),
      isHorizontal: true,
    ),
  ],
);

/// 4-strip asymmetric stagger: H top, V1 from left end, H middle offset, V2 from end of H middle
const GridTemplate branchStagger4 = GridTemplate(
  name: 'branch_stagger_4',
  rows: 5,
  cols: 7,
  strips: [
    TemplateStrip(
      id: 'h1',
      aPos: Pos(0, 0),
      opPos: Pos(0, 1),
      bPos: Pos(0, 2),
      eqPos: Pos(0, 3),
      cPos: Pos(0, 4),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'v1',
      aPos: Pos(0, 0),
      opPos: Pos(1, 0),
      bPos: Pos(2, 0),
      eqPos: Pos(3, 0),
      cPos: Pos(4, 0),
      isHorizontal: false,
    ),
    TemplateStrip(
      id: 'h2',
      aPos: Pos(2, 0),
      opPos: Pos(2, 1),
      bPos: Pos(2, 2),
      eqPos: Pos(2, 3),
      cPos: Pos(2, 4),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'v2',
      aPos: Pos(0, 4),
      opPos: Pos(1, 4),
      bPos: Pos(2, 4),
      eqPos: Pos(3, 4),
      cPos: Pos(4, 4),
      isHorizontal: false,
    ),
  ],
);

/// 5-strip H-ladder with central spine: 3H rows connected by 2V columns
const GridTemplate branchLadder5 = GridTemplate(
  name: 'branch_ladder_5',
  rows: 5,
  cols: 5,
  strips: [
    TemplateStrip(
      id: 'h1',
      aPos: Pos(0, 0),
      opPos: Pos(0, 1),
      bPos: Pos(0, 2),
      eqPos: Pos(0, 3),
      cPos: Pos(0, 4),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'h2',
      aPos: Pos(2, 0),
      opPos: Pos(2, 1),
      bPos: Pos(2, 2),
      eqPos: Pos(2, 3),
      cPos: Pos(2, 4),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'h3',
      aPos: Pos(4, 0),
      opPos: Pos(4, 1),
      bPos: Pos(4, 2),
      eqPos: Pos(4, 3),
      cPos: Pos(4, 4),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'v1',
      aPos: Pos(0, 0),
      opPos: Pos(1, 0),
      bPos: Pos(2, 0),
      eqPos: Pos(3, 0),
      cPos: Pos(4, 0),
      isHorizontal: false,
    ),
    TemplateStrip(
      id: 'v2',
      aPos: Pos(0, 4),
      opPos: Pos(1, 4),
      bPos: Pos(2, 4),
      eqPos: Pos(3, 4),
      cPos: Pos(4, 4),
      isHorizontal: false,
    ),
  ],
);

/// 5-strip cross-fence: 2H spaced, 3V connecting
const GridTemplate branchCrossFence5 = GridTemplate(
  name: 'branch_cross_fence_5',
  rows: 5,
  cols: 5,
  strips: [
    TemplateStrip(
      id: 'h1',
      aPos: Pos(0, 0),
      opPos: Pos(0, 1),
      bPos: Pos(0, 2),
      eqPos: Pos(0, 3),
      cPos: Pos(0, 4),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'h2',
      aPos: Pos(4, 0),
      opPos: Pos(4, 1),
      bPos: Pos(4, 2),
      eqPos: Pos(4, 3),
      cPos: Pos(4, 4),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'v1',
      aPos: Pos(0, 0),
      opPos: Pos(1, 0),
      bPos: Pos(2, 0),
      eqPos: Pos(3, 0),
      cPos: Pos(4, 0),
      isHorizontal: false,
    ),
    TemplateStrip(
      id: 'v2',
      aPos: Pos(0, 2),
      opPos: Pos(1, 2),
      bPos: Pos(2, 2),
      eqPos: Pos(3, 2),
      cPos: Pos(4, 2),
      isHorizontal: false,
    ),
    TemplateStrip(
      id: 'v3',
      aPos: Pos(0, 4),
      opPos: Pos(1, 4),
      bPos: Pos(2, 4),
      eqPos: Pos(3, 4),
      cPos: Pos(4, 4),
      isHorizontal: false,
    ),
  ],
);

/// 5-strip offset zigzag: H-V-H-V-H cascading down and right
const GridTemplate branchZigzag5 = GridTemplate(
  name: 'branch_zigzag_5',
  rows: 5,
  cols: 9,
  strips: [
    TemplateStrip(
      id: 'h1',
      aPos: Pos(0, 0),
      opPos: Pos(0, 1),
      bPos: Pos(0, 2),
      eqPos: Pos(0, 3),
      cPos: Pos(0, 4),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'v1',
      aPos: Pos(0, 4),
      opPos: Pos(1, 4),
      bPos: Pos(2, 4),
      eqPos: Pos(3, 4),
      cPos: Pos(4, 4),
      isHorizontal: false,
    ),
    TemplateStrip(
      id: 'h2',
      aPos: Pos(2, 4),
      opPos: Pos(2, 5),
      bPos: Pos(2, 6),
      eqPos: Pos(2, 7),
      cPos: Pos(2, 8),
      isHorizontal: true,
    ),
    TemplateStrip(
      id: 'v2',
      aPos: Pos(0, 2),
      opPos: Pos(1, 2),
      bPos: Pos(2, 2),
      eqPos: Pos(3, 2),
      cPos: Pos(4, 2),
      isHorizontal: false,
    ),
    TemplateStrip(
      id: 'h3',
      aPos: Pos(4, 0),
      opPos: Pos(4, 1),
      bPos: Pos(4, 2),
      eqPos: Pos(4, 3),
      cPos: Pos(4, 4),
      isHorizontal: true,
    ),
  ],
);

// ─────────────────────────────────────────────────────────────────────────────
// Equation solving helpers (matching PuzzleGenerator's logic)
// ─────────────────────────────────────────────────────────────────────────────

class Equation {
  final int a;
  final String op;
  final int b;
  final int c;
  Equation(this.a, this.op, this.b, this.c);
}

int? evalResult(int a, String op, int b) {
  switch (op) {
    case '+':
      return a + b;
    case '-':
      return a > b ? a - b : null;
    case 'x':
      return a * b;
    case '/':
      return (b > 0 && a % b == 0) ? a ~/ b : null;
    default:
      return null;
  }
}

int? solveForB(int a, String op, int c) {
  switch (op) {
    case '+':
      return c > a ? c - a : null;
    case '-':
      return a > c ? a - c : null;
    case 'x':
      return (a > 0 && c % a == 0 && c ~/ a >= 2) ? c ~/ a : null;
    case '/':
      return (c > 0 && a % c == 0 && a ~/ c >= 2) ? a ~/ c : null;
    default:
      return null;
  }
}

int? solveForA(String op, int b, int c) {
  switch (op) {
    case '+':
      return c > b ? c - b : null;
    case '-':
      return b + c;
    case 'x':
      return (b > 0 && c % b == 0 && c ~/ b >= 2) ? c ~/ b : null;
    case '/':
      return b * c;
    default:
      return null;
  }
}

List<Equation> findCandidateEquations({
  int? assignedA,
  int? assignedB,
  int? assignedC,
  required List<String> operators,
  required int minOp,
  required int maxOp,
  required int maxRes,
  required Random random,
}) {
  final results = <Equation>[];
  final shuffledOps = List<String>.from(operators)..shuffle(random);

  for (final op in shuffledOps) {
    if (assignedA != null && assignedB != null && assignedC != null) {
      if (evalStrip(assignedA, op, assignedB, assignedC)) {
        results.add(Equation(assignedA, op, assignedB, assignedC));
      }
    } else if (assignedA != null && assignedB != null) {
      final c = evalResult(assignedA, op, assignedB);
      if (c != null && c > 0 && c <= maxRes) {
        results.add(Equation(assignedA, op, assignedB, c));
      }
    } else if (assignedA != null && assignedC != null) {
      final b = solveForB(assignedA, op, assignedC);
      if (b != null && b > 0 && b <= maxOp) {
        results.add(Equation(assignedA, op, b, assignedC));
      }
    } else if (assignedB != null && assignedC != null) {
      final a = solveForA(op, assignedB, assignedC);
      if (a != null && a > 0 && a <= maxRes) {
        results.add(Equation(a, op, assignedB, assignedC));
      }
    } else if (assignedA != null) {
      for (var i = 0; i < 6; i++) {
        _genWithA(assignedA, op, minOp, maxOp, maxRes, random, results);
      }
    } else if (assignedB != null) {
      for (var i = 0; i < 6; i++) {
        _genWithB(assignedB, op, minOp, maxOp, maxRes, random, results);
      }
    } else if (assignedC != null) {
      for (var i = 0; i < 6; i++) {
        _genWithC(assignedC, op, minOp, maxOp, maxRes, random, results);
      }
    } else {
      for (var i = 0; i < 6; i++) {
        _genFresh(op, minOp, maxOp, maxRes, random, results);
      }
    }
    if (results.length >= 12) break;
  }
  results.shuffle(random);
  return results;
}

void _genFresh(
  String op,
  int minOp,
  int maxOp,
  int maxRes,
  Random r,
  List<Equation> out,
) {
  if (op == '+') {
    final a = minOp + r.nextInt(maxOp - minOp + 1);
    final b = minOp + r.nextInt(maxOp - minOp + 1);
    final c = a + b;
    if (c <= maxRes) out.add(Equation(a, op, b, c));
  } else if (op == '-') {
    final b = minOp + r.nextInt(maxOp - minOp + 1);
    final c = minOp + r.nextInt(maxOp - minOp + 1);
    final a = b + c;
    if (a <= maxRes) out.add(Equation(a, op, b, c));
  } else if (op == 'x') {
    final a = 2 + r.nextInt(8);
    final b = 2 + r.nextInt(8);
    final c = a * b;
    if (c <= maxRes) out.add(Equation(a, op, b, c));
  } else if (op == '/') {
    final b = 2 + r.nextInt(10);
    final c = 2 + r.nextInt(10);
    final a = b * c;
    if (a <= maxRes) out.add(Equation(a, op, b, c));
  }
}

void _genWithA(
  int a,
  String op,
  int minOp,
  int maxOp,
  int maxRes,
  Random r,
  List<Equation> out,
) {
  if (op == '+') {
    final b = minOp + r.nextInt(maxOp - minOp + 1);
    final c = a + b;
    if (c <= maxRes) out.add(Equation(a, op, b, c));
  } else if (op == '-') {
    if (a > 1) {
      final b = 1 + r.nextInt(a - 1);
      final c = a - b;
      out.add(Equation(a, op, b, c));
    }
  } else if (op == 'x') {
    if (a >= 2) {
      final b = 2 + r.nextInt(8);
      final c = a * b;
      if (c <= maxRes) out.add(Equation(a, op, b, c));
    }
  } else if (op == '/') {
    final divisors = <int>[];
    for (var d = 2; d <= 12; d++) {
      if (a % d == 0) divisors.add(d);
    }
    if (divisors.isNotEmpty) {
      final b = divisors[r.nextInt(divisors.length)];
      out.add(Equation(a, op, b, a ~/ b));
    }
  }
}

void _genWithB(
  int b,
  String op,
  int minOp,
  int maxOp,
  int maxRes,
  Random r,
  List<Equation> out,
) {
  if (op == '+') {
    final a = minOp + r.nextInt(maxOp - minOp + 1);
    final c = a + b;
    if (c <= maxRes) out.add(Equation(a, op, b, c));
  } else if (op == '-') {
    final c = minOp + r.nextInt(maxOp - minOp + 1);
    final a = b + c;
    if (a <= maxRes) out.add(Equation(a, op, b, c));
  } else if (op == 'x') {
    if (b >= 2) {
      final a = 2 + r.nextInt(8);
      final c = a * b;
      if (c <= maxRes) out.add(Equation(a, op, b, c));
    }
  } else if (op == '/') {
    if (b >= 2) {
      final c = 2 + r.nextInt(10);
      final a = b * c;
      if (a <= maxRes) out.add(Equation(a, op, b, c));
    }
  }
}

void _genWithC(
  int c,
  String op,
  int minOp,
  int maxOp,
  int maxRes,
  Random r,
  List<Equation> out,
) {
  if (op == '+') {
    if (c > 2) {
      final a = 1 + r.nextInt(c - 1);
      final b = c - a;
      out.add(Equation(a, op, b, c));
    }
  } else if (op == '-') {
    final b = minOp + r.nextInt(maxOp - minOp + 1);
    final a = c + b;
    if (a <= maxRes) out.add(Equation(a, op, b, c));
  } else if (op == 'x') {
    final factors = <int>[];
    for (var f = 2; f * f <= c; f++) {
      if (c % f == 0) factors.add(f);
    }
    if (factors.isNotEmpty) {
      final a = factors[r.nextInt(factors.length)];
      final b = c ~/ a;
      out.add(Equation(a, op, b, c));
    }
  } else if (op == '/') {
    final b = 2 + r.nextInt(10);
    final a = c * b;
    if (a <= maxRes) out.add(Equation(a, op, b, c));
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Core generation logic
// ─────────────────────────────────────────────────────────────────────────────

class BranchingConfig {
  final String difficulty;
  final List<GridTemplate> templates;
  final List<String> operators;
  final int minOp;
  final int maxOp;
  final int maxRes;
  final int targetBlanks;
  final int targetDecoys;
  final int minStrips;

  const BranchingConfig({
    required this.difficulty,
    required this.templates,
    required this.operators,
    required this.minOp,
    required this.maxOp,
    required this.maxRes,
    required this.targetBlanks,
    required this.targetDecoys,
    required this.minStrips,
  });
}

Level? generateBranchingPuzzle({
  required BranchingConfig config,
  required int levelId,
  required Random random,
  required Set<String> existingKeys,
}) {
  const maxAttempts = 200;

  for (var attempt = 0; attempt < maxAttempts; attempt++) {
    final template = config.templates[random.nextInt(config.templates.length)];

    // Ensure minimum strip count
    if (template.strips.length < config.minStrips) continue;

    // Solve the template with arithmetic values
    final numberValues = <Pos, int>{};
    final opValues = <Pos, String>{};

    bool backtrack(int stripIndex) {
      if (stripIndex >= template.strips.length) return true;

      final strip = template.strips[stripIndex];
      final aA = numberValues[strip.aPos];
      final aB = numberValues[strip.bPos];
      final aC = numberValues[strip.cPos];

      final candidates = findCandidateEquations(
        assignedA: aA,
        assignedB: aB,
        assignedC: aC,
        operators: config.operators,
        minOp: config.minOp,
        maxOp: config.maxOp,
        maxRes: config.maxRes,
        random: random,
      );

      for (final eq in candidates) {
        numberValues[strip.aPos] = eq.a;
        numberValues[strip.bPos] = eq.b;
        numberValues[strip.cPos] = eq.c;
        opValues[strip.opPos] = eq.op;

        if (backtrack(stripIndex + 1)) return true;

        if (aA == null) numberValues.remove(strip.aPos);
        if (aB == null) numberValues.remove(strip.bPos);
        if (aC == null) numberValues.remove(strip.cPos);
        opValues.remove(strip.opPos);
      }
      return false;
    }

    if (!backtrack(0)) continue;

    // Choose blank cells
    final allNumbers = template.numberPositions;
    final intersections = template.intersectionPositions;
    final targetBlanks = config.targetBlanks.clamp(1, allNumbers.length - 1);

    final candidateBlanks = <Pos>[];
    final shuffledIntersections = List<Pos>.from(intersections)
      ..shuffle(random);
    for (final p in shuffledIntersections) {
      if (candidateBlanks.length < targetBlanks) candidateBlanks.add(p);
    }
    final nonIntersections =
        allNumbers.where((p) => !candidateBlanks.contains(p)).toList()
          ..shuffle(random);
    for (final p in nonIntersections) {
      if (candidateBlanks.length < targetBlanks) candidateBlanks.add(p);
    }

    // Build tray
    final tray = <int>[];
    for (final blankPos in candidateBlanks) {
      tray.add(numberValues[blankPos]!);
    }
    for (var d = 0; d < config.targetDecoys; d++) {
      for (var i = 0; i < 20; i++) {
        final candidate =
            config.minOp + random.nextInt(config.maxOp - config.minOp + 1);
        if (candidate > 0 && !tray.contains(candidate)) {
          tray.add(candidate);
          break;
        }
        if (i == 19) {
          // Fallback decoy
          final base = tray[random.nextInt(tray.length)];
          final delta = (random.nextBool() ? 1 : -1) * (random.nextInt(4) + 1);
          final val = base + delta;
          tray.add(val > 0 ? val : base + 2);
        }
      }
    }
    tray.shuffle(random);

    // Build grid
    final grid = List.generate(
      template.rows,
      (_) => List.generate(template.cols, (_) => Cell.empty()),
    );

    for (final entry in numberValues.entries) {
      final pos = entry.key;
      final val = entry.value;
      final isBlank = candidateBlanks.contains(pos);
      grid[pos.r][pos.c] = Cell.number(value: val, isBlank: isBlank);
    }
    for (final entry in opValues.entries) {
      final pos = entry.key;
      grid[pos.r][pos.c] = Cell.op(entry.value);
    }
    for (final strip in template.strips) {
      grid[strip.eqPos.r][strip.eqPos.c] = Cell.equals();
    }

    final strips = template.strips.map((s) => Strip(s.positions)).toList();

    final level = Level(
      id: levelId,
      difficulty: config.difficulty,
      rows: template.rows,
      cols: template.cols,
      grid: grid,
      strips: strips,
      tray: tray,
    );

    // Dedup check
    if (existingKeys.contains(level.canonicalKey)) continue;

    // Schema round-trip
    try {
      final jsonMap = LevelParser.toJson(level);
      LevelParser.fromJson(jsonMap);
    } catch (_) {
      continue;
    }

    // Uniqueness check
    final solutionCount = PuzzleSolver.countSolutions(level, limit: 2);
    if (solutionCount != 1) continue;

    return level;
  }
  return null;
}

// ─────────────────────────────────────────────────────────────────────────────
// Main
// ─────────────────────────────────────────────────────────────────────────────

void main() {
  print('╔════════════════════════════════════════════════════════════╗');
  print('║  SumBuddy Branching Puzzle Generator (Design C)          ║');
  print('╚════════════════════════════════════════════════════════════╝');
  print('');

  final mediumConfig = BranchingConfig(
    difficulty: 'Medium',
    templates: [
      branchT3,
      branchL3,
      branchZ3,
      branchPlus3,
      branchHub3,
      branchWindow4,
      branchTSpine4,
      branchStagger4,
      // Also use existing 3+ strip templates
      GridTemplate.ladder3,
      GridTemplate.doubleV3,
    ],
    operators: ['+', '-', 'x', '/'],
    minOp: 1,
    maxOp: 20,
    maxRes: 50,
    targetBlanks: 3,
    targetDecoys: 2,
    minStrips: 3,
  );

  final hardConfig = BranchingConfig(
    difficulty: 'Hard',
    templates: [
      branchWindow4,
      branchTSpine4,
      branchStagger4,
      branchLadder5,
      branchCrossFence5,
      branchZigzag5,
      // Also use existing 4+ strip templates
      GridTemplate.window4,
      GridTemplate.grid5,
      GridTemplate.dense6,
      GridTemplate.irregularCross5,
      GridTemplate.doubleCross5,
      GridTemplate.staggered6,
    ],
    operators: ['+', '-', 'x', '/'],
    minOp: 1,
    maxOp: 30,
    maxRes: 80,
    targetBlanks: 4,
    targetDecoys: 3,
    minStrips: 4,
  );

  final mediumKeys = <String>{};
  final hardKeys = <String>{};

  // Load existing canonical keys from assets
  _loadExistingKeys('assets/levels/medium', mediumKeys);
  _loadExistingKeys('assets/levels/hard', hardKeys);

  const mediumTarget = 25;
  const hardTarget = 25;

  // Determine starting level numbers (after existing ones)
  final mediumStart = _countExistingLevels('assets/levels/medium') + 1;
  final hardStart = _countExistingLevels('assets/levels/hard') + 1;

  print('Medium puzzles start at level $mediumStart');
  print('Hard puzzles start at level $hardStart');
  print('');

  // Generate Medium branching puzzles
  print('── Generating Medium Branching Puzzles ──');
  var mediumGenerated = 0;
  var mediumSeed = 42000;
  final mediumLevels = <Level>[];

  while (mediumGenerated < mediumTarget && mediumSeed < 52000) {
    final random = Random(mediumSeed);
    mediumSeed++;

    final level = generateBranchingPuzzle(
      config: mediumConfig,
      levelId: mediumStart + mediumGenerated,
      random: random,
      existingKeys: mediumKeys,
    );

    if (level != null) {
      mediumKeys.add(level.canonicalKey);
      mediumLevels.add(level);
      mediumGenerated++;
      final stripCount = level.strips.length;
      final blankCount = level.blankCount;
      final intersections = _countIntersections(level);
      print(
        '  ✓ Medium #${mediumStart + mediumGenerated - 1}: '
        '${level.rows}×${level.cols} grid, '
        '$stripCount strips, $blankCount blanks, $intersections intersections '
        '(seed=${mediumSeed - 1})',
      );
    }
  }

  print('');
  print('── Generating Hard Branching Puzzles ──');
  var hardGenerated = 0;
  var hardSeed = 62000;
  final hardLevels = <Level>[];

  while (hardGenerated < hardTarget && hardSeed < 72000) {
    final random = Random(hardSeed);
    hardSeed++;

    final level = generateBranchingPuzzle(
      config: hardConfig,
      levelId: hardStart + hardGenerated,
      random: random,
      existingKeys: hardKeys,
    );

    if (level != null) {
      hardKeys.add(level.canonicalKey);
      hardLevels.add(level);
      hardGenerated++;
      final stripCount = level.strips.length;
      final blankCount = level.blankCount;
      final intersections = _countIntersections(level);
      print(
        '  ✓ Hard #${hardStart + hardGenerated - 1}: '
        '${level.rows}×${level.cols} grid, '
        '$stripCount strips, $blankCount blanks, $intersections intersections '
        '(seed=${hardSeed - 1})',
      );
    }
  }

  // Write JSON files
  print('');
  print('── Writing JSON Files ──');

  for (var i = 0; i < mediumLevels.length; i++) {
    final level = mediumLevels[i];
    final paddedId = level.id.toString().padLeft(3, '0');
    final path = 'assets/levels/medium/level_$paddedId.json';
    final json = LevelParser.toJson(level);
    final jsonStr = const JsonEncoder.withIndent('  ').convert(json);
    File(path).writeAsStringSync(jsonStr);
    print('  Written: $path');
  }

  for (var i = 0; i < hardLevels.length; i++) {
    final level = hardLevels[i];
    final paddedId = level.id.toString().padLeft(3, '0');
    final path = 'assets/levels/hard/level_$paddedId.json';
    final json = LevelParser.toJson(level);
    final jsonStr = const JsonEncoder.withIndent('  ').convert(json);
    File(path).writeAsStringSync(jsonStr);
    print('  Written: $path');
  }

  print('');
  print('╔════════════════════════════════════════════════════════════╗');
  print('║  Generation Summary                                      ║');
  print('╠════════════════════════════════════════════════════════════╣');
  print(
    '║  Medium branching puzzles generated: $mediumGenerated / $mediumTarget target     ║',
  );
  print(
    '║  Hard branching puzzles generated:   $hardGenerated / $hardTarget target     ║',
  );
  print('║  All puzzles verified: unique solution, valid arithmetic  ║');
  print('║  All puzzles deduplicated by canonical key                ║');
  print('╚════════════════════════════════════════════════════════════╝');
}

int _countExistingLevels(String dir) {
  final directory = Directory(dir);
  if (!directory.existsSync()) return 0;
  return directory
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.json'))
      .length;
}

void _loadExistingKeys(String dir, Set<String> keys) {
  final directory = Directory(dir);
  if (!directory.existsSync()) return;
  for (final file in directory.listSync().whereType<File>()) {
    if (!file.path.endsWith('.json')) continue;
    try {
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final level = LevelParser.fromJson(json);
      keys.add(level.canonicalKey);
    } catch (_) {
      // Skip malformed existing files
    }
  }
}

int _countIntersections(Level level) {
  final counts = <Pos, int>{};
  for (final strip in level.strips) {
    for (final p in strip.numberPositions) {
      counts[p] = (counts[p] ?? 0) + 1;
    }
  }
  return counts.values.where((c) => c > 1).length;
}
