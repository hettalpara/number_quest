#!/usr/bin/env python3
"""SumBuddy Validated Crossmath Puzzle Generator - Main Entry Point.

Run directly via:
    python generate_puzzles.py --count 20 --difficulty medium
    python generate_puzzles.py --count 20 --difficulty hard --seed 42
"""
import sys
from pathlib import Path

# Ensure local package import works
sys.path.insert(0, str(Path(__file__).parent))

from python_generator.cli import main

if __name__ == "__main__":
    main()
