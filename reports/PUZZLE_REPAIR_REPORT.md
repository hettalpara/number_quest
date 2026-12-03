# SumBuddy — Puzzle Repair & Regeneration Report

## Executive Summary

- **Total Puzzles Examined**: 550
- **Puzzles Already Valid**: 301
- **Puzzles Repaired / Regenerated**: 249
- **Original Assets Backup Location**: `assets/levels_backup/`

## Root Cause & Repair Methodology

### 1. Root Cause Analysis
- **Commutative Intersection Trap**: In puzzles sharing a cell between horizontal and vertical equations (such as Easy Level 12), the original generator allowed both operands of a commutative operation (`+` or `*`) to be blanked simultaneously.
- **Player Contradiction**: When a player placed tiles into commutative blanks, swapping the operands produced a mathematically true horizontal equation (e.g., `11 + 4 = 15`) while forcing the intersecting vertical equation into an impossible contradiction (e.g., `4 - 10 = 1`).
- **Lack of Canonical Board Enforcement**: The original generator lacked a single canonical solution board model where shared cells are globally verified and blank selection is constrained against commutative trap configurations.

### 2. Repair Architecture
1. **Preserved Backups**: Full copies of all original puzzle assets stored in `assets/levels_backup/`.
2. **Canonical Solution Board**: Generated single-matrix canonical ground truth boards where each cell coordinate has exactly one integer value.
3. **Anti-Trap Blank Selection**: Enforced that commutative operands sharing an intersection are never simultaneously blanked without anchoring clues.
4. **Target Recalculation**: All targets derived strictly from canonical board values.
5. **Strict Uniqueness Verification**: Every puzzle independently solved and confirmed to have strictly 1 solution.

## Repaired Levels Log (Sample)

| Puzzle ID | Tier | File | Action Taken | Original Issue |
| :--- | :--- | :--- | :--- | :--- |
| 12 | Easy | `level_012.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (1, 0) (v=4) and (1, 2) (v=11) are blank with operator '+' |
| 15 | Easy | `level_015.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (0, 0) (v=5) and (2, 0) (v=2) are blank with operator '+' |
| 17 | Easy | `level_017.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (2, 0) (v=16) and (2, 2) (v=1) are blank with operator '+' |
| 19 | Easy | `level_019.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (0, 2) (v=7) and (2, 2) (v=12) are blank with operator '+' |
| 21 | Easy | `level_021.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (0, 0) (v=14) and (0, 2) (v=1) are blank with operator '+' |
| 23 | Easy | `level_023.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (0, 0) (v=8) and (0, 2) (v=2) are blank with operator '+' |
| 24 | Easy | `level_024.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (0, 0) (v=14) and (0, 2) (v=2) are blank with operator '+' |
| 25 | Easy | `level_025.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (0, 0) (v=6) and (2, 0) (v=4) are blank with operator '+' |
| 26 | Easy | `level_026.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (2, 0) (v=5) and (2, 2) (v=7) are blank with operator '+' |
| 31 | Easy | `level_031.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (2, 0) (v=6) and (2, 2) (v=4) are blank with operator '+' |
| 33 | Easy | `level_033.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (0, 0) (v=1) and (0, 2) (v=18) are blank with operator '+' |
| 38 | Easy | `level_038.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (0, 2) (v=8) and (2, 2) (v=11) are blank with operator '+' |
| 39 | Easy | `level_039.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (2, 4) (v=10) and (4, 4) (v=4) are blank with operator '+' |
| 40 | Easy | `level_040.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (1, 2) (v=4) and (3, 2) (v=7) are blank with operator '+' |
| 48 | Easy | `level_048.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (1, 0) (v=11) and (1, 2) (v=3) are blank with operator '+' |
| 49 | Easy | `level_049.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (0, 2) (v=1) and (2, 2) (v=2) are blank with operator '+' |
| 50 | Easy | `level_050.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (0, 2) (v=3) and (2, 2) (v=4) are blank with operator '+' |
| 60 | Easy | `level_060.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (2, 4) (v=10) and (4, 4) (v=9) are blank with operator '+' |
| 61 | Easy | `level_061.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (2, 0) (v=10) and (2, 2) (v=1) are blank with operator '+' |
| 63 | Easy | `level_063.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (0, 0) (v=1) and (0, 2) (v=10) are blank with operator '+' |
| 66 | Easy | `level_066.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 2: both operands (4, 0) (v=1) and (4, 2) (v=14) are blank with operator '+' |
| 71 | Easy | `level_071.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 2: both operands (0, 4) (v=1) and (2, 4) (v=17) are blank with operator '+' |
| 72 | Easy | `level_072.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (2, 0) (v=2) and (2, 2) (v=10) are blank with operator '+' |
| 74 | Easy | `level_074.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (0, 2) (v=8) and (2, 2) (v=3) are blank with operator '+' |
| 76 | Easy | `level_076.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (0, 2) (v=3) and (2, 2) (v=6) are blank with operator '+' |
| 79 | Easy | `level_079.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (1, 0) (v=8) and (1, 2) (v=3) are blank with operator '+' |
| 80 | Easy | `level_080.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (0, 0) (v=9) and (0, 2) (v=4) are blank with operator '+' |
| 84 | Easy | `level_084.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (2, 0) (v=8) and (2, 2) (v=1) are blank with operator '+' |
| 88 | Easy | `level_088.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (0, 0) (v=4) and (2, 0) (v=3) are blank with operator '+' |
| 89 | Easy | `level_089.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (0, 0) (v=4) and (0, 2) (v=15) are blank with operator '+' |
| 93 | Easy | `level_093.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (0, 0) (v=1) and (2, 0) (v=9) are blank with operator '+' |
| 95 | Easy | `level_095.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (1, 2) (v=7) and (3, 2) (v=5) are blank with operator '+' |
| 97 | Easy | `level_097.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (0, 2) (v=4) and (2, 2) (v=8) are blank with operator '+' |
| 99 | Easy | `level_099.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (1, 0) (v=18) and (1, 2) (v=1) are blank with operator '+' |
| 100 | Easy | `level_100.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (0, 0) (v=4) and (2, 0) (v=15) are blank with operator '+' |
| 101 | Easy | `level_101.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (1, 2) (v=3) and (3, 2) (v=16) are blank with operator '+' |
| 111 | Easy | `level_111.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (2, 0) (v=11) and (2, 2) (v=2) are blank with operator '+' |
| 113 | Easy | `level_113.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (2, 0) (v=12) and (2, 2) (v=2) are blank with operator '+' |
| 114 | Easy | `level_114.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (2, 4) (v=4) and (4, 4) (v=16) are blank with operator '+' |
| 115 | Easy | `level_115.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (2, 0) (v=1) and (2, 2) (v=5) are blank with operator '+'; Commutative intersection trap in strip 2: both operands (2, 2) (v=5) and (4, 2) (v=3) are blank with operator '+' |
| 120 | Easy | `level_120.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (2, 0) (v=2) and (2, 2) (v=7) are blank with operator '+' |
| 122 | Easy | `level_122.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (2, 0) (v=2) and (2, 2) (v=18) are blank with operator '+' |
| 131 | Easy | `level_131.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (1, 2) (v=2) and (3, 2) (v=4) are blank with operator '+' |
| 135 | Easy | `level_135.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (0, 0) (v=3) and (0, 2) (v=7) are blank with operator '+' |
| 139 | Easy | `level_139.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (1, 2) (v=5) and (3, 2) (v=4) are blank with operator '+' |
| 142 | Easy | `level_142.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 0: both operands (0, 0) (v=5) and (0, 2) (v=1) are blank with operator '+' |
| 143 | Easy | `level_143.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (0, 2) (v=6) and (2, 2) (v=13) are blank with operator '+' |
| 150 | Easy | `level_150.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (1, 2) (v=1) and (3, 2) (v=4) are blank with operator '+' |
| 153 | Easy | `level_153.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (0, 2) (v=1) and (2, 2) (v=4) are blank with operator '+' |
| 155 | Easy | `level_155.json` | Repaired blanks (eliminated commutative trap, preserved canonical arithmetic) | Commutative intersection trap in strip 1: both operands (1, 2) (v=2) and (3, 2) (v=18) are blank with operator '+' |
| ... | ... | ... | ... | *(199 additional repaired levels)* |
