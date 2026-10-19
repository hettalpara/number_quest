"""Duplicate puzzle detection and symmetry normalization registry for SumBuddy.

Detects:
1. Exact duplicates via canonical level keys.
2. Equivalent puzzles under geometric symmetry (rotations, reflections).
3. Structural/topology signatures.
"""
from typing import Set, Tuple, Optional, Dict
from .models import Level, Pos, CellType


def compute_symmetry_variants(level: Level) -> Set[str]:
    """Computes canonical keys across valid 2D grid symmetries (rotations and reflections).

    For square/rectangular layouts, checks up to 8 dihedral transformations:
    - Identity, 90 deg, 180 deg, 270 deg rotations
    - Horizontal and vertical reflections
    """
    variants: Set[str] = set()
    rows, cols = level.rows, level.cols

    # Collect non-empty cells
    cells = []
    for r in range(rows):
        for c in range(cols):
            cell = level.grid[r][c]
            if cell.cell_type != CellType.EMPTY:
                cells.append((r, c, cell.cell_type, cell.op, cell.value, cell.is_blank))

    # Strip coordinates
    strips_coords = [
        [(p.r, p.c) for p in s.cells]
        for s in level.strips
    ]

    tray_part = ",".join(map(str, sorted(level.tray)))

    # Define coordinate transforms (r, c) -> (new_r, new_c, new_rows, new_cols)
    transforms = [
        ("id", lambda r, c, R, C: (r, c, R, C)),
        ("rot180", lambda r, c, R, C: (R - 1 - r, C - 1 - c, R, C)),
        ("flip_h", lambda r, c, R, C: (r, C - 1 - c, R, C)),
        ("flip_v", lambda r, c, R, C: (R - 1 - r, c, R, C)),
    ]

    # If square, also allow 90 and 270 deg rotations and diagonal flips
    if rows == cols:
        transforms.extend([
            ("rot90", lambda r, c, R, C: (c, R - 1 - r, C, R)),
            ("rot270", lambda r, c, R, C: (C - 1 - c, r, C, R)),
            ("flip_diag1", lambda r, c, R, C: (c, r, C, R)),
            ("flip_diag2", lambda r, c, R, C: (R - 1 - c, C - 1 - r, C, R)),
        ])

    for _, t_fn in transforms:
        transformed_cells = []
        new_R, new_C = rows, cols
        for r, c, t, op, v, is_blank in cells:
            nr, nc, new_R, new_C = t_fn(r, c, rows, cols)
            transformed_cells.append(f"{nr},{nc}:{t}:{op}:{v}:{is_blank}")
        transformed_cells.sort()

        transformed_strips = []
        for s in strips_coords:
            t_strip = [t_fn(r, c, rows, cols)[:2] for r, c in s]
            # Strip ordering can run in either direction if equation was reversed,
            # but in Crossmath equations flow [a, op, b, =, c]. We normalize coordinate string:
            transformed_strips.append("->".join(f"{r},{c}" for r, c in t_strip))
        transformed_strips.sort()

        sig = f"{new_R}x{new_C}|{';'.join(transformed_cells)}|{';'.join(transformed_strips)}|{tray_part}"
        variants.add(sig)

    return variants


def get_topology_signature(level: Level) -> str:
    """Computes an abstract topology signature describing strip intersections,
    independent of grid position or specific arithmetic values.
    """
    intersections = []
    for i, s1 in enumerate(level.strips):
        for j, s2 in enumerate(level.strips):
            if i < j:
                shared = set(s1.number_positions).intersection(s2.number_positions)
                if shared:
                    intersections.append(f"s{i}&s{j}:{len(shared)}")
    intersections.sort()
    return f"strips:{len(level.strips)}|blanks:{level.blank_count}|intersections:{';'.join(intersections)}"


class PuzzleRegistry:
    """Registry maintaining unique puzzles and rejecting exact or symmetric duplicates."""

    def __init__(self, check_symmetry: bool = True):
        self.check_symmetry = check_symmetry
        self.exact_keys: Set[str] = set()
        self.symmetry_keys: Set[str] = set()
        self.topologies_seen: Dict[str, int] = {}

    def check_duplicate(self, level: Level) -> Tuple[bool, Optional[str]]:
        """Checks if `level` is a duplicate of a previously accepted puzzle.

        Returns:
            Tuple[is_duplicate, reason]
            - (False, None) if genuinely unique.
            - (True, "exact") if identical canonical key.
            - (True, "symmetric") if equivalent under geometric rotation/reflection.
        """
        canonical = level.canonical_key
        if canonical in self.exact_keys:
            return True, "exact"

        if self.check_symmetry:
            variants = compute_symmetry_variants(level)
            if any(v in self.symmetry_keys for v in variants):
                return True, "symmetric"

        return False, None

    def register(self, level: Level):
        """Adds `level` to the registry."""
        canonical = level.canonical_key
        self.exact_keys.add(canonical)

        if self.check_symmetry:
            variants = compute_symmetry_variants(level)
            self.symmetry_keys.update(variants)

        topo = get_topology_signature(level)
        self.topologies_seen[topo] = self.topologies_seen.get(topo, 0) + 1

    def clear(self):
        self.exact_keys.clear(self.symmetry_keys.clear())
        self.topologies_seen.clear()

    def __len__(self) -> int:
        return len(self.exact_keys)
