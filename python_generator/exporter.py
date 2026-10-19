"""JSON export utilities for SumBuddy puzzle collections and individual levels.

Features:
- Atomic writing to disk via temporary file rename to prevent file corruption.
- Full schema compatibility with Flutter's LevelParser.
- Export as standalone collection bundle or individual level assets.
"""
from __future__ import annotations
import json
from pathlib import Path
from typing import List, Union, Dict, Any
from .models import Level

SCHEMA_VERSION = 1
GENERATOR_NAME = "sumbuddy_validated_crossmath_generator"


def export_collection_json(
    puzzles: List[Level],
    output_path: Union[str, Path],
    difficulty: str,
) -> Path:
    """Exports a collection bundle of puzzles to a single JSON file atomically."""
    path = Path(output_path)
    path.parent.mkdir(parents=True, exist_ok=True)

    payload: Dict[str, Any] = {
        "version": SCHEMA_VERSION,
        "generator": GENERATOR_NAME,
        "difficulty": difficulty.lower(),
        "count": len(puzzles),
        "puzzles": [p.to_dict(schema_version=SCHEMA_VERSION) for p in puzzles],
    }

    temp_path = path.with_suffix(path.suffix + ".tmp")
    with open(temp_path, "w", encoding="utf-8") as f:
        json.dump(payload, f, indent=2, ensure_ascii=False)
        f.write("\n")

    temp_path.replace(path)
    return path


def export_individual_levels(
    puzzles: List[Level],
    output_dir: Union[str, Path],
    start_id: int = 1,
) -> List[Path]:
    """Exports puzzles as individual level_<id>.json files matching Flutter asset structure."""
    out_dir = Path(output_dir)
    out_dir.mkdir(parents=True, exist_ok=True)

    saved_paths = []
    for idx, puzzle in enumerate(puzzles):
        level_id = start_id + idx
        puzzle.id = level_id
        padded_id = f"{level_id:03d}"
        file_path = out_dir / f"level_{padded_id}.json"

        temp_path = file_path.with_suffix(file_path.suffix + ".tmp")
        with open(temp_path, "w", encoding="utf-8") as f:
            json.dump(puzzle.to_dict(schema_version=SCHEMA_VERSION), f, indent=2, ensure_ascii=False)
            f.write("\n")

        temp_path.replace(file_path)
        saved_paths.append(file_path)

    return saved_paths
