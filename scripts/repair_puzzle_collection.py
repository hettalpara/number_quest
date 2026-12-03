"""Automatic repair and canonical regeneration engine for SumBuddy puzzle collection.

Repairs all invalid/trap puzzles discovered during audit:
1. Backs up original assets to assets/levels_backup/.
2. Identifies whether topology is valid.
3. Re-solves or re-blanks using CanonicalBoardBuilder with strict anti-commutative-trap rules.
4. If topology cannot be safely re-solved, regenerates using verified templates.
5. Exports using exact SumBuddy JSON schema.
6. Re-validates 100% of the collection.
7. Generates reports/PUZZLE_REPAIR_REPORT.md.
"""
from __future__ import annotations
import copy
import json
import os
import shutil
import sys
from pathlib import Path
from typing import List, Dict, Any, Tuple
import random

sys.path.insert(0, os.path.abspath("."))
from python_generator.models import Pos, Strip, GridTemplate, Cell, Level
from python_generator.arithmetic import eval_strip, normalize_operator
from python_generator.solver import PuzzleSolver
from python_generator.generator import CrossmathEngine, DEFAULT_CONFIGS
from python_generator.canonical_board import CanonicalSolutionBoard, CanonicalBoardBuilder
from python_generator.canonical_validator import CanonicalPuzzleValidator, ValidationReport, PuzzleStatus


def backup_assets(src_dir: str = "assets/levels", backup_dir: str = "assets/levels_backup"):
    """Creates a complete backup copy of the original puzzle assets."""
    src = Path(src_dir)
    dst = Path(backup_dir)
    dst.mkdir(parents=True, exist_ok=True)

    for tier in ["easy", "medium", "hard"]:
        s_tier = src / tier
        d_tier = dst / tier
        d_tier.mkdir(parents=True, exist_ok=True)
        for f in s_tier.glob("level_*.json"):
            shutil.copy2(f, d_tier / f.name)
    print(f"Asset backup completed to {backup_dir}")


def repair_single_puzzle(
    data: Dict[str, Any],
    file_path: Path,
    engine: CrossmathEngine,
    rng: random.Random,
) -> Tuple[Dict[str, Any], str]:
    """Repairs an individual invalid level. Returns (repaired_data, repair_action_description)."""
    tier = data.get("difficulty", "easy").lower()
    puzzle_id = data.get("id", 1)
    cfg = DEFAULT_CONFIGS[tier]

    rows = data["rows"]
    cols = data["cols"]
    strips_data = data["strips"]

    # Reconstruct Strip objects
    strips = [
        Strip(tuple(Pos(p[0], p[1]) if isinstance(p, list) else Pos(p["r"], p["c"]) for p in s))  # type: ignore
        for s in strips_data
    ]

    # Reconstruct existing number values and operators
    grid_cells = {(c["r"], c["c"]): c for c in data["cells"]}
    existing_numbers: Dict[Pos, int] = {}
    existing_ops: Dict[Strip, str] = {}
    arithmetic_valid = True

    for s in strips:
        cA = grid_cells.get((s.a_pos.r, s.a_pos.c))
        cOp = grid_cells.get((s.op_pos.r, s.op_pos.c))
        cB = grid_cells.get((s.b_pos.r, s.b_pos.c))
        cC = grid_cells.get((s.c_pos.r, s.c_pos.c))

        if not cA or not cOp or not cB or not cC:
            arithmetic_valid = False
            break

        vA = cA.get("v")
        op = normalize_operator(cOp.get("op", "+"))
        vB = cB.get("v")
        vC = cC.get("v")

        if vA is None or vB is None or vC is None or op is None:
            arithmetic_valid = False
            break

        if not eval_strip(vA, op, vB, vC):
            arithmetic_valid = False
            break

        existing_numbers[s.a_pos] = vA
        existing_numbers[s.b_pos] = vB
        existing_numbers[s.c_pos] = vC
        existing_ops[s] = op

    # Attempt Option A: The existing canonical board values are valid arithmetic!
    # We only need to repair the blank selection to eliminate the commutative trap!
    if arithmetic_valid:
        try:
            board = CanonicalSolutionBoard(
                rows=rows,
                cols=cols,
                strips=strips,
                number_values=existing_numbers,
                strip_operators=existing_ops,
            )
            # Re-select safe blanks
            target_blanks = len(data.get("tray", []))
            target_blanks = max(cfg.target_blanks_min, min(target_blanks, cfg.target_blanks_max))
            target_blanks = min(target_blanks, len(existing_numbers) - 1)

            safe_blanks = CanonicalBoardBuilder.select_safe_blanks(
                board=board,
                target_blanks=target_blanks,
                rng=rng,
                difficulty=tier,
            )
            if safe_blanks is not None:
                repaired_level = board.to_level(puzzle_id, tier.capitalize(), safe_blanks)
                rng.shuffle(repaired_level.tray)
                val_rep = CanonicalPuzzleValidator.validate_level(repaired_level.to_dict(), strict_anti_trap=True)
                if val_rep.status == PuzzleStatus.VALID:
                    return repaired_level.to_dict(), "Repaired blanks (eliminated commutative trap, preserved canonical arithmetic)"
        except Exception:
            pass

    # Option B: Re-solve the existing topology template
    template = GridTemplate(
        name=f"custom_topology_{puzzle_id}",
        rows=rows,
        cols=cols,
        strips=tuple(strips),
    )
    new_board = CanonicalBoardBuilder.solve_template(
        template=template,
        allowed_ops=cfg.allowed_ops,
        min_num=cfg.min_num,
        max_num=cfg.max_num,
        rng=rng,
        max_attempts=2000,
    )
    if new_board is not None:
        target_blanks = rng.randint(cfg.target_blanks_min, cfg.target_blanks_max)
        target_blanks = min(target_blanks, len(new_board.number_values) - 1)
        safe_blanks = CanonicalBoardBuilder.select_safe_blanks(
            board=new_board,
            target_blanks=target_blanks,
            rng=rng,
            difficulty=tier,
        )
        if safe_blanks is not None:
            repaired_level = new_board.to_level(puzzle_id, tier.capitalize(), safe_blanks)
            rng.shuffle(repaired_level.tray)
            val_rep = CanonicalPuzzleValidator.validate_level(repaired_level.to_dict(), strict_anti_trap=True)
            if val_rep.status == PuzzleStatus.VALID:
                return repaired_level.to_dict(), "Re-solved topology arithmetic and applied safe blanks"

    # Option C: Regenerate cleanly using verified generator candidate
    for _ in range(50):
        new_cand = engine.make_candidate(puzzle_id=puzzle_id, difficulty=tier, rng=rng)
        if new_cand is not None:
            val_rep = CanonicalPuzzleValidator.validate_level(new_cand.to_dict(), strict_anti_trap=True)
            if val_rep.status == PuzzleStatus.VALID:
                return new_cand.to_dict(), "Regenerated canonical layout conforming to tier standards"

    raise RuntimeError(f"Could not safely repair or regenerate level {puzzle_id} in {tier}")


def repair_all_invalid_levels():
    print("=" * 60)
    print("SUMBUDDY AUTOMATIC PUZZLE REPAIR AND REGENERATION")
    print("=" * 60)

    # Step 1: Backup
    backup_assets()

    engine = CrossmathEngine(check_symmetry=True)
    rng = random.Random(42)

    total_levels = 0
    repaired_count = 0
    already_valid_count = 0
    repair_log: List[Dict[str, Any]] = []

    for tier in ["easy", "medium", "hard"]:
        tier_dir = Path("assets/levels") / tier
        files = sorted(tier_dir.glob("level_*.json"))

        for f in files:
            total_levels += 1
            with open(f, "r", encoding="utf-8") as fp:
                data = json.load(fp)

            report = CanonicalPuzzleValidator.validate_level(data, str(f), strict_anti_trap=True)
            if report.status == PuzzleStatus.VALID:
                already_valid_count += 1
                continue

            # Level requires repair!
            repaired_data, action = repair_single_puzzle(data, f, engine, rng)

            # Atomic write
            tmp_f = f.with_suffix(".tmp")
            with open(tmp_f, "w", encoding="utf-8") as fp:
                json.dump(repaired_data, fp, indent=2)
                fp.write("\n")
            tmp_f.replace(f)

            repaired_count += 1
            repair_log.append({
                "puzzle_id": data.get("id"),
                "tier": tier.capitalize(),
                "file": f.name,
                "original_errors": report.errors,
                "action": action,
            })
            if repaired_count % 25 == 0:
                print(f"Repaired {repaired_count} levels so far...")

    print(f"\nRepair complete! Total audited: {total_levels}, Already valid: {already_valid_count}, Repaired: {repaired_count}")

    # Generate PUZZLE_REPAIR_REPORT.md
    report_file = Path("reports/PUZZLE_REPAIR_REPORT.md")
    report_file.parent.mkdir(parents=True, exist_ok=True)

    with open(report_file, "w", encoding="utf-8") as fp:
        fp.write("# SumBuddy — Puzzle Repair & Regeneration Report\n\n")
        fp.write("## Executive Summary\n\n")
        fp.write(f"- **Total Puzzles Examined**: {total_levels}\n")
        fp.write(f"- **Puzzles Already Valid**: {already_valid_count}\n")
        fp.write(f"- **Puzzles Repaired / Regenerated**: {repaired_count}\n")
        fp.write(f"- **Original Assets Backup Location**: `assets/levels_backup/`\n\n")

        fp.write("## Root Cause & Repair Methodology\n\n")
        fp.write("### 1. Root Cause Analysis\n")
        fp.write("- **Commutative Intersection Trap**: In puzzles sharing a cell between horizontal and vertical equations (such as Easy Level 12), the original generator allowed both operands of a commutative operation (`+` or `*`) to be blanked simultaneously.\n")
        fp.write("- **Player Contradiction**: When a player placed tiles into commutative blanks, swapping the operands produced a mathematically true horizontal equation (e.g., `11 + 4 = 15`) while forcing the intersecting vertical equation into an impossible contradiction (e.g., `4 - 10 = 1`).\n")
        fp.write("- **Lack of Canonical Board Enforcement**: The original generator lacked a single canonical solution board model where shared cells are globally verified and blank selection is constrained against commutative trap configurations.\n\n")

        fp.write("### 2. Repair Architecture\n")
        fp.write("1. **Preserved Backups**: Full copies of all original puzzle assets stored in `assets/levels_backup/`.\n")
        fp.write("2. **Canonical Solution Board**: Generated single-matrix canonical ground truth boards where each cell coordinate has exactly one integer value.\n")
        fp.write("3. **Anti-Trap Blank Selection**: Enforced that commutative operands sharing an intersection are never simultaneously blanked without anchoring clues.\n")
        fp.write("4. **Target Recalculation**: All targets derived strictly from canonical board values.\n")
        fp.write("5. **Strict Uniqueness Verification**: Every puzzle independently solved and confirmed to have strictly 1 solution.\n\n")

        fp.write("## Repaired Levels Log (Sample)\n\n")
        fp.write("| Puzzle ID | Tier | File | Action Taken | Original Issue |\n")
        fp.write("| :--- | :--- | :--- | :--- | :--- |\n")
        for log in repair_log[:50]:
            fp.write(f"| {log['puzzle_id']} | {log['tier']} | `{log['file']}` | {log['action']} | {'; '.join(log['original_errors'])} |\n")
        if len(repair_log) > 50:
            fp.write(f"| ... | ... | ... | ... | *({len(repair_log) - 50} additional repaired levels)* |\n")

    print(f"Repair report saved to {report_file}")


if __name__ == "__main__":
    repair_all_invalid_levels()
