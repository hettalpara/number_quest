"""Constraint satisfaction solver with MRV (Minimum Remaining Values) heuristic
to prove solution uniqueness for SumBuddy crossword puzzles.

Counts solutions up to a specified limit (default 2), stopping early as soon as
non-uniqueness is detected.
"""
from typing import Dict, List, Optional, Tuple, Set
from collections import Counter
from .models import Level, Pos, CellType
from .arithmetic import eval_strip


class PuzzleSolver:
    """Backtracking solver with MRV heuristic and forward checking."""

    @classmethod
    def count_solutions(
        cls, level: Level, limit: int = 2
    ) -> Tuple[int, Optional[Dict[Pos, int]]]:
        """Counts valid solutions for `level` up to `limit`.

        Returns:
            Tuple[count, first_solution_dict]
            - count: 0 (impossible), 1 (uniquely solvable), or >= limit (ambiguous)
            - first_solution_dict: Map of Pos -> placed int for the blanks in the first solution found.
        """
        if limit <= 0 or not level.strips:
            return 0, None

        blanks = level.blank_positions
        tray = list(level.tray)

        # Fast checks
        if len(tray) < len(blanks):
            return 0, None

        # Initialize board state: fixed cells have values, blanks are None
        board_values: Dict[Pos, Optional[int]] = {}
        for r in range(level.rows):
            for c in range(level.cols):
                cell = level.grid[r][c]
                if cell.cell_type == CellType.NUMBER:
                    pos = Pos(r, c)
                    board_values[pos] = None if cell.is_blank else cell.value

        # Fast check: 0 blanks
        if not blanks:
            all_valid = True
            for s in level.strips:
                a = board_values.get(s.a_pos)
                b = board_values.get(s.b_pos)
                c = board_values.get(s.c_pos)
                op_cell = level.cell_at(s.op_pos)
                op = op_cell.op if op_cell else ""
                if a is None or b is None or c is None or not eval_strip(a, op or "", b, c):
                    all_valid = False
                    break
            return (1, {}) if all_valid else (0, None)

        # Index strips by the number positions they contain
        strips_containing: Dict[Pos, List] = {}
        for s in level.strips:
            for p in s.number_positions:
                strips_containing.setdefault(p, []).append(s)

        def fits(pos: Pos, val: int) -> bool:
            """Checks if placing `val` at `pos` satisfies all newly completed strips containing `pos`."""
            board_values[pos] = val
            satisfies = True
            for s in strips_containing.get(pos, []):
                a = board_values.get(s.a_pos)
                b = board_values.get(s.b_pos)
                c = board_values.get(s.c_pos)
                # If strip is fully filled, check arithmetic equation
                if a is not None and b is not None and c is not None:
                    op_cell = level.cell_at(s.op_pos)
                    op = op_cell.op if op_cell else ""
                    if not eval_strip(a, op or "", b, c):
                        satisfies = False
                        break
            board_values[pos] = None
            return satisfies

        solutions_count = 0
        first_solution: Optional[Dict[Pos, int]] = None

        def dfs(remaining_pool: List[int]):
            nonlocal solutions_count, first_solution
            if solutions_count >= limit:
                return

            # Choose unfilled blank using MRV (Minimum Remaining Values)
            best_pos: Optional[Pos] = None
            best_candidates: Optional[List[int]] = None

            unique_in_pool = sorted(set(remaining_pool))

            for pos in blanks:
                if board_values[pos] is not None:
                    continue

                candidates = [v for v in unique_in_pool if fits(pos, v)]

                # Dead end pruning: this blank has no legal options
                if not candidates:
                    return

                if best_candidates is None or len(candidates) < len(best_candidates):
                    best_pos = pos
                    best_candidates = candidates
                    if len(candidates) == 1:
                        break  # Can't get fewer than 1 without being 0

            # If all blanks are filled, solution found!
            if best_pos is None:
                solutions_count += 1
                if first_solution is None:
                    first_solution = {p: board_values[p] for p in blanks if board_values[p] is not None}
                return

            # Branch on each legal candidate
            for cand in best_candidates:
                board_values[best_pos] = cand
                next_pool = list(remaining_pool)
                next_pool.remove(cand)

                dfs(next_pool)

                board_values[best_pos] = None  # Backtrack
                if solutions_count >= limit:
                    return

        dfs(tray)
        return solutions_count, first_solution

    @classmethod
    def is_uniquely_solvable(cls, level: Level) -> bool:
        """Returns True if the level has exactly 1 valid solution."""
        count, _ = cls.count_solutions(level, limit=2)
        return count == 1
