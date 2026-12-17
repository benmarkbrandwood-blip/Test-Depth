#!/usr/bin/env python3
"""Jobs-only early-cash trial (plan-g15 E4d). A design tool: it does NOT change the game.

jobs_sim.py [--runs 2000] [--days 60] [DATA_DIR]

A player who only takes jobs (no trading, no loans, no night on the town): at each port it takes the job with the
best profit per day (pay, less wages, fuel and mooring along the way), goes there, and is paid. If nothing here
pays, it goes to the port with the best job. Journeys follow the real legs and lanes, so Halden Gate is reached
through Haven. Intercept and snare jobs are left out (they need the drone and boarding rules). Each journey has a
one in four chance of running a day late (10% off the pay). The old paper test (docs/playtest/RESULTS-trade-jobs.md)
found jobs-only players in debt in 16% of games on the hardest setting; this asks how often cash falls below zero
and how much is left at the end, with Grenzstern alone and with both systems.
"""
import argparse, heapq, json, os, random, statistics

ap = argparse.ArgumentParser()
ap.add_argument("data", nargs="?", default=os.path.join(os.path.dirname(__file__), "../../game/data"))
ap.add_argument("--runs", type=int, default=2000)
ap.add_argument("--days", type=int, default=60)
a = ap.parse_args()
load = lambda n: json.load(open(os.path.join(a.data, n + ".json")))
systems, ports, jobs, rules = load("systems"), {p["id"]: p for p in load("ports")}, load("jobs"), load("rules")


def graph(use):
    edges = {}
    for s in systems:
        if s["id"] not in use:
            continue
        for x, y, d in s["legs"] + s.get("lanes", []):
            if ports[x]["id"] in scope(use) and ports[y]["id"] in scope(use):
                edges.setdefault(x, {})[y] = d
                edges.setdefault(y, {})[x] = d
    return edges


def scope(use):
    return {p for s in systems if s["id"] in use for p in s["ports"]}


def route(edges, src, dst):
    """cheapest path in days: (days, cost in cash of wages, fuel and mooring)"""
    best, queue = {src: (0, 0)}, [(0, 0, src)]
    while queue:
        days, cost, u = heapq.heappop(queue)
        if u == dst:
            return days, cost
        if best.get(u, (99, 0))[0] < days:
            continue
        for v, d in edges.get(u, {}).items():
            c = d * (rules["wage_per_day"] + ports[u]["fuel_per_day"]) + ports[v]["mooring"]
            if v not in best or days + d < best[v][0]:
                best[v] = (days + d, cost + c)
                heapq.heappush(queue, (days + d, cost + c, v))
    return None


def play(use, rng):
    edges, here, cash, day, taken, low = graph(use), systems[0]["start_port"], rules["start_cash"], 0, {}, rules["start_cash"]
    menu = [j for j in jobs if j["type"] not in ("intercept", "snare") and j["from_port"] in scope(use) and j["to_port"] in scope(use)]
    while day < a.days:
        open_ = [j for j in menu if j["from_port"] == here and day - taken.get(j["id"], -99) >= rules["job_renew_days"] and j["crates"] <= rules["hold_crates"]]
        best = None
        for j in open_:
            r = route(edges, here, j["to_port"])
            if r:
                score = (j["pay"] - r[1]) / max(1, r[0])
                if best is None or score > best[0]:
                    best = (score, j, r)
        if best and best[0] > 0:
            _, j, (days, cost) = best
            late = rng.random() < 0.25
            taken[j["id"]] = day
            cash += int(j["pay"] * (0.9 if late else 1)) - cost
            day += days + (1 if late else 0)
            here = j["to_port"]
        else:       # nothing pays here: go where the best job is, or wait a day
            options = []
            for j in menu:
                if day - taken.get(j["id"], -99) >= rules["job_renew_days"]:
                    r = route(edges, here, j["from_port"])
                    if r and r[0] > 0:
                        options.append((r[0], r[1], j["from_port"]))
            if options:
                days, cost, to = min(options)
                cash -= cost
                day += days
                here = to
            else:
                cash -= rules["wage_per_day"]
                day += 1
        low = min(low, cash)
    return cash, low


for use in (["grenzstern"], ["grenzstern", "halden_gate"]):
    rng = random.Random(7)
    results = [play(use, rng) for _ in range(a.runs)]
    broke = sum(1 for c, low in results if low < 0)
    print("%-26s runs %d: cash below zero at some point in %.0f%%; median cash at day %d: %d; lowest 10%%: %d" % (
        " + ".join(use), a.runs, 100 * broke / a.runs, a.days, statistics.median(c for c, _ in results),
        sorted(c for c, _ in results)[a.runs // 10]))

# profit per day of each plain job on its own, so a system whose jobs are far better or worse shows up
edges = graph(["grenzstern", "halden_gate"])
rows = []
for j in jobs:
    if j["type"] in ("intercept", "snare"):
        continue
    r = route(edges, j["from_port"], j["to_port"])
    rows.append(((j["pay"] - r[1]) / r[0], j["id"], j["from_port"], j["to_port"], r[0], j["pay"]))
print("\nprofit per day by job (pay less wages, fuel and mooring, over the days of the journey):")
for score, id, f, t, d, pay in sorted(rows, reverse=True):
    print("  %-4s %-10s to %-10s %d d  pay %4d  %4d/day" % (id, f, t, d, pay, score))
