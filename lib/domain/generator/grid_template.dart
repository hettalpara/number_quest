import '../models/models.dart';

/// Represents a geometric strip definition inside a layout template.
class TemplateStrip {
  final String id;
  final Pos aPos;
  final Pos opPos;
  final Pos bPos;
  final Pos eqPos;
  final Pos cPos;
  final bool isHorizontal;

  const TemplateStrip({
    required this.id,
    required this.aPos,
    required this.opPos,
    required this.bPos,
    required this.eqPos,
    required this.cPos,
    required this.isHorizontal,
  });

  List<Pos> get positions => [aPos, opPos, bPos, eqPos, cPos];
  List<Pos> get numberPositions => [aPos, bPos, cPos];
}

/// A crossword grid layout defining dimensions and intersecting equation strips.
class GridTemplate {
  final String name;
  final int rows;
  final int cols;
  final List<TemplateStrip> strips;

  const GridTemplate({
    required this.name,
    required this.rows,
    required this.cols,
    required this.strips,
  });

  /// All unique number cell coordinates across all strips in this layout.
  List<Pos> get numberPositions {
    final seen = <Pos>{};
    final result = <Pos>[];
    for (final strip in strips) {
      for (final p in strip.numberPositions) {
        if (seen.add(p)) result.add(p);
      }
    }
    return result;
  }

  /// All number coordinates that belong to 2 or more intersecting strips.
  List<Pos> get intersectionPositions {
    final counts = <Pos, int>{};
    for (final strip in strips) {
      for (final p in strip.numberPositions) {
        counts[p] = (counts[p] ?? 0) + 1;
      }
    }
    return counts.entries.where((e) => e.value > 1).map((e) => e.key).toList();
  }

  // ---------------------------------------------------------------------------
  // Predefined Standard Layout Templates
  // ---------------------------------------------------------------------------

  /// 2 strips (1 H, 1 V) intersecting at 1 shared number cell (1, 2).
  /// Perfect for Easy introductory puzzles.
  static const GridTemplate cross2 = GridTemplate(
    name: 'cross_2',
    rows: 6,
    cols: 5,
    strips: [
      TemplateStrip(
        id: 'h1',
        aPos: Pos(1, 0),
        opPos: Pos(1, 1),
        bPos: Pos(1, 2),
        eqPos: Pos(1, 3),
        cPos: Pos(1, 4),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'v1',
        aPos: Pos(1, 2),
        opPos: Pos(2, 2),
        bPos: Pos(3, 2),
        eqPos: Pos(4, 2),
        cPos: Pos(5, 2),
        isHorizontal: false,
      ),
    ],
  );

  /// 2 strips (1 H, 1 V) intersecting at (2, 4) - end of H, start of V.
  static const GridTemplate cross2Alt = GridTemplate(
    name: 'cross_2_alt',
    rows: 6,
    cols: 6,
    strips: [
      TemplateStrip(
        id: 'h1',
        aPos: Pos(1, 0),
        opPos: Pos(1, 1),
        bPos: Pos(1, 2),
        eqPos: Pos(1, 3),
        cPos: Pos(1, 4),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'v1',
        aPos: Pos(1, 0),
        opPos: Pos(2, 0),
        bPos: Pos(3, 0),
        eqPos: Pos(4, 0),
        cPos: Pos(5, 0),
        isHorizontal: false,
      ),
    ],
  );

  /// 3 strips (2 H, 1 V) in an H-ladder shape with 2 intersections.
  /// H1 at row 1, H2 at row 5, connected by vertical strip at col 2.
  static const GridTemplate ladder3 = GridTemplate(
    name: 'ladder_3',
    rows: 6,
    cols: 5,
    strips: [
      TemplateStrip(
        id: 'h1',
        aPos: Pos(1, 0),
        opPos: Pos(1, 1),
        bPos: Pos(1, 2),
        eqPos: Pos(1, 3),
        cPos: Pos(1, 4),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'h2',
        aPos: Pos(5, 0),
        opPos: Pos(5, 1),
        bPos: Pos(5, 2),
        eqPos: Pos(5, 3),
        cPos: Pos(5, 4),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'v1',
        aPos: Pos(1, 2),
        opPos: Pos(2, 2),
        bPos: Pos(3, 2),
        eqPos: Pos(4, 2),
        cPos: Pos(5, 2),
        isHorizontal: false,
      ),
    ],
  );

  /// 3 strips (1 H, 2 V) with 2 intersections at (2, 0) and (2, 4).
  static const GridTemplate doubleV3 = GridTemplate(
    name: 'double_v_3',
    rows: 6,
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
        aPos: Pos(0, 4),
        opPos: Pos(1, 4),
        bPos: Pos(2, 4),
        eqPos: Pos(3, 4),
        cPos: Pos(4, 4),
        isHorizontal: false,
      ),
    ],
  );

  /// 4 strips (2 H, 2 V) forming a closed 2x2 window with 4 intersections.
  static const GridTemplate window4 = GridTemplate(
    name: 'window_4',
    rows: 6,
    cols: 6,
    strips: [
      TemplateStrip(
        id: 'h1',
        aPos: Pos(1, 1),
        opPos: Pos(1, 2),
        bPos: Pos(1, 3),
        eqPos: Pos(1, 4),
        cPos: Pos(1, 5),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'h2',
        aPos: Pos(5, 1),
        opPos: Pos(5, 2),
        bPos: Pos(5, 3),
        eqPos: Pos(5, 4),
        cPos: Pos(5, 5),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'v1',
        aPos: Pos(1, 1),
        opPos: Pos(2, 1),
        bPos: Pos(3, 1),
        eqPos: Pos(4, 1),
        cPos: Pos(5, 1),
        isHorizontal: false,
      ),
      TemplateStrip(
        id: 'v2',
        aPos: Pos(1, 5),
        opPos: Pos(2, 5),
        bPos: Pos(3, 5),
        eqPos: Pos(4, 5),
        cPos: Pos(5, 5),
        isHorizontal: false,
      ),
    ],
  );

  /// 5 strips (3 H, 2 V) with 6 intersections.
  static const GridTemplate grid5 = GridTemplate(
    name: 'grid_5',
    rows: 6,
    cols: 6,
    strips: [
      TemplateStrip(
        id: 'h1',
        aPos: Pos(1, 1),
        opPos: Pos(1, 2),
        bPos: Pos(1, 3),
        eqPos: Pos(1, 4),
        cPos: Pos(1, 5),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'h2',
        aPos: Pos(3, 1),
        opPos: Pos(3, 2),
        bPos: Pos(3, 3),
        eqPos: Pos(3, 4),
        cPos: Pos(3, 5),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'h3',
        aPos: Pos(5, 1),
        opPos: Pos(5, 2),
        bPos: Pos(5, 3),
        eqPos: Pos(5, 4),
        cPos: Pos(5, 5),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'v1',
        aPos: Pos(1, 1),
        opPos: Pos(2, 1),
        bPos: Pos(3, 1),
        eqPos: Pos(4, 1),
        cPos: Pos(5, 1),
        isHorizontal: false,
      ),
      TemplateStrip(
        id: 'v2',
        aPos: Pos(1, 5),
        opPos: Pos(2, 5),
        bPos: Pos(3, 5),
        eqPos: Pos(4, 5),
        cPos: Pos(5, 5),
        isHorizontal: false,
      ),
    ],
  );

  /// 6 strips (3 H, 3 V) forming a dense 3x3 crossword grid with 9 intersections.
  static const GridTemplate dense6 = GridTemplate(
    name: 'dense_6',
    rows: 6,
    cols: 6,
    strips: [
      TemplateStrip(
        id: 'h1',
        aPos: Pos(1, 1),
        opPos: Pos(1, 2),
        bPos: Pos(1, 3),
        eqPos: Pos(1, 4),
        cPos: Pos(1, 5),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'h2',
        aPos: Pos(3, 1),
        opPos: Pos(3, 2),
        bPos: Pos(3, 3),
        eqPos: Pos(3, 4),
        cPos: Pos(3, 5),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'h3',
        aPos: Pos(5, 1),
        opPos: Pos(5, 2),
        bPos: Pos(5, 3),
        eqPos: Pos(5, 4),
        cPos: Pos(5, 5),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'v1',
        aPos: Pos(1, 1),
        opPos: Pos(2, 1),
        bPos: Pos(3, 1),
        eqPos: Pos(4, 1),
        cPos: Pos(5, 1),
        isHorizontal: false,
      ),
      TemplateStrip(
        id: 'v2',
        aPos: Pos(1, 3),
        opPos: Pos(2, 3),
        bPos: Pos(3, 3),
        eqPos: Pos(4, 3),
        cPos: Pos(5, 3),
        isHorizontal: false,
      ),
      TemplateStrip(
        id: 'v3',
        aPos: Pos(1, 5),
        opPos: Pos(2, 5),
        bPos: Pos(3, 5),
        eqPos: Pos(4, 5),
        cPos: Pos(5, 5),
        isHorizontal: false,
      ),
    ],
  );

  /// 5 strips (2 H, 3 V) forming a high-density double horizontal cross with 6 intersections.
  static const GridTemplate doubleCross5 = GridTemplate(
    name: 'double_cross_5',
    rows: 6,
    cols: 6,
    strips: [
      TemplateStrip(
        id: 'h1',
        aPos: Pos(1, 1),
        opPos: Pos(1, 2),
        bPos: Pos(1, 3),
        eqPos: Pos(1, 4),
        cPos: Pos(1, 5),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'h2',
        aPos: Pos(5, 1),
        opPos: Pos(5, 2),
        bPos: Pos(5, 3),
        eqPos: Pos(5, 4),
        cPos: Pos(5, 5),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'v1',
        aPos: Pos(1, 1),
        opPos: Pos(2, 1),
        bPos: Pos(3, 1),
        eqPos: Pos(4, 1),
        cPos: Pos(5, 1),
        isHorizontal: false,
      ),
      TemplateStrip(
        id: 'v2',
        aPos: Pos(1, 3),
        opPos: Pos(2, 3),
        bPos: Pos(3, 3),
        eqPos: Pos(4, 3),
        cPos: Pos(5, 3),
        isHorizontal: false,
      ),
      TemplateStrip(
        id: 'v3',
        aPos: Pos(1, 5),
        opPos: Pos(2, 5),
        bPos: Pos(3, 5),
        eqPos: Pos(4, 5),
        cPos: Pos(5, 5),
        isHorizontal: false,
      ),
    ],
  );

  /// 5 strips (3 H, 2 V) in an irregular staggered arrangement with 6 intersections and open spaces.
  static const GridTemplate irregularCross5 = GridTemplate(
    name: 'irregular_cross_5',
    rows: 7,
    cols: 7,
    strips: [
      TemplateStrip(
        id: 'h1',
        aPos: Pos(1, 0),
        opPos: Pos(1, 1),
        bPos: Pos(1, 2),
        eqPos: Pos(1, 3),
        cPos: Pos(1, 4),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'h2',
        aPos: Pos(3, 2),
        opPos: Pos(3, 3),
        bPos: Pos(3, 4),
        eqPos: Pos(3, 5),
        cPos: Pos(3, 6),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'h3',
        aPos: Pos(5, 2),
        opPos: Pos(5, 3),
        bPos: Pos(5, 4),
        eqPos: Pos(5, 5),
        cPos: Pos(5, 6),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'v1',
        aPos: Pos(1, 2),
        opPos: Pos(2, 2),
        bPos: Pos(3, 2),
        eqPos: Pos(4, 2),
        cPos: Pos(5, 2),
        isHorizontal: false,
      ),
      TemplateStrip(
        id: 'v2',
        aPos: Pos(1, 4),
        opPos: Pos(2, 4),
        bPos: Pos(3, 4),
        eqPos: Pos(4, 4),
        cPos: Pos(5, 4),
        isHorizontal: false,
      ),
    ],
  );

  /// 6 strips (3 H, 3 V) in an irregular staggered crossword layout with 8 intersections.
  static const GridTemplate staggered6 = GridTemplate(
    name: 'staggered_6',
    rows: 7,
    cols: 7,
    strips: [
      TemplateStrip(
        id: 'h1',
        aPos: Pos(1, 0),
        opPos: Pos(1, 1),
        bPos: Pos(1, 2),
        eqPos: Pos(1, 3),
        cPos: Pos(1, 4),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'h2',
        aPos: Pos(3, 2),
        opPos: Pos(3, 3),
        bPos: Pos(3, 4),
        eqPos: Pos(3, 5),
        cPos: Pos(3, 6),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'h3',
        aPos: Pos(5, 0),
        opPos: Pos(5, 1),
        bPos: Pos(5, 2),
        eqPos: Pos(5, 3),
        cPos: Pos(5, 4),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'v1',
        aPos: Pos(1, 0),
        opPos: Pos(2, 0),
        bPos: Pos(3, 0),
        eqPos: Pos(4, 0),
        cPos: Pos(5, 0),
        isHorizontal: false,
      ),
      TemplateStrip(
        id: 'v2',
        aPos: Pos(1, 2),
        opPos: Pos(2, 2),
        bPos: Pos(3, 2),
        eqPos: Pos(4, 2),
        cPos: Pos(5, 2),
        isHorizontal: false,
      ),
      TemplateStrip(
        id: 'v3',
        aPos: Pos(1, 4),
        opPos: Pos(2, 4),
        bPos: Pos(3, 4),
        eqPos: Pos(4, 4),
        cPos: Pos(5, 4),
        isHorizontal: false,
      ),
    ],
  );

  /// 6 strips in a dual-cluster layout with a bridge equation and open gaps.
  static const GridTemplate mediumTwinLoops6 = GridTemplate(
    name: 'medium_twin_loops_6',
    rows: 8,
    cols: 8,
    strips: [
      TemplateStrip(
        id: 'h1',
        aPos: Pos(1, 1),
        opPos: Pos(1, 2),
        bPos: Pos(1, 3),
        eqPos: Pos(1, 4),
        cPos: Pos(1, 5),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'v1',
        aPos: Pos(1, 1),
        opPos: Pos(2, 1),
        bPos: Pos(3, 1),
        eqPos: Pos(4, 1),
        cPos: Pos(5, 1),
        isHorizontal: false,
      ),
      TemplateStrip(
        id: 'v2',
        aPos: Pos(1, 5),
        opPos: Pos(2, 5),
        bPos: Pos(3, 5),
        eqPos: Pos(4, 5),
        cPos: Pos(5, 5),
        isHorizontal: false,
      ),
      TemplateStrip(
        id: 'h2',
        aPos: Pos(5, 1),
        opPos: Pos(5, 2),
        bPos: Pos(5, 3),
        eqPos: Pos(5, 4),
        cPos: Pos(5, 5),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'h3',
        aPos: Pos(3, 3),
        opPos: Pos(3, 4),
        bPos: Pos(3, 5),
        eqPos: Pos(3, 6),
        cPos: Pos(3, 7),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'v3',
        aPos: Pos(3, 7),
        opPos: Pos(4, 7),
        bPos: Pos(5, 7),
        eqPos: Pos(6, 7),
        cPos: Pos(7, 7),
        isHorizontal: false,
      ),
    ],
  );

  /// 7 strips forming an interconnected network of equation groups with bridge strips and gaps.
  static const GridTemplate mediumStaggered7 = GridTemplate(
    name: 'medium_staggered_7',
    rows: 8,
    cols: 8,
    strips: [
      TemplateStrip(
        id: 'h1',
        aPos: Pos(1, 1),
        opPos: Pos(1, 2),
        bPos: Pos(1, 3),
        eqPos: Pos(1, 4),
        cPos: Pos(1, 5),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'v1',
        aPos: Pos(1, 1),
        opPos: Pos(2, 1),
        bPos: Pos(3, 1),
        eqPos: Pos(4, 1),
        cPos: Pos(5, 1),
        isHorizontal: false,
      ),
      TemplateStrip(
        id: 'v2',
        aPos: Pos(1, 5),
        opPos: Pos(2, 5),
        bPos: Pos(3, 5),
        eqPos: Pos(4, 5),
        cPos: Pos(5, 5),
        isHorizontal: false,
      ),
      TemplateStrip(
        id: 'h_bridge',
        aPos: Pos(3, 3),
        opPos: Pos(3, 4),
        bPos: Pos(3, 5),
        eqPos: Pos(3, 6),
        cPos: Pos(3, 7),
        isHorizontal: true,
      ),
      TemplateStrip(
        id: 'v_left',
        aPos: Pos(3, 3),
        opPos: Pos(4, 3),
        bPos: Pos(5, 3),
        eqPos: Pos(6, 3),
        cPos: Pos(7, 3),
        isHorizontal: false,
      ),
      TemplateStrip(
        id: 'v_right',
        aPos: Pos(3, 7),
        opPos: Pos(4, 7),
        bPos: Pos(5, 7),
        eqPos: Pos(6, 7),
        cPos: Pos(7, 7),
        isHorizontal: false,
      ),
      TemplateStrip(
        id: 'h_bottom',
        aPos: Pos(7, 3),
        opPos: Pos(7, 4),
        bPos: Pos(7, 5),
        eqPos: Pos(7, 6),
        cPos: Pos(7, 7),
        isHorizontal: true,
      ),
    ],
  );
}
