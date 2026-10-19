import time
import random
from python_generator.generator import CrossmathEngine, DEFAULT_CONFIGS
from python_generator.models import Pos, Strip, GridTemplate
from python_generator.templates import _make_strip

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

start = time.time()
found = 0
for attempt in range(50):
    res = engine._solve_template_arithmetic(CLASSIC_3X3, cfg, rng)
    if res is not None:
        found += 1
        assignment, strip_ops = res
        print(f"Solved in attempt {attempt}: {len(assignment)} numbers assigned.")
        break
elapsed = time.time() - start
print(f"Time taken: {elapsed:.3f}s, found={found}")
