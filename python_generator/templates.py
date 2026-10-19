"""Crossword layout templates for SumBuddy.

Includes:
- Easy: 2-strip intersecting layouts (Cross-2, Offset Cross-2)
- Medium: 3-strip branching layouts (T-shape, L-shape, Z-shape, Hub, Plus)
- Hard: 4-5 strip connected layouts (Window-4, T-Spine-4, Stagger-4, Ladder-5)
- Classic: 3x3 Crossmath full grid (3 horizontal + 3 vertical strips, 9 numbers, 6 equations)
"""
from typing import Dict, List
from .models import Pos, Strip, GridTemplate


def _make_strip(coords: List[List[int]]) -> Strip:
    return Strip(tuple(Pos(r, c) for r, c in coords))  # type: ignore


# ─────────────────────────────────────────────────────────────────────────────
# EASY TEMPLATES (2 strips, 1 intersection)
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


# ─────────────────────────────────────────────────────────────────────────────
# MEDIUM TEMPLATES (3 strips, 2-3 intersections, branching & T/L/Z shapes)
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

BRANCH_HUB_3 = GridTemplate(
    name="branch_hub_3",
    rows=5,
    cols=5,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
        _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
    ),
)


# ─────────────────────────────────────────────────────────────────────────────
# HARD TEMPLATES (4-5 strips, 4+ intersections, tight constraints)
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


# ─────────────────────────────────────────────────────────────────────────────
# HARD TEMPLATES (6–9 strips, 6+ intersections, interconnected deduction)
# ─────────────────────────────────────────────────────────────────────────────

# 6 Strips: Classic 3x3 Crossmath (3 H, 3 V, 9 shared number cells)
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

# 6 Strips: Staggered Crossword (3 H, 3 V, 8 shared number cells)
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

# 6 Strips: Twin Window Loops (3 H, 3 V, 6 shared number cells)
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

# 7 Strips: Ladder Cross (4 H, 3 V, 9 shared number cells)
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

# 7 Strips: Interconnected Staggered (3 H, 4 V, 7 shared number cells)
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

# 8 Strips: T-Shaped Branched Window (4 H, 4 V, 7 shared number cells)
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

# 8 Strips: Dual-Rail Ladder (4 H rungs, 4 V rails, 8 shared number cells)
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

# 8 Strips: Asymmetric Branching Crossword (4 H, 4 V, 10 shared number cells)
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

# 9 Strips: Grand Cross (5 H, 4 V, 11 shared number cells)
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

TEMPLATES_BY_DIFFICULTY: Dict[str, List[GridTemplate]] = {
    "easy": [CROSS_2, CROSS_2_ALT],
    "medium": [BRANCH_T_3, BRANCH_L_3, BRANCH_Z_3, BRANCH_PLUS_3, BRANCH_HUB_3],
    "hard": [
        CLASSIC_3X3,
        STAGGERED_6,
        TWIN_WINDOW_6,
        LADDER_CROSS_7,
        MEDIUM_STAGGERED_7,
        T_SHAPED_8,
        LADDER_8,
        ASYMMETRIC_8,
        GRAND_CROSS_9,
    ],
}

