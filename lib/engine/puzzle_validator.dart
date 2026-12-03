/// Pure Dart puzzle validator for SumBuddy.
///
/// Implements complete Phase 1 validation:
/// - Board dimensions and cell coordinates.
/// - Equation strip structure and connectedness.
/// - Shared-cell consistency (identical values across all intersecting strips).
/// - Difficulty-specific allowed and required operators:
///     * Easy: '+' and '-' only. No required operator. Rejects '*' and '/'.
///     * Medium: '+', '-', and '*'. Requires at least one '*'. Rejects '/'.
///     * Hard: '+', '-', '*', and '/'. Requires at least one '/'.
///     * Strip count, blank count, layout, and numbers are unrestricted at every difficulty.
/// - Number rules: whole numbers only, within [1, 999]. No zero tiles, no negative numbers.
/// - Tray consistency: tray multiset must match blank cell solutions exactly (1-to-1).
/// - Arithmetic correctness: every strip evaluated using normal mathematical precedence.
/// - Solution uniqueness: verified with backtracking solver (strictly 1 solution).
/// - Zero Flutter UI or widget dependencies.
library;

import 'arithmetic_evaluator.dart';
import 'engine_solver.dart';

class EngineValidationResult {
  final bool isValid;
  final List<String> errors;
  final int solutionCount;

  const EngineValidationResult({
    required this.isValid,
    required this.errors,
    this.solutionCount = 0,
  });

  @override
  String toString() => isValid
      ? 'EngineValidationResult(VALID, solutions: $solutionCount)'
      : 'EngineValidationResult(INVALID, errors: ${errors.join("; ")})';
}

class PuzzleValidator {
  /// Validates a puzzle definition provided as a JSON map.
  static EngineValidationResult validateJson(
    Map<String, dynamic> json, {
    bool checkSolver = true,
  }) {
    final errors = <String>[];

    // 1. Difficulty & Dimensions
    final rawDifficulty = json['difficulty']?.toString().toLowerCase().trim();
    if (rawDifficulty == null || rawDifficulty.isEmpty) {
      errors.add('Missing difficulty');
      return EngineValidationResult(isValid: false, errors: errors);
    }

    if (rawDifficulty != 'easy' && rawDifficulty != 'medium' && rawDifficulty != 'hard') {
      errors.add('Unrecognized difficulty: $rawDifficulty. Must be Easy, Medium, or Hard');
    }

    final rows = json['rows'];
    final cols = json['cols'];
    if (rows is! int || rows <= 0 || cols is! int || cols <= 0) {
      errors.add('Invalid board dimensions: ${rows}x$cols');
      return EngineValidationResult(isValid: false, errors: errors);
    }

    // 2. Parse cells
    final rawCells = json['cells'];
    if (rawCells is! List || rawCells.isEmpty) {
      errors.add('Missing or empty cells list');
      return EngineValidationResult(isValid: false, errors: errors);
    }

    final cellMap = <EnginePos, Map<String, dynamic>>{};
    final seenCoords = <EnginePos>{};

    for (var i = 0; i < rawCells.length; i++) {
      final c = rawCells[i];
      if (c is! Map) {
        errors.add('Cell at index $i is not a valid map');
        continue;
      }
      final r = c['r'];
      final col = c['c'];
      if (r is! int || col is! int || r < 0 || r >= rows || col < 0 || col >= cols) {
        errors.add('Cell at index $i has invalid coordinates ($r, $col)');
        continue;
      }
      final pos = EnginePos(r, col);
      if (!seenCoords.add(pos)) {
        errors.add('Duplicate cell coordinate at $pos');
      }
      cellMap[pos] = Map<String, dynamic>.from(c);
    }

    // 3. Parse equation strips
    final rawStrips = json['strips'];
    if (rawStrips is! List || rawStrips.isEmpty) {
      errors.add('Missing or empty strips list');
      return EngineValidationResult(isValid: false, errors: errors);
    }

    final parsedStrips = <EngineStripDef>[];
    final stripCellsList = <List<EnginePos>>[];
    final usedOps = <String>{};

    // Shared cell value tracking
    final sharedValues = <EnginePos, int>{};

    for (var sIdx = 0; sIdx < rawStrips.length; sIdx++) {
      final s = rawStrips[sIdx];
      if (s is! List || s.length != 5) {
        errors.add('Strip $sIdx length is not 5');
        continue;
      }

      final coords = <EnginePos>[];
      var stripCoordsValid = true;
      for (var cIdx = 0; cIdx < 5; cIdx++) {
        final pair = s[cIdx];
        if (pair is! List || pair.length != 2 || pair[0] is! int || pair[1] is! int) {
          errors.add('Strip $sIdx, cell $cIdx is not an [r, c] pair');
          stripCoordsValid = false;
          break;
        }
        final pr = pair[0] as int;
        final pc = pair[1] as int;
        if (pr < 0 || pr >= rows || pc < 0 || pc >= cols) {
          errors.add('Strip $sIdx, cell $cIdx coordinate ($pr, $pc) out of bounds');
          stripCoordsValid = false;
          break;
        }
        coords.add(EnginePos(pr, pc));
      }

      if (!stripCoordsValid) continue;

      final posA = coords[0];
      final posOp = coords[1];
      final posB = coords[2];
      final posEq = coords[3];
      final posC = coords[4];

      final cellA = cellMap[posA];
      final cellOp = cellMap[posOp];
      final cellB = cellMap[posB];
      final cellEq = cellMap[posEq];
      final cellC = cellMap[posC];

      if (cellA == null || cellOp == null || cellB == null || cellEq == null || cellC == null) {
        errors.add('Strip $sIdx references undefined cells in the grid');
        continue;
      }

      final tA = (cellA['t'] ?? cellA['type'])?.toString().toLowerCase();
      final tOp = (cellOp['t'] ?? cellOp['type'])?.toString().toLowerCase();
      final tB = (cellB['t'] ?? cellB['type'])?.toString().toLowerCase();
      final tEq = (cellEq['t'] ?? cellEq['type'])?.toString().toLowerCase();
      final tC = (cellC['t'] ?? cellC['type'])?.toString().toLowerCase();

      if (tA != 'n' && tA != 'number' ||
          tB != 'n' && tB != 'number' ||
          tC != 'n' && tC != 'number') {
        errors.add('Strip $sIdx operand cells must be number cells');
      }
      if (tOp != 'o' && tOp != 'op' && tOp != 'operator') {
        errors.add('Strip $sIdx operator cell must be of type operator');
      }
      if (tEq != 'e' && tEq != 'equals') {
        errors.add('Strip $sIdx equals cell must be of type equals');
      }

      final vA = cellA['v'] ?? cellA['value'];
      final vB = cellB['v'] ?? cellB['value'];
      final vC = cellC['v'] ?? cellC['value'];
      final rawOp = cellOp['op']?.toString() ?? '';
      final op = normalizeOperator(rawOp);

      if (op == null) {
        errors.add('Strip $sIdx has unrecognized operator: "$rawOp"');
        continue;
      }
      usedOps.add(op);

      if (vA is! int || vB is! int || vC is! int) {
        errors.add('Strip $sIdx contains null or non-integer numbers');
        continue;
      }

      // Check number range: whole numbers from 1 to 999. No zero tiles!
      for (final val in [vA, vB, vC]) {
        if (val < kMinValidNumber || val > kMaxValidNumber) {
          errors.add('Number $val in strip $sIdx outside allowed range [1, 999]');
        }
      }

      // Check shared-cell consistency
      for (final pair in [(posA, vA), (posB, vB), (posC, vC)]) {
        final pos = pair.$1;
        final val = pair.$2;
        if (sharedValues.containsKey(pos) && sharedValues[pos] != val) {
          errors.add('Shared-cell conflict at $pos: ${sharedValues[pos]} != $val');
        }
        sharedValues[pos] = val;
      }

      // Evaluate equation strip with normal mathematical precedence
      if (!evalStrip(vA, op, vB, vC)) {
        errors.add('Strip $sIdx equation fails evaluation: $vA $op $vB != $vC');
      }

      parsedStrips.add(EngineStripDef(a: posA, op: op, b: posB, c: posC));
      stripCellsList.add([posA, posB, posC]);
    }

    // 4. Connected layout check (all strips form a single connected component)
    if (parsedStrips.length > 1) {
      final adj = List.generate(parsedStrips.length, (_) => <int>{});
      for (var i = 0; i < parsedStrips.length; i++) {
        final setI = stripCellsList[i].toSet();
        for (var j = i + 1; j < parsedStrips.length; j++) {
          if (stripCellsList[j].any(setI.contains)) {
            adj[i].add(j);
            adj[j].add(i);
          }
        }
      }

      final visited = <int>{};
      final queue = [0];
      while (queue.isNotEmpty) {
        final curr = queue.removeLast();
        if (visited.add(curr)) {
          queue.addAll(adj[curr].difference(visited));
        }
      }

      if (visited.length != parsedStrips.length) {
        errors.add('Equation layout is disconnected (multiple separate components)');
      }
    }

    // 5. Difficulty-specific operator rules
    if (rawDifficulty == 'easy') {
      if (usedOps.contains('*') || usedOps.contains('/')) {
        errors.add('Easy difficulty rejects multiplication and division');
      }
    } else if (rawDifficulty == 'medium') {
      if (!usedOps.contains('*')) {
        errors.add('Medium difficulty requires at least one multiplication operator (*)');
      }
      if (usedOps.contains('/')) {
        errors.add('Medium difficulty rejects division');
      }
    } else if (rawDifficulty == 'hard') {
      if (!usedOps.contains('/')) {
        errors.add('Hard difficulty requires at least one division operator (/)');
      }
    }

    // 6. Tray consistency: exactly matches blank cell ground-truth multiset
    final blankPositions = <EnginePos>[];
    final groundTruthBlankValues = <int>[];
    final boardNumbers = <EnginePos, int?>{};

    for (final entry in cellMap.entries) {
      final pos = entry.key;
      final c = entry.value;
      final type = (c['t'] ?? c['type'])?.toString().toLowerCase();
      if (type == 'n' || type == 'number') {
        final val = c['v'] ?? c['value'];
        final isBlank = c['blank'] == true || c['isBlank'] == true;
        if (isBlank) {
          blankPositions.add(pos);
          if (val is int) groundTruthBlankValues.add(val);
          boardNumbers[pos] = null;
        } else {
          boardNumbers[pos] = val is int ? val : null;
        }
      }
    }

    final rawTray = json['tray'];
    if (rawTray is! List) {
      errors.add('Missing or non-list tray');
      return EngineValidationResult(isValid: false, errors: errors);
    }

    final trayNumbers = <int>[];
    for (final t in rawTray) {
      if (t is! int) {
        errors.add('Non-integer value in tray: $t');
      } else {
        trayNumbers.add(t);
      }
    }

    if (trayNumbers.length != blankPositions.length) {
      errors.add('Tray size (${trayNumbers.length}) must equal blank count (${blankPositions.length})');
    }

    final sortedTray = List<int>.from(trayNumbers)..sort();
    final sortedBlanks = List<int>.from(groundTruthBlankValues)..sort();
    if (sortedTray.length != sortedBlanks.length ||
        !Iterable.generate(sortedTray.length, (i) => sortedTray[i] == sortedBlanks[i]).every((b) => b)) {
      errors.add('Tray tiles $sortedTray do not match blank solutions $sortedBlanks');
    }

    // 7. Solution Uniqueness Check via Pure Dart EngineSolver
    var solutionCount = 0;
    if (checkSolver && errors.isEmpty) {
      solutionCount = EngineSolver.countSolutions(
        boardNumbers: boardNumbers,
        blankPositions: blankPositions,
        strips: parsedStrips,
        tray: trayNumbers,
        limit: 2,
      );

      if (solutionCount == 0) {
        errors.add('Puzzle is unsolvable (0 solutions)');
      } else if (solutionCount > 1) {
        errors.add('Puzzle has multiple solutions ($solutionCount solutions)');
      }
    }

    return EngineValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      solutionCount: solutionCount,
    );
  }
}
