import json
from pathlib import Path
import random
import time

from python_generator.generator import CrossmathEngine, DEFAULT_CONFIGS
from python_generator.models import Level, Pos, Strip, Cell
from python_generator.templates import _make_strip
from python_generator.solver import PuzzleSolver
from python_generator.exporter import export_individual_levels

def generate_playable_assets():
    print("=" * 60)
    print("Generating Verified Diverse Playable Asset Levels")
    print("=" * 60)
    
    engine = CrossmathEngine(check_symmetry=True)
    seen_canonical_keys = set()
    
    # 1. EASY TIER (200 levels)
    print("\n--- Generating Easy Tier (200 levels) ---")
    easy_dir = Path("assets/levels/easy")
    easy_dir.mkdir(parents=True, exist_ok=True)
    
    # Easy 1: Canonical fixture valid_unique_level.json
    fixture_path = Path("assets/levels/valid_unique_level.json")
    easy_1_data = json.loads(fixture_path.read_text(encoding="utf-8"))
    easy_1_file = easy_dir / "level_001.json"
    with open(easy_1_file, "w", encoding="utf-8") as f:
        json.dump(easy_1_data, f, indent=2)
        f.write("\n")
        
    # Reconstruct Level for key
    e1_grid = [[Cell.empty() for _ in range(easy_1_data["cols"])] for _ in range(easy_1_data["rows"])]
    for c in easy_1_data["cells"]:
        if c["t"] == "n":
            e1_grid[c["r"]][c["c"]] = Cell.number(c["v"], is_blank=c.get("blank", False))
        elif c["t"] == "o":
            e1_grid[c["r"]][c["c"]] = Cell.operator(c["op"])
        elif c["t"] == "e":
            e1_grid[c["r"]][c["c"]] = Cell.equals()
    e1_strips = [Strip(tuple(Pos(r, c) for r, c in s)) for s in easy_1_data["strips"]]
    e1_level = Level(1, "Easy", easy_1_data["rows"], easy_1_data["cols"], e1_grid, e1_strips, easy_1_data["tray"])
    seen_canonical_keys.add(e1_level.canonical_key)
    engine.registry.register(e1_level)
    
    # Generate remaining 199 Easy levels (id 2..200)
    t0 = time.time()
    easy_puzzles, easy_stats = engine.generate_many(
        difficulty="easy",
        count=199,
        seed=1001,
        max_attempts=3000,
    )
    for idx, p in enumerate(easy_puzzles):
        p.id = idx + 2
        seen_canonical_keys.add(p.canonical_key)
    export_individual_levels(easy_puzzles, easy_dir, start_id=2)
    print(f"Easy generation complete in {time.time() - t0:.2f}s: {len(easy_puzzles) + 1} levels saved.")

    # 2. MEDIUM TIER (225 levels)
    print("\n--- Generating Medium Tier (225 levels) ---")
    medium_dir = Path("assets/levels/medium")
    medium_dir.mkdir(parents=True, exist_ok=True)
    
    t0 = time.time()
    med_puzzles, med_stats = engine.generate_many(
        difficulty="medium",
        count=225,
        seed=2002,
        max_attempts=4000,
    )
    for idx, p in enumerate(med_puzzles):
        p.id = idx + 1
        seen_canonical_keys.add(p.canonical_key)
    export_individual_levels(med_puzzles, medium_dir, start_id=1)
    print(f"Medium generation complete in {time.time() - t0:.2f}s: {len(med_puzzles)} levels saved.")

    # 3. HARD TIER (125 levels)
    print("\n--- Generating Hard Tier (125 levels) ---")
    hard_dir = Path("assets/levels/hard")
    hard_dir.mkdir(parents=True, exist_ok=True)
    
    # Hard 1: Verified interconnected layout (tested in puzzle_gameplay_test and level_collection_test)
    h1_file = hard_dir / "level_001.json"
    h1_data = json.loads(h1_file.read_text(encoding="utf-8"))
    h1_grid = [[Cell.empty() for _ in range(h1_data["cols"])] for _ in range(h1_data["rows"])]
    for c in h1_data["cells"]:
        if c["t"] == "n":
            h1_grid[c["r"]][c["c"]] = Cell.number(c["v"], is_blank=c.get("blank", False))
        elif c["t"] == "o":
            h1_grid[c["r"]][c["c"]] = Cell.operator(c["op"])
        elif c["t"] == "e":
            h1_grid[c["r"]][c["c"]] = Cell.equals()
    h1_strips = [Strip(tuple(Pos(r, c) for r, c in s)) for s in h1_data["strips"]]
    h1_level = Level(1, "Hard", h1_data["rows"], h1_data["cols"], h1_grid, h1_strips, h1_data["tray"])
    seen_canonical_keys.add(h1_level.canonical_key)
    engine.registry.register(h1_level)

    t0 = time.time()
    hard_puzzles, hard_stats = engine.generate_many(
        difficulty="hard",
        count=124,
        seed=3003,
        max_attempts=5000,
    )
    for idx, p in enumerate(hard_puzzles):
        p.id = idx + 2
        seen_canonical_keys.add(p.canonical_key)
    export_individual_levels(hard_puzzles, hard_dir, start_id=2)
    print(f"Hard generation complete in {time.time() - t0:.2f}s: {len(hard_puzzles) + 1} levels saved.")

    print(f"\nTotal canonical keys registered: {len(seen_canonical_keys)} (expected 550)")
    assert len(seen_canonical_keys) == 550, f"Expected 550 unique keys, got {len(seen_canonical_keys)}"
    print("ALL 550 playable asset levels generated and verified with 0 duplicates!")

if __name__ == "__main__":
    generate_playable_assets()
