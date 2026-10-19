import sys
import random

from python_generator.models import Pos, Strip, GridTemplate
from python_generator.templates import _make_strip

# Test creating 6-9 strip templates
CLASSIC_3X3 = GridTemplate(
    name="classic_3x3",
    rows=5,
    cols=5,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
        _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
        _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
        _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
        _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
    ),
)

STAGGERED_6 = GridTemplate(
    name="staggered_6",
    rows=7,
    cols=7,
    strips=(
        _make_strip([[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]),
        _make_strip([[3, 2], [3, 3], [3, 4], [3, 5], [3, 6]]),
        _make_strip([[5, 0], [5, 1], [5, 2], [5, 3], [5, 4]]),
        _make_strip([[1, 0], [2, 0], [3, 0], [4, 0], [5, 0]]),
        _make_strip([[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]]),
        _make_strip([[1, 4], [2, 4], [3, 4], [4, 4], [5, 4]]),
    ),
)

LADDER_CROSS_7 = GridTemplate(
    name="ladder_cross_7",
    rows=7,
    cols=7,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
        _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
        _make_strip([[2, 2], [2, 3], [2, 4], [2, 5], [2, 6]]),
        _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
        _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
        _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
    ),
)

for t in [CLASSIC_3X3, STAGGERED_6, LADDER_CROSS_7]:
    print(f"Template {t.name}: strips={len(t.strips)}, numbers={len(t.number_positions)}, intersections={len(t.intersection_positions)}")
