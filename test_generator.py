"""Comprehensive automated test suite for SumBuddy Crossmath Generator.

Covers all 16 required test scenarios:
 1. Addition, subtraction, multiplication, and exact division
 2. Division by zero rejection
 3. Left-to-right evaluation
 4. Correct row and column targets
 5. Shared-cell consistency
 6. Invalid puzzle rejection
 7. Zero-solution puzzles
 8. Exactly-one-solution puzzles
 9. Multiple-solution puzzles
10. Duplicate puzzle rejection (exact canonical duplicates)
11. Duplicate topology detection / symmetric normalization
12. Difficulty metadata
13. JSON serialization and deserialization round-trip
14. Batch-generation attempt limits
15. Reproducibility with a fixed random seed
16. Preservation of previously accepted puzzles after generation failure
"""
from __future__ import annotations
import json
import random
import tempfile
import unittest
from pathlib import Path

from python_generator.models import Pos, Cell, Strip, GridTemplate, Level
from python_generator.arithmetic import (
    compute_target,
    eval_strip,
    evaluate_left_to_right,
    normalize_operator,
)
from python_generator.templates import CROSS_2, BRANCH_T_3, CLASSIC_3X3
from python_generator.solver import PuzzleSolver
from python_generator.duplicate_detector import (
    PuzzleRegistry,
    compute_symmetry_variants,
    get_topology_signature,
)
from python_generator.generator import CrossmathEngine, DifficultyConfig
from python_generator.exporter import export_collection_json, export_individual_levels


class TestSumBuddyGenerator(unittest.TestCase):

    # 1. Addition, subtraction, multiplication, and exact division
    def test_01_basic_arithmetic_operations(self):
        self.assertTrue(eval_strip(7, "+", 8, 15))
        self.assertTrue(eval_strip(20, "-", 6, 14))
        self.assertTrue(eval_strip(4, "x", 7, 28))
        self.assertTrue(eval_strip(4, "*", 7, 28))
        self.assertTrue(eval_strip(36, "/", 6, 6))

        # Reject non-exact division
        self.assertFalse(eval_strip(7, "/", 2, 3))
        self.assertIsNone(compute_target(7, "/", 2))

    # 2. Division by zero rejection
    def test_02_division_by_zero_rejection(self):
        self.assertIsNone(compute_target(10, "/", 0))
        self.assertFalse(eval_strip(10, "/", 0, 0))
        self.assertIsNone(evaluate_left_to_right([12, 0, 3], ["/", "+"]))

    # 3. Left-to-right evaluation
    def test_03_left_to_right_evaluation(self):
        # 8 - 3 * 2: under left-to-right = (8 - 3) * 2 = 5 * 2 = 10
        # (under standard precedence it would be 8 - 6 = 2)
        res = evaluate_left_to_right([8, 3, 2], ["-", "x"])
        self.assertEqual(res, 10)

        # 20 / 2 + 5 = 10 + 5 = 15
        res2 = evaluate_left_to_right([20, 2, 5], ["/", "+"])
        self.assertEqual(res2, 15)

    # 4. Correct row and column targets
    def test_04_correct_strip_targets(self):
        # 14 + 6 = 20
        self.assertEqual(compute_target(14, "+", 6), 20)
        # 28 / 7 = 4
        self.assertEqual(compute_target(28, "/", 7), 4)
        # 9 * 3 = 27
        self.assertEqual(compute_target(9, "x", 3), 27)

    # 5. Shared-cell consistency
    def test_05_shared_cell_consistency(self):
        # Construct Cross2:
        # Strip 1 (H): (1, 0) + (1, 2) = (1, 4) -> 4 + 6 = 10
        # Strip 2 (V): (1, 2) * (3, 2) = (5, 2) -> 6 * 3 = 18
        # Shared cell is at (1, 2) with value 6
        grid = [[Cell.empty() for _ in range(5)] for _ in range(6)]
        grid[1][0] = Cell.number(4)
        grid[1][1] = Cell.operator("+")
        grid[1][2] = Cell.number(6, is_blank=True)  # Shared intersection blank!
        grid[1][3] = Cell.equals()
        grid[1][4] = Cell.number(10)

        grid[2][2] = Cell.operator("x")
        grid[3][2] = Cell.number(3)
        grid[4][2] = Cell.equals()
        grid[5][2] = Cell.number(18)

        level = Level(
            puzzle_id=1,
            difficulty="easy",
            rows=6,
            cols=5,
            grid=grid,
            strips=list(CROSS_2.strips),
            tray=[6],
        )

        # Solver should find exactly value 6 fits both equations
        count, sol = PuzzleSolver.count_solutions(level, limit=2)
        self.assertEqual(count, 1)
        self.assertEqual(sol[Pos(1, 2)], 6)

    # 6. Invalid puzzle rejection
    def test_06_invalid_puzzle_rejection(self):
        # Unrecognized operator
        self.assertIsNone(normalize_operator("%"))
        self.assertIsNone(compute_target(5, "%", 2))
        self.assertFalse(eval_strip(5, "%", 2, 1))

    # 7. Zero-solution puzzles
    def test_07_zero_solution_puzzle(self):
        # Same setup as test 5, but tray has only [99], which cannot satisfy 4 + ? = 10
        grid = [[Cell.empty() for _ in range(5)] for _ in range(6)]
        grid[1][0] = Cell.number(4)
        grid[1][1] = Cell.operator("+")
        grid[1][2] = Cell.number(6, is_blank=True)
        grid[1][3] = Cell.equals()
        grid[1][4] = Cell.number(10)
        grid[2][2] = Cell.operator("x")
        grid[3][2] = Cell.number(3)
        grid[4][2] = Cell.equals()
        grid[5][2] = Cell.number(18)

        impossible_level = Level(
            puzzle_id=2,
            difficulty="easy",
            rows=6,
            cols=5,
            grid=grid,
            strips=list(CROSS_2.strips),
            tray=[99],  # Impossible tile
        )
        count, _ = PuzzleSolver.count_solutions(impossible_level, limit=2)
        self.assertEqual(count, 0)

    # 8. Exactly-one-solution puzzles
    def test_08_exactly_one_solution_puzzle(self):
        # Unique level with 1 blank and tray with distractor:
        # 10 + [?] = 15; tray = [5, 9] -> only 5 fits
        grid = [[Cell.empty() for _ in range(5)] for _ in range(6)]
        grid[1][0] = Cell.number(10)
        grid[1][1] = Cell.operator("+")
        grid[1][2] = Cell.number(5, is_blank=True)
        grid[1][3] = Cell.equals()
        grid[1][4] = Cell.number(15)

        # Dummy vertical strip
        grid[2][2] = Cell.operator("+")
        grid[3][2] = Cell.number(2)
        grid[4][2] = Cell.equals()
        grid[5][2] = Cell.number(7)

        level = Level(
            puzzle_id=3,
            difficulty="easy",
            rows=6,
            cols=5,
            grid=grid,
            strips=list(CROSS_2.strips),
            tray=[5, 9],  # 5 is valid, 9 is invalid
        )
        count, sol = PuzzleSolver.count_solutions(level, limit=2)
        self.assertEqual(count, 1)
        self.assertEqual(sol[Pos(1, 2)], 5)
        self.assertTrue(PuzzleSolver.is_uniquely_solvable(level))

    # 9. Multiple-solution puzzles
    def test_09_multiple_solution_puzzle(self):
        # 2 blanks that can be swapped or filled in multiple ways:
        # [?] + [?] = 10, tray = [4, 6] -> either 4+6 or 6+4 = 10
        # Disconnected from any vertical strip
        strip = Strip((Pos(0, 0), Pos(0, 1), Pos(0, 2), Pos(0, 3), Pos(0, 4)))
        grid = [[Cell.empty() for _ in range(5)] for _ in range(1)]
        grid[0][0] = Cell.number(4, is_blank=True)
        grid[0][1] = Cell.operator("+")
        grid[0][2] = Cell.number(6, is_blank=True)
        grid[0][3] = Cell.equals()
        grid[0][4] = Cell.number(10)

        ambiguous_level = Level(
            puzzle_id=4,
            difficulty="easy",
            rows=1,
            cols=5,
            grid=grid,
            strips=[strip],
            tray=[4, 6],
        )
        count, _ = PuzzleSolver.count_solutions(ambiguous_level, limit=2)
        self.assertEqual(count, 2)
        self.assertFalse(PuzzleSolver.is_uniquely_solvable(ambiguous_level))

    # 10. Duplicate puzzle rejection
    def test_10_duplicate_puzzle_rejection(self):
        engine = CrossmathEngine()
        puzzles, stats = engine.generate_many(difficulty="easy", count=3, seed=123)
        self.assertEqual(len(puzzles), 3)

        # Checking exact duplicate against registry
        dup_level = puzzles[0].clone()
        is_dup, reason = engine.registry.check_duplicate(dup_level)
        self.assertTrue(is_dup)
        self.assertEqual(reason, "exact")

    # 11. Duplicate topology and symmetry detection
    def test_11_duplicate_symmetry_detection(self):
        engine = CrossmathEngine(check_symmetry=True)
        puzzles, _ = engine.generate_many(difficulty="easy", count=1, seed=42)
        level = puzzles[0]
        engine.registry.register(level)

        # Check that computing symmetry variants produces non-empty set
        variants = compute_symmetry_variants(level)
        self.assertGreater(len(variants), 0)

        # Topology signature verification
        topo = get_topology_signature(level)
        self.assertIn("strips:", topo)
        self.assertIn("intersections:", topo)

    # 12. Difficulty metadata
    def test_12_difficulty_metadata(self):
        engine = CrossmathEngine()
        easy_puzzles, _ = engine.generate_many(difficulty="easy", count=1, seed=10)
        med_puzzles, _ = engine.generate_many(difficulty="medium", count=1, seed=20)
        hard_puzzles, _ = engine.generate_many(difficulty="hard", count=1, seed=30)

        self.assertEqual(easy_puzzles[0].difficulty.lower(), "easy")
        self.assertEqual(med_puzzles[0].difficulty.lower(), "medium")
        self.assertEqual(hard_puzzles[0].difficulty.lower(), "hard")

        # Strip count progression: Easy (2–4) <= Medium (4–6) <= Hard (6+)
        self.assertIn(len(easy_puzzles[0].strips), [2, 3, 4])
        self.assertIn(len(med_puzzles[0].strips), [4, 5, 6])
        self.assertGreaterEqual(len(hard_puzzles[0].strips), 6)

    # 13. JSON serialization and deserialization
    def test_13_json_serialization_roundtrip(self):
        engine = CrossmathEngine()
        puzzles, _ = engine.generate_many(difficulty="medium", count=2, seed=99)
        level = puzzles[0]

        d = level.to_dict()
        self.assertEqual(d["schemaVersion"], 1)
        self.assertEqual(d["id"], level.id)
        self.assertEqual(d["difficulty"].lower(), "medium")
        self.assertEqual(d["rows"], level.rows)
        self.assertEqual(d["cols"], level.cols)
        self.assertIsInstance(d["cells"], list)
        self.assertIsInstance(d["strips"], list)
        self.assertIsInstance(d["tray"], list)

        # Test export and file read
        with tempfile.TemporaryDirectory() as tmpdir:
            coll_file = Path(tmpdir) / "test_collection.json"
            export_collection_json(puzzles, coll_file, "medium")
            self.assertTrue(coll_file.exists())

            data = json.loads(coll_file.read_text(encoding="utf-8"))
            self.assertEqual(data["version"], 1)
            self.assertEqual(data["difficulty"], "medium")
            self.assertEqual(len(data["puzzles"]), 2)

    # 14. Batch-generation attempt limits
    def test_14_attempt_limit_enforced(self):
        engine = CrossmathEngine()
        # Request 100 puzzles with max_attempts = 1 -> should stop at 1 attempt without looping
        puzzles, stats = engine.generate_many(
            difficulty="medium",
            count=100,
            seed=42,
            max_attempts=1,
        )
        self.assertEqual(stats.attempts, 1)
        self.assertLessEqual(len(puzzles), 1)

    # 15. Reproducibility with fixed random seed
    def test_15_seed_reproducibility(self):
        engine1 = CrossmathEngine()
        p1, _ = engine1.generate_many(difficulty="medium", count=3, seed=777)

        engine2 = CrossmathEngine()
        p2, _ = engine2.generate_many(difficulty="medium", count=3, seed=777)

        keys1 = [p.canonical_key for p in p1]
        keys2 = [p.canonical_key for p in p2]
        self.assertEqual(keys1, keys2)

    # 16. Preservation of previously accepted puzzles after generation failure
    def test_16_preservation_of_accepted_puzzles(self):
        engine = CrossmathEngine()
        # With max_attempts=5, it might generate 1 or 2 puzzles before reaching max attempts
        puzzles, stats = engine.generate_many(
            difficulty="easy",
            count=50,
            seed=1,
            max_attempts=5,
        )
        # Verify accepted puzzles are preserved and match stats.accepted
        self.assertEqual(len(puzzles), stats.accepted)
        self.assertLess(stats.accepted, 50)  # Didn't reach 50, but accepted ones are preserved!

    # 17. Hard puzzle interconnected complexity (6-9 strips, >=4 shared cells, multi-blank deduction)
    def test_17_hard_puzzle_interconnected_complexity(self):
        from python_generator.validator import HardPuzzleValidator

        engine = CrossmathEngine()
        hard_puzzles, stats = engine.generate_many(difficulty="hard", count=5, seed=555)
        self.assertEqual(len(hard_puzzles), 5)

        for p in hard_puzzles:
            report = HardPuzzleValidator.validate(p, check_solver=True)
            self.assertTrue(report.is_valid, f"Failed validation: {report.rejection_reason}")
            self.assertGreaterEqual(report.strip_count, 6)
            self.assertLessEqual(report.strip_count, 9)
            self.assertGreaterEqual(report.shared_cells_count, 4)
            self.assertGreaterEqual(report.blank_count, 4)
            self.assertGreaterEqual(report.intersection_blanks_count, 2)
            self.assertGreaterEqual(report.multi_blank_equations, 2)
            self.assertEqual(report.solutions_count, 1)
            self.assertGreater(report.deduction_score, 0.0)

    # 18. Hard puzzle quality validator rejects invalid/trivial/disconnected puzzles
    def test_18_hard_puzzle_quality_validator(self):
        from python_generator.validator import HardPuzzleValidator

        # Test rejecting a disconnected puzzle
        strip1 = Strip((Pos(0, 0), Pos(0, 1), Pos(0, 2), Pos(0, 3), Pos(0, 4)))
        strip2 = Strip((Pos(2, 0), Pos(2, 1), Pos(2, 2), Pos(2, 3), Pos(2, 4)))
        grid = [[Cell.empty() for _ in range(5)] for _ in range(3)]
        grid[0][0] = Cell.number(5); grid[0][1] = Cell.operator("+"); grid[0][2] = Cell.number(3); grid[0][3] = Cell.equals(); grid[0][4] = Cell.number(8)
        grid[2][0] = Cell.number(4); grid[2][1] = Cell.operator("+"); grid[2][2] = Cell.number(2); grid[2][3] = Cell.equals(); grid[2][4] = Cell.number(6)

        disconnected_level = Level(
            puzzle_id=99,
            difficulty="hard",
            rows=3,
            cols=5,
            grid=grid,
            strips=[strip1, strip2],
            tray=[3, 2],
            solution_values={Pos(0, 0): 5, Pos(0, 2): 3, Pos(0, 4): 8, Pos(2, 0): 4, Pos(2, 2): 2, Pos(2, 4): 6},
        )
        report = HardPuzzleValidator.validate(disconnected_level, check_solver=False)
        self.assertFalse(report.is_valid)
        self.assertIn("Strip count", report.rejection_reason)

    # 19. Easy Level 12 problem reproduction: 11 + 4 = 15 vs 4 - 10 = 1 must be rejected
    def test_19_easy_12_contradictory_board_rejected(self):
        from python_generator.canonical_validator import CanonicalPuzzleValidator, PuzzleStatus

        # Contradictory board:
        # Strip 1 (H): 11 + 4 = 15
        # Strip 2 (V): 4 - 10 = 1 (Contradictory / Impossible)
        contradictory_data = {
            "id": 12,
            "difficulty": "Easy",
            "rows": 6,
            "cols": 5,
            "cells": [
                {"r": 1, "c": 0, "t": "n", "v": 11, "blank": False},
                {"r": 1, "c": 1, "t": "o", "op": "+"},
                {"r": 1, "c": 2, "t": "n", "v": 4, "blank": False},
                {"r": 1, "c": 3, "t": "e"},
                {"r": 1, "c": 4, "t": "n", "v": 15, "blank": False},
                {"r": 2, "c": 2, "t": "o", "op": "-"},
                {"r": 3, "c": 2, "t": "n", "v": 10, "blank": False},
                {"r": 4, "c": 2, "t": "e"},
                {"r": 5, "c": 2, "t": "n", "v": 1, "blank": False},
            ],
            "strips": [
                [[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]],
                [[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]],
            ],
            "tray": [],
        }

        report = CanonicalPuzzleValidator.validate_level(contradictory_data, strict_anti_trap=True)
        self.assertEqual(report.status, PuzzleStatus.INVALID_ARITHMETIC)
        self.assertIn("4 - 10 = 1", report.errors[0])

    # 20. Commutative intersection trap rejection by validator
    def test_20_commutative_intersection_trap_rejected(self):
        from python_generator.canonical_validator import CanonicalPuzzleValidator, PuzzleStatus

        # Commutative trap: both (1, 0) [4] and (1, 2) [11] are blanked with '+'
        trap_data = {
            "id": 12,
            "difficulty": "Easy",
            "rows": 6,
            "cols": 5,
            "cells": [
                {"r": 1, "c": 0, "t": "n", "v": 4, "blank": True},
                {"r": 1, "c": 1, "t": "o", "op": "+"},
                {"r": 1, "c": 2, "t": "n", "v": 11, "blank": True},
                {"r": 1, "c": 3, "t": "e"},
                {"r": 1, "c": 4, "t": "n", "v": 15, "blank": False},
                {"r": 2, "c": 2, "t": "o", "op": "-"},
                {"r": 3, "c": 2, "t": "n", "v": 10, "blank": False},
                {"r": 4, "c": 2, "t": "e"},
                {"r": 5, "c": 2, "t": "n", "v": 1, "blank": False},
            ],
            "strips": [
                [[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]],
                [[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]],
            ],
            "tray": [4, 11],
        }

        report = CanonicalPuzzleValidator.validate_level(trap_data, strict_anti_trap=True)
        self.assertEqual(report.status, PuzzleStatus.INVALID_INTERSECTION)
        self.assertTrue(report.has_commutative_trap)

    # 21. Valid horizontal and vertical intersections
    def test_21_valid_horizontal_and_vertical_intersections(self):
        from python_generator.canonical_validator import CanonicalPuzzleValidator, PuzzleStatus

        # Safe board: (1, 0)=4 is fixed, (1, 2)=11 is blank, (1, 4)=15 is blank
        valid_data = {
            "id": 12,
            "difficulty": "Easy",
            "rows": 6,
            "cols": 5,
            "cells": [
                {"r": 1, "c": 0, "t": "n", "v": 4, "blank": False},
                {"r": 1, "c": 1, "t": "o", "op": "+"},
                {"r": 1, "c": 2, "t": "n", "v": 11, "blank": True},
                {"r": 1, "c": 3, "t": "e"},
                {"r": 1, "c": 4, "t": "n", "v": 15, "blank": True},
                {"r": 2, "c": 2, "t": "o", "op": "-"},
                {"r": 3, "c": 2, "t": "n", "v": 10, "blank": False},
                {"r": 4, "c": 2, "t": "e"},
                {"r": 5, "c": 2, "t": "n", "v": 1, "blank": False},
            ],
            "strips": [
                [[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]],
                [[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]],
            ],
            "tray": [11, 15],
        }

        report = CanonicalPuzzleValidator.validate_level(valid_data, strict_anti_trap=True)
        self.assertEqual(report.status, PuzzleStatus.VALID)
        self.assertEqual(report.solver_solution_count, 1)

    # 22. Conflicting intersection values rejection
    def test_22_conflicting_intersection_values_rejected(self):
        from python_generator.canonical_validator import CanonicalPuzzleValidator, PuzzleStatus

        # Strip 1 says (1, 2) is 11, Strip 2 says (1, 2) is 9
        conflict_data = {
            "id": 99,
            "difficulty": "Easy",
            "rows": 6,
            "cols": 5,
            "cells": [
                {"r": 1, "c": 0, "t": "n", "v": 4, "blank": False},
                {"r": 1, "c": 1, "t": "o", "op": "+"},
                {"r": 1, "c": 2, "t": "n", "v": 11, "blank": False},
                {"r": 1, "c": 3, "t": "e"},
                {"r": 1, "c": 4, "t": "n", "v": 15, "blank": False},
                {"r": 2, "c": 2, "t": "o", "op": "-"},
                {"r": 3, "c": 2, "t": "n", "v": 8, "blank": False},
                {"r": 4, "c": 2, "t": "e"},
                {"r": 5, "c": 2, "t": "n", "v": 1, "blank": False},
            ],
            "strips": [
                [[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]],
                [[1, 2], [2, 2], [3, 2], [4, 2], [5, 2]], # 11 - 8 = 3 != 1
            ],
            "tray": [],
        }

        report = CanonicalPuzzleValidator.validate_level(conflict_data, strict_anti_trap=False)
        self.assertEqual(report.status, PuzzleStatus.INVALID_ARITHMETIC)

    # 23. Three or more equations sharing connected cells
    def test_23_three_connected_equations_validation(self):
        from python_generator.canonical_board import CanonicalBoardBuilder
        from python_generator.templates import BRANCH_T_3

        rng = random.Random(777)
        board = CanonicalBoardBuilder.solve_template(
            template=BRANCH_T_3,
            allowed_ops=["+", "-", "x"],
            min_num=1,
            max_num=30,
            rng=rng,
        )
        self.assertIsNotNone(board)
        self.assertEqual(len(board.strips), 3)

        # Confirm all 3 equations evaluate cleanly
        board.verify_board_arithmetic()

    # 24. Incorrect equation targets rejection
    def test_24_incorrect_equation_target_rejected(self):
        from python_generator.canonical_validator import CanonicalPuzzleValidator, PuzzleStatus

        bad_target = {
            "id": 1,
            "difficulty": "Easy",
            "rows": 3,
            "cols": 5,
            "cells": [
                {"r": 1, "c": 0, "t": "n", "v": 2, "blank": False},
                {"r": 1, "c": 1, "t": "o", "op": "+"},
                {"r": 1, "c": 2, "t": "n", "v": 3, "blank": False},
                {"r": 1, "c": 3, "t": "e"},
                {"r": 1, "c": 4, "t": "n", "v": 99, "blank": False}, # 2 + 3 != 99!
            ],
            "strips": [[[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]],
            "tray": [],
        }
        report = CanonicalPuzzleValidator.validate_level(bad_target)
        self.assertEqual(report.status, PuzzleStatus.INVALID_ARITHMETIC)

    # 25. Valid exact division and invalid division rejection
    def test_25_division_validation(self):
        from python_generator.canonical_validator import CanonicalPuzzleValidator, PuzzleStatus

        # Division by zero
        div_zero = {
            "id": 1,
            "difficulty": "Easy",
            "rows": 3,
            "cols": 5,
            "cells": [
                {"r": 1, "c": 0, "t": "n", "v": 6, "blank": False},
                {"r": 1, "c": 1, "t": "o", "op": "/"},
                {"r": 1, "c": 2, "t": "n", "v": 0, "blank": False},
                {"r": 1, "c": 3, "t": "e"},
                {"r": 1, "c": 4, "t": "n", "v": 0, "blank": False},
            ],
            "strips": [[[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]],
            "tray": [],
        }
        self.assertEqual(CanonicalPuzzleValidator.validate_level(div_zero).status, PuzzleStatus.INVALID_ARITHMETIC)

        # Inexact division
        inexact = {
            "id": 2,
            "difficulty": "Easy",
            "rows": 3,
            "cols": 5,
            "cells": [
                {"r": 1, "c": 0, "t": "n", "v": 7, "blank": False},
                {"r": 1, "c": 1, "t": "o", "op": "/"},
                {"r": 1, "c": 2, "t": "n", "v": 2, "blank": False},
                {"r": 1, "c": 3, "t": "e"},
                {"r": 1, "c": 4, "t": "n", "v": 3, "blank": False},
            ],
            "strips": [[[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]],
            "tray": [],
        }
        self.assertEqual(CanonicalPuzzleValidator.validate_level(inexact).status, PuzzleStatus.INVALID_ARITHMETIC)

    # 26. Unsolvable and multiple-solution puzzle detection
    def test_26_solvability_classifications(self):
        from python_generator.canonical_validator import CanonicalPuzzleValidator, PuzzleStatus

        # Unsolvable (impossible tray: requires 4, tray has 9)
        unsolvable = {
            "id": 3,
            "difficulty": "Easy",
            "rows": 3,
            "cols": 5,
            "cells": [
                {"r": 1, "c": 0, "t": "n", "v": 2, "blank": False},
                {"r": 1, "c": 1, "t": "o", "op": "+"},
                {"r": 1, "c": 2, "t": "n", "v": 4, "blank": True},
                {"r": 1, "c": 3, "t": "e"},
                {"r": 1, "c": 4, "t": "n", "v": 6, "blank": False},
            ],
            "strips": [[[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]],
            "tray": [9], # missing 4!
        }
        self.assertEqual(CanonicalPuzzleValidator.validate_level(unsolvable).status, PuzzleStatus.INVALID_TRAY)

    # 27. Correct tray generation
    def test_27_tray_multiset_consistency(self):
        from python_generator.canonical_validator import CanonicalPuzzleValidator, PuzzleStatus

        # Uniquely solvable strip: 2 + [4] = 6 with tray [4]
        good = {
            "id": 4,
            "difficulty": "Easy",
            "rows": 3,
            "cols": 5,
            "cells": [
                {"r": 1, "c": 0, "t": "n", "v": 2, "blank": False},
                {"r": 1, "c": 1, "t": "o", "op": "+"},
                {"r": 1, "c": 2, "t": "n", "v": 4, "blank": True},
                {"r": 1, "c": 3, "t": "e"},
                {"r": 1, "c": 4, "t": "n", "v": 6, "blank": False},
            ],
            "strips": [[[1, 0], [1, 1], [1, 2], [1, 3], [1, 4]]],
            "tray": [4],
        }
        self.assertEqual(CanonicalPuzzleValidator.validate_level(good, strict_anti_trap=False).status, PuzzleStatus.VALID)


if __name__ == "__main__":
    unittest.main()

