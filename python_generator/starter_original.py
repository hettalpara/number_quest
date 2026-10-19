#!/usr/bin/env python3
"""SumBuddy starter puzzle generator (Original reference code provided by user).

Generates 3x3 arithmetic grids and exports JSON. Arithmetic is evaluated
left-to-right. IMPORTANT: this starter does not prove that a playable puzzle
has exactly one solution, and it does not yet generate branching topologies.
"""
import argparse
import json
import random
from pathlib import Path

OPS = ["+", "-", "*", "/"]
VERSION = 1


def evaluate(numbers, operators):
    """Evaluate left-to-right; return None for invalid/inexact division."""
    if len(numbers) != len(operators) + 1 or not numbers:
        return None
    result = numbers[0]
    for op, value in zip(operators, numbers[1:]):
        if op == "+":
            result += value
        elif op == "-":
            result -= value
        elif op == "*":
            result *= value
        elif op == "/":
            if value == 0 or result % value != 0:
                return None
            result //= value
        else:
            return None
    return result


def make_candidate(rng, puzzle_id, difficulty):
    digits = list(range(1, 10))
    rng.shuffle(digits)
    grid = [digits[0:3], digits[3:6], digits[6:9]]
    row_ops = [[rng.choice(OPS), rng.choice(OPS)] for _ in range(3)]
    col_ops = [[rng.choice(OPS), rng.choice(OPS)] for _ in range(3)]

    rows = []
    for i, nums in enumerate(grid):
        target = evaluate(nums, row_ops[i])
        if target is None:
            return None
        rows.append({"numbers": nums, "operators": row_ops[i], "target": target})

    columns = []
    for c in range(3):
        nums = [grid[r][c] for r in range(3)]
        target = evaluate(nums, col_ops[c])
        if target is None:
            return None
        columns.append({"numbers": nums, "operators": col_ops[c], "target": target})

    return {
        "id": puzzle_id,
        "difficulty": difficulty,
        "size": 3,
        "rules": {"evaluation": "left_to_right"},
        "grid": grid,
        "rows": rows,
        "columns": columns,
        "solution_key": grid,
    }


def validate(puzzle):
    grid = puzzle.get("grid")
    if not isinstance(grid, list) or len(grid) != 3:
        return False
    if any(not isinstance(row, list) or len(row) != 3 for row in grid):
        return False
    if sorted(v for row in grid for v in row) != list(range(1, 10)):
        return False
    for row in puzzle["rows"]:
        if evaluate(row["numbers"], row["operators"]) != row["target"]:
            return False
    for col in puzzle["columns"]:
        if evaluate(col["numbers"], col["operators"]) != col["target"]:
            return False
    return True


def signature(puzzle):
    data = {
        "grid": puzzle["grid"],
        "row_ops": [x["operators"] for x in puzzle["rows"]],
        "col_ops": [x["operators"] for x in puzzle["columns"]],
        "row_targets": [x["target"] for x in puzzle["rows"]],
        "col_targets": [x["target"] for x in puzzle["columns"]],
    }
    return json.dumps(data, sort_keys=True, separators=(",", ":"))


def generate_many(count=20, difficulty="medium", seed=None, max_attempts=None):
    if count < 1:
        raise ValueError("count must be at least 1")
    difficulty = difficulty.lower()
    if difficulty not in {"easy", "medium", "hard"}:
        raise ValueError("difficulty must be easy, medium, or hard")
    if max_attempts is None:
        max_attempts = max(100, count * 100)

    rng = random.Random(seed)
    puzzles, seen = [], set()
    attempts, rejected, duplicates = 0, 0, 0
    while len(puzzles) < count and attempts < max_attempts:
        attempts += 1
        candidate = make_candidate(
            rng, f"{difficulty}_{len(puzzles) + 1:04d}", difficulty
        )
        if candidate is None or not validate(candidate):
            rejected += 1
            continue
        sig = signature(candidate)
        if sig in seen:
            duplicates += 1
            continue
        seen.add(sig)
        puzzles.append(candidate)

    stats = {
        "requested": count,
        "accepted": len(puzzles),
        "attempts": attempts,
        "rejected_invalid": rejected,
        "duplicates": duplicates,
    }
    return puzzles, stats


def export_json(puzzles, output_path, difficulty):
    output_path = Path(output_path)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    payload = {
        "version": VERSION,
        "generator": "sumbuddy_python_starter",
        "difficulty": difficulty.lower(),
        "puzzles": puzzles,
    }
    temp_path = output_path.with_suffix(output_path.suffix + ".tmp")
    temp_path.write_text(
        json.dumps(payload, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    temp_path.replace(output_path)


def print_puzzle(puzzle):
    print(f"\nPuzzle {puzzle['id']} ({puzzle['difficulty']})")
    for row in puzzle["grid"]:
        print(" ".join(map(str, row)))
    print("Rows:")
    for row in puzzle["rows"]:
        a, b, c = row["numbers"]
        op1, op2 = row["operators"]
        print(f"  {a} {op1} {b} {op2} {c} = {row['target']}")
    print("Columns:")
    for col in puzzle["columns"]:
        a, b, c = col["numbers"]
        op1, op2 = col["operators"]
        print(f"  {a} {op1} {b} {op2} {c} = {col['target']}")


def main():
    parser = argparse.ArgumentParser(description="Generate SumBuddy puzzle JSON.")
    parser.add_argument("--count", type=int, default=20)
    parser.add_argument("--difficulty", choices=["easy", "medium", "hard"], default="medium")
    parser.add_argument("--seed", type=int, default=None)
    parser.add_argument("--max-attempts", type=int, default=None)
    parser.add_argument("--output", type=Path, default=Path("generated/medium_puzzles.json"))
    parser.add_argument("--print-puzzles", action="store_true")
    args = parser.parse_args()

    puzzles, stats = generate_many(
        count=args.count,
        difficulty=args.difficulty,
        seed=args.seed,
        max_attempts=args.max_attempts,
    )
    export_json(puzzles, args.output, args.difficulty)
    print("Generation summary:")
    for key, value in stats.items():
        print(f"  {key}: {value}")
    print(f"  output: {args.output.resolve()}")
    if args.print_puzzles:
        for puzzle in puzzles:
            print_puzzle(puzzle)
    if stats["accepted"] != stats["requested"]:
        print("WARNING: Attempt limit reached; only accepted puzzles were exported.")


if __name__ == "__main__":
    main()
