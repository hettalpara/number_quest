import random
import time
from typing import Dict, List, Optional, Tuple
from python_generator.models import Pos, Strip, GridTemplate
from python_generator.arithmetic import eval_strip, compute_target
from python_generator.templates import _make_strip

CLASSIC_3X3 = GridTemplate(
    name="classic_3x3",
    rows=5,
    cols=5,
    strips=(
        _make_strip([[0, 0], [0, 1], [0, 2], [0, 3], [0, 4]]),
        _make_strip([[2, 0], [2, 1], [2, 2], [2, 3], [2, 4]]),
        _make_strip([[4, 0], [4, 1], [4, 2], [4, 3], [4, 4]]),
        _make_strip([[0, 0], [1, 0], [2, 0], [3, 0], [4, 0]]),
        _make_strip([[0, 2], [1, 2], [2, 2], [3, 2], [4, 2]]),
        _make_strip([[0, 4], [1, 4], [2, 4], [3, 4], [4, 4]]),
    ),
)

def solve_template_fast(template: GridTemplate, rng: random.Random, min_val=1, max_val=40, max_attempts=500):
    strips = list(template.strips)
    ops = ["+", "-", "x", "/"]
    
    number_values: Dict[Pos, int] = {}
    op_values: Dict[Strip, str] = {}
    attempts = 0

    def find_candidates(strip: Strip):
        a = number_values.get(strip.a_pos)
        b = number_values.get(strip.b_pos)
        c = number_values.get(strip.c_pos)
        
        cand = []
        shuffled_ops = list(ops)
        rng.shuffle(shuffled_ops)
        
        for op in shuffled_ops:
            if a is not None and b is not None and c is not None:
                if eval_strip(a, op, b, c):
                    cand.append((a, op, b, c))
            elif a is not None and b is not None:
                c_val = compute_target(a, op, b)
                if c_val is not None and min_val <= c_val <= max_val:
                    cand.append((a, op, b, c_val))
            elif a is not None and c is not None:
                # solve for b
                if op == "+":
                    b_val = c - a
                    if min_val <= b_val <= max_val: cand.append((a, op, b_val, c))
                elif op == "-":
                    b_val = a - c
                    if min_val <= b_val <= max_val: cand.append((a, op, b_val, c))
                elif op == "x":
                    if c % a == 0:
                        b_val = c // a
                        if min_val <= b_val <= max_val: cand.append((a, op, b_val, c))
                elif op == "/":
                    if a % c == 0:
                        b_val = a // c
                        if min_val <= b_val <= max_val: cand.append((a, op, b_val, c))
            elif b is not None and c is not None:
                # solve for a
                if op == "+":
                    a_val = c - b
                    if min_val <= a_val <= max_val: cand.append((a_val, op, b, c))
                elif op == "-":
                    a_val = c + b
                    if min_val <= a_val <= max_val: cand.append((a_val, op, b, c))
                elif op == "x":
                    if c % b == 0:
                        a_val = c // b
                        if min_val <= a_val <= max_val: cand.append((a_val, op, b, c))
                elif op == "/":
                    a_val = c * b
                    if min_val <= a_val <= max_val: cand.append((a_val, op, b, c))
            elif a is not None:
                # sample b
                sample_b = list(range(min_val, min(max_val + 1, 25)))
                rng.shuffle(sample_b)
                for b_val in sample_b[:8]:
                    c_val = compute_target(a, op, b_val)
                    if c_val is not None and min_val <= c_val <= max_val:
                        cand.append((a, op, b_val, c_val))
            elif b is not None:
                sample_a = list(range(min_val, min(max_val + 1, 25)))
                rng.shuffle(sample_a)
                for a_val in sample_a[:8]:
                    c_val = compute_target(a_val, op, b)
                    if c_val is not None and min_val <= c_val <= max_val:
                        cand.append((a_val, op, b, c_val))
            else:
                # completely free strip
                sample_a = list(range(min_val, 20))
                rng.shuffle(sample_a)
                for a_val in sample_a[:5]:
                    sample_b = list(range(min_val, 20))
                    rng.shuffle(sample_b)
                    for b_val in sample_b[:5]:
                        c_val = compute_target(a_val, op, b_val)
                        if c_val is not None and min_val <= c_val <= max_val:
                            cand.append((a_val, op, b_val, c_val))
                            if len(cand) >= 10:
                                break
                    if len(cand) >= 10:
                        break
        rng.shuffle(cand)
        return cand

    def backtrack(strip_idx: int) -> bool:
        nonlocal attempts
        attempts += 1
        if attempts > max_attempts:
            return False
            
        if strip_idx >= len(strips):
            return True
            
        strip = strips[strip_idx]
        assigned_a = number_values.get(strip.a_pos)
        assigned_b = number_values.get(strip.b_pos)
        assigned_c = number_values.get(strip.c_pos)
        
        candidates = find_candidates(strip)
        for a_val, op, b_val, c_val in candidates:
            number_values[strip.a_pos] = a_val
            number_values[strip.b_pos] = b_val
            number_values[strip.c_pos] = c_val
            op_values[strip] = op
            
            if backtrack(strip_idx + 1):
                return True
                
            if assigned_a is None: number_values.pop(strip.a_pos, None)
            if assigned_b is None: number_values.pop(strip.b_pos, None)
            if assigned_c is None: number_values.pop(strip.c_pos, None)
            op_values.pop(strip, None)
            
        return False

    if backtrack(0):
        return number_values, op_values
    return None

rng = random.Random(42)
for i in range(5):
    t0 = time.time()
    res = solve_template_fast(CLASSIC_3X3, rng)
    print(f"Run {i}: success={res is not None}, time={time.time() - t0:.3f}s")
    if res:
        nums, ops = res
        for s in CLASSIC_3X3.strips:
            print(f"  {nums[s.a_pos]} {ops[s]} {nums[s.b_pos]} = {nums[s.c_pos]}")
