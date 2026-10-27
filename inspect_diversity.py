import json

for tier in ['easy', 'medium', 'hard']:
    with open(f'generated/{tier}_collection.json', 'r', encoding='utf-8') as f:
        data = json.load(f)
    puzzles = data['puzzles']
    eq_dist = {}
    size_dist = {}
    inter_dist = {}
    
    for p in puzzles:
        eq_cnt = len(p['strips'])
        eq_dist[eq_cnt] = eq_dist.get(eq_cnt, 0) + 1
        size = f"{p['rows']}x{p['cols']}"
        size_dist[size] = size_dist.get(size, 0) + 1
        
        # Calculate intersections
        counts = {}
        for s in p['strips']:
            # number positions in 5-cell strip: index 0, 2, 4
            for idx in [0, 2, 4]:
                pos = tuple(s[idx])
                counts[pos] = counts.get(pos, 0) + 1
        num_inter = sum(1 for c in counts.values() if c > 1)
        inter_dist[num_inter] = inter_dist.get(num_inter, 0) + 1
        
    print(f"\n=================== {tier.upper()} ({len(puzzles)} puzzles) ===================")
    print("  Equation counts:", sorted(eq_dist.items()))
    print("  Grid dimensions:", sorted(size_dist.items()))
    print("  Intersection counts:", sorted(inter_dist.items()))
