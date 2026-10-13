# Number Quest

An original, production-oriented Android arithmetic-crossword puzzle game built with Flutter and Dart.

## Overview
Number Quest challenges players to solve intersecting arithmetic equation strips on a crossword-style grid using numbers from a tray.

- **Warm ivory & navy visual aesthetic** with teal primary actions and gold highlights.
- **Three difficulty tiers**: Easy (200 levels), Medium (200 levels), Hard (100 levels) — 500 unique puzzles total.
- **Strict single-operation equations**: $a \text{ op } b = c$ ($+$, $-$, $\times$, $\div$ with exact division and non-zero divisors).
- **Offline-first architecture**: Pure Dart game engine with zero presentation dependencies.

## Architecture
- `lib/core/theme/`: Visual tokens, typography, and Material 3 theme.
- `lib/domain/`: Pure Dart domain models (`Pos`, `Cell`, `Strip`, `Level`) and arithmetic rules engine (`evalStrip`, `stripState`, `isWon`).
- `lib/features/`: Screen shells (`home`, `level_selection`, `puzzle`, `victory`, `progression`, `settings`).

## Development & Testing
```bash
# Analyze project
flutter analyze

# Run all automated tests
flutter test

# Run app on connected device / desktop
flutter run
```
