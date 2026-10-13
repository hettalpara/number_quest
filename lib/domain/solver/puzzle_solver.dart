import '../models/models.dart';
import '../rules/rules.dart';

/// Backtracking solver with MRV (Minimum Remaining Values) heuristic pruning
/// to prove puzzle solution uniqueness and count solutions up to a given limit.
class PuzzleSolver {
  /// Counts valid solutions for [level] up to [limit].
  ///
  /// Interpretations:
  /// - `0`: Impossible or invalid puzzle (no solution exists).
  /// - `1`: Uniquely solvable puzzle (valid production level).
  /// - `>= 2`: Ambiguous puzzle (multiple distinct solutions exist; rejected).
  ///
  /// Assumptions:
  /// - Fixed number cells (`isBlank == false`) are constant and cannot be modified.
  /// - Blank number cells (`isBlank == true`) must each receive one number from the tray pool.
  /// - Each number in [level.tray] represents a separate tile instance; duplicate numbers
  ///   can be placed in multiple blanks up to their frequency in the tray.
  /// - Does NOT mutate [level].
  static int countSolutions(Level level, {int limit = 2}) {
    if (limit <= 0) return 0;
    if (level.strips.isEmpty) return 0;

    final blanks = level.blankPositions;
    final tray = List<int>.from(level.tray);

    // If there are more blanks than tray tiles, a solution is impossible
    if (tray.length < blanks.length) return 0;

    // Fast-path: 0 blanks
    if (blanks.isEmpty) {
      return isWon(level) ? 1 : 0;
    }

    // Working board map with fixed numbers and blanks initialized to null
    final boardValues = <Pos, int?>{};
    for (var r = 0; r < level.rows; r++) {
      for (var c = 0; c < level.cols; c++) {
        final cell = level.grid[r][c];
        if (cell.type == CellType.number) {
          final pos = Pos(r, c);
          boardValues[pos] = cell.isBlank ? null : cell.value;
        }
      }
    }

    // Map each number cell position to all strips that pass through it
    final stripsContaining = <Pos, List<Strip>>{};
    for (final strip in level.strips) {
      for (final p in strip.numberPositions) {
        (stripsContaining[p] ??= []).add(strip);
      }
    }

    /// Checks if placing number [val] at blank [pos] satisfies all completed equations containing [pos].
    bool fits(Pos pos, int val) {
      boardValues[pos] = val;
      var satisfiesAll = true;

      final strips = stripsContaining[pos] ?? const [];
      for (final strip in strips) {
        final a = boardValues[strip.aPos];
        final b = boardValues[strip.bPos];
        final c = boardValues[strip.cPos];

        // If this strip now has all 3 numbers filled, check its arithmetic truth
        if (a != null && b != null && c != null) {
          final opCell = level.cellAt(strip.opPos);
          final op = opCell?.op ?? '';
          if (!evalStrip(a, op, b, c)) {
            satisfiesAll = false;
            break;
          }
        }
      }

      boardValues[pos] = null; // Revert temporary placement
      return satisfiesAll;
    }

    var solutionsCount = 0;

    void dfs(List<int> pool) {
      if (solutionsCount >= limit) return;

      // Find unfilled blank using MRV (Minimum Remaining Values heuristic)
      Pos? bestPos;
      List<int>? bestCandidates;

      for (final pos in blanks) {
        if (boardValues[pos] != null) continue;

        // Distinct candidate numbers from remaining tray pool that fit this cell
        final uniqueInPool = pool.toSet();
        final legalCandidates = uniqueInPool
            .where((x) => fits(pos, x))
            .toList();

        // Dead end: this blank cannot legally be filled with any available number
        if (legalCandidates.isEmpty) return;

        // Choose blank with fewest candidate options (tightest constraint)
        if (bestCandidates == null ||
            legalCandidates.length < bestCandidates.length) {
          bestPos = pos;
          bestCandidates = legalCandidates;
        }
      }

      // If all blanks are filled, we found a valid solution!
      if (bestPos == null) {
        solutionsCount++;
        return;
      }

      // Branch on each valid candidate for the chosen blank
      for (final candidate in bestCandidates!) {
        boardValues[bestPos] = candidate;

        // Remove exactly one occurrence of candidate from the multiset pool
        final nextPool = List<int>.from(pool)..remove(candidate);
        dfs(nextPool);

        boardValues[bestPos] = null; // Backtrack

        if (solutionsCount >= limit) return;
      }
    }

    dfs(tray);
    return solutionsCount;
  }

  /// Convenience helper returning true if [level] has exactly 1 valid solution.
  static bool isUniquelySolvable(Level level) {
    return countSolutions(level, limit: 2) == 1;
  }
}
