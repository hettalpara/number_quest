from python_generator.models import Pos, Strip, GridTemplate
from python_generator.templates import _make_strip

def test_all_templates():
    templates = []
    
    # Category 1: Small Cross
    CROSS_2 = GridTemplate(
        name="cross_2", rows=6, cols=5,
        strips=(_make_strip([[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]),
                _make_strip([[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]]))
    )
    CROSS_2_ALT = GridTemplate(
        name="cross_2_alt", rows=7, cols=5,
        strips=(_make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
                _make_strip([[2, 4], [3, 4], [4, 4], [5, 4], [6, 4]]))
    )
    CROSS_2_CENTER = GridTemplate(
        name="cross_2_center", rows=5, cols=5,
        strips=(_make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
                _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]))
    )
    CROSS_2_CORNER = GridTemplate(
        name="cross_2_corner", rows=5, cols=5,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]))
    )
    templates.extend([CROSS_2, CROSS_2_ALT, CROSS_2_CENTER, CROSS_2_CORNER])

    # Category 2: T-Shaped
    BRANCH_T_3 = GridTemplate(
        name="branch_t_3", rows=5, cols=5,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
                _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]))
    )
    INVERTED_T_3 = GridTemplate(
        name="inverted_t_3", rows=5, cols=7,
        strips=(_make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
                _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
                _make_strip([[2, 2], [2, 3], [2, 4], [2, 5], [2, 6]]))
    )
    SIDEWAYS_T_3 = GridTemplate(
        name="sideways_t_3", rows=5, cols=5,
        strips=(_make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
                _make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
                _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]))
    )
    templates.extend([BRANCH_T_3, INVERTED_T_3, SIDEWAYS_T_3])

    # Category 3: L-Shaped / Zigzag
    BRANCH_L_3 = GridTemplate(
        name="branch_l_3", rows=5, cols=5,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
                _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]))
    )
    CORNER_L_3 = GridTemplate(
        name="corner_l_3", rows=5, cols=9,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
                _make_strip([[4, 4], [4, 5], [4, 6], [4, 7], [4, 8]]))
    )
    BRANCH_Z_3 = GridTemplate(
        name="branch_z_3", rows=5, cols=7,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
                _make_strip([[2, 2], [2, 3], [2, 4], [2, 5], [2, 6]]))
    )
    templates.extend([BRANCH_L_3, CORNER_L_3, BRANCH_Z_3])

    # Category 4: Offset Crosses
    BRANCH_PLUS_3 = GridTemplate(
        name="branch_plus_3", rows=7, cols=5,
        strips=(_make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
                _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
                _make_strip([[2, 2], [3, 2], [4, 2], [5, 2], [6, 2]]))
    )
    OFFSET_CROSS_3 = GridTemplate(
        name="offset_cross_3", rows=6, cols=7,
        strips=(_make_strip([[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]),
                _make_strip([[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]]),
                _make_strip([[5, 2], [5, 3], [5, 4], [5, 5], [5, 6]]))
    )
    STAGGER_CROSS_4 = GridTemplate(
        name="stagger_cross_4", rows=8, cols=7,
        strips=(_make_strip([[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]),
                _make_strip([[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]]),
                _make_strip([[3, 2], [3, 3], [3, 4], [3, 5], [3, 6]]),
                _make_strip([[3, 6], [4, 6], [5, 6], [6, 6], [7, 6]]))
    )
    templates.extend([BRANCH_PLUS_3, OFFSET_CROSS_3, STAGGER_CROSS_4])

    # Category 5: Asymmetric Branching
    BRANCH_STAGGER_4 = GridTemplate(
        name="branch_stagger_4", rows=5, cols=5,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
                _make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
                _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]))
    )
    ASYMMETRIC_BRANCH_5 = GridTemplate(
        name="asymmetric_branch_5", rows=7, cols=9,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
                _make_strip([[2, 2], [2, 3], [2, 4], [2, 5], [2, 6]]),
                _make_strip([[2, 6], [3, 6], [4, 6], [5, 6], [6, 6]]),
                _make_strip([[6, 4], [6, 5], [6, 6], [6, 7], [6, 8]]))
    )
    BRANCH_ZIGZAG_5 = GridTemplate(
        name="branch_zigzag_5", rows=5, cols=9,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
                _make_strip([[2, 4], [2, 5], [2, 6], [2, 7], [2, 8]]),
                _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
                _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]))
    )
    templates.extend([BRANCH_STAGGER_4, ASYMMETRIC_BRANCH_5, BRANCH_ZIGZAG_5])

    # Category 6: Tall Vertical Chains with Branches (Screenshot 2)
    TALL_VERTICAL_SNAKE_4 = GridTemplate(
        name="tall_vertical_snake_4", rows=9, cols=7,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
                _make_strip([[4, 2], [4, 3], [4, 4], [4, 5], [4, 6]]),
                _make_strip([[4, 6], [5, 6], [6, 6], [7, 6], [8, 6]]))
    )
    TALL_SPINE_5 = GridTemplate(
        name="tall_spine_5", rows=9, cols=7,
        strips=(_make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
                _make_strip([[4, 2], [5, 2], [6, 2], [7, 2], [8, 2]]),
                _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
                _make_strip([[8, 2], [8, 3], [8, 4], [8, 5], [8, 6]]))
    )
    TALL_SPINE_6 = GridTemplate(
        name="tall_spine_6", rows=9, cols=7,
        strips=(_make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
                _make_strip([[4, 2], [5, 2], [6, 2], [7, 2], [8, 2]]),
                _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[2, 2], [2, 3], [2, 4], [2, 5], [2, 6]]),
                _make_strip([[6, 0], [6, 1], [6, 2], [6, 3], [6, 4]]),
                _make_strip([[8, 2], [8, 3], [8, 4], [8, 5], [8, 6]]))
    )
    templates.extend([TALL_VERTICAL_SNAKE_4, TALL_SPINE_5, TALL_SPINE_6])

    # Category 7: Ladder Layouts
    BRANCH_LADDER_5 = GridTemplate(
        name="branch_ladder_5", rows=5, cols=5,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
                _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
                _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
                _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]))
    )
    BRANCH_CROSS_FENCE_5 = GridTemplate(
        name="branch_cross_fence_5", rows=5, cols=5,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
                _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
                _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
                _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]))
    )
    LADDER_CROSS_7 = GridTemplate(
        name="ladder_cross_7", rows=7, cols=9,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
                _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
                _make_strip([[2, 4], [2, 5], [2, 6], [2, 7], [2, 8]]),
                _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
                _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
                _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]))
    )
    LADDER_8 = GridTemplate(
        name="ladder_8", rows=9, cols=7,
        strips=(_make_strip([[0, 1], [0, 2], [0, 3], [0, 4], [0, 5]]),
                _make_strip([[2, 1], [2, 2], [2, 3], [2, 4], [2, 5]]),
                _make_strip([[4, 1], [4, 2], [4, 3], [4, 4], [4, 5]]),
                _make_strip([[8, 1], [8, 2], [8, 3], [8, 4], [8, 5]]),
                _make_strip([[0, 1], [1, 1], [2, 1], [3, 1], [4, 1]]),
                _make_strip([[4, 1], [5, 1], [6, 1], [7, 1], [8, 1]]),
                _make_strip([[0, 5], [1, 5], [2, 5], [3, 5], [4, 5]]),
                _make_strip([[4, 5], [5, 5], [6, 5], [7, 5], [8, 5]]))
    )
    templates.extend([BRANCH_LADDER_5, BRANCH_CROSS_FENCE_5, LADDER_CROSS_7, LADDER_8])

    # Category 8: Window or Box-Shaped (Screenshots 3, 4, 5)
    BRANCH_WINDOW_4 = GridTemplate(
        name="branch_window_4", rows=5, cols=5,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
                _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
                _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]))
    )
    WINDOW_BRANCH_5 = GridTemplate(
        name="window_branch_5", rows=9, cols=5,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
                _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
                _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
                _make_strip([[4, 4], [5, 4], [6, 4], [7, 4], [8, 4]]))
    )
    WINDOW_EXTENDED_6 = GridTemplate(
        name="window_extended_6", rows=7, cols=9,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
                _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
                _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
                _make_strip([[2, 2], [2, 3], [2, 4], [2, 5], [2, 6]]),
                _make_strip([[2, 6], [3, 6], [4, 6], [5, 6], [6, 6]]))
    )
    WINDOW_DOUBLE_BRANCH_6 = GridTemplate(
        name="window_double_branch_6", rows=9, cols=7,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
                _make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
                _make_strip([[2, 0], [3, 0], [4, 0], [5, 0], [6, 0]]),
                _make_strip([[6, 0], [6, 1], [6, 2], [6, 3], [6, 4]]),
                _make_strip([[4, 4], [5, 4], [6, 4], [7, 4], [8, 4]]))
    )
    templates.extend([BRANCH_WINDOW_4, WINDOW_BRANCH_5, WINDOW_EXTENDED_6, WINDOW_DOUBLE_BRANCH_6])

    # Category 9: Dense Interconnected Crosswords (Screenshot 1)
    CLASSIC_3X3 = GridTemplate(
        name="classic_3x3", rows=5, cols=5,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
                _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
                _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
                _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
                _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]))
    )
    STAGGERED_6 = GridTemplate(
        name="staggered_6", rows=7, cols=7,
        strips=(_make_strip([[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]),
                _make_strip([[3, 2], [3, 3], [3, 4], [3, 5], [3, 6]]),
                _make_strip([[5, 0], [5, 1], [5, 2], [5, 3], [5, 4]]),
                _make_strip([[1, 0], [2, 0], [3, 0], [4, 0], [5, 0]]),
                _make_strip([[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]]),
                _make_strip([[1, 4], [2, 4], [3, 4], [4, 4], [5, 4]]))
    )
    TWIN_WINDOW_6 = GridTemplate(
        name="twin_window_6", rows=7, cols=7,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
                _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
                _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
                _make_strip([[2, 2], [2, 3], [2, 4], [2, 5], [2, 6]]),
                _make_strip([[2, 6], [3, 6], [4, 6], [5, 6], [6, 6]]))
    )
    CROSSWORD_GRID_8 = GridTemplate(
        name="crossword_grid_8", rows=8, cols=9,
        strips=(_make_strip([[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]),
                _make_strip([[1, 4], [1, 5], [1, 6], [1, 7], [1, 8]]),
                _make_strip([[3, 2], [3, 3], [3, 4], [3, 5], [3, 6]]),
                _make_strip([[5, 0], [5, 1], [5, 2], [5, 3], [5, 4]]),
                _make_strip([[1, 0], [2, 0], [3, 0], [4, 0], [5, 0]]),
                _make_strip([[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]]),
                _make_strip([[1, 4], [2, 4], [3, 4], [4, 4], [5, 4]]),
                _make_strip([[3, 6], [4, 6], [5, 6], [6, 6], [7, 6]]))
    )
    GRAND_CROSS_9 = GridTemplate(
        name="grand_cross_9", rows=7, cols=9,
        strips=(_make_strip([[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]),
                _make_strip([[1, 4], [1, 5], [1, 6], [1, 7], [1, 8]]),
                _make_strip([[3, 2], [3, 3], [3, 4], [3, 5], [3, 6]]),
                _make_strip([[5, 0], [5, 1], [5, 2], [5, 3], [5, 4]]),
                _make_strip([[5, 4], [5, 5], [5, 6], [5, 7], [5, 8]]),
                _make_strip([[1, 0], [2, 0], [3, 0], [4, 0], [5, 0]]),
                _make_strip([[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]]),
                _make_strip([[1, 4], [2, 4], [3, 4], [4, 4], [5, 4]]),
                _make_strip([[1, 6], [2, 6], [3, 6], [4, 6], [5, 6]]))
    )
    templates.extend([CLASSIC_3X3, STAGGERED_6, TWIN_WINDOW_6, CROSSWORD_GRID_8, GRAND_CROSS_9])

    # Category 10: Larger Interconnected Layouts
    MEDIUM_STAGGERED_7 = GridTemplate(
        name="medium_staggered_7", rows=8, cols=8,
        strips=(_make_strip([[1, 1], [1, 2], [1, 3], [1, 4], [1, 5]]),
                _make_strip([[1, 1], [2, 1], [3, 1], [4, 1], [5, 1]]),
                _make_strip([[1, 5], [2, 5], [3, 5], [4, 5], [5, 5]]),
                _make_strip([[3, 3], [3, 4], [3, 5], [3, 6], [3, 7]]),
                _make_strip([[3, 3], [4, 3], [5, 3], [6, 3], [7, 3]]),
                _make_strip([[3, 7], [4, 7], [5, 7], [6, 7], [7, 7]]),
                _make_strip([[7, 3], [7, 4], [7, 5], [7, 6], [7, 7]]))
    )
    T_SHAPED_8 = GridTemplate(
        name="t_shaped_8", rows=9, cols=9,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[0, 4], [0, 5], [0, 6], [0, 7], [0, 8]]),
                _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
                _make_strip([[4, 4], [5, 4], [6, 4], [7, 4], [8, 4]]),
                _make_strip([[4, 2], [4, 3], [4, 4], [4, 5], [4, 6]]),
                _make_strip([[6, 2], [6, 3], [6, 4], [6, 5], [6, 6]]),
                _make_strip([[2, 2], [3, 2], [4, 2], [5, 2], [6, 2]]),
                _make_strip([[2, 6], [3, 6], [4, 6], [5, 6], [6, 6]]))
    )
    ASYMMETRIC_8 = GridTemplate(
        name="asymmetric_8", rows=8, cols=10,
        strips=(_make_strip([[1, 1], [1, 2], [1, 3], [1, 4], [1, 5]]),
                _make_strip([[3, 1], [3, 2], [3, 3], [3, 4], [3, 5]]),
                _make_strip([[5, 1], [5, 2], [5, 3], [5, 4], [5, 5]]),
                _make_strip([[3, 5], [3, 6], [3, 7], [3, 8], [3, 9]]),
                _make_strip([[1, 1], [2, 1], [3, 1], [4, 1], [5, 1]]),
                _make_strip([[1, 3], [2, 3], [3, 3], [4, 3], [5, 3]]),
                _make_strip([[1, 5], [2, 5], [3, 5], [4, 5], [5, 5]]),
                _make_strip([[3, 7], [4, 7], [5, 7], [6, 7], [7, 7]]))
    )
    BRANCH_T_SPINE_4 = GridTemplate(
        name="branch_t_spine_4", rows=5, cols=7,
        strips=(_make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
                _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
                _make_strip([[2, 2], [2, 3], [2, 4], [2, 5], [2, 6]]),
                _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]))
    )
    templates.extend([MEDIUM_STAGGERED_7, T_SHAPED_8, ASYMMETRIC_8, BRANCH_T_SPINE_4])

    from scratch_validate_geometry import validate_template
    total_errors = 0
    for t in templates:
        errs = validate_template(t)
        if errs:
            print(f"FAILED {t.name}:")
            for e in errs:
                print(f"  - {e}")
            total_errors += len(errs)
        else:
            print(f"OK {t.name}: {len(t.strips)} strips, {len(t.number_positions)} numbers, {len(t.intersection_positions)} intersections")
    print(f"\nTotal templates tested: {len(templates)}, Total errors: {total_errors}")

test_all_templates()
