"""Crossword layout templates for SumBuddy arithmetic crossword puzzles.

Structural categories inspired by reference puzzle designs:
1. Small cross layouts (2 strips: Cross-2, Cross-2 Alt, Center-Cross-2, Corner-Cross-2)
2. T-shaped layouts (3 strips: Branch-T-3, Inverted-T-3, Sideways-T-3)
3. L-shaped / Zigzag layouts (3 strips: Branch-L-3, Corner-L-3, Branch-Z-3)
4. Offset crosses (3-4 strips: Branch-Plus-3, Offset-Cross-3, Stagger-Cross-4)
5. Asymmetric branching layouts (4-5 strips: Branch-Stagger-4, Asymmetric-Branch-5, Branch-Zigzag-5)
6. Tall vertical chains with horizontal branches (4-6 strips: Tall-Vertical-Snake-4, Tall-Spine-5, Tall-Spine-6)
7. Ladder layouts (5 & 8 strips: Branch-Ladder-5, Branch-Cross-Fence-5, Ladder-Cross-7, Ladder-8)
8. Window or box-shaped layouts (4-6 strips: Branch-Window-4, Window-Branch-5, Window-Extended-6, Window-Double-Branch-6)
9. Dense interconnected crosswords (6-9 strips: Classic-3x3, Staggered-6, Twin-Window-6, Crossword-Grid-8, Grand-Cross-9)
10. Larger layouts with multiple shared number cells (7-9 strips: Medium-Staggered-7, T-Shaped-8, Asymmetric-8, Branch-T-Spine-4)
"""
from typing import Dict, List
from .models import Pos, Strip, GridTemplate


def _make_strip(coords: List[List[int]]) -> Strip:
    return Strip(tuple(Pos(r, c) for r, c in coords))  # type: ignore


# ─────────────────────────────────────────────────────────────────────────────
# CATEGORY 1: SMALL CROSS LAYOUTS (2 strips, 1 intersection)
# ─────────────────────────────────────────────────────────────────────────────

CROSS_2 = GridTemplate(
    name="cross_2",
    rows=6,
    cols=5,
    strips=(
        _make_strip([[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]),
        _make_strip([[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]]),
    ),
)

CROSS_2_ALT = GridTemplate(
    name="cross_2_alt",
    rows=7,
    cols=5,
    strips=(
        _make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
        _make_strip([[2, 4], [3, 4], [4, 4], [5, 4], [6, 4]]),
    ),
)

CROSS_2_CENTER = GridTemplate(
    name="cross_2_center",
    rows=5,
    cols=5,
    strips=(
        _make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
        _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
    ),
)

CROSS_2_CORNER = GridTemplate(
    name="cross_2_corner",
    rows=5,
    cols=5,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
    ),
)


# ─────────────────────────────────────────────────────────────────────────────
# CATEGORY 2: T-SHAPED LAYOUTS (3 strips, 2 intersections)
# ─────────────────────────────────────────────────────────────────────────────

BRANCH_T_3 = GridTemplate(
    name="branch_t_3",
    rows=5,
    cols=5,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
        _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
    ),
)

INVERTED_T_3 = GridTemplate(
    name="inverted_t_3",
    rows=5,
    cols=7,
    strips=(
        _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
        _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
        _make_strip([[2, 2], [2, 3], [2, 4], [2, 5], [2, 6]]),
    ),
)

SIDEWAYS_T_3 = GridTemplate(
    name="sideways_t_3",
    rows=5,
    cols=5,
    strips=(
        _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
        _make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
        _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
    ),
)


# ─────────────────────────────────────────────────────────────────────────────
# CATEGORY 3: L-SHAPED / ZIGZAG LAYOUTS (3 strips, 2 intersections)
# ─────────────────────────────────────────────────────────────────────────────

BRANCH_L_3 = GridTemplate(
    name="branch_l_3",
    rows=5,
    cols=5,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
        _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
    ),
)

CORNER_L_3 = GridTemplate(
    name="corner_l_3",
    rows=5,
    cols=9,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
        _make_strip([[4, 4], [4, 5], [4, 6], [4, 7], [4, 8]]),
    ),
)

BRANCH_Z_3 = GridTemplate(
    name="branch_z_3",
    rows=5,
    cols=7,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
        _make_strip([[2, 2], [2, 3], [2, 4], [2, 5], [2, 6]]),
    ),
)


# ─────────────────────────────────────────────────────────────────────────────
# CATEGORY 4: OFFSET CROSSES (3-4 strips, 2-3 intersections)
# ─────────────────────────────────────────────────────────────────────────────

BRANCH_PLUS_3 = GridTemplate(
    name="branch_plus_3",
    rows=7,
    cols=5,
    strips=(
        _make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
        _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
        _make_strip([[2, 2], [3, 2], [4, 2], [5, 2], [6, 2]]),
    ),
)

OFFSET_CROSS_3 = GridTemplate(
    name="offset_cross_3",
    rows=6,
    cols=7,
    strips=(
        _make_strip([[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]),
        _make_strip([[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]]),
        _make_strip([[5, 2], [5, 3], [5, 4], [5, 5], [5, 6]]),
    ),
)

STAGGER_CROSS_4 = GridTemplate(
    name="stagger_cross_4",
    rows=8,
    cols=7,
    strips=(
        _make_strip([[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]),
        _make_strip([[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]]),
        _make_strip([[3, 2], [3, 3], [3, 4], [3, 5], [3, 6]]),
        _make_strip([[3, 6], [4, 6], [5, 6], [6, 6], [7, 6]]),
    ),
)


# ─────────────────────────────────────────────────────────────────────────────
# CATEGORY 5: ASYMMETRIC BRANCHING LAYOUTS (4-5 strips)
# ─────────────────────────────────────────────────────────────────────────────

BRANCH_STAGGER_4 = GridTemplate(
    name="branch_stagger_4",
    rows=5,
    cols=5,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
        _make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
        _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
    ),
)

ASYMMETRIC_BRANCH_5 = GridTemplate(
    name="asymmetric_branch_5",
    rows=7,
    cols=9,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
        _make_strip([[2, 2], [2, 3], [2, 4], [2, 5], [2, 6]]),
        _make_strip([[2, 6], [3, 6], [4, 6], [5, 6], [6, 6]]),
        _make_strip([[6, 4], [6, 5], [6, 6], [6, 7], [6, 8]]),
    ),
)

BRANCH_ZIGZAG_5 = GridTemplate(
    name="branch_zigzag_5",
    rows=5,
    cols=9,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
        _make_strip([[2, 4], [2, 5], [2, 6], [2, 7], [2, 8]]),
        _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
        _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
    ),
)


# ─────────────────────────────────────────────────────────────────────────────
# CATEGORY 6: TALL VERTICAL CHAINS WITH HORIZONTAL BRANCHES (4-6 strips)
# ─────────────────────────────────────────────────────────────────────────────

TALL_VERTICAL_SNAKE_4 = GridTemplate(
    name="tall_vertical_snake_4",
    rows=9,
    cols=7,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
        _make_strip([[4, 2], [4, 3], [4, 4], [4, 5], [4, 6]]),
        _make_strip([[4, 6], [5, 6], [6, 6], [7, 6], [8, 6]]),
    ),
)

TALL_SPINE_5 = GridTemplate(
    name="tall_spine_5",
    rows=9,
    cols=7,
    strips=(
        _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
        _make_strip([[4, 2], [5, 2], [6, 2], [7, 2], [8, 2]]),
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
        _make_strip([[8, 2], [8, 3], [8, 4], [8, 5], [8, 6]]),
    ),
)

TALL_SPINE_6 = GridTemplate(
    name="tall_spine_6",
    rows=9,
    cols=7,
    strips=(
        _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
        _make_strip([[4, 2], [5, 2], [6, 2], [7, 2], [8, 2]]),
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[2, 2], [2, 3], [2, 4], [2, 5], [2, 6]]),
        _make_strip([[6, 0], [6, 1], [6, 2], [6, 3], [6, 4]]),
        _make_strip([[8, 2], [8, 3], [8, 4], [8, 5], [8, 6]]),
    ),
)


# ─────────────────────────────────────────────────────────────────────────────
# CATEGORY 7: LADDER LAYOUTS (5 & 8 strips)
# ─────────────────────────────────────────────────────────────────────────────

BRANCH_LADDER_5 = GridTemplate(
    name="branch_ladder_5",
    rows=5,
    cols=5,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
        _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
        _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
        _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
    ),
)

BRANCH_CROSS_FENCE_5 = GridTemplate(
    name="branch_cross_fence_5",
    rows=5,
    cols=5,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
        _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
        _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
        _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
    ),
)

LADDER_CROSS_7 = GridTemplate(
    name="ladder_cross_7",
    rows=7,
    cols=9,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
        _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
        _make_strip([[2, 4], [2, 5], [2, 6], [2, 7], [2, 8]]),
        _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
        _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
        _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
    ),
)

LADDER_8 = GridTemplate(
    name="ladder_8",
    rows=9,
    cols=7,
    strips=(
        _make_strip([[0, 1], [0, 2], [0, 3], [0, 4], [0, 5]]),
        _make_strip([[2, 1], [2, 2], [2, 3], [2, 4], [2, 5]]),
        _make_strip([[4, 1], [4, 2], [4, 3], [4, 4], [4, 5]]),
        _make_strip([[8, 1], [8, 2], [8, 3], [8, 4], [8, 5]]),
        _make_strip([[0, 1], [1, 1], [2, 1], [3, 1], [4, 1]]),
        _make_strip([[4, 1], [5, 1], [6, 1], [7, 1], [8, 1]]),
        _make_strip([[0, 5], [1, 5], [2, 5], [3, 5], [4, 5]]),
        _make_strip([[4, 5], [5, 5], [6, 5], [7, 5], [8, 5]]),
    ),
)


# ─────────────────────────────────────────────────────────────────────────────
# CATEGORY 8: WINDOW OR BOX-SHAPED LAYOUTS (4-6 strips)
# ─────────────────────────────────────────────────────────────────────────────

BRANCH_WINDOW_4 = GridTemplate(
    name="branch_window_4",
    rows=5,
    cols=5,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
        _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
        _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
    ),
)

WINDOW_BRANCH_5 = GridTemplate(
    name="window_branch_5",
    rows=9,
    cols=5,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
        _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
        _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
        _make_strip([[4, 4], [5, 4], [6, 4], [7, 4], [8, 4]]),
    ),
)

WINDOW_EXTENDED_6 = GridTemplate(
    name="window_extended_6",
    rows=7,
    cols=9,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
        _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
        _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
        _make_strip([[2, 2], [2, 3], [2, 4], [2, 5], [2, 6]]),
        _make_strip([[2, 6], [3, 6], [4, 6], [5, 6], [6, 6]]),
    ),
)

WINDOW_DOUBLE_BRANCH_6 = GridTemplate(
    name="window_double_branch_6",
    rows=9,
    cols=7,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
        _make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
        _make_strip([[2, 0], [3, 0], [4, 0], [5, 0], [6, 0]]),
        _make_strip([[6, 0], [6, 1], [6, 2], [6, 3], [6, 4]]),
        _make_strip([[4, 4], [5, 4], [6, 4], [7, 4], [8, 4]]),
    ),
)


# ─────────────────────────────────────────────────────────────────────────────
# CATEGORY 9: DENSE INTERCONNECTED CROSSWORDS (6-9 strips)
# ─────────────────────────────────────────────────────────────────────────────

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

TWIN_WINDOW_6 = GridTemplate(
    name="twin_window_6",
    rows=7,
    cols=7,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
        _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
        _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
        _make_strip([[2, 2], [2, 3], [2, 4], [2, 5], [2, 6]]),
        _make_strip([[2, 6], [3, 6], [4, 6], [5, 6], [6, 6]]),
    ),
)

CROSSWORD_GRID_8 = GridTemplate(
    name="crossword_grid_8",
    rows=8,
    cols=9,
    strips=(
        _make_strip([[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]),
        _make_strip([[1, 4], [1, 5], [1, 6], [1, 7], [1, 8]]),
        _make_strip([[3, 2], [3, 3], [3, 4], [3, 5], [3, 6]]),
        _make_strip([[5, 0], [5, 1], [5, 2], [5, 3], [5, 4]]),
        _make_strip([[1, 0], [2, 0], [3, 0], [4, 0], [5, 0]]),
        _make_strip([[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]]),
        _make_strip([[1, 4], [2, 4], [3, 4], [4, 4], [5, 4]]),
        _make_strip([[3, 6], [4, 6], [5, 6], [6, 6], [7, 6]]),
    ),
)

GRAND_CROSS_9 = GridTemplate(
    name="grand_cross_9",
    rows=7,
    cols=9,
    strips=(
        _make_strip([[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]),
        _make_strip([[1, 4], [1, 5], [1, 6], [1, 7], [1, 8]]),
        _make_strip([[3, 2], [3, 3], [3, 4], [3, 5], [3, 6]]),
        _make_strip([[5, 0], [5, 1], [5, 2], [5, 3], [5, 4]]),
        _make_strip([[5, 4], [5, 5], [5, 6], [5, 7], [5, 8]]),
        _make_strip([[1, 0], [2, 0], [3, 0], [4, 0], [5, 0]]),
        _make_strip([[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]]),
        _make_strip([[1, 4], [2, 4], [3, 4], [4, 4], [5, 4]]),
        _make_strip([[1, 6], [2, 6], [3, 6], [4, 6], [5, 6]]),
    ),
)


# ─────────────────────────────────────────────────────────────────────────────
# CATEGORY 10: LARGER INTERCONNECTED LAYOUTS (7-8 strips)
# ─────────────────────────────────────────────────────────────────────────────

MEDIUM_STAGGERED_7 = GridTemplate(
    name="medium_staggered_7",
    rows=8,
    cols=8,
    strips=(
        _make_strip([[1, 1], [1, 2], [1, 3], [1, 4], [1, 5]]),
        _make_strip([[1, 1], [2, 1], [3, 1], [4, 1], [5, 1]]),
        _make_strip([[1, 5], [2, 5], [3, 5], [4, 5], [5, 5]]),
        _make_strip([[3, 3], [3, 4], [3, 5], [3, 6], [3, 7]]),
        _make_strip([[3, 3], [4, 3], [5, 3], [6, 3], [7, 3]]),
        _make_strip([[3, 7], [4, 7], [5, 7], [6, 7], [7, 7]]),
        _make_strip([[7, 3], [7, 4], [7, 5], [7, 6], [7, 7]]),
    ),
)

T_SHAPED_8 = GridTemplate(
    name="t_shaped_8",
    rows=9,
    cols=9,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[0, 4], [0, 5], [0, 6], [0, 7], [0, 8]]),
        _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
        _make_strip([[4, 4], [5, 4], [6, 4], [7, 4], [8, 4]]),
        _make_strip([[4, 2], [4, 3], [4, 4], [4, 5], [4, 6]]),
        _make_strip([[6, 2], [6, 3], [6, 4], [6, 5], [6, 6]]),
        _make_strip([[2, 2], [3, 2], [4, 2], [5, 2], [6, 2]]),
        _make_strip([[2, 6], [3, 6], [4, 6], [5, 6], [6, 6]]),
    ),
)

ASYMMETRIC_8 = GridTemplate(
    name="asymmetric_8",
    rows=8,
    cols=10,
    strips=(
        _make_strip([[1, 1], [1, 2], [1, 3], [1, 4], [1, 5]]),
        _make_strip([[3, 1], [3, 2], [3, 3], [3, 4], [3, 5]]),
        _make_strip([[5, 1], [5, 2], [5, 3], [5, 4], [5, 5]]),
        _make_strip([[3, 5], [3, 6], [3, 7], [3, 8], [3, 9]]),
        _make_strip([[1, 1], [2, 1], [3, 1], [4, 1], [5, 1]]),
        _make_strip([[1, 3], [2, 3], [3, 3], [4, 3], [5, 3]]),
        _make_strip([[1, 5], [2, 5], [3, 5], [4, 5], [5, 5]]),
        _make_strip([[3, 7], [4, 7], [5, 7], [6, 7], [7, 7]]),
    ),
)

BRANCH_T_SPINE_4 = GridTemplate(
    name="branch_t_spine_4",
    rows=5,
    cols=7,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
        _make_strip([[2, 2], [2, 3], [2, 4], [2, 5], [2, 6]]),
        _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
    ),
)


# ─────────────────────────────────────────────────────────────────────────────
# TEMPLATE LISTINGS BY DIFFICULTY TIER
# ─────────────────────────────────────────────────────────────────────────────

TEMPLATES_BY_DIFFICULTY: Dict[str, List[GridTemplate]] = {
    "easy": [
        # 2-4 equations: Small crosses, T-shapes, L-shapes, offset crosses, small window
        CROSS_2,
        CROSS_2_ALT,
        CROSS_2_CENTER,
        CROSS_2_CORNER,
        BRANCH_T_3,
        INVERTED_T_3,
        SIDEWAYS_T_3,
        BRANCH_L_3,
        CORNER_L_3,
        BRANCH_Z_3,
        BRANCH_PLUS_3,
        OFFSET_CROSS_3,
        BRANCH_WINDOW_4,
        STAGGER_CROSS_4,
    ],
    "medium": [
        # 4-6 equations: Window/box, tall vertical chains, ladder, asymmetric, twin loops
        BRANCH_WINDOW_4,
        BRANCH_T_SPINE_4,
        BRANCH_STAGGER_4,
        TALL_VERTICAL_SNAKE_4,
        STAGGER_CROSS_4,
        BRANCH_LADDER_5,
        BRANCH_CROSS_FENCE_5,
        BRANCH_ZIGZAG_5,
        WINDOW_BRANCH_5,
        TALL_SPINE_5,
        ASYMMETRIC_BRANCH_5,
        CLASSIC_3X3,
        STAGGERED_6,
        TWIN_WINDOW_6,
        WINDOW_EXTENDED_6,
        WINDOW_DOUBLE_BRANCH_6,
        TALL_SPINE_6,
    ],
    "hard": [
        # 6-9 equations: Dense interconnected crosswords, multi-rail ladders, large asymmetric
        CLASSIC_3X3,
        STAGGERED_6,
        TWIN_WINDOW_6,
        WINDOW_EXTENDED_6,
        WINDOW_DOUBLE_BRANCH_6,
        TALL_SPINE_6,
        LADDER_CROSS_7,
        MEDIUM_STAGGERED_7,
        T_SHAPED_8,
        LADDER_8,
        ASYMMETRIC_8,
        CROSSWORD_GRID_8,
        GRAND_CROSS_9,
    ],
}
