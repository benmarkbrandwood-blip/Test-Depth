#!/usr/bin/env python3
"""World validator (plan-g15 stage E2, first version). Read-only: it reads game/data and prints a report.

validate.py [DATA_DIR]            default game/data
Exit status 1 if a HARD check fails; the SOFT checks only report.

Checks so far (design-systems-expansion.md 4.4, 6.5, R4, R8):
  HARD  every port is in exactly one system; every system has 3 to 9 places (A5)
  HARD  every pair of ports in a system has a travel time, the same both ways (travel graph complete)
  HARD  every good has a producer within 6 hops of every port (6.5). A producer is a port 15% or more under the median
        buy price; if none is, the cheapest port stands in and a SOFT note says so
  HARD  the location catalogue (tools/world/locations.json) is L1 to L23 with every field filled
  HARD  sameness (R4): no two systems share both a tag set and a job set (skipped with one system)
  SOFT  no good is the best trade on more than 25% of routes (R8, placeholder number)
  SOFT  every good is the best trade on at least one route (R8)
  SOFT  the best good changes along the days (not testable until prices move; reported as 'static')
"""
import json, os, sys
from collections import Counter, deque
from statistics import median

DATA = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), "../../game/data")


def load(name):
    with open(os.path.join(DATA, name + ".json")) as f:
        return json.load(f)


systems, ports, goods = load("systems"), {p["id"]: p for p in load("ports")}, [g["id"] for g in load("goods")]
travel = [leg for s in systems for leg in s["legs"] + s.get("lanes", [])]   # legs and lanes are kept under each system (E3, E4a)
hard, soft = [], []

# A5 and membership
member = Counter(p for s in systems for p in s["ports"])
for p in ports:
    if member[p] != 1:
        hard.append("port %s is in %d systems" % (p, member[p]))
for s in systems:
    if not 3 <= len(s["ports"]) <= 9:
        hard.append("system %s has %d places (A5 wants 3 to 9)" % (s["id"], len(s["ports"])))

# travel graph
days = {}
for a, b, d in travel:
    if days.get((a, b), d) != d or days.get((b, a), d) != d:
        hard.append("travel %s-%s has two different times" % (a, b))
    days[(a, b)] = days[(b, a)] = d
for s in systems:
    for a in s["ports"]:
        for b in s["ports"]:
            if a != b and (a, b) not in days:
                hard.append("no travel time %s to %s" % (a, b))


def hops(src):
    seen, queue = {src: 0}, deque([src])
    while queue:
        u = queue.popleft()
        for (a, b) in days:
            if a == u and b not in seen:
                seen[b] = seen[u] + 1
                queue.append(b)
    return seen


# 6.5 supply check: a producer is a port whose buy price is 15% or more under the median buy price of that good
producers = {}
for g in goods:
    mid = median(ports[p]["buy"][g] for p in ports)
    producers[g] = [p for p in ports if ports[p]["buy"][g] <= 0.85 * mid]
    if not producers[g]:      # no port is clearly cheap: the cheapest one stands in, and it is noted
        cheapest = min(ports, key=lambda p: ports[p]["buy"][g])
        producers[g] = [cheapest]
        soft.append("good %s: no port is 15%% under the median; the cheapest (%s, %d%% of the median) stands in as its producer" % (g, cheapest, round(100 * ports[cheapest]["buy"][g] / mid)))
    for p in ports:
        if min(hops(p).get(q, 99) for q in producers[g]) > 6:
            hard.append("good %s: no producer within 6 hops of %s" % (g, p))

# R8: the best good per route, by the margin per crate
best = Counter()
routes = [(a, b) for a in ports for b in ports if a != b]
for a, b in routes:
    top = max(goods, key=lambda g: ports[b]["sell"][g] - ports[a]["buy"][g])
    best[top] += 1
for g in goods:
    share = best[g] / len(routes)
    if share > 0.25:
        soft.append("good %s is the best trade on %d%% of routes (placeholder limit 25%%)" % (g, round(100 * share)))
    if best[g] == 0:
        soft.append("good %s is never the best trade on any route" % g)
soft.append("prices are static in the data, so 'the best route changes every 10 days' cannot be tested yet")

# the location catalogue (L1 to L23, kept in tools/world/locations.json)
FIELDS = ["id", "type", "band", "makes", "needs", "held_by", "venues", "jobs"]
catalogue = json.load(open(os.path.join(os.path.dirname(__file__), "locations.json")))
if [c["id"] for c in catalogue] != ["L%d" % n for n in range(1, 24)]:
    hard.append("the location catalogue must be L1 to L23 in order")
for c in catalogue:
    for field in FIELDS:
        if not c.get(field):
            hard.append("location %s has no %s" % (c.get("id", "?"), field))

# R4 sameness check: placeholder until systems carry tags; with one system there is nothing to compare
if len(systems) < 2:
    soft.append("sameness check (R4) needs two or more systems; skipped")
else:
    seen = {}
    for s in systems:
        key = (tuple(sorted(s.get("tags", []))), tuple(sorted(s.get("jobs", []))))
        if not key[0] and not key[1]:
            soft.append("system %s has no tags or job set; sameness check cannot judge it" % s["id"])
        elif key in seen:
            hard.append("systems %s and %s share both a job set and a tag set (R4)" % (seen[key], s["id"]))
        else:
            seen[key] = s["id"]

print("systems: %s; ports: %d; goods: %d; routes: %d" % (", ".join(s["name"] for s in systems), len(ports), len(goods), len(routes)))
print("producers:", {g: producers[g] for g in goods})
print("best good per route:", dict(best.most_common()))
print("\nHARD failures: %d" % len(hard))
for line in hard:
    print("  FAIL", line)
print("SOFT notes: %d" % len(soft))
for line in soft:
    print("  note", line)
sys.exit(1 if hard else 0)
