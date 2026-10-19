import random
from python_generator.generator import CrossmathEngine, DEFAULT_CONFIGS
from python_generator.models import Pos, Cell, GridTemplate, Level
from python_generator.templates import _make_strip
from python_generator.solver import PuzzleSolver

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

engine = CrossmathEngine()
cfg = DEFAULT_CONFIGS["hard"]
rng = random.Random(42)

for trial in range(30):
    res = engine._solve_template_arithmetic(CLASSIC_3X3, cfg, rng)
    if res is None:
        continue
    assignment, strip_ops = res
    
    grid = [[Cell.empty() for _ in range(CLASSIC_3X3.cols)] for _ in range(CLASSIC_3X3.rows)]
    for s in CLASSIC_3X3.strips:
        grid[s.op_pos.r][s.op_pos.c] = Cell.operator(strip_ops[s])
        grid[s.eq_pos.r][s.eq_pos.c] = Cell.equals()
    for p, val in assignment.items():
        grid[p.r][p.c] = Cell.number(value=val, is_blank=False)
        
    # Choose 5 blanks from the 9 numbers
    all_num = list(assignment.keys())
    rng.shuffle(all_num)
    blanks = all_num[:5]
    tray = [assignment[p] for p in blanks]
    for p in blanks:
        grid[p.r][p.c].is_blank = True
        
    level = Level(
        puzzle_id=trial+1,
        difficulty="hard",
        rows=CLASSIC_3X3.rows,
        cols=CLASSIC_3X3.cols,
        grid=grid,
        strips=list(CLASSIC_3X3.strips),
        tray=tray,
        solution_values=assignment
    )
    
    sol_count, found_sol = PuzzleSolver.count_solutions(level, limit=2)
    if sol_count == 1:
        print(f"Trial {trial} yielded a UNIQUE puzzle! blanks={blanks}, tray={tray}")
        # print strips
        for s in level.strips:
            a_str = "?" if s.a_pos in blanks else str(assignment[s.a_pos])
            b_str = "?" if s.b_pos in blanks else str(assignment[s.b_pos])
            c_str = "?" if s.c_pos in blanks else str(assignment[s.c_pos])
            print(f"  Strip: {a_str} {strip_ops[s]} {b_str} = {c_str}")
        break
