from python_generator.models import Pos, Strip, GridTemplate
from python_generator.templates import _make_strip

ASYMMETRIC_8 = GridTemplate(
    name="asymmetric_8",
    rows=8,
    cols=8,
    strips=(
        _make_strip([[1, 1], [1, 2], [1, 3], [1, 4], [1, 5]]), # H1
        _make_strip([[3, 1], [3, 2], [3, 3], [3, 4], [3, 5]]), # H2
        _make_strip([[5, 1], [5, 2], [5, 3], [5, 4], [5, 5]]), # H3
        _make_strip([[3, 3], [3, 4], [3, 5], [3, 6], [3, 7]]), # H4
        _make_strip([[1, 1], [2, 1], [3, 1], [4, 1], [5, 1]]), # V1
        _make_strip([[1, 3], [2, 3], [3, 3], [4, 3], [5, 3]]), # V2
        _make_strip([[1, 5], [2, 5], [3, 5], [4, 5], [5, 5]]), # V3
        _make_strip([[3, 7], [4, 7], [5, 7], [6, 7], [7, 7]]), # V4
    ),
)

GRAND_CROSS_9 = GridTemplate(
    name="grand_cross_9",
    rows=7,
    cols=7,
    strips=(
        _make_strip([[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]), # H1
        _make_strip([[3, 0], [3, 1], [3, 2], [3, 3], [3, 4]]), # H2
        _make_strip([[5, 0], [5, 1], [5, 2], [5, 3], [5, 4]]), # H3
        _make_strip([[1, 2], [1, 3], [1, 4], [1, 5], [1, 6]]), # H4
        _make_strip([[5, 2], [5, 3], [5, 4], [5, 5], [5, 6]]), # H5
        _make_strip([[1, 0], [2, 0], [3, 0], [4, 0], [5, 0]]), # V1
        _make_strip([[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]]), # V2
        _make_strip([[1, 4], [2, 4], [3, 4], [4, 4], [5, 4]]), # V3
        _make_strip([[1, 6], [2, 6], [3, 6], [4, 6], [5, 6]]), # V4
    ),
)

for t in [ASYMMETRIC_8, GRAND_CROSS_9]:
    print(f"{t.name}: strips={len(t.strips)}, numbers={len(t.number_positions)}, intersections={len(t.intersection_positions)}")
