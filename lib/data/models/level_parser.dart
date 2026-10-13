import '../../domain/domain.dart';

/// Serializes and deserializes versioned Level JSON formats with strict validation.
class LevelParser {
  static const int currentSchemaVersion = 1;

  /// Parses a Level object from a JSON map with comprehensive validation.
  /// Throws [LevelValidationException] on malformed or invalid schemas.
  static Level fromJson(Map<String, dynamic> json) {
    // 1. Validate Level ID and difficulty
    final id = json['id'];
    if (id is! int || id <= 0) {
      throw const LevelValidationException(
        'Level "id" must be a positive integer.',
      );
    }

    final difficulty = json['difficulty'];
    if (difficulty is! String || difficulty.trim().isEmpty) {
      throw const LevelValidationException(
        'Level "difficulty" must be a non-empty string.',
      );
    }

    // 2. Validate Grid Dimensions
    final rows = json['rows'];
    final cols = json['cols'];
    if (rows is! int || rows <= 0) {
      throw const LevelValidationException(
        'Level "rows" must be a positive integer.',
      );
    }
    if (cols is! int || cols <= 0) {
      throw const LevelValidationException(
        'Level "cols" must be a positive integer.',
      );
    }

    // Initialize full 2D grid filled with empty cells
    final grid = List.generate(
      rows,
      (_) => List.generate(cols, (_) => Cell.empty()),
    );

    // 3. Parse Cells
    final rawCells = json['cells'];
    if (rawCells is! List) {
      throw const LevelValidationException(
        'Level "cells" must be a list of cell objects.',
      );
    }

    final seenPositions = <Pos>{};

    for (var i = 0; i < rawCells.length; i++) {
      final cellMap = rawCells[i];
      if (cellMap is! Map) {
        throw LevelValidationException(
          'Cell at index $i is not a valid JSON map.',
        );
      }

      final r = cellMap['r'];
      final c = cellMap['c'];
      if (r is! int || r < 0 || r >= rows || c is! int || c < 0 || c >= cols) {
        throw LevelValidationException(
          'Cell at index $i has invalid coordinates ($r, $c) for a ${rows}x$cols grid.',
        );
      }

      final pos = Pos(r, c);
      if (!seenPositions.add(pos)) {
        throw LevelValidationException(
          'Duplicate cell definition found at position ($r, $c).',
        );
      }

      final rawType = (cellMap['t'] ?? cellMap['type'])
          ?.toString()
          .toLowerCase();
      if (rawType == null) {
        throw LevelValidationException(
          'Cell at ($r, $c) is missing required "t" or "type" field.',
        );
      }

      switch (rawType) {
        case 'n':
        case 'number':
          final v = cellMap['v'] ?? cellMap['value'];
          if (v is! int) {
            throw LevelValidationException(
              'Number cell at ($r, $c) requires integer "v" (value).',
            );
          }
          final isBlank =
              cellMap['blank'] == true || cellMap['isBlank'] == true;
          grid[r][c] = Cell.number(value: v, isBlank: isBlank);
          break;

        case 'o':
        case 'op':
        case 'operator':
          final rawOp = cellMap['op']?.toString();
          if (rawOp == null) {
            throw LevelValidationException(
              'Operator cell at ($r, $c) requires an "op" string.',
            );
          }
          final normalized = normalizeOperator(rawOp);
          if (normalized == null) {
            throw LevelValidationException(
              'Operator cell at ($r, $c) has unsupported operator "$rawOp". Supported: +, -, x, /.',
            );
          }
          grid[r][c] = Cell.op(normalized);
          break;

        case 'e':
        case 'equals':
          grid[r][c] = Cell.equals();
          break;

        default:
          throw LevelValidationException(
            'Cell at ($r, $c) has unrecognized type "$rawType".',
          );
      }
    }

    // 4. Parse Equation Strips
    final rawStrips = json['strips'];
    if (rawStrips is! List || rawStrips.isEmpty) {
      throw const LevelValidationException(
        'Level "strips" must be a non-empty list of strips.',
      );
    }

    final strips = <Strip>[];

    for (var sIdx = 0; sIdx < rawStrips.length; sIdx++) {
      final stripData = rawStrips[sIdx];
      if (stripData is! List || stripData.length != 5) {
        throw LevelValidationException(
          'Strip at index $sIdx must contain exactly 5 coordinate pairs [a, op, b, =, c].',
        );
      }

      final positions = <Pos>[];
      for (var cIdx = 0; cIdx < 5; cIdx++) {
        final pair = stripData[cIdx];
        if (pair is! List ||
            pair.length != 2 ||
            pair[0] is! int ||
            pair[1] is! int) {
          throw LevelValidationException(
            'Strip $sIdx, cell $cIdx must be a [row, col] integer coordinate pair.',
          );
        }
        final pr = pair[0] as int;
        final pc = pair[1] as int;
        if (pr < 0 || pr >= rows || pc < 0 || pc >= cols) {
          throw LevelValidationException(
            'Strip $sIdx, cell $cIdx coordinate ($pr, $pc) is out of bounds.',
          );
        }
        positions.add(Pos(pr, pc));
      }

      // Validate strip cell types
      final cellA = grid[positions[0].r][positions[0].c];
      final cellOp = grid[positions[1].r][positions[1].c];
      final cellB = grid[positions[2].r][positions[2].c];
      final cellEq = grid[positions[3].r][positions[3].c];
      final cellC = grid[positions[4].r][positions[4].c];

      if (cellA.type != CellType.number ||
          cellOp.type != CellType.op ||
          cellB.type != CellType.number ||
          cellEq.type != CellType.equals ||
          cellC.type != CellType.number) {
        throw LevelValidationException(
          'Strip $sIdx does not follow [number, op, number, equals, number] structure. '
          'Found: [${cellA.type.name}, ${cellOp.type.name}, ${cellB.type.name}, ${cellEq.type.name}, ${cellC.type.name}].',
        );
      }

      strips.add(Strip(positions));
    }

    // 5. Parse Number Tray
    final rawTray = json['tray'];
    if (rawTray is! List) {
      throw const LevelValidationException(
        'Level "tray" must be a list of integers.',
      );
    }

    final tray = <int>[];
    for (var i = 0; i < rawTray.length; i++) {
      final t = rawTray[i];
      if (t is! int) {
        throw LevelValidationException(
          'Tray item at index $i is not an integer ($t).',
        );
      }
      tray.add(t);
    }

    // Count blanks
    var blankCount = 0;
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        if (grid[r][c].isBlank) blankCount++;
      }
    }

    if (tray.length < blankCount) {
      throw LevelValidationException(
        'Tray has fewer tiles (${tray.length}) than blank cells ($blankCount) on the board.',
      );
    }

    return Level(
      id: id,
      difficulty: difficulty,
      rows: rows,
      cols: cols,
      grid: grid,
      strips: strips,
      tray: tray,
    );
  }

  /// Serializes a [Level] object into a versioned JSON-compatible map.
  static Map<String, dynamic> toJson(
    Level level, {
    int schemaVersion = currentSchemaVersion,
  }) {
    final cellsJson = <Map<String, dynamic>>[];

    for (var r = 0; r < level.rows; r++) {
      for (var c = 0; c < level.cols; c++) {
        final cell = level.grid[r][c];
        if (cell.type == CellType.empty) continue;

        switch (cell.type) {
          case CellType.number:
            cellsJson.add({
              'r': r,
              'c': c,
              't': 'n',
              'v': cell.value,
              'blank': cell.isBlank,
            });
            break;
          case CellType.op:
            cellsJson.add({'r': r, 'c': c, 't': 'o', 'op': cell.op});
            break;
          case CellType.equals:
            cellsJson.add({'r': r, 'c': c, 't': 'e'});
            break;
          case CellType.empty:
            break;
        }
      }
    }

    final stripsJson = level.strips
        .map((s) => s.cells.map((p) => [p.r, p.c]).toList())
        .toList();

    return {
      'schemaVersion': schemaVersion,
      'id': level.id,
      'difficulty': level.difficulty,
      'rows': level.rows,
      'cols': level.cols,
      'cells': cellsJson,
      'strips': stripsJson,
      'tray': List<int>.from(level.tray),
    };
  }
}
