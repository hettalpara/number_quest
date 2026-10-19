"""Domain models for SumBuddy Crossmath arithmetic puzzle generator.

Represents positions, cells, equation strips, grid templates, and playable levels.
Compatible with Flutter SumBuddy's Level and LevelParser representations.
"""
from __future__ import annotations
from dataclasses import dataclass, field
from typing import List, Optional, Dict, Any, Tuple, Set


@dataclass(frozen=True)
class Pos:
    """Integer 2D grid coordinate (row, col)."""
    r: int
    c: int

    def __iter__(self):
        yield self.r
        yield self.c

    def to_list(self) -> List[int]:
        return [self.r, self.c]

    def __repr__(self) -> str:
        return f"Pos({self.r}, {self.c})"


class CellType:
    EMPTY = "empty"
    NUMBER = "n"
    OP = "o"
    EQUALS = "e"


@dataclass
class Cell:
    """Represents a single cell on the puzzle board."""
    cell_type: str = CellType.EMPTY
    value: Optional[int] = None
    is_blank: bool = False
    op: Optional[str] = None

    @classmethod
    def empty(cls) -> Cell:
        return cls(cell_type=CellType.EMPTY)

    @classmethod
    def number(cls, value: int, is_blank: bool = False) -> Cell:
        return cls(cell_type=CellType.NUMBER, value=value, is_blank=is_blank)

    @classmethod
    def operator(cls, op: str) -> Cell:
        return cls(cell_type=CellType.OP, op=op)

    @classmethod
    def equals(cls) -> Cell:
        return cls(cell_type=CellType.EQUALS)

    @property
    def is_empty(self) -> bool:
        return self.cell_type == CellType.EMPTY

    @property
    def shown(self) -> Optional[int]:
        """Value visible to the player during solving (None if blank)."""
        return None if self.is_blank else self.value

    def copy(self) -> Cell:
        return Cell(
            cell_type=self.cell_type,
            value=self.value,
            is_blank=self.is_blank,
            op=self.op,
        )


@dataclass(frozen=True)
class Strip:
    """An equation strip of exactly 5 ordered cell positions: [a, op, b, =, c]."""
    cells: Tuple[Pos, Pos, Pos, Pos, Pos]

    def __post_init__(self):
        if len(self.cells) != 5:
            raise ValueError(f"Strip must have exactly 5 cells, got {len(self.cells)}")

    @property
    def a_pos(self) -> Pos:
        return self.cells[0]

    @property
    def op_pos(self) -> Pos:
        return self.cells[1]

    @property
    def b_pos(self) -> Pos:
        return self.cells[2]

    @property
    def eq_pos(self) -> Pos:
        return self.cells[3]

    @property
    def c_pos(self) -> Pos:
        return self.cells[4]

    @property
    def number_positions(self) -> List[Pos]:
        return [self.cells[0], self.cells[2], self.cells[4]]

    @property
    def is_horizontal(self) -> bool:
        return all(p.r == self.cells[0].r for p in self.cells)

    @property
    def is_vertical(self) -> bool:
        return all(p.c == self.cells[0].c for p in self.cells)

    def shares_cell_with(self, other: Strip) -> bool:
        other_set = set(other.cells)
        return any(p in other_set for p in self.cells)


@dataclass(frozen=True)
class GridTemplate:
    """A geometric crossword grid layout defining dimensions and equation strips."""
    name: str
    rows: int
    cols: int
    strips: Tuple[Strip, ...]

    @property
    def number_positions(self) -> List[Pos]:
        seen: Set[Pos] = set()
        result: List[Pos] = []
        for s in self.strips:
            for p in s.number_positions:
                if p not in seen:
                    seen.add(p)
                    result.append(p)
        return result

    @property
    def intersection_positions(self) -> List[Pos]:
        counts: Dict[Pos, int] = {}
        for s in self.strips:
            for p in s.number_positions:
                counts[p] = counts.get(p, 0) + 1
        return [p for p, count in counts.items() if count > 1]


class Level:
    """Represents a playable crossword puzzle level matching SumBuddy's domain model."""

    def __init__(
        self,
        puzzle_id: int,
        difficulty: str,
        rows: int,
        cols: int,
        grid: List[List[Cell]],
        strips: List[Strip],
        tray: List[int],
        solution_values: Optional[Dict[Pos, int]] = None,
    ):
        self.id = puzzle_id
        self.difficulty = difficulty
        self.rows = rows
        self.cols = cols
        self.grid = grid
        self.strips = strips
        self.tray = list(tray)
        self.solution_values = solution_values or {}

    def cell_at(self, pos: Pos) -> Optional[Cell]:
        if 0 <= pos.r < self.rows and 0 <= pos.c < self.cols:
            return self.grid[pos.r][pos.c]
        return None

    @property
    def blank_positions(self) -> List[Pos]:
        blanks: List[Pos] = []
        for r in range(self.rows):
            for c in range(self.cols):
                if self.grid[r][c].is_blank:
                    blanks.append(Pos(r, c))
        return blanks

    @property
    def blank_count(self) -> int:
        return len(self.blank_positions)

    def clone(self) -> Level:
        new_grid = [
            [cell.copy() for cell in row]
            for row in self.grid
        ]
        return Level(
            puzzle_id=self.id,
            difficulty=self.difficulty,
            rows=self.rows,
            cols=self.cols,
            grid=new_grid,
            strips=list(self.strips),
            tray=list(self.tray),
            solution_values=dict(self.solution_values),
        )

    @property
    def canonical_key(self) -> str:
        """Normalized string matching Flutter Level.canonicalKey for exact duplicate detection."""
        cell_entries = []
        for r in range(self.rows):
            for c in range(self.cols):
                cell = self.grid[r][c]
                if cell.cell_type != CellType.EMPTY:
                    cell_entries.append(
                        f"{r},{c}:{cell.cell_type}:{cell.op}:{cell.value}:{cell.is_blank}"
                    )
        strip_entries = sorted(
            "->".join(f"{p.r},{p.c}" for p in s.cells)
            for s in self.strips
        )
        sorted_tray = sorted(self.tray)
        return (
            f"{self.rows}x{self.cols}|"
            f"{';'.join(cell_entries)}|"
            f"{';'.join(strip_entries)}|"
            f"{','.join(map(str, sorted_tray))}"
        )

    def to_dict(self, schema_version: int = 1) -> Dict[str, Any]:
        """Serializes the Level into the exact JSON map expected by Flutter's LevelParser."""
        cells_json = []
        for r in range(self.rows):
            for c in range(self.cols):
                cell = self.grid[r][c]
                if cell.cell_type == CellType.EMPTY:
                    continue
                if cell.cell_type == CellType.NUMBER:
                    cells_json.append({
                        "r": r,
                        "c": c,
                        "t": "n",
                        "v": cell.value,
                        "blank": cell.is_blank,
                    })
                elif cell.cell_type == CellType.OP:
                    cells_json.append({
                        "r": r,
                        "c": c,
                        "t": "o",
                        "op": cell.op,
                    })
                elif cell.cell_type == CellType.EQUALS:
                    cells_json.append({
                        "r": r,
                        "c": c,
                        "t": "e",
                    })

        strips_json = [
            [[p.r, p.c] for p in s.cells]
            for s in self.strips
        ]

        return {
            "schemaVersion": schema_version,
            "id": self.id,
            "difficulty": self.difficulty.capitalize(),
            "rows": self.rows,
            "cols": self.cols,
            "cells": cells_json,
            "strips": strips_json,
            "tray": list(self.tray),
        }
