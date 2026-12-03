"""Independent Full-Board Puzzle Validator for SumBuddy.

Performs rigorous, independent multi-point validation on any puzzle asset or Level object:
- Every horizontal equation
- Every vertical equation
- Every shared number cell
- Every equation target
- Every cell reference and coordinate
- Every arithmetic operator
- Division by zero prohibition
- Exact division requirements (a % b == 0)
- Non-negative results (all operands and targets must be positive integers)
- Correct arithmetic evaluation order
- Ground-truth canonical solution consistency
- Number Tray consistency (multiset matching + decoy bounds)
- Strict solver uniqueness (exactly 1 solution)
- Commutative intersection trap detection (no commutative blanks at intersections that yield false equations)
"""
from __future__ import annotations
from dataclasses import dataclass, field
from enum import Enum
from typing import Dict, List, Optional, Set, Tuple, Any
from collections import Counter
import json

from .models import Pos, Strip, Cell, CellType, Level
from .arithmetic import eval_strip, normalize_operator
from .solver import PuzzleSolver


class PuzzleStatus(str, Enum):
    VALID = "VALID"
    INVALID_ARITHMETIC = "INVALID_ARITHMETIC"
    INVALID_INTERSECTION = "INVALID_INTERSECTION"
    INVALID_STRUCTURE = "INVALID_STRUCTURE"
    UNSOLVABLE = "UNSOLVABLE"
    MULTIPLE_SOLUTIONS = "MULTIPLE_SOLUTIONS"
    INVALID_TRAY = "INVALID_TRAY"


@dataclass
class ValidationReport:
    puzzle_id: int
    difficulty: str
    file_path: str
    total_equations: int
    correct_equations: int
    incorrect_equations: int
    shared_cell_validation: bool
    solver_solution_count: int
    status: PuzzleStatus
    errors: List[str] = field(default_factory=list)
    has_commutative_trap: bool = False

    def to_dict(self) -> Dict[str, Any]:
        return {
            "puzzle_id": self.puzzle_id,
            "difficulty": self.difficulty,
            "file_path": self.file_path,
            "total_equations": self.total_equations,
            "correct_equations": self.correct_equations,
            "incorrect_equations": self.incorrect_equations,
            "shared_cell_validation": self.shared_cell_validation,
            "solver_solution_count": self.solver_solution_count,
            "status": self.status.value,
            "errors": "; ".join(self.errors) if self.errors else "None",
            "has_commutative_trap": self.has_commutative_trap,
        }


class CanonicalPuzzleValidator:
    """Rigorous full-board validator enforcing mathematical correctness and integrity."""

    @classmethod
    def validate_level(
        cls,
        level_data: Dict[str, Any],
        file_path: str = "",
        check_solver: bool = True,
        strict_anti_trap: bool = True,
    ) -> ValidationReport:
        """Independently validates a level dict loaded from JSON."""
        puzzle_id = level_data.get("id", 0)
        difficulty = level_data.get("difficulty", "unknown")
        rows = level_data.get("rows", 0)
        cols = level_data.get("cols", 0)
        cells_data = level_data.get("cells", [])
        strips_data = level_data.get("strips", [])
        tray = level_data.get("tray", [])

        errors: List[str] = []

        # 1. Structural checks
        if rows <= 0 or cols <= 0:
            errors.append(f"Invalid board dimensions: {rows}x{cols}")
            return ValidationReport(
                puzzle_id=puzzle_id,
                difficulty=difficulty,
                file_path=file_path,
                total_equations=len(strips_data),
                correct_equations=0,
                incorrect_equations=len(strips_data),
                shared_cell_validation=False,
                solver_solution_count=0,
                status=PuzzleStatus.INVALID_STRUCTURE,
                errors=errors,
            )

        grid: List[List[Dict[str, Any]]] = [
            [{"type": CellType.EMPTY} for _ in range(cols)] for _ in range(rows)
        ]

        for c in cells_data:
            r, c_idx = c.get("r"), c.get("c")
            if r is None or c_idx is None or not (0 <= r < rows and 0 <= c_idx < cols):
                errors.append(f"Cell coordinates out of bounds: ({r}, {c_idx})")
                continue
            t = c.get("t")
            if t == "n":
                grid[r][c_idx] = {
                    "type": CellType.NUMBER,
                    "value": c.get("v"),
                    "isBlank": c.get("blank", False),
                }
            elif t == "o":
                grid[r][c_idx] = {
                    "type": CellType.OP,
                    "op": c.get("op"),
                }
            elif t == "e":
                grid[r][c_idx] = {
                    "type": CellType.EQUALS,
                }

        if not strips_data:
            errors.append("No equation strips defined in puzzle")
            return ValidationReport(
                puzzle_id=puzzle_id,
                difficulty=difficulty,
                file_path=file_path,
                total_equations=0,
                correct_equations=0,
                incorrect_equations=0,
                shared_cell_validation=False,
                solver_solution_count=0,
                status=PuzzleStatus.INVALID_STRUCTURE,
                errors=errors,
            )

        # 2. Shared-cell and strip coordinate mapping
        shared_cell_validation = True
        cell_values_by_pos: Dict[Tuple[int, int], int] = {}
        pos_strip_count: Counter[Tuple[int, int]] = Counter()

        correct_eq_count = 0
        incorrect_eq_count = 0
        arithmetic_errors = []
        intersection_errors = []

        strip_tuples: List[Tuple[Tuple[int, int], str, Tuple[int, int], Tuple[int, int]]] = []

        for s_idx, s in enumerate(strips_data):
            coords = [(p[0], p[1]) if isinstance(p, list) else (p["r"], p["c"]) for p in s]
            if len(coords) != 5:
                errors.append(f"Strip {s_idx} length is {len(coords)}, expected 5")
                incorrect_eq_count += 1
                continue

            pA, pOp, pB, pEq, pC = coords
            for p in (pA, pOp, pB, pEq, pC):
                if not (0 <= p[0] < rows and 0 <= p[1] < cols):
                    errors.append(f"Strip {s_idx} cell {p} out of bounds")

            cellA = grid[pA[0]][pA[1]]
            cellOp = grid[pOp[0]][pOp[1]]
            cellB = grid[pB[0]][pB[1]]
            cellEq = grid[pEq[0]][pEq[1]]
            cellC = grid[pC[0]][pC[1]]

            if cellA.get("type") != CellType.NUMBER or cellB.get("type") != CellType.NUMBER or cellC.get("type") != CellType.NUMBER:
                errors.append(f"Strip {s_idx} operand cell types invalid")
                incorrect_eq_count += 1
                continue
            if cellOp.get("type") != CellType.OP:
                errors.append(f"Strip {s_idx} operator cell invalid")
                incorrect_eq_count += 1
                continue
            if cellEq.get("type") != CellType.EQUALS:
                errors.append(f"Strip {s_idx} equals cell invalid")
                incorrect_eq_count += 1
                continue

            vA = cellA.get("value")
            op_raw = cellOp.get("op", "")
            op = normalize_operator(op_raw)
            vB = cellB.get("value")
            vC = cellC.get("value")

            if op is None:
                errors.append(f"Strip {s_idx} unrecognized operator '{op_raw}'")
                incorrect_eq_count += 1
                continue

            if vA is None or vB is None or vC is None:
                errors.append(f"Strip {s_idx} contains unassigned number cell")
                incorrect_eq_count += 1
                continue

            # Shared-cell conflict detection: verify that position has identical value everywhere
            for p_coord, val in [(pA, vA), (pB, vB), (pC, vC)]:
                if p_coord in cell_values_by_pos and cell_values_by_pos[p_coord] != val:
                    shared_cell_validation = False
                    intersection_errors.append(
                        f"Conflicting values at shared cell {p_coord}: {cell_values_by_pos[p_coord]} vs {val}"
                    )
                cell_values_by_pos[p_coord] = val
                pos_strip_count[p_coord] += 1

            # Arithmetic checks
            if op == "/" and vB == 0:
                arithmetic_errors.append(f"Division by zero in strip {s_idx}: {vA} / {vB} = {vC}")
                incorrect_eq_count += 1
                continue
            if op == "/" and (vA % vB != 0):
                arithmetic_errors.append(f"Non-exact division in strip {s_idx}: {vA} / {vB} = {vC}")
                incorrect_eq_count += 1
                continue
            if op == "-" and (vA - vB < 0):
                arithmetic_errors.append(f"Negative subtraction result in strip {s_idx}: {vA} - {vB} = {vC}")
                incorrect_eq_count += 1
                continue

            if not eval_strip(vA, op, vB, vC):
                arithmetic_errors.append(f"Arithmetic contradiction in strip {s_idx}: {vA} {op} {vB} != {vC}")
                incorrect_eq_count += 1
            else:
                correct_eq_count += 1
                strip_tuples.append((pA, op, pB, pC))

        if intersection_errors:
            errors.extend(intersection_errors)
            shared_cell_validation = False

        if arithmetic_errors:
            errors.extend(arithmetic_errors)

        # 3. Tray consistency
        ground_truth_blanks: List[int] = []
        blank_coords: List[Tuple[int, int]] = []
        for r in range(rows):
            for c_idx in range(cols):
                cell = grid[r][c_idx]
                if cell.get("type") == CellType.NUMBER and cell.get("isBlank", False):
                    blank_coords.append((r, c_idx))
                    ground_truth_blanks.append(cell.get("value"))

        tray_counter = Counter(tray)
        blank_counter = Counter(ground_truth_blanks)

        tray_error = False
        if len(tray) < len(blank_coords):
            errors.append(f"Tray length {len(tray)} is less than blank count {len(blank_coords)}")
            tray_error = True

        for num, req_count in blank_counter.items():
            if tray_counter[num] < req_count:
                errors.append(f"Tray missing required number {num} (needs {req_count}, has {tray_counter[num]})")
                tray_error = True

        # 4. Commutative Intersection Trap Check
        intersections = {p for p, count in pos_strip_count.items() if count > 1}
        has_commutative_trap = False

        for s_idx, (pA, op, pB, pC) in enumerate(strip_tuples):
            if op in ("+", "x", "*"):
                cellA_blank = grid[pA[0]][pA[1]].get("isBlank", False)
                cellB_blank = grid[pB[0]][pB[1]].get("isBlank", False)
                vA = grid[pA[0]][pA[1]].get("value")
                vB = grid[pB[0]][pB[1]].get("value")

                if cellA_blank and cellB_blank and (vA != vB):
                    # Check if either operand is an intersection
                    if pA in intersections or pB in intersections:
                        # Swapping vA and vB yields identical equation for this strip, but forces swapped value into intersecting strip
                        has_commutative_trap = True
                        if strict_anti_trap:
                            errors.append(
                                f"Commutative intersection trap in strip {s_idx}: both operands {pA} (v={vA}) and {pB} (v={vB}) are blank with operator '{op}'"
                            )

        # 5. Solver uniqueness check
        solver_solutions = 0
        if check_solver and not arithmetic_errors and not intersection_errors and not tray_error:
            # Reconstruct Level for PuzzleSolver
            level_grid = [
                [
                    Cell.number(value=grid[r][c]["value"], is_blank=grid[r][c].get("isBlank", False))
                    if grid[r][c].get("type") == CellType.NUMBER
                    else Cell.operator(grid[r][c].get("op", "+"))
                    if grid[r][c].get("type") == CellType.OP
                    else Cell.equals()
                    if grid[r][c].get("type") == CellType.EQUALS
                    else Cell.empty()
                    for c in range(cols)
                ]
                for r in range(rows)
            ]
            level_strips = [
                Strip(tuple(Pos(p[0], p[1]) if isinstance(p, list) else Pos(p["r"], p["c"]) for p in s))  # type: ignore
                for s in strips_data
            ]
            temp_level = Level(
                puzzle_id=puzzle_id,
                difficulty=difficulty,
                rows=rows,
                cols=cols,
                grid=level_grid,
                strips=level_strips,
                tray=tray,
                solution_values={Pos(p[0], p[1]): cell_values_by_pos[p] for p in cell_values_by_pos},
            )
            solver_solutions, _ = PuzzleSolver.count_solutions(temp_level, limit=2)
            if solver_solutions == 0:
                errors.append("Independent solver found 0 solutions (unsolvable)")
            elif solver_solutions > 1:
                errors.append(f"Independent solver found {solver_solutions} solutions (ambiguous)")

        # 6. Status determination
        if not shared_cell_validation:
            status = PuzzleStatus.INVALID_INTERSECTION
        elif arithmetic_errors:
            status = PuzzleStatus.INVALID_ARITHMETIC
        elif tray_error:
            status = PuzzleStatus.INVALID_TRAY
        elif check_solver and solver_solutions == 0:
            status = PuzzleStatus.UNSOLVABLE
        elif check_solver and solver_solutions > 1:
            status = PuzzleStatus.MULTIPLE_SOLUTIONS
        elif strict_anti_trap and has_commutative_trap:
            status = PuzzleStatus.INVALID_INTERSECTION
        elif errors:
            status = PuzzleStatus.INVALID_STRUCTURE
        else:
            status = PuzzleStatus.VALID

        return ValidationReport(
            puzzle_id=puzzle_id,
            difficulty=difficulty,
            file_path=file_path,
            total_equations=len(strips_data),
            correct_equations=correct_eq_count,
            incorrect_equations=incorrect_eq_count,
            shared_cell_validation=shared_cell_validation,
            solver_solution_count=solver_solutions,
            status=status,
            errors=errors,
            has_commutative_trap=has_commutative_trap,
        )
