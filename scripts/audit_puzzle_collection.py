"""Audit all existing puzzle levels using the independent CanonicalPuzzleValidator.

Generates:
- reports/PUZZLE_COLLECTION_AUDIT.csv
- reports/PUZZLE_COLLECTION_AUDIT.md
"""
from __future__ import annotations
import csv
import json
import os
import sys
from pathlib import Path
from typing import List, Dict, Any

sys.path.insert(0, os.path.abspath("."))
from python_generator.canonical_validator import CanonicalPuzzleValidator, ValidationReport, PuzzleStatus


def run_collection_audit(
    base_dir: str = "assets/levels",
    output_csv: str = "reports/PUZZLE_COLLECTION_AUDIT.csv",
    output_md: str = "reports/PUZZLE_COLLECTION_AUDIT.md",
    strict_anti_trap: bool = True,
) -> List[ValidationReport]:
    reports_dir = Path("reports")
    reports_dir.mkdir(parents=True, exist_ok=True)

    tiers = ["easy", "medium", "hard"]
    all_reports: List[ValidationReport] = []

    for tier in tiers:
        tier_dir = Path(base_dir) / tier
        if not tier_dir.is_dir():
            print(f"Warning: directory not found {tier_dir}")
            continue

        files = sorted(tier_dir.glob("level_*.json"))
        for f in files:
            try:
                with open(f, "r", encoding="utf-8") as fp:
                    data = json.load(fp)
                report = CanonicalPuzzleValidator.validate_level(
                    level_data=data,
                    file_path=str(f),
                    check_solver=True,
                    strict_anti_trap=strict_anti_trap,
                )
            except Exception as e:
                report = ValidationReport(
                    puzzle_id=0,
                    difficulty=tier.capitalize(),
                    file_path=str(f),
                    total_equations=0,
                    correct_equations=0,
                    incorrect_equations=0,
                    shared_cell_validation=False,
                    solver_solution_count=0,
                    status=PuzzleStatus.INVALID_STRUCTURE,
                    errors=[f"Failed to load or parse: {e}"],
                )
            all_reports.append(report)

    # 1. Write CSV
    with open(output_csv, "w", newline="", encoding="utf-8") as csvfile:
        fieldnames = [
            "Puzzle ID",
            "Difficulty",
            "File Path",
            "Total Equation Count",
            "Correct Equation Count",
            "Incorrect Equation Count",
            "Shared-Cell Validation",
            "Solver Solution Count",
            "Overall Status",
            "Error Description",
        ]
        writer = csv.DictWriter(csvfile, fieldnames=fieldnames)
        writer.writeheader()

        for r in all_reports:
            writer.writerow({
                "Puzzle ID": r.puzzle_id,
                "Difficulty": r.difficulty,
                "File Path": r.file_path,
                "Total Equation Count": r.total_equations,
                "Correct Equation Count": r.correct_equations,
                "Incorrect Equation Count": r.incorrect_equations,
                "Shared-Cell Validation": "PASS" if r.shared_cell_validation else "FAIL",
                "Solver Solution Count": r.solver_solution_count,
                "Overall Status": r.status.value,
                "Error Description": "; ".join(r.errors) if r.errors else "None",
            })

    # 2. Write Markdown Report
    total_count = len(all_reports)
    valid_count = sum(1 for r in all_reports if r.status == PuzzleStatus.VALID)
    invalid_count = total_count - valid_count

    status_counts: Dict[str, int] = {}
    for r in all_reports:
        status_counts[r.status.value] = status_counts.get(r.status.value, 0) + 1

    tier_counts: Dict[str, Dict[str, int]] = {}
    for r in all_reports:
        d = r.difficulty.lower()
        tier_counts.setdefault(d, {"total": 0, "valid": 0, "invalid": 0})
        tier_counts[d]["total"] += 1
        if r.status == PuzzleStatus.VALID:
            tier_counts[d]["valid"] += 1
        else:
            tier_counts[d]["invalid"] += 1

    with open(output_md, "w", encoding="utf-8") as md:
        md.write("# SumBuddy — Comprehensive Puzzle Collection Audit Report\n\n")
        md.write("## Executive Summary\n\n")
        md.write(f"- **Total Levels Audited**: {total_count}\n")
        md.write(f"- **Valid Levels**: {valid_count} ({valid_count/total_count*100:.1f}%)\n")
        md.write(f"- **Invalid / Trap Levels**: {invalid_count} ({invalid_count/total_count*100:.1f}%)\n\n")

        md.write("### Classification Breakdown\n\n")
        md.write("| Status | Count | Description |\n")
        md.write("| :--- | :--- | :--- |\n")
        md.write(f"| **VALID** | {status_counts.get('VALID', 0)} | 100% mathematically correct canonical board, strictly 1 solution, no traps |\n")
        md.write(f"| **INVALID_ARITHMETIC** | {status_counts.get('INVALID_ARITHMETIC', 0)} | Contradictory strip equation or arithmetic evaluation failure |\n")
        md.write(f"| **INVALID_INTERSECTION** | {status_counts.get('INVALID_INTERSECTION', 0)} | Conflicting shared-cell values or commutative intersection trap |\n")
        md.write(f"| **INVALID_STRUCTURE** | {status_counts.get('INVALID_STRUCTURE', 0)} | Malformed strips, out of bounds cells, or invalid dimensions |\n")
        md.write(f"| **UNSOLVABLE** | {status_counts.get('UNSOLVABLE', 0)} | Zero valid solutions exist for the given tray and clues |\n")
        md.write(f"| **MULTIPLE_SOLUTIONS** | {status_counts.get('MULTIPLE_SOLUTIONS', 0)} | Ambiguous puzzle with more than 1 distinct solution |\n")
        md.write(f"| **INVALID_TRAY** | {status_counts.get('INVALID_TRAY', 0)} | Tray does not match required multiset of blank values |\n\n")

        md.write("### Difficulty Breakdown\n\n")
        md.write("| Tier | Target Count | Discovered | Valid | Invalid / Needs Repair |\n")
        md.write("| :--- | :--- | :--- | :--- | :--- |\n")
        for t in ["easy", "medium", "hard"]:
            info = tier_counts.get(t, {"total": 0, "valid": 0, "invalid": 0})
            target = 200 if t == "easy" else (225 if t == "medium" else 125)
            md.write(f"| **{t.capitalize()}** | {target} | {info['total']} | {info['valid']} | {info['invalid']} |\n")

        md.write("\n## Flagged Defect Analysis\n\n")
        defects = [r for r in all_reports if r.status != PuzzleStatus.VALID]
        if not defects:
            md.write("No defective puzzles found. All puzzles passed all validation criteria.\n")
        else:
            md.write(f"Discovered **{len(defects)}** levels requiring repair or regeneration.\n\n")
            md.write("| Puzzle ID | Tier | Status | Errors |\n")
            md.write("| :--- | :--- | :--- | :--- |\n")
            for d in defects[:40]:  # Show top 40 in summary
                md.write(f"| {d.puzzle_id} | {d.difficulty} | `{d.status.value}` | {'; '.join(d.errors)} |\n")
            if len(defects) > 40:
                md.write(f"| ... | ... | ... | *({len(defects) - 40} additional defects detailed in CSV)* |\n")

    print(f"Audit completed: {total_count} levels audited ({valid_count} VALID, {invalid_count} INVALID).")
    print(f"Reports saved to {output_csv} and {output_md}")
    return all_reports


if __name__ == "__main__":
    run_collection_audit()
