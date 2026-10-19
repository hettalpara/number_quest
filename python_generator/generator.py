"""Automatic puzzle generator for SumBuddy Crossmath arithmetic puzzles.

Generates verified, uniquely solvable arithmetic crossword puzzles with:
- Easy, Medium, and Hard difficulty configurations
- Branching layouts, T-shapes, L-shapes, Z-shapes, Window, and Ladder topologies
- Exact integer arithmetic (left-to-right evaluation within strips)
- Proved solution uniqueness via MRV constraint solver
- Multi-tier duplicate and symmetry detection
- Configurable batch generation and reproducibility via random seed
"""
from __future__ import annotations
import random
from dataclasses import dataclass, field
from typing import List, Dict, Optional, Tuple, Set, Any

from .models import Pos, Cell, CellType, Strip, GridTemplate, Level
from .arithmetic import compute_target, eval_strip, normalize_operator
from .templates import TEMPLATES_BY_DIFFICULTY, GridTemplate
from .solver import PuzzleSolver
from .duplicate_detector import PuzzleRegistry
from .validator import HardPuzzleValidator, ComplexityReport


@dataclass
class DifficultyConfig:
    """Configuration parameters for a specific puzzle difficulty tier."""
    name: str
    templates: List[GridTemplate]
    allowed_ops: List[str]
    min_num: int
    max_num: int
    target_blanks_min: int
    target_blanks_max: int
    max_solve_attempts: int = 150


DEFAULT_CONFIGS: Dict[str, DifficultyConfig] = {
    "easy": DifficultyConfig(
        name="easy",
        templates=TEMPLATES_BY_DIFFICULTY["easy"],
        allowed_ops=["+", "-"],
        min_num=1,
        max_num=20,
        target_blanks_min=2,
        target_blanks_max=3,
        max_solve_attempts=100,
    ),
    "medium": DifficultyConfig(
        name="medium",
        templates=TEMPLATES_BY_DIFFICULTY["medium"],
        allowed_ops=["+", "-", "x"],
        min_num=1,
        max_num=30,
        target_blanks_min=3,
        target_blanks_max=5,
        max_solve_attempts=250,
    ),
    "hard": DifficultyConfig(
        name="hard",
        templates=TEMPLATES_BY_DIFFICULTY["hard"],
        allowed_ops=["+", "-", "x", "/"],
        min_num=1,
        max_num=40,
        target_blanks_min=5,
        target_blanks_max=7,
        max_solve_attempts=1000,
    ),
}



@dataclass
class GenerationStats:
    """Statistics tracked during puzzle generation."""
    requested: int = 0
    accepted: int = 0
    attempts: int = 0
    rejected_arithmetic: int = 0
    rejected_zero_solutions: int = 0
    rejected_multiple_solutions: int = 0
    rejected_exact_duplicates: int = 0
    rejected_symmetric_duplicates: int = 0

    def to_dict(self) -> Dict[str, int]:
        return {
            "requested": self.requested,
            "accepted": self.accepted,
            "attempts": self.attempts,
            "rejected_arithmetic": self.rejected_arithmetic,
            "rejected_zero_solutions": self.rejected_zero_solutions,
            "rejected_multiple_solutions": self.rejected_multiple_solutions,
            "rejected_exact_duplicates": self.rejected_exact_duplicates,
            "rejected_symmetric_duplicates": self.rejected_symmetric_duplicates,
        }


class CrossmathEngine:
    """Main puzzle generation engine for SumBuddy."""

    def __init__(self, check_symmetry: bool = True):
        self.registry = PuzzleRegistry(check_symmetry=check_symmetry)

    def _solve_template_arithmetic(
        self,
        template: GridTemplate,
        config: DifficultyConfig,
        rng: random.Random,
    ) -> Optional[Tuple[Dict[Pos, int], Dict[Strip, str]]]:
        """Fills a template with consistent arithmetic numbers and operators using backtracking."""
        strips = list(template.strips)
        ops = list(config.allowed_ops)
        min_val = config.min_num
        max_val = config.max_num

        number_values: Dict[Pos, int] = {}
        op_values: Dict[Strip, str] = {}
        attempts = 0

        def find_candidates(strip: Strip) -> List[Tuple[int, str, int, int]]:
            a = number_values.get(strip.a_pos)
            b = number_values.get(strip.b_pos)
            c = number_values.get(strip.c_pos)

            cand: List[Tuple[int, str, int, int]] = []
            shuffled_ops = list(ops)
            rng.shuffle(shuffled_ops)

            for op in shuffled_ops:
                if a is not None and b is not None and c is not None:
                    if eval_strip(a, op, b, c):
                        cand.append((a, op, b, c))
                elif a is not None and b is not None:
                    c_val = compute_target(a, op, b)
                    if c_val is not None and min_val <= c_val <= max_val:
                        cand.append((a, op, b, c_val))
                elif a is not None and c is not None:
                    if op == "+":
                        b_val = c - a
                        if min_val <= b_val <= max_val: cand.append((a, op, b_val, c))
                    elif op == "-":
                        b_val = a - c
                        if min_val <= b_val <= max_val: cand.append((a, op, b_val, c))
                    elif op == "x":
                        if c % a == 0:
                            b_val = c // a
                            if min_val <= b_val <= max_val: cand.append((a, op, b_val, c))
                    elif op == "/":
                        if a % c == 0:
                            b_val = a // c
                            if min_val <= b_val <= max_val: cand.append((a, op, b_val, c))
                elif b is not None and c is not None:
                    if op == "+":
                        a_val = c - b
                        if min_val <= a_val <= max_val: cand.append((a_val, op, b, c))
                    elif op == "-":
                        a_val = c + b
                        if min_val <= a_val <= max_val: cand.append((a_val, op, b, c))
                    elif op == "x":
                        if c % b == 0:
                            a_val = c // b
                            if min_val <= a_val <= max_val: cand.append((a_val, op, b, c))
                    elif op == "/":
                        a_val = c * b
                        if min_val <= a_val <= max_val: cand.append((a_val, op, b, c))
                elif a is not None:
                    sample_b = list(range(min_val, min(max_val + 1, 25)))
                    rng.shuffle(sample_b)
                    for b_val in sample_b[:8]:
                        c_val = compute_target(a, op, b_val)
                        if c_val is not None and min_val <= c_val <= max_val:
                            cand.append((a, op, b_val, c_val))
                elif b is not None:
                    sample_a = list(range(min_val, min(max_val + 1, 25)))
                    rng.shuffle(sample_a)
                    for a_val in sample_a[:8]:
                        c_val = compute_target(a_val, op, b)
                        if c_val is not None and min_val <= c_val <= max_val:
                            cand.append((a_val, op, b, c_val))
                else:
                    sample_a = list(range(min_val, 20))
                    rng.shuffle(sample_a)
                    for a_val in sample_a[:5]:
                        sample_b = list(range(min_val, 20))
                        rng.shuffle(sample_b)
                        for b_val in sample_b[:5]:
                            c_val = compute_target(a_val, op, b_val)
                            if c_val is not None and min_val <= c_val <= max_val:
                                cand.append((a_val, op, b_val, c_val))
                                if len(cand) >= 10:
                                    break
                        if len(cand) >= 10:
                            break

            rng.shuffle(cand)
            return cand

        def backtrack(strip_idx: int) -> bool:
            nonlocal attempts
            attempts += 1
            if attempts > config.max_solve_attempts:
                return False

            if strip_idx >= len(strips):
                return True

            strip = strips[strip_idx]
            assigned_a = number_values.get(strip.a_pos)
            assigned_b = number_values.get(strip.b_pos)
            assigned_c = number_values.get(strip.c_pos)

            candidates = find_candidates(strip)
            for a_val, op, b_val, c_val in candidates:
                number_values[strip.a_pos] = a_val
                number_values[strip.b_pos] = b_val
                number_values[strip.c_pos] = c_val
                op_values[strip] = op

                if backtrack(strip_idx + 1):
                    return True

                if assigned_a is None: number_values.pop(strip.a_pos, None)
                if assigned_b is None: number_values.pop(strip.b_pos, None)
                if assigned_c is None: number_values.pop(strip.c_pos, None)
                op_values.pop(strip, None)

            return False

        if backtrack(0):
            return number_values, op_values
        return None

    def _select_hard_deduction_blanks(
        self,
        template: GridTemplate,
        assignment: Dict[Pos, int],
        target_blanks: int,
        rng: random.Random,
    ) -> List[Pos]:
        """Selects blank cells emphasizing shared intersections and coupled multi-blank equations."""
        intersections = list(template.intersection_positions)
        rng.shuffle(intersections)

        chosen: Set[Pos] = set()
        # Take at least 3-4 intersection blanks
        target_inter = min(len(intersections), rng.randint(3, 4))
        for p in intersections[:target_inter]:
            chosen.add(p)

        # Ensure coupled equations (equations with >= 2 blanks for deduction)
        strips = list(template.strips)
        rng.shuffle(strips)
        for s in strips:
            blanks_in_s = [p for p in s.number_positions if p in chosen]
            if len(blanks_in_s) == 1 and len(chosen) < target_blanks:
                avail = [p for p in s.number_positions if p not in chosen]
                if avail:
                    chosen.add(rng.choice(avail))

        # Fill remaining blanks if needed
        remaining = [p for p in template.number_positions if p not in chosen]
        rng.shuffle(remaining)
        while len(chosen) < target_blanks and remaining:
            chosen.add(remaining.pop())

        return list(chosen)

    def make_candidate(
        self,
        puzzle_id: int,
        difficulty: str,
        rng: random.Random,
        config: Optional[DifficultyConfig] = None,
    ) -> Optional[Level]:
        """Generates a candidate level for the given difficulty."""
        diff_key = difficulty.lower()
        cfg = config or DEFAULT_CONFIGS.get(diff_key)
        if cfg is None:
            raise ValueError(f"Unknown difficulty: {difficulty}")

        template = rng.choice(cfg.templates)
        solved = self._solve_template_arithmetic(template, cfg, rng)
        if solved is None:
            return None

        assignment, strip_ops = solved

        # Create 2D grid initialized to empty
        grid = [[Cell.empty() for _ in range(template.cols)] for _ in range(template.rows)]

        # Place operator and equals cells
        for s in template.strips:
            grid[s.op_pos.r][s.op_pos.c] = Cell.operator(strip_ops[s])
            grid[s.eq_pos.r][s.eq_pos.c] = Cell.equals()

        # Place numbers as fixed initially
        for p, val in assignment.items():
            grid[p.r][p.c] = Cell.number(value=val, is_blank=False)

        target_blanks = rng.randint(cfg.target_blanks_min, cfg.target_blanks_max)
        target_blanks = min(target_blanks, len(assignment) - 1)  # Leave at least 1 clue

        if diff_key == "hard":
            chosen_blanks = self._select_hard_deduction_blanks(template, assignment, target_blanks, rng)
        else:
            # Select blanks prioritizing intersections
            intersections = [p for p in template.intersection_positions if p in assignment]
            non_intersections = [p for p in template.number_positions if p not in set(intersections)]

            rng.shuffle(intersections)
            rng.shuffle(non_intersections)

            chosen_blanks = []
            for p in intersections:
                if len(chosen_blanks) < target_blanks:
                    chosen_blanks.append(p)

            for p in non_intersections:
                if len(chosen_blanks) < target_blanks:
                    chosen_blanks.append(p)

        # Mark blanks and build tray
        tray = []
        for p in chosen_blanks:
            grid[p.r][p.c].is_blank = True
            tray.append(assignment[p])

        # For Hard puzzles, add up to 1-2 verified decoy tiles that do not break solution uniqueness
        if diff_key == "hard":
            temp_level = Level(
                puzzle_id=puzzle_id,
                difficulty=difficulty,
                rows=template.rows,
                cols=template.cols,
                grid=grid,
                strips=list(template.strips),
                tray=list(tray),
                solution_values=assignment,
            )
            potential_decoys = list(range(cfg.min_num, cfg.max_num + 1))
            rng.shuffle(potential_decoys)
            decoys_added = 0
            for d in potential_decoys:
                if decoys_added >= 1:
                    break
                if d not in tray:
                    temp_level.tray.append(d)
                    sol_cnt, _ = PuzzleSolver.count_solutions(temp_level, limit=2)
                    if sol_cnt == 1:
                        tray.append(d)
                        decoys_added += 1
                    else:
                        temp_level.tray.pop()

        rng.shuffle(tray)

        level = Level(
            puzzle_id=puzzle_id,
            difficulty=difficulty,
            rows=template.rows,
            cols=template.cols,
            grid=grid,
            strips=list(template.strips),
            tray=tray,
            solution_values=assignment,
        )

        # For Hard puzzles, verify structural complexity standards immediately
        if diff_key == "hard":
            report = HardPuzzleValidator.validate(level, check_solver=False)
            if not report.is_valid:
                return None

        return level

    def generate_many(
        self,
        difficulty: str = "medium",
        count: int = 20,
        seed: Optional[int] = None,
        max_attempts: Optional[int] = None,
    ) -> Tuple[List[Level], GenerationStats]:
        """Automatically generates a batch of verified, unique puzzles."""
        if count < 1:
            raise ValueError("count must be at least 1")

        diff_key = difficulty.lower()
        if diff_key not in DEFAULT_CONFIGS:
            raise ValueError(f"difficulty must be one of: {list(DEFAULT_CONFIGS.keys())}")

        if max_attempts is None:
            max_attempts = max(200, count * 50)

        rng = random.Random(seed)
        stats = GenerationStats(requested=count)
        accepted_puzzles: List[Level] = []

        while len(accepted_puzzles) < count and stats.attempts < max_attempts:
            stats.attempts += 1
            puzzle_id = len(accepted_puzzles) + 1

            candidate = self.make_candidate(
                puzzle_id=puzzle_id,
                difficulty=diff_key,
                rng=rng,
            )

            if candidate is None:
                stats.rejected_arithmetic += 1
                continue

            # 1. Check duplicate against previously accepted puzzles
            is_dup, dup_reason = self.registry.check_duplicate(candidate)
            if is_dup:
                if dup_reason == "exact":
                    stats.rejected_exact_duplicates += 1
                else:
                    stats.rejected_symmetric_duplicates += 1
                continue

            # 2. Check uniqueness with PuzzleSolver (stop after 2 solutions)
            solutions_count, found_sol = PuzzleSolver.count_solutions(candidate, limit=2)

            if solutions_count == 0:
                stats.rejected_zero_solutions += 1
                continue
            elif solutions_count >= 2:
                stats.rejected_multiple_solutions += 1
                continue

            # 3. Verify that the unique solution matches the original solution
            solution_matches = True
            for blank_pos in candidate.blank_positions:
                if found_sol is None or found_sol.get(blank_pos) != candidate.solution_values.get(blank_pos):
                    solution_matches = False
                    break

            if not solution_matches:
                stats.rejected_arithmetic += 1
                continue

            # For Hard puzzles, verify full complexity report
            if diff_key == "hard":
                report = HardPuzzleValidator.validate(candidate, check_solver=False)
                if not report.is_valid:
                    stats.rejected_arithmetic += 1
                    continue

            # Register and accept!
            self.registry.register(candidate)
            accepted_puzzles.append(candidate)
            stats.accepted += 1

        return accepted_puzzles, stats
