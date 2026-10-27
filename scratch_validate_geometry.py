from python_generator.models import Pos, Strip, GridTemplate
from python_generator.templates import _make_strip

def validate_template(t: GridTemplate):
    errors = []
    # 1. Bounds
    for s_idx, s in enumerate(t.strips):
        if not (s.is_horizontal or s.is_vertical):
            errors.append(f"{t.name} strip {s_idx} is neither horizontal nor vertical: {s.cells}")
        for p in s.cells:
            if p.r < 0 or p.r >= t.rows or p.c < 0 or p.c >= t.cols:
                errors.append(f"{t.name} strip {s_idx} cell {p} out of bounds ({t.rows}x{t.cols})")
    
    # 2. Intersections must only be at number positions
    for i, s1 in enumerate(t.strips):
        for j, s2 in enumerate(t.strips):
            if i < j:
                s1_set = set(s1.cells)
                s2_set = set(s2.cells)
                overlap = s1_set.intersection(s2_set)
                for p in overlap:
                    # must be number position in both
                    p_is_num1 = p in s1.number_positions
                    p_is_num2 = p in s2.number_positions
                    if not (p_is_num1 and p_is_num2):
                        errors.append(f"{t.name} strips {i} & {j} illegal intersection at non-number cell {p}")
                        
    # 3. Connectedness
    adj = {i: set() for i in range(len(t.strips))}
    for i, s1 in enumerate(t.strips):
        s1_nums = set(s1.number_positions)
        for j in range(i + 1, len(t.strips)):
            s2 = t.strips[j]
            if s1_nums.intersection(s2.number_positions):
                adj[i].add(j)
                adj[j].add(i)
    visited = set()
    queue = [0]
    while queue:
        curr = queue.pop()
        if curr not in visited:
            visited.add(curr)
            queue.extend(adj[curr] - visited)
    if len(visited) != len(t.strips):
        errors.append(f"{t.name} is not connected! Visited {len(visited)} / {len(t.strips)} strips")
        
    return errors

print("Validator function defined")
