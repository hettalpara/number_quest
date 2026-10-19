import random
import time
from typing import Dict, List, Optional, Set, Tuple

from python_generator.models import Pos, Cell, GridTemplate, Level
from python_generator.templates import _make_strip
from python_generator.solver import PuzzleSolver
from scratch_test_fast_solve import solve_template_fast, CLASSIC_3X3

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

def select_deduction_blanks(template: GridTemplate, assignment: Dict[Pos, int], rng: random.Random, target_blanks=6):
    intersections = list(template.intersection_positions)
    rng.shuffle(intersections)
    
    # We want at least 3 intersection blanks
    chosen_blanks = set()
    num_inter_blanks = min(len(intersections), rng.randint(3, 4))
    for p in intersections[:num_inter_blanks]:
        chosen_blanks.add(p)
        
    # To create coupled equations with >= 2 blanks:
    # Pick a strip containing one of the intersection blanks, and add another blank in that strip
    strips = list(template.strips)
    rng.shuffle(strips)
    for s in strips:
        blanks_in_s = [p for p in s.number_positions if p in chosen_blanks]
        if len(blanks_in_s) == 1 and len(chosen_blanks) < target_blanks:
            non_blanks = [p for p in s.number_positions if p not in chosen_blanks]
            if non_blanks:
                chosen_blanks.add(rng.choice(non_blanks))
                
    # If still need more blanks
    remaining = [p for p in template.number_positions if p not in chosen_blanks]
    rng.shuffle(remaining)
    while len(chosen_blanks) < target_blanks and remaining:
        chosen_blanks.add(remaining.pop())
        
    return list(chosen_blanks)

def evaluate_complexity(level: Level):
    """Measures puzzle complexity metrics."""
    strip_count = len(level.strips)
    blank_positions = set(level.blank_positions)
    
    # Calculate shared cells (intersections)
    counts = {}
    for s in level.strips:
        for p in s.number_positions:
            counts[p] = counts.get(p, 0) + 1
    intersections = {p for p, c in counts.items() if c > 1}
    shared_cells_count = len(intersections)
    
    intersection_blanks = blank_positions.intersection(intersections)
    
    # Count equations with >= 2 blanks
    multi_blank_equations = 0
    for s in level.strips:
        blanks_in_s = [p for p in s.number_positions if p in blank_positions]
        if len(blanks_in_s) >= 2:
            multi_blank_equations += 1
            
    # Check if any equation has only 1 blank (immediate 1-step)
    immediate_equations = 0
    for s in level.strips:
        blanks_in_s = [p for p in s.number_positions if p in blank_positions]
        if len(blanks_in_s) == 1:
            immediate_equations += 1

    return {
        "strip_count": strip_count,
        "shared_cells_count": shared_cells_count,
        "blank_count": len(blank_positions),
        "intersection_blanks_count": len(intersection_blanks),
        "multi_blank_equations": multi_blank_equations,
        "immediate_equations": immediate_equations,
    }

rng = random.Random(100)
templates = [CLASSIC_3X3, STAGGERED_6, LADDER_CROSS_7]
success_count = 0

for i in range(20):
    tmpl = templates[i % len(templates)]
    solved = solve_template_fast(tmpl, rng, max_attempts=1000)
    if not solved:
        continue
    assignment, strip_ops = solved
    
    blanks = select_deduction_blanks(tmpl, assignment, rng, target_blanks=rng.randint(5, 6))
    
    grid = [[Cell.empty() for _ in range(tmpl.cols)] for _ in range(tmpl.rows)]
    for s in tmpl.strips:
        grid[s.op_pos.r][s.op_pos.c] = Cell.operator(strip_ops[s])
        grid[s.eq_pos.r][s.eq_pos.c] = Cell.equals()
    for p, val in assignment.items():
        grid[p.r][p.c] = Cell.number(value=val, is_blank=(p in blanks))
        
    tray = [assignment[p] for p in blanks]
    rng.shuffle(tray)
    
    level = Level(
        puzzle_id=i+1,
        difficulty="hard",
        rows=tmpl.rows,
        cols=tmpl.cols,
        grid=grid,
        strips=list(tmpl.strips),
        tray=tray,
        solution_values=assignment
    )
    
    sol_count, found_sol = PuzzleSolver.count_solutions(level, limit=2)
    if sol_count == 1:
        comp = evaluate_complexity(level)
        print(f"Generated UNIQUE Hard Level on {tmpl.name}:")
        print(f"  Strips={comp['strip_count']}, Shared={comp['shared_cells_count']}, Blanks={comp['blank_count']}, InterBlanks={comp['intersection_blanks_count']}, MultiBlankEqs={comp['multi_blank_equations']}")
        success_count += 1
        if success_count >= 3:
            break

print(f"Total verified unique hard puzzles: {success_count}")
