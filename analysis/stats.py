#!/usr/bin/env python3
"""Wilson 95% confidence intervals for the success proportions in results/*.csv.
Treats 'crossed', 'took' and 'poisoned' as success counts out of 'trials'."""
import csv, os, math, glob
RES = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "results")

def wilson(k, n, z=1.96):
    if n == 0:
        return (0.0, 0.0, 0.0)
    p = k / n
    d = 1 + z * z / n
    c = (p + z * z / (2 * n)) / d
    h = (z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n))) / d
    return (p, max(0.0, c - h), min(1.0, c + h))

SUCCESS = ("crossed", "took", "poisoned")
for path in sorted(glob.glob(os.path.join(RES, "*.csv"))):
    rows = list(csv.DictReader(open(path)))
    if not rows or "trials" not in rows[0]:
        continue
    cols = [c for c in SUCCESS if c in rows[0]]
    print(f"\n# {os.path.basename(path)}  (Wilson 95% CI)")
    print("variant,guard," + ",".join(f"{c},{c}_lo,{c}_hi" for c in cols))
    for r in rows:
        n = int(r["trials"]); cells = []
        for c in cols:
            p, lo, hi = wilson(int(r[c]), n)
            cells += [f"{p:.2f}", f"{lo:.2f}", f"{hi:.2f}"]
        print(f"{r['variant']},{r['guard']}," + ",".join(cells))
