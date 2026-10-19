"""Command-line interface for SumBuddy puzzle generation."""
from __future__ import annotations
import argparse
import sys
from pathlib import Path

from .generator import CrossmathEngine
from .exporter import export_collection_json, export_individual_levels
from .models import Level


def print_level_ascii(level: Level):
    """Prints a friendly ASCII board view of the level."""
    print(f"\n--- Level {level.id} [{level.difficulty.capitalize()}] ({level.rows}x{level.cols}) ---")
    for r in range(level.rows):
        row_str = []
        for c in range(level.cols):
            cell = level.grid[r][c]
            if cell.is_empty:
                row_str.append(" . ")
            elif cell.cell_type == "n":
                if cell.is_blank:
                    row_str.append(" [?]")
                else:
                    row_str.append(f"{cell.value:^4}")
            elif cell.cell_type == "o":
                row_str.append(f" {cell.op}  ")
            elif cell.cell_type == "e":
                row_str.append(" =  ")
        print("".join(row_str))
    print(f"Tray tiles: {sorted(level.tray)}")
    print(f"Equations ({len(level.strips)}):")
    for idx, s in enumerate(level.strips, 1):
        a_val = level.cell_at(s.a_pos).value if level.cell_at(s.a_pos) else "?"
        op_val = level.cell_at(s.op_pos).op if level.cell_at(s.op_pos) else "?"
        b_val = level.cell_at(s.b_pos).value if level.cell_at(s.b_pos) else "?"
        c_val = level.cell_at(s.c_pos).value if level.cell_at(s.c_pos) else "?"
        print(f"  Strip {idx}: {a_val} {op_val} {b_val} = {c_val}")


def main():
    parser = argparse.ArgumentParser(
        description="SumBuddy Validated Arithmetic Puzzle Generator",
        formatter_class=argparse.ArgumentDefaultsHelpFormatter,
    )
    parser.add_argument("--count", type=int, default=20, help="Number of unique puzzles to generate")
    parser.add_argument(
        "--difficulty",
        choices=["easy", "medium", "hard"],
        default="medium",
        help="Difficulty tier",
    )
    parser.add_argument("--seed", type=int, default=None, help="Random seed for reproducible generation")
    parser.add_argument("--max-attempts", type=int, default=None, help="Max candidate attempts")
    parser.add_argument(
        "--output",
        type=Path,
        default=None,
        help="Path to output collection JSON (default: generated/<difficulty>_collection.json)",
    )
    parser.add_argument(
        "--export-levels-dir",
        type=Path,
        default=None,
        help="Directory to export individual level_<id>.json files",
    )
    parser.add_argument("--print-puzzles", action="store_true", help="Print visual board layouts to stdout")
    parser.add_argument(
        "--disable-symmetry-check",
        action="store_true",
        help="Disable rotation/reflection duplicate rejection (exact duplicates only)",
    )

    args = parser.parse_args()

    output_path = args.output
    if output_path is None:
        output_path = Path("generated") / f"{args.difficulty}_collection.json"

    print("=" * 60)
    print(" SumBuddy Validated Puzzle Generator")
    print("=" * 60)
    print(f"Difficulty: {args.difficulty.capitalize()}")
    print(f"Requested Count: {args.count}")
    print(f"Random Seed: {args.seed}")
    print(f"Symmetry Filter: {'Disabled' if args.disable_symmetry_check else 'Enabled'}")
    print("Generating validated puzzles...")

    engine = CrossmathEngine(check_symmetry=not args.disable_symmetry_check)
    puzzles, stats = engine.generate_many(
        difficulty=args.difficulty,
        count=args.count,
        seed=args.seed,
        max_attempts=args.max_attempts,
    )

    # Export collection JSON
    saved_file = export_collection_json(puzzles, output_path, args.difficulty)
    print(f"\nCollection exported to: {saved_file.resolve()}")

    # Export individual levels if requested
    if args.export_levels_dir:
        exported = export_individual_levels(puzzles, args.export_levels_dir)
        print(f"Exported {len(exported)} individual level files to: {args.export_levels_dir.resolve()}")

    if args.print_puzzles:
        for p in puzzles:
            print_level_ascii(p)

    print("\n" + "=" * 60)
    print(" Generation Summary Statistics")
    print("=" * 60)
    print(f"  Difficulty:                   {args.difficulty.capitalize()}")
    print(f"  Requested:                    {stats.requested}")
    print(f"  Unique puzzles accepted:      {stats.accepted}")
    print(f"  Total candidate attempts:     {stats.attempts}")
    print(f"  Rejected (invalid arithmetic):{stats.rejected_arithmetic}")
    print(f"  Rejected (0 solutions):       {stats.rejected_zero_solutions}")
    print(f"  Rejected (multiple solutions):{stats.rejected_multiple_solutions}")
    print(f"  Rejected (exact duplicates):  {stats.rejected_exact_duplicates}")
    print(f"  Rejected (symmetry dupes):    {stats.rejected_symmetric_duplicates}")
    print("=" * 60)

    if stats.accepted < stats.requested:
        print(f"WARNING: Max attempts reached! Preserved {stats.accepted}/{stats.requested} valid puzzles.")
        sys.exit(1)
    else:
        print(f"SUCCESS: Generated all {stats.accepted} requested {args.difficulty} puzzles!")


if __name__ == "__main__":
    main()
