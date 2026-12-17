#!/usr/bin/env python3
"""Does a fault that adds heat make a Silent Running dive unwinnable? A design tool, not game code.

For every sequence of orders (quiet, listen, drift, vent) over a whole dive, in the worst case for the dice (the most
each order can add) and every sweep offset, find the lowest search left at the end without being forced up. Prints how many
sequences survive and the best one, for a sound ship and for each fault and for all of them at once.
Reads game/data/rules.json and game/data/faults.json."""
import itertools, json, os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
rules = json.load(open(os.path.join(ROOT, "game/data/rules.json")))["dive"]
faults = {f["id"]: f for f in json.load(open(os.path.join(ROOT, "game/data/faults.json")))}
NAMES = ["quiet", "listen", "drift", "vent"]


def heat_of(name, active, sweep):
    h = rules["orders"][name]["heat"]
    for f in active:
        e = faults[f]["effects"]
        h += e.get("dive_heat", 0) + (e.get("sweep_heat", 0) if sweep else 0) + e.get("order_heat", {}).get(name, 0)
    return h


def run(seq, offset, active, worst):
    search = heat = 0
    for turn, name in enumerate(seq):
        o = rules["orders"][name]
        sweep = (turn + offset) % rules["cycle"] == 0
        search = max(0, search + (o["sweep"] if sweep else o["gap"]) + (o["spread"] if worst else 0))
        heat = max(0, heat + heat_of(name, active, sweep))
        if search >= rules["search_max"] or heat >= rules["heat_max"]:
            return None
    return search


def best(active):
    survivors = 0
    top = None
    for seq in itertools.product(NAMES, repeat=rules["turns"]):
        results = [run(seq, off, active, True) for off in range(rules["cycle"])]
        if None in results:
            continue
        survivors += 1
        worst = max(results)
        if top is None or worst < top[0]:
            top = (worst, seq)
    return survivors, top


for label, active in [("sound ship", []), ("harmonics", ["harmonics"]), ("fin", ["fin"]), ("harmonics + fin", ["harmonics", "fin"])]:
    n, top = best(active)
    print("%-16s %6d sequences survive the worst dice%s" % (label, n, "" if top is None else "; best leaves search %d: %s" % (top[0], " ".join(top[1]))))
