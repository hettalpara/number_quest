import json
from pathlib import Path

def generate_report():
    report_lines = []
    
    for tier in ["easy", "medium", "hard"]:
        coll_file = Path(f"generated/{tier}_collection.json")
        data = json.loads(coll_file.read_text(encoding="utf-8"))
        puzzles = data["puzzles"]
        
        report_lines.append(f"## {tier.upper()} COLLECTION ANALYSIS ({len(puzzles)} Puzzles)")
        report_lines.append("")
        
        # Analyze distribution
        eq_counts = {}
        inter_counts = {}
        size_counts = {}
        
        for p in puzzles:
            eq = len(p["strips"])
            eq_counts[eq] = eq_counts.get(eq, 0) + 1
            
            size = f"{p['rows']}x{p['cols']}"
            size_counts[size] = size_counts.get(size, 0) + 1
            
            counts = {}
            for s in p["strips"]:
                for idx in [0, 2, 4]:
                    pos = tuple(s[idx])
                    counts[pos] = counts.get(pos, 0) + 1
            inter = sum(1 for c in counts.values() if c > 1)
            inter_counts[inter] = inter_counts.get(inter, 0) + 1
            
        report_lines.append(f"- **Equation Count Distribution**: {sorted(eq_counts.items())}")
        report_lines.append(f"- **Grid Dimension Distribution**: {sorted(size_counts.items())}")
        report_lines.append(f"- **Intersection Distribution**: {sorted(inter_counts.items())}")
        report_lines.append("")
        report_lines.append(f"### Sample 10 Puzzles for {tier.capitalize()}")
        report_lines.append("")
        
        # Pick 10 representative puzzles
        indices = [0, 10, 20, 30, 40, 50, 60, 70, 80, 90]
        for rank, idx in enumerate(indices, 1):
            p = puzzles[idx]
            rows, cols = p["rows"], p["cols"]
            grid = [[" . " for _ in range(cols)] for _ in range(rows)]
            
            for c in p["cells"]:
                r, col = c["r"], c["c"]
                if c["t"] == "n":
                    if c.get("blank"):
                        grid[r][col] = " [?]"
                    else:
                        grid[r][col] = f"{c['v']:^4}"
                elif c["t"] == "o":
                    grid[r][col] = f" {c['op']}  "
                elif c["t"] == "e":
                    grid[r][col] = " =  "
                    
            board_str = "\n".join("".join(row) for row in grid)
            
            # Equation summary
            eq_strs = []
            for s_idx, s in enumerate(p["strips"], 1):
                cell_dict = {(c["r"], c["c"]): c for c in p["cells"]}
                a = cell_dict.get(tuple(s[0]), {}).get("v", "?")
                op = cell_dict.get(tuple(s[1]), {}).get("op", "?")
                b = cell_dict.get(tuple(s[2]), {}).get("v", "?")
                c_val = cell_dict.get(tuple(s[4]), {}).get("v", "?")
                eq_strs.append(f"{a} {op} {b} = {c_val}")
                
            counts = {}
            for s in p["strips"]:
                for s_idx in [0, 2, 4]:
                    pos = tuple(s[s_idx])
                    counts[pos] = counts.get(pos, 0) + 1
            num_inter = sum(1 for c in counts.values() if c > 1)
            
            report_lines.append(f"#### Sample {rank}: Level {p['id']} ({rows}x{cols}, {len(p['strips'])} Equations, {num_inter} Intersections)")
            report_lines.append(f"**Equations**: {', '.join(eq_strs)}")
            report_lines.append(f"**Tray**: {p['tray']}")
            report_lines.append("```text")
            report_lines.append(board_str)
            report_lines.append("```")
            report_lines.append("")
            
    Path("structural_diversity_report.md").write_text("\n".join(report_lines), encoding="utf-8")
    print("Report written to structural_diversity_report.md")

if __name__ == "__main__":
    generate_report()
