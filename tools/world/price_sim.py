#!/usr/bin/env python3
"""Moving-price trial (plan-g15 E2, R5 and R8). A design tool: it does NOT change the game, whose prices are fixed.

price_sim.py [--days 365] [--seed 1] [--wobble 0.04] [--pull 0.10] [--limit 0.35] [DATA_DIR]

Model (placeholder numbers): each port's buy and sell price for a good is its listed price times (1 + x).
x drifts by a random step each day (--wobble, the size of a step) and is pulled back toward zero by --pull
of its size a day (mean reversion), and is held within +/- --limit. Each day the best deal is the
route and good with the most profit per crate per day of travel, from buying at A and selling at B.

R8 acceptance tests, from design-systems-expansion.md (the numbers are placeholders):
  1. no good is the best deal on more than 25% of days
  2. the best deal changes at least every 10 days on average (the best good or the best route)
  3. no price reaches zero or runs away (stays within 50% to 150% of its listed price)
  4. every good is the best deal on at least one day
Exit status 1 if any of them fails.
"""
import argparse, json, os, random
from collections import Counter

ap = argparse.ArgumentParser()
ap.add_argument("data", nargs="?", default=os.path.join(os.path.dirname(__file__), "../../game/data"))
ap.add_argument("--days", type=int, default=365)
ap.add_argument("--seed", type=int, default=1)
ap.add_argument("--wobble", type=float, default=0.04)
ap.add_argument("--pull", type=float, default=0.10)
ap.add_argument("--limit", type=float, default=0.35)
a = ap.parse_args()

load = lambda n: json.load(open(os.path.join(a.data, n + ".json")))
ports = {p["id"]: p for p in load("ports")}
goods = [g["id"] for g in load("goods")]
systems = load("systems")
days_between = {}
for s in systems:
    for x, y, d in s["legs"]:
        days_between[(x, y)] = days_between[(y, x)] = d

rng = random.Random(a.seed)
x = {(p, g): 0.0 for p in ports for g in goods}
best_good, best_deal, low, high = Counter(), [], 1.0, 1.0
for day in range(a.days):
    for k in x:
        x[k] = max(-a.limit, min(a.limit, x[k] * (1 - a.pull) + rng.gauss(0, a.wobble)))
        for side in ("buy", "sell"):
            ratio = 1 + x[k]
            low, high = min(low, ratio), max(high, ratio)
    top = None
    for (p, q), d in days_between.items():
        for g in goods:
            profit = (ports[q]["sell"][g] * (1 + x[(q, g)]) - ports[p]["buy"][g] * (1 + x[(p, g)])) / d
            if top is None or profit > top[0]:
                top = (profit, g, p, q)
    best_good[top[1]] += 1
    best_deal.append((top[1], top[2], top[3]))

changes = sum(1 for i in range(1, len(best_deal)) if best_deal[i] != best_deal[i - 1])
gap = a.days / max(1, changes)
fails = []
for g in goods:
    share = best_good[g] / a.days
    print("  %-12s best on %3d%% of days" % (g, round(100 * share)))
    if share > 0.25:
        fails.append("good %s is the best deal on %d%% of days (limit 25%%)" % (g, round(100 * share)))
    if best_good[g] == 0:
        fails.append("good %s is never the best deal" % g)
print("the best deal changed %d times in %d days (every %.1f days)" % (changes, a.days, gap))
if gap > 10:
    fails.append("the best deal changes only every %.1f days (limit 10)" % gap)
print("price ratio stayed between %.2f and %.2f of its listed price" % (low, high))
if low < 0.5 or high > 1.5:
    fails.append("a price left 50%-150% of its listed price")
print("\nR8 FAILED: %d" % len(fails) if fails else "\nR8 passed")
for f in fails:
    print("  FAIL", f)
raise SystemExit(1 if fails else 0)
