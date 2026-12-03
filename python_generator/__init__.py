"""SumBuddy Validated Crossmath Puzzle Generator.

A modular, robust, and extensible Python engine for generating verified,
uniquely solvable arithmetic crossword puzzles compatible with Flutter SumBuddy.
"""

from .models import Pos, Cell, CellType, Strip, GridTemplate, Level
from .arithmetic import normalize_operator, compute_target, eval_strip, evaluate_left_to_right
from .templates import TEMPLATES_BY_DIFFICULTY, GridTemplate
from .solver import PuzzleSolver
from .duplicate_detector import PuzzleRegistry, compute_symmetry_variants, get_topology_signature
from .generator import CrossmathEngine, DifficultyConfig, DEFAULT_CONFIGS, GenerationStats
from .exporter import export_collection_json, export_individual_levels

from .canonical_board import CanonicalSolutionBoard, CanonicalBoardBuilder
from .canonical_validator import CanonicalPuzzleValidator, ValidationReport, PuzzleStatus

__all__ = [
    "Pos",
    "Cell",
    "CellType",
    "Strip",
    "GridTemplate",
    "Level",
    "normalize_operator",
    "compute_target",
    "eval_strip",
    "evaluate_left_to_right",
    "TEMPLATES_BY_DIFFICULTY",
    "PuzzleSolver",
    "PuzzleRegistry",
    "compute_symmetry_variants",
    "get_topology_signature",
    "CrossmathEngine",
    "DifficultyConfig",
    "DEFAULT_CONFIGS",
    "GenerationStats",
    "export_collection_json",
    "export_individual_levels",
    "CanonicalSolutionBoard",
    "CanonicalBoardBuilder",
    "CanonicalPuzzleValidator",
    "ValidationReport",
    "PuzzleStatus",
]
