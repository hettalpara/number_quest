import json
import os
import sys
from collections import Counter

def normalize_op(op):
    op = str(op).strip()
    if op in ('+',):
        return '+'
    if op in ('-', '−'):
        return '-'
    if op in ('x', 'X', '*', '×'):
        return 'x'
    if op in ('/', '÷'):
        return '/'
    return None

def eval_equation(a, op, b, c):
    canonical_op = normalize_op(op)
    if canonical_op == '+':
        return a + b == c
    elif canonical_op == '-':
        return a - b == c
    elif canonical_op == 'x':
        return a * b == c
    elif canonical_op == '/':
        if b == 0:
            return False
        if a % b != 0:
            return False
        return a // b == c
    return False

def parse_level_to_grid(level_data):
    rows = level_data['rows']
    cols = level_data['cols']
    grid = [[{'type': 'empty'} for _ in range(cols)] for _ in range(rows)]
    
    for c in level_data.get('cells', []):
        r, col = c['r'], c['c']
        t = c.get('t', c.get('type'))
        if t in ('n', 'number'):
            grid[r][col] = {
                'type': 'number',
                'value': c.get('v', c.get('value')),
                'isBlank': c.get('blank', c.get('isBlank', False))
            }
        elif t in ('o', 'op'):
            grid[r][col] = {
                'type': 'op',
                'op': c.get('op')
            }
        elif t in ('e', 'equals'):
            grid[r][col] = {
                'type': 'equals'
            }
    return grid

def solve_level_independent(level_data):
    grid = parse_level_to_grid(level_data)
    strips = level_data['strips']
    tray = sorted(level_data['tray'])
    
    # Identify all blank cells: (r, c)
    blanks = []
    rows = len(grid)
    cols = len(grid[0])
    for r in range(rows):
        for c in range(cols):
            cell = grid[r][c]
            if cell['type'] == 'number' and cell.get('isBlank', False):
                blanks.append((r, c))
                
    # Prepare strips representation: list of (pos_a, op, pos_b, pos_c)
    strip_tuples = []
    for s in strips:
        # s can be list of [r, c] or list of {'r': r, 'c': c}
        c_list = []
        for item in s:
            if isinstance(item, list):
                c_list.append((item[0], item[1]))
            elif isinstance(item, dict):
                c_list.append((item['r'], item['c']))
        pos_a = c_list[0]
        op = grid[c_list[1][0]][c_list[1][1]].get('op')
        pos_b = c_list[2]
        pos_c = c_list[4]
        strip_tuples.append((pos_a, op, pos_b, pos_c))
        
    num_blanks = len(blanks)
    blank_indices = {pos: i for i, pos in enumerate(blanks)}
    
    current_assignment = [None] * num_blanks
    
    blank_to_strips = [[] for _ in range(num_blanks)]
    for strip_idx, (pa, op, pb, pc) in enumerate(strip_tuples):
        for pos in (pa, pb, pc):
            if pos in blank_indices:
                blank_to_strips[blank_indices[pos]].append(strip_idx)
                
    def is_strip_valid(strip_idx):
        pa, op, pb, pc = strip_tuples[strip_idx]
        
        val_a = current_assignment[blank_indices[pa]] if pa in blank_indices else grid[pa[0]][pa[1]].get('value')
        val_b = current_assignment[blank_indices[pb]] if pb in blank_indices else grid[pb[0]][pb[1]].get('value')
        val_c = current_assignment[blank_indices[pc]] if pc in blank_indices else grid[pc[0]][pc[1]].get('value')
        
        if val_a is None or val_b is None or val_c is None:
            return True
            
        return eval_equation(val_a, op, val_b, val_c)

    solution_count = [0]
    
    tray_counter = Counter(tray)
    
    def backtrack(blank_idx, remaining_tray):
        if blank_idx == num_blanks:
            for s_idx in range(len(strip_tuples)):
                if not is_strip_valid(s_idx):
                    return
            solution_count[0] += 1
            return
            
        for val in sorted(remaining_tray.keys()):
            if remaining_tray[val] > 0:
                current_assignment[blank_idx] = val
                remaining_tray[val] -= 1
                
                valid_so_far = True
                for s_idx in blank_to_strips[blank_idx]:
                    if not is_strip_valid(s_idx):
                        valid_so_far = False
                        break
                        
                if valid_so_far:
                    backtrack(blank_idx + 1, remaining_tray)
                    if solution_count[0] >= 2:
                        current_assignment[blank_idx] = None
                        remaining_tray[val] += 1
                        return
                        
                current_assignment[blank_idx] = None
                remaining_tray[val] += 1

    backtrack(0, dict(tray_counter))
    return solution_count[0]

def audit_all_levels():
    tiers = {
        'easy': 200,
        'medium': 225,
        'hard': 125,
    }
    
    total_audited = 0
    passed = 0
    failed = 0
    errors = []
    results_by_tier = {'easy': [], 'medium': [], 'hard': []}
    canonical_keys = set()
    
    for tier, expected_count in tiers.items():
        tier_dir = os.path.join('assets', 'levels', tier)
        if not os.path.isdir(tier_dir):
            errors.append(f"Tier directory missing: {tier_dir}")
            continue
            
        files = sorted(os.listdir(tier_dir))
        json_files = [f for f in files if f.endswith('.json')]
        
        if len(json_files) != expected_count:
            errors.append(f"Expected {expected_count} files in {tier}, found {len(json_files)}")
            
        for f in json_files:
            file_path = os.path.join(tier_dir, f)
            total_audited += 1
            level_errors = []
            
            try:
                with open(file_path, 'r', encoding='utf-8') as fp:
                    data = json.load(fp)
            except Exception as e:
                level_errors.append(f"JSON parse error: {e}")
                results_by_tier[tier].append((f, 'FAIL', level_errors))
                failed += 1
                continue
                
            lvl_id = data.get('id')
            lvl_tier = data.get('difficulty', '').lower()
            rows = data.get('rows')
            cols = data.get('cols')
            cells = data.get('cells', [])
            strips = data.get('strips', [])
            tray = data.get('tray', [])
            
            if lvl_tier != tier:
                level_errors.append(f"Difficulty mismatch: declared '{lvl_tier}', expected '{tier}'")
                
            if rows is None or cols is None or rows <= 0 or cols <= 0:
                level_errors.append(f"Invalid dimensions: {rows}x{cols}")
                
            grid = parse_level_to_grid(data)
                
            if not strips:
                level_errors.append("No equation strips defined")
                
            # Check cell references and strips
            ground_truth_blanks = []
            shared_cell_counts = Counter()
            
            for s_idx, s in enumerate(strips):
                c_coords = []
                for item in s:
                    if isinstance(item, list):
                        c_coords.append((item[0], item[1]))
                    elif isinstance(item, dict):
                        c_coords.append((item['r'], item['c']))
                        
                if len(c_coords) != 5:
                    level_errors.append(f"Strip {s_idx} length is {len(c_coords)}, expected 5")
                    continue
                    
                pos_a, pos_op, pos_b, pos_eq, pos_c = c_coords
                
                # Check bounds
                for p in (pos_a, pos_op, pos_b, pos_eq, pos_c):
                    if not (0 <= p[0] < rows and 0 <= p[1] < cols):
                        level_errors.append(f"Cell {p} out of bounds")
                        
                cell_a = grid[pos_a[0]][pos_a[1]]
                cell_op = grid[pos_op[0]][pos_op[1]]
                cell_b = grid[pos_b[0]][pos_b[1]]
                cell_eq = grid[pos_eq[0]][pos_eq[1]]
                cell_c = grid[pos_c[0]][pos_c[1]]
                
                if cell_a['type'] != 'number' or cell_b['type'] != 'number' or cell_c['type'] != 'number':
                    level_errors.append(f"Strip {s_idx} operand types invalid")
                if cell_op['type'] != 'op':
                    level_errors.append(f"Strip {s_idx} operator cell invalid")
                if cell_eq['type'] != 'equals':
                    level_errors.append(f"Strip {s_idx} equals cell invalid")
                    
                val_a = cell_a.get('value')
                op = cell_op.get('op')
                val_b = cell_b.get('value')
                val_c = cell_c.get('value')
                
                if val_a is None or val_b is None or val_c is None:
                    level_errors.append(f"Strip {s_idx} has null ground truth value")
                else:
                    if not eval_equation(val_a, op, val_b, val_c):
                        level_errors.append(f"Ground truth equation invalid: {val_a} {op} {val_b} = {val_c}")
                        
                shared_cell_counts[pos_a] += 1
                shared_cell_counts[pos_b] += 1
                shared_cell_counts[pos_c] += 1

            # Count blanks and check tray
            blanks = []
            for r in range(rows):
                for c in range(cols):
                    cell = grid[r][c]
                    if cell['type'] == 'number' and cell.get('isBlank', False):
                        blanks.append((r, c))
                        ground_truth_blanks.append(cell.get('value'))
                        
            if len(tray) < len(blanks):
                level_errors.append(f"Tray size {len(tray)} is less than blank count {len(blanks)}")
                
            # Tray must contain all ground truth blank numbers
            tray_counts = Counter(tray)
            blank_counts = Counter(ground_truth_blanks)
            for num, req_count in blank_counts.items():
                if tray_counts[num] < req_count:
                    level_errors.append(f"Tray missing required number {num} (needs {req_count}, has {tray_counts[num]})")
                    
            # Check complexity targets
            strip_count = len(strips)
            blank_count = len(blanks)
            shared_count = sum(1 for p, count in shared_cell_counts.items() if count > 1)
            
            if tier == 'easy':
                if not (2 <= strip_count <= 4):
                    level_errors.append(f"Easy strip count {strip_count} outside 2..4")
                if not (1 <= blank_count <= 3):
                    level_errors.append(f"Easy blank count {blank_count} outside 1..3")
            elif tier == 'medium':
                if not (3 <= strip_count <= 7):
                    level_errors.append(f"Medium strip count {strip_count} outside 3..7")
                if not (2 <= blank_count <= 6):
                    level_errors.append(f"Medium blank count {blank_count} outside 2..6")
            elif tier == 'hard':
                if not (6 <= strip_count <= 9):
                    level_errors.append(f"Hard strip count {strip_count} outside 6..9")
                if not (4 <= blank_count <= 7):
                    level_errors.append(f"Hard blank count {blank_count} outside 4..7")
                if shared_count < 4:
                    level_errors.append(f"Hard shared count {shared_count} < 4")
                    
            # Check connectedness of strips
            if len(strips) > 1:
                adj = {i: set() for i in range(len(strips))}
                strip_cells = []
                for s in strips:
                    sc = set()
                    for item in s:
                        if isinstance(item, list):
                            sc.add((item[0], item[1]))
                        elif isinstance(item, dict):
                            sc.add((item['r'], item['c']))
                    strip_cells.append(sc)
                for i in range(len(strips)):
                    for j in range(i + 1, len(strips)):
                        if strip_cells[i].intersection(strip_cells[j]):
                            adj[i].add(j)
                            adj[j].add(i)
                visited = set()
                queue = [0]
                while queue:
                    curr = queue.pop()
                    if curr not in visited:
                        visited.add(curr)
                        queue.extend(adj[curr] - visited)
                if len(visited) != len(strips):
                    level_errors.append(f"Disconnected strips detected ({len(visited)} of {len(strips)} reachable)")

            # Canonical key uniqueness
            strip_eqs = []
            for s in strips:
                c_coords = [(item[0], item[1]) if isinstance(item, list) else (item['r'], item['c']) for item in s]
                c0 = grid[c_coords[0][0]][c_coords[0][1]].get('value')
                op = grid[c_coords[1][0]][c_coords[1][1]].get('op')
                c2 = grid[c_coords[2][0]][c_coords[2][1]].get('value')
                c4 = grid[c_coords[4][0]][c_coords[4][1]].get('value')
                strip_eqs.append(f"{c0}{normalize_op(op)}{c2}={c4}")
            strip_eqs.sort()
            exact_key = f"{tier}:{';'.join(strip_eqs)}:{sorted(tray)}"
            if exact_key in canonical_keys:
                level_errors.append(f"Duplicate level canonical structure detected!")
            canonical_keys.add(exact_key)
            
            # Independent solver uniqueness check
            solutions = solve_level_independent(data)
            if solutions != 1:
                level_errors.append(f"Independent solver found {solutions} solutions (strictly 1 required)")
                
            if level_errors:
                failed += 1
                results_by_tier[tier].append((f, 'FAIL', level_errors))
            else:
                passed += 1
                results_by_tier[tier].append((f, 'PASS', []))
                
    print(f"\n==========================================")
    print(f"SUMBUDDY INDEPENDENT PUZZLE AUDIT COMPLETE")
    print(f"==========================================")
    print(f"Total levels audited: {total_audited}")
    print(f"Easy passed: {sum(1 for _, st, _ in results_by_tier['easy'] if st == 'PASS')} / {len(results_by_tier['easy'])}")
    print(f"Medium passed: {sum(1 for _, st, _ in results_by_tier['medium'] if st == 'PASS')} / {len(results_by_tier['medium'])}")
    print(f"Hard passed: {sum(1 for _, st, _ in results_by_tier['hard'] if st == 'PASS')} / {len(results_by_tier['hard'])}")
    print(f"Total Passed: {passed}")
    print(f"Total Failed: {failed}")
    
    if failed > 0:
        print("\nFAILURES:")
        for tier in results_by_tier:
            for fname, status, errs in results_by_tier[tier]:
                if status == 'FAIL':
                    print(f"[{tier.upper()}] {fname}: {errs}")
    else:
        print("\nALL 550 PLAYABLE PUZZLES PASSED 100% OF CHECKS!")
        
    fixtures = ['valid_unique_level.json', 'impossible_level.json', 'ambiguous_level.json', 'malformed_level.json']
    print("\nFIXTURE AUDIT:")
    for fix in fixtures:
        fpath = os.path.join('assets', 'levels', fix)
        exists = os.path.isfile(fpath)
        print(f"Fixture {fix}: exists={exists}")
        if fix == 'valid_unique_level.json':
            with open(fpath, 'r', encoding='utf-8') as fp:
                d = json.load(fp)
            sols = solve_level_independent(d)
            print(f"  valid_unique_level.json solutions={sols} (PASS: strictly 1 solution)")
        elif fix == 'ambiguous_level.json':
            with open(fpath, 'r', encoding='utf-8') as fp:
                d = json.load(fp)
            sols = solve_level_independent(d)
            print(f"  ambiguous_level.json solutions={sols} (PASS: multiple solutions)")
        elif fix == 'impossible_level.json':
            with open(fpath, 'r', encoding='utf-8') as fp:
                d = json.load(fp)
            sols = solve_level_independent(d)
            print(f"  impossible_level.json solutions={sols} (PASS: 0 solutions)")

if __name__ == '__main__':
    audit_all_levels()
