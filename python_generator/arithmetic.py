"""Arithmetic evaluation rules for SumBuddy Crossmath puzzle generator.

Enforces strictly left-to-right evaluation, exact integer division,
nonzero divisors, and consistent operator normalization.
Matches Flutter's arithmetic_rules.dart.
"""
from typing import Optional, List, Sequence


def normalize_operator(op: str) -> Optional[str]:
    """Normalizes operator glyphs into canonical internal tokens: '+', '-', 'x', '/'.

    Returns None if operator is unrecognized. Matches Flutter's normalizeOperator.
    """
    trimmed = op.strip()
    if trimmed == "+":
        return "+"
    elif trimmed in ("-", "−"):
        return "-"
    elif trimmed in ("x", "X", "*", "×"):
        return "x"
    elif trimmed in ("/", "÷"):
        return "/"
    return None


def compute_target(a: int, op: str, b: int) -> Optional[int]:
    """Computes `a op b` using integer arithmetic.

    Returns:
        int result if valid, or None if invalid (e.g. division by zero or non-exact division).
    """
    canonical_op = normalize_operator(op)
    if canonical_op is None:
        return None

    if canonical_op == "+":
        return a + b
    elif canonical_op == "-":
        return a - b
    elif canonical_op == "x":
        return a * b
    elif canonical_op == "/":
        if b == 0:
            return None  # Division by zero prohibited
        if a % b != 0:
            return None  # Exact integer division only (no remainders)
        return a // b
    return None


def eval_strip(a: int, op: str, b: int, c: int) -> bool:
    """Evaluates whether the arithmetic equation `a op b = c` is mathematically true.

    Rules:
    - Addition (+): `a + b == c`
    - Subtraction (-): `a - b == c`
    - Multiplication (x): `a * b == c`
    - Division (/): `b != 0 and a % b == 0 and a // b == c`
    """
    target = compute_target(a, op, b)
    if target is None:
        return False
    return target == c


def evaluate_left_to_right(
    numbers: Sequence[int],
    operators: Sequence[str]
) -> Optional[int]:
    """Evaluates an expression of arbitrary length strictly left-to-right.

    Example:
        numbers = [8, 3, 2], operators = ['-', 'x']
        (8 - 3) * 2 = 5 * 2 = 10.

    Returns:
        int result, or None if invalid (division by zero, non-exact division, operator mismatch).
    """
    if len(numbers) != len(operators) + 1 or not numbers:
        return None

    result = numbers[0]
    for op, val in zip(operators, numbers[1:]):
        step = compute_target(result, op, val)
        if step is None:
            return None
        result = step
    return result
