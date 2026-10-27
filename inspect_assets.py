import json
import glob

for tier in ['easy', 'medium', 'hard']:
    files = sorted(glob.glob(f'assets/levels/{tier}/*.json'))
    eq_dist = {}
    size_dist = {}
    inter_dist = {}
    for f in files:
        data = json.load(open(f, encoding='utf-8'))
        eq_cnt = len(data['strips'])
        eq_dist[eq_cnt] = eq_dist.get(eq_cnt, 0) + 1
        size = f"{data['rows']}x{data['cols']}"
        size_dist[size] = size_dist.get(size, 0) + 1
        
        counts = {}
        for s in data['strips']:
            for idx in [0, 2, 4]:
                pos = tuple(s[idx])
                counts[pos] = counts.get(pos, 0) + 1
        num_inter = sum(1 for c in counts.values() if c > 1)
        inter_dist[num_inter] = inter_dist.get(num_inter, 0) + 1

    print(f"\n=================== ASSETS {tier.upper()} ({len(files)} files) ===================")
    print("  Equation counts:", sorted(eq_dist.items()))
    print("  Grid dimensions:", sorted(size_dist.items()))
    print("  Intersection counts:", sorted(inter_dist.items()))
