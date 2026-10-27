import time
import random
from python_generator.generator import CrossmathEngine, DEFAULT_CONFIGS
from python_generator.duplicate_detector import get_topology_signature

def test_engine_tier(tier, count=5):
    print(f"\n--- Testing tier: {tier} (count={count}) ---")
    engine = CrossmathEngine(check_symmetry=True)
    t0 = time.time()
    puzzles, stats = engine.generate_many(difficulty=tier, count=count, seed=42)
    dt = time.time() - t0
    print(f"Accepted: {len(puzzles)} / {count} in {dt:.2f}s")
    print("Stats:", stats.to_dict())
    for p in puzzles:
        print(f"  Level {p.id}: {p.rows}x{p.cols}, {len(p.strips)} strips, {p.blank_count} blanks, tray={p.tray}")

test_engine_tier("easy", 5)
test_engine_tier("medium", 5)
test_engine_tier("hard", 5)
