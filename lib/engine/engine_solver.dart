/// Pure Dart solver for SumBuddy arithmetic crossword puzzles.
///
/// Features:
/// - MRV (Minimum Remaining Values) heuristic pruning.
/// - Validates completed equations using the arithmetic evaluator.
/// - Checks puzzle solution uniqueness (stops at limit=2).
/// - 100% pure Dart, zero UI or Flutter dependencies.
library;

import 'arithmetic_evaluator.dart';

class EnginePos {
  final int r;
  final int c;
  const EnginePos(this.r, this.c);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EnginePos && runtimeType == other.runtimeType && r == other.r && c == other.c;

  @override
  int get hashCode => Object.hash(r, c);

  @override
  String toString() => '($r, $c)';
}

class EngineStripDef {
  final EnginePos a;
  final String op;
  final EnginePos b;
  final EnginePos c;

  const EngineStripDef({
    required this.a,
    required this.op,
    required this.b,
    required this.c,
  });

  List<EnginePos> get numberPositions => [a, b, c];
}

class EngineSolver {
  /// Counts the number of valid solutions up to [limit].
  ///
  /// Returns 1 if uniquely solvable.
  static int countSolutions({
    required Map<EnginePos, int?> boardNumbers,
    required List<EnginePos> blankPositions,
    required List<EngineStripDef> strips,
    required List<int> tray,
    int limit = 2,
  }) {
    if (limit <= 0) return 0;
    if (strips.isEmpty) return 0;
    if (tray.length != blankPositions.length) return 0;
    if (blankPositions.isEmpty) return 1;

    // Working board map with fixed and currently placed values
    final workingBoard = Map<EnginePos, int?>.from(boardNumbers);

    // Map each number cell position to strips that traverse it
    final stripsContaining = <EnginePos, List<EngineStripDef>>{};
    for (final strip in strips) {
      for (final p in strip.numberPositions) {
        (stripsContaining[p] ??= []).add(strip);
      }
    }

    bool fits(EnginePos pos, int val) {
      workingBoard[pos] = val;
      var satisfiesAll = true;

      final traversingStrips = stripsContaining[pos] ?? const [];
      for (final strip in traversingStrips) {
        final valA = workingBoard[strip.a];
        final valB = workingBoard[strip.b];
        final valC = workingBoard[strip.c];

        if (valA != null && valB != null && valC != null) {
          if (!evalStrip(valA, strip.op, valB, valC)) {
            satisfiesAll = false;
            break;
          }
        }
      }

      workingBoard[pos] = null; // Revert temporary placement
      return satisfiesAll;
    }

    var solutionsCount = 0;

    void dfs(List<int> pool) {
      if (solutionsCount >= limit) return;

      // MRV heuristic: choose blank with the fewest valid candidate numbers
      EnginePos? bestPos;
      List<int>? bestCandidates;

      for (final pos in blankPositions) {
        if (workingBoard[pos] != null) continue;

        final uniquePool = pool.toSet();
        final legalCandidates = uniquePool.where((x) => fits(pos, x)).toList();

        // Dead end: no remaining tray number fits this blank
        if (legalCandidates.isEmpty) return;

        if (bestCandidates == null || legalCandidates.length < bestCandidates.length) {
          bestPos = pos;
          bestCandidates = legalCandidates;
        }
      }

      // If all blanks are filled, a valid solution has been reached!
      if (bestPos == null) {
        solutionsCount++;
        return;
      }

      for (final candidate in bestCandidates!) {
        workingBoard[bestPos] = candidate;

        // Remove exactly one instance of candidate from the multiset pool
        final nextPool = List<int>.from(pool)..remove(candidate);
        dfs(nextPool);

        workingBoard[bestPos] = null; // Backtrack

        if (solutionsCount >= limit) return;
      }
    }

    dfs(tray);
    return solutionsCount;
  }
}
