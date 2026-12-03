"""Canonical Solution Board for SumBuddy / Number Quest.

Enforces a single, globally consistent ground-truth solution board across all intersecting
horizontal and vertical equations before clue/blank selection and puzzle export.

Rules enforced:
1. Generate/validate board topology first.
2. Define coordinates for all number cells and equation strips.
3. Assign exactly ONE canonical integer value to each number coordinate.
4. Shared intersection cells are assigned exactly once; conflicting assignments are prohibited.
5. All equation targets are derived directly from canonical operands on the board: c = a op b.
6. Independent, conflicting equation generation is structurally prevented.
7. Arithmetic validation (including non-zero divisor, exact division, non-negative subtraction)
   is enforced for every equation on the canonical board.
8. Anti-commutative-trap blank selection: If an equation has a commutative operator (+ or *),
   both operands cannot simultaneously be blanked if one is an intersection where swapping
   the values produces a valid horizontal equation but an impossible intersecting vertical equation.
"""
from __future__ import annotations
from dataclasses import dataclass, field
from typing import Dict, List, Optional, Set, Tuple
import random

from .models import Pos, Strip, GridTemplate, Cell, Level
from .arithmetic import compute_target, eval_strip, normalize_operator
from .solver import PuzzleSolver


@dataclass
class CanonicalSolutionBoard:
    """A fully instantiated, globally verified ground-truth solution board."""
    rows: int
    cols: int
    strips: List[Strip]
    number_values: Dict[Pos, int]
    strip_operators: Dict[Strip, str]

    def __post_init__(self):
        # Validate that every strip is mathematically consistent with the board's numbers
        self.verify_board_arithmetic()

    def get_value(self, pos: Pos) -> int:
        if pos not in self.number_values:
            raise KeyError(f"Position {pos} is not assigned on canonical board")
        return self.number_values[pos]

    def verify_board_arithmetic(self) -> None:
        """Verifies that all strips on this board evaluate to True with no contradictions."""
        for strip in self.strips:
            if strip.a_pos not in self.number_values:
                raise ValueError(f"Strip operand a at {strip.a_pos} is unassigned")
            if strip.b_pos not in self.number_values:
                raise ValueError(f"Strip operand b at {strip.b_pos} is unassigned")
            if strip.c_pos not in self.number_values:
                raise ValueError(f"Strip target c at {strip.c_pos} is unassigned")
            if strip not in self.strip_operators:
                raise ValueError(f"Strip operator for {strip} is unassigned")

            a = self.number_values[strip.a_pos]
            b = self.number_values[strip.b_pos]
            c = self.number_values[strip.c_pos]
            op = self.strip_operators[strip]

            if not eval_strip(a, op, b, c):
                raise ValueError(
                    f"Contradictory equation in strip {strip}: {a} {op} {b} != {c}"
                )

    def to_level(
        self,
        puzzle_id: int,
        difficulty: str,
        blanks: List[Pos],
        extra_decoys: Optional[List[int]] = None,
    ) -> Level:
        """Converts this canonical board into a playable Level with specified blanks."""
        grid = [[Cell.empty() for _ in range(self.cols)] for _ in range(self.rows)]

        # Place numbers
        blank_set = set(blanks)
        tray: List[int] = []
        for pos, val in self.number_values.items():
            is_b = pos in blank_set
            grid[pos.r][pos.c] = Cell.number(value=val, is_blank=is_b)
            if is_b:
                tray.append(val)

        # Add decoys if requested
        if extra_decoys:
            tray.extend(extra_decoys)

        # Place operators and equals
        for strip in self.strips:
            grid[strip.op_pos.r][strip.op_pos.c] = Cell.operator(self.strip_operators[strip])
            grid[strip.eq_pos.r][strip.eq_pos.c] = Cell.equals()

        return Level(
            puzzle_id=puzzle_id,
            difficulty=difficulty,
            rows=self.rows,
            cols=self.cols,
            grid=grid,
            strips=list(self.strips),
            tray=tray,
            solution_values=dict(self.number_values),
        )


class CanonicalBoardBuilder:
    """Builder that uses constraint solving / backtracking to construct a valid CanonicalSolutionBoard."""

    @classmethod
    def solve_template(
        cls,
        template: GridTemplate,
        allowed_ops: List[str],
        min_num: int,
        max_num: int,
        rng: random.Random,
        max_attempts: int = 2000,
    ) -> Optional[CanonicalSolutionBoard]:
        """Finds a globally consistent assignment of numbers and operators for the given template."""
        strips = list(template.strips)
        number_values: Dict[Pos, int] = {}
        strip_ops: Dict[Strip, str] = {}
        attempts = 0

        # Precompute positions map
        strip_intersections: Dict[Pos, List[Strip]] = {}
        for s in strips:
            for p in s.number_positions:
                strip_intersections.setdefault(p, []).append(s)

        def find_candidates(strip: Strip) -> List[Tuple[int, str, int, int]]:
            assigned_a = number_values.get(strip.a_pos)
            assigned_b = number_values.get(strip.b_pos)
            assigned_c = number_values.get(strip.c_pos)

            shuffled_ops = list(allowed_ops)
            rng.shuffle(shuffled_ops)
            candidates: List[Tuple[int, str, int, int]] = []

            for op in shuffled_ops:
                if assigned_a is not None and assigned_b is not None and assigned_c is not None:
                    if eval_strip(assigned_a, op, assigned_b, assigned_c):
                        candidates.append((assigned_a, op, assigned_b, assigned_c))
                elif assigned_a is not None and assigned_b is not None:
                    c = compute_target(assigned_a, op, assigned_b)
                    if c is not None and min_num <= c <= max_num:
                        candidates.append((assigned_a, op, assigned_b, c))
                elif assigned_a is not None and assigned_c is not None:
                    if op == "+":
                        b = assigned_c - assigned_a
                        if min_num <= b <= max_num: candidates.append((assigned_a, op, b, assigned_c))
                    elif op == "-":
                        b = assigned_a - assigned_c
                        if min_num <= b <= max_num: candidates.append((assigned_a, op, b, assigned_c))
                    elif op in ("x", "*"):
                        if assigned_a > 0 and assigned_c % assigned_a == 0:
                            b = assigned_c // assigned_a
                            if min_num <= b <= max_num: candidates.append((assigned_a, op, b, assigned_c))
                    elif op in ("/", "÷"):
                        if assigned_c > 0 and assigned_a % assigned_c == 0:
                            b = assigned_a // assigned_c
                            if min_num <= b <= max_num: candidates.append((assigned_a, op, b, assigned_c))
                elif assigned_b is not None and assigned_c is not None:
                    if op == "+":
                        a = assigned_c - assigned_b
                        if min_num <= a <= max_num: candidates.append((a, op, assigned_b, assigned_c))
                    elif op == "-":
                        a = assigned_c + assigned_b
                        if min_num <= a <= max_num: candidates.append((a, op, assigned_b, assigned_c))
                    elif op in ("x", "*"):
                        if assigned_b > 0 and assigned_c % assigned_b == 0:
                            a = assigned_c // assigned_b
                            if min_num <= a <= max_num: candidates.append((a, op, assigned_b, assigned_c))
                    elif op in ("/", "÷"):
                        a = assigned_c * assigned_b
                        if min_num <= a <= max_num: candidates.append((a, op, assigned_b, assigned_c))
                elif assigned_a is not None:
                    sample_b = list(range(min_num, min(max_num + 1, 25)))
                    rng.shuffle(sample_b)
                    for b in sample_b[:8]:
                        c = compute_target(assigned_a, op, b)
                        if c is not None and min_num <= c <= max_num:
                            candidates.append((assigned_a, op, b, c))
                elif assigned_b is not None:
                    sample_a = list(range(min_num, min(max_num + 1, 25)))
                    rng.shuffle(sample_a)
                    for a in sample_a[:8]:
                        c = compute_target(a, op, assigned_b)
                        if c is not None and min_num <= c <= max_num:
                            candidates.append((a, op, assigned_b, c))
                else:
                    sample_a = list(range(min_num, min(max_num + 1, 20)))
                    rng.shuffle(sample_a)
                    for a in sample_a[:5]:
                        sample_b = list(range(min_num, min(max_num + 1, 20)))
                        rng.shuffle(sample_b)
                        for b in sample_b[:5]:
                            c = compute_target(a, op, b)
                            if c is not None and min_num <= c <= max_num:
                                candidates.append((a, op, b, c))
                                if len(candidates) >= 10:
                                    break
                        if len(candidates) >= 10:
                            break

            rng.shuffle(candidates)
            return candidates

        def backtrack(strip_idx: int) -> bool:
            nonlocal attempts
            attempts += 1
            if attempts > max_attempts:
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
                strip_ops[strip] = op

                if backtrack(strip_idx + 1):
                    return True

                if assigned_a is None: number_values.pop(strip.a_pos, None)
                if assigned_b is None: number_values.pop(strip.b_pos, None)
                if assigned_c is None: number_values.pop(strip.c_pos, None)
                strip_ops.pop(strip, None)

            return False

        if backtrack(0):
            try:
                board = CanonicalSolutionBoard(
                    rows=template.rows,
                    cols=template.cols,
                    strips=strips,
                    number_values=number_values,
                    strip_operators=strip_ops,
                )
                return board
            except ValueError:
                return None
        return None

    @classmethod
    def select_safe_blanks(
        cls,
        board: CanonicalSolutionBoard,
        target_blanks: int,
        rng: random.Random,
        difficulty: str = "medium",
    ) -> Optional[List[Pos]]:
        """Selects blanks while strictly preventing commutative intersection traps and ambiguity.
        
        Anti-Commutative-Trap Rule:
        In any strip with commutative operator (+ or *), both operands (a_pos, b_pos) must NOT
        both be blanked if one of them is an intersection cell whose swapped value would violate
        an intersecting strip. One of the operands or the intersection MUST remain a fixed clue.
        """
        all_number_positions = sorted(list(board.number_values.keys()), key=lambda p: (p.r, p.c))
        
        # Identify intersection positions
        pos_strip_count: Dict[Pos, int] = {}
        for s in board.strips:
            for p in s.number_positions:
                pos_strip_count[p] = pos_strip_count.get(p, 0) + 1
        intersections = {p for p, count in pos_strip_count.items() if count > 1}

        # Commutative operand pairs that share an intersection
        commutative_danger_pairs: List[Tuple[Pos, Pos]] = []
        for s in board.strips:
            op = board.strip_operators[s]
            if op in ("+", "x", "*"):
                if (s.a_pos in intersections or s.b_pos in intersections) and (board.get_value(s.a_pos) != board.get_value(s.b_pos)):
                    commutative_danger_pairs.append((s.a_pos, s.b_pos))

        def has_commutative_trap(chosen_blanks: Set[Pos]) -> bool:
            for p1, p2 in commutative_danger_pairs:
                if p1 in chosen_blanks and p2 in chosen_blanks:
                    return True
            return False

        # Try multiple candidate subsets of blanks
        for _ in range(150):
            chosen: Set[Pos] = set()

            # For Hard difficulty, prioritize intersecting deduction cells
            if difficulty.lower() == "hard":
                avail_inter = [p for p in intersections]
                rng.shuffle(avail_inter)
                for p in avail_inter[:min(len(avail_inter), rng.randint(3, 4))]:
                    chosen.add(p)
                # Couple equations
                shuffled_strips = list(board.strips)
                rng.shuffle(shuffled_strips)
                for s in shuffled_strips:
                    blanks_in_s = [p for p in s.number_positions if p in chosen]
                    if len(blanks_in_s) == 1 and len(chosen) < target_blanks:
                        avail = [p for p in s.number_positions if p not in chosen]
                        if avail:
                            chosen.add(rng.choice(avail))
            else:
                # Easy / Medium: mix intersections and non-intersections
                shuffled_inter = list(intersections)
                rng.shuffle(shuffled_inter)
                # Take at most 1 intersection blank for Easy to ensure clarity and no traps
                max_inter = 1 if difficulty.lower() == "easy" else min(len(intersections), 2)
                for p in shuffled_inter[:max_inter]:
                    if len(chosen) < target_blanks:
                        chosen.add(p)

            # Fill remaining blanks from non-intersections
            remaining = [p for p in all_number_positions if p not in chosen]
            rng.shuffle(remaining)
            while len(chosen) < target_blanks and remaining:
                chosen.add(remaining.pop())

            # Check commutative trap constraint!
            if has_commutative_trap(chosen):
                continue

            # Must leave at least one fixed clue
            if len(chosen) >= len(all_number_positions):
                continue

            # Verify that the candidate level has strictly 1 solution
            temp_level = board.to_level(1, difficulty, list(chosen))
            sol_count, _ = PuzzleSolver.count_solutions(temp_level, limit=2)
            if sol_count == 1:
                return sorted(list(chosen), key=lambda p: (p.r, p.c))

        return None
