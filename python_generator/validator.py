"""Puzzle Quality Validator for SumBuddy / Number Quest.

Performs strict structural, arithmetic, solvability, and complexity validation
to guarantee that Hard puzzles require real deduction across interconnected equations.
"""
from __future__ import annotations
from dataclasses import dataclass, field
from typing import Dict, List, Optional, Set, Tuple

from .models import Pos, Strip, Level
from .arithmetic import eval_strip
from .solver import PuzzleSolver


@dataclass
class ComplexityReport:
    """Detailed complexity and quality metrics for a puzzle."""
    is_valid: bool
    rejection_reason: Optional[str] = None
    strip_count: int = 0
    shared_cells_count: int = 0
    blank_count: int = 0
    intersection_blanks_count: int = 0
    multi_blank_equations: int = 0
    single_blank_equations: int = 0
    is_connected: bool = True
    solutions_count: int = 0
    deduction_score: float = 0.0

    def to_dict(self) -> Dict[str, object]:
        return {
            "is_valid": self.is_valid,
            "rejection_reason": self.rejection_reason,
            "strip_count": self.strip_count,
            "shared_cells_count": self.shared_cells_count,
            "blank_count": self.blank_count,
            "intersection_blanks_count": self.intersection_blanks_count,
            "multi_blank_equations": self.multi_blank_equations,
            "single_blank_equations": self.single_blank_equations,
            "is_connected": self.is_connected,
            "solutions_count": self.solutions_count,
            "deduction_score": self.deduction_score,
        }


class HardPuzzleValidator:
    """Validator enforcing Hard-mode quality and deduction standards."""

    MIN_STRIP_COUNT: int = 6
    MAX_STRIP_COUNT: int = 9
    MIN_SHARED_CELLS: int = 4
    MIN_BLANKS: int = 4
    MIN_INTERSECTION_BLANKS: int = 2
    MIN_MULTI_BLANK_EQUATIONS: int = 2

    @classmethod
    def check_connectedness(cls, level: Level) -> bool:
        """Verifies that all strips form a single connected component."""
        if not level.strips:
            return False
        if len(level.strips) == 1:
            return True

        # Build adjacency graph between strips based on shared number positions
        adj: Dict[int, Set[int]] = {i: set() for i in range(len(level.strips))}
        for i, s1 in enumerate(level.strips):
            s1_nums = set(s1.number_positions)
            for j in range(i + 1, len(level.strips)):
                s2 = level.strips[j]
                if s1_nums.intersection(s2.number_positions):
                    adj[i].add(j)
                    adj[j].add(i)

        visited: Set[int] = set()
        queue = [0]
        while queue:
            curr = queue.pop()
            if curr not in visited:
                visited.add(curr)
                queue.extend(adj[curr] - visited)

        return len(visited) == len(level.strips)

    @classmethod
    def validate(cls, level: Level, check_solver: bool = True) -> ComplexityReport:
        """Thoroughly checks a level against Hard-mode quality standards."""
        strip_count = len(level.strips)

        # 1. Strip count check
        if strip_count < cls.MIN_STRIP_COUNT or strip_count > cls.MAX_STRIP_COUNT:
            return ComplexityReport(
                is_valid=False,
                rejection_reason=f"Strip count {strip_count} not in range [{cls.MIN_STRIP_COUNT}, {cls.MAX_STRIP_COUNT}]",
                strip_count=strip_count,
            )

        # 2. Check connectedness
        if not cls.check_connectedness(level):
            return ComplexityReport(
                is_valid=False,
                rejection_reason="Puzzle strips are disconnected (multiple disjoint components)",
                strip_count=strip_count,
                is_connected=False,
            )

        # 3. Calculate intersections (shared number cells)
        pos_counts: Dict[Pos, int] = {}
        for s in level.strips:
            for p in s.number_positions:
                pos_counts[p] = pos_counts.get(p, 0) + 1
        intersections = {p for p, c in pos_counts.items() if c > 1}
        shared_cells_count = len(intersections)

        if shared_cells_count < cls.MIN_SHARED_CELLS:
            return ComplexityReport(
                is_valid=False,
                rejection_reason=f"Shared cells count {shared_cells_count} < minimum {cls.MIN_SHARED_CELLS}",
                strip_count=strip_count,
                shared_cells_count=shared_cells_count,
            )

        # 4. Check arithmetic validity of intended solution and division rules
        for s in level.strips:
            a_val = level.solution_values.get(s.a_pos)
            b_val = level.solution_values.get(s.b_pos)
            c_val = level.solution_values.get(s.c_pos)
            op_cell = level.cell_at(s.op_pos)
            if a_val is None or b_val is None or c_val is None or op_cell is None:
                return ComplexityReport(
                    is_valid=False,
                    rejection_reason=f"Missing cell value or operator in strip {s}",
                    strip_count=strip_count,
                )
            op_str = op_cell.op or "+"
            if op_str == "/":
                if b_val == 0:
                    return ComplexityReport(
                        is_valid=False,
                        rejection_reason=f"Division by zero in strip {s}",
                        strip_count=strip_count,
                    )
                if a_val % b_val != 0:
                    return ComplexityReport(
                        is_valid=False,
                        rejection_reason=f"Non-exact division in strip {s}: {a_val} / {b_val}",
                        strip_count=strip_count,
                    )
            if not eval_strip(a_val, op_str, b_val, c_val):
                return ComplexityReport(
                    is_valid=False,
                    rejection_reason=f"Strip arithmetic invalid: {a_val} {op_str} {b_val} != {c_val}",
                    strip_count=strip_count,
                )

        # Verify shared-cell values consistency across all intersecting strips
        for p in intersections:
            val_in_cell = level.cell_at(p)
            sol_val = level.solution_values.get(p)
            if val_in_cell is None or val_in_cell.value != sol_val:
                return ComplexityReport(
                    is_valid=False,
                    rejection_reason=f"Shared cell value mismatch at {p}",
                    strip_count=strip_count,
                )

        # 5. Measure blanks and deduction structure
        blanks = set(level.blank_positions)
        blank_count = len(blanks)
        if blank_count < cls.MIN_BLANKS:
            return ComplexityReport(
                is_valid=False,
                rejection_reason=f"Blank count {blank_count} < minimum {cls.MIN_BLANKS}",
                strip_count=strip_count,
                blank_count=blank_count,
            )

        intersection_blanks = blanks.intersection(intersections)
        inter_blanks_count = len(intersection_blanks)
        if inter_blanks_count < cls.MIN_INTERSECTION_BLANKS:
            return ComplexityReport(
                is_valid=False,
                rejection_reason=f"Intersection blanks count {inter_blanks_count} < minimum {cls.MIN_INTERSECTION_BLANKS}",
                strip_count=strip_count,
                blank_count=blank_count,
                intersection_blanks_count=inter_blanks_count,
            )

        # Count multi-blank vs single-blank equations
        multi_blank_eqs = 0
        single_blank_eqs = 0
        for s in level.strips:
            eq_blanks = [p for p in s.number_positions if p in blanks]
            if len(eq_blanks) >= 2:
                multi_blank_eqs += 1
            elif len(eq_blanks) == 1:
                single_blank_eqs += 1

        if multi_blank_eqs < cls.MIN_MULTI_BLANK_EQUATIONS:
            return ComplexityReport(
                is_valid=False,
                rejection_reason=f"Multi-blank equations {multi_blank_eqs} < minimum {cls.MIN_MULTI_BLANK_EQUATIONS} (puzzle allows isolated trivial solving)",
                strip_count=strip_count,
                blank_count=blank_count,
                multi_blank_equations=multi_blank_eqs,
            )

        # 6. Uniqueness check via solver
        solutions_count = 1
        if check_solver:
            solutions_count, found_sol = PuzzleSolver.count_solutions(level, limit=2)
            if solutions_count != 1:
                return ComplexityReport(
                    is_valid=False,
                    rejection_reason=f"Puzzle has {solutions_count} solutions instead of exactly 1",
                    strip_count=strip_count,
                    solutions_count=solutions_count,
                )
            # Verify found solution matches intended solution
            for p in blanks:
                if found_sol is None or found_sol.get(p) != level.solution_values.get(p):
                    return ComplexityReport(
                        is_valid=False,
                        rejection_reason="Solver solution differs from intended solution",
                        strip_count=strip_count,
                        solutions_count=solutions_count,
                    )

        # Deduction score combines multi-blank density and intersection blank ratio
        deduction_score = round(
            (inter_blanks_count * 2.0 + multi_blank_eqs * 1.5 + shared_cells_count * 0.5),
            2,
        )

        return ComplexityReport(
            is_valid=True,
            strip_count=strip_count,
            shared_cells_count=shared_cells_count,
            blank_count=blank_count,
            intersection_blanks_count=inter_blanks_count,
            multi_blank_equations=multi_blank_eqs,
            single_blank_equations=single_blank_eqs,
            is_connected=True,
            solutions_count=solutions_count,
            deduction_score=deduction_score,
        )


class TierValidator:
    """Validates any puzzle level according to Phase 4 & Phase 5 difficulty and quality criteria."""

    @classmethod
    def validate_tier_criteria(cls, level: Level, tier: str) -> Tuple[bool, Optional[str]]:
        t = tier.lower()
        strip_count = len(level.strips)

        # 1. Connectedness
        if not HardPuzzleValidator.check_connectedness(level):
            return False, "Disconnected equation strips (disjoint components)"

        # 2. Arithmetic and division validity
        for s in level.strips:
            a_cell = level.cell_at(s.a_pos)
            op_cell = level.cell_at(s.op_pos)
            b_cell = level.cell_at(s.b_pos)
            c_cell = level.cell_at(s.c_pos)

            a_val = level.solution_values.get(s.a_pos, a_cell.value if a_cell else None)
            b_val = level.solution_values.get(s.b_pos, b_cell.value if b_cell else None)
            c_val = level.solution_values.get(s.c_pos, c_cell.value if c_cell else None)
            op_str = op_cell.op if op_cell else None

            if a_val is None or b_val is None or c_val is None or op_str is None:
                return False, f"Missing values or operator in strip {s}"

            if op_str == "/":
                if b_val == 0:
                    return False, f"Division by zero in strip {s}"
                if a_val % b_val != 0:
                    return False, f"Non-exact division in strip {s}: {a_val} / {b_val}"
            if not eval_strip(a_val, op_str, b_val, c_val):
                return False, f"Invalid arithmetic: {a_val} {op_str} {b_val} != {c_val}"

        # 3. Operations and strip count allowed by tier
        ops_present = {level.cell_at(s.op_pos).op for s in level.strips if level.cell_at(s.op_pos)}
        if t == "easy":
            if not (2 <= strip_count <= 4):
                return False, f"Easy strip count {strip_count} not in range [2, 4]"
            if not ops_present.issubset({"+", "-"}):
                return False, f"Easy tier contains disallowed operators: {ops_present}"
            if not (2 <= level.blank_count <= 4):
                return False, f"Easy blank count {level.blank_count} not in range [2, 4]"
        elif t == "medium":
            if not (4 <= strip_count <= 6):
                return False, f"Medium strip count {strip_count} not in range [4, 6]"
            if not ops_present.issubset({"+", "-", "x", "*"}):
                return False, f"Medium tier contains disallowed operators: {ops_present}"
            if not (3 <= level.blank_count <= 6):
                return False, f"Medium blank count {level.blank_count} not in range [3, 6]"
        elif t == "hard":
            report = HardPuzzleValidator.validate(level, check_solver=False)
            if not report.is_valid:
                return False, report.rejection_reason

        # 4. Solvability and Uniqueness via solver
        sol_count, found_sol = PuzzleSolver.count_solutions(level, limit=2)
        if sol_count != 1:
            return False, f"Level has {sol_count} solutions (expected strictly 1)"

        return True, None
