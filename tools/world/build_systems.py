#!/usr/bin/env python3
"""Builds the eleven new systems (plan-g15-e6-systems.md) from tools/world/systems_spec.py.

build_systems.py --out DIR     dry run: copies game/data's systems, ports and jobs files into DIR with the new entries added
build_systems.py --write       adds them to game/data itself (run once; to run again, restore the three files from git first)

The new entries are appended after the old ones as compact lines, so a diff shows only what was added. Nothing already in
the files is changed. Needs no random numbers: every "jitter" is a hash of the place and the good, so the output is the same each run.
"""
import argparse, hashlib, json, math, os, sys

sys.path.insert(0, os.path.dirname(__file__))
import systems_spec as spec

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.join(HERE, "../../game/data")
GOODS = ["staples", "water", "alloys", "parts", "medicine", "electronics", "coolant", "luxuries", "stimulants", "elixir"]
BASE = {"staples": 10, "water": 8, "alloys": 60, "parts": 110, "medicine": 130, "electronics": 180, "coolant": 90, "luxuries": 280, "stimulants": 150, "elixir": 160}
SELL = 0.88
WAGE = 70            # rules.wage_per_day: the cost of a day under way, before fuel
FIRST_JOB = 40       # new job ids run j40, j41, ...


def h(*parts) -> float:
    """A steady number in 0..1 from the names given."""
    d = hashlib.md5("|".join(str(p) for p in parts).encode()).digest()
    return int.from_bytes(d[:4], "big") / 2**32


def load(name):
    with open(os.path.join(DATA, name + ".json")) as f:
        return json.load(f)


def legs_of(s):
    """Days between every pair of a system's places: the hand-set ones, else from how far apart they sit."""
    out = []
    ports = s["ports"]
    fixed = s.get("legs", {})
    for i, a in enumerate(ports):
        for b in ports[i + 1:]:
            key = (a[0], b[0])
            if key in fixed:
                days = fixed[key]
            else:
                gap = abs(math.log2(a[5] / b[5]))
                days = 1 + round(s["spread"] * gap)
                days = max(1, min(s["cap"], days))
            out.append([a[0], b[0], days])
    return out


def port_of(p, ports):
    pid, name, loc, faction, kind, au = p
    t = spec.TYPES[loc]
    buy, sell = {}, {}
    for g in GOODS:
        v = BASE[g] * t["mult"].get(g, 1.0) * (0.94 + 0.12 * h(pid, g))
        buy[g] = max(2, round(v))
        sell[g] = max(1, round(buy[g] * SELL))
    return {"id": pid, "name": name, "kind": kind, "faction": faction, "fuel_per_day": t["fuel"], "mooring": t["mooring"], "buy": buy, "sell": sell}


def spots_of(s):
    """Positions on the 620 by 420 map: in order of distance from the star, left to right, going up and down."""
    ports = sorted(s["ports"], key=lambda p: p[5])
    n = len(ports)
    ys = [210, 110, 300, 150, 270, 90]
    out = {}
    for i, p in enumerate(ports):
        x = 90 + (440 * i // max(1, n - 1)) if n > 1 else 300
        y = ys[(i + int(h(s["id"]) * 5)) % len(ys)]
        out[p[0]] = [x, y]
    return out


def pay_for(days, from_port, to_port, ports, crates, tag):
    cost = days * (WAGE + ports[from_port]["fuel_per_day"]) + ports[to_port]["mooring"]
    net = max(110, days * (130 + round(70 * h(tag))))
    return int(round((cost + net) / 10.0)) * 10


def system_of(pid, systems):
    return next(s["id"] for s in systems if pid in [p[0] for p in s["ports"]])


def build(base_ports, base_jobs):
    ports = {p["id"]: p for p in base_ports}
    new_ports, new_systems, new_jobs = [], [], []
    next_id = FIRST_JOB
    days_between = {}
    for s in spec.SYSTEMS:
        legs = legs_of(s)
        for a, b, d in legs:
            days_between[(a, b)] = days_between[(b, a)] = d
        for p in s["ports"]:
            built = port_of(p, ports)
            ports[p[0]] = built
            new_ports.append(built)
        entry = {"id": s["id"], "name": s["name"], "meaning": s["meaning"], "sovereign": s["sovereign"], "real": s["real"],
                 "ports": [p[0] for p in s["ports"]], "wreck": [0, 0], "spots": spots_of(s), "legs": legs, "lanes": [s["lane"]]}
        new_systems.append(entry)
    for s in spec.SYSTEMS:
        lane = s["lane"]
        days_between[(lane[0], lane[1])] = days_between[(lane[1], lane[0])] = lane[2]
    # jobs
    def job(frm, to, crates, tag, kind="cargo", extra=None):
        nonlocal next_id
        days = days_between[(frm, to)]
        entry = {"id": "j%d" % next_id, "from_port": frm, "to_port": to, "type": kind, "days_allowed": days + 3,
                 "pay": pay_for(days, frm, to, ports, crates, tag), "crates": crates}
        if extra:
            entry.update(extra)
        next_id += 1
        new_jobs.append(entry)
    for s in spec.SYSTEMS:
        ids = [p[0] for p in s["ports"]]
        for p in ids:
            others = sorted((o for o in ids if o != p), key=lambda o: (days_between[(p, o)], o))
            near, far = others[0], others[-1]
            job(p, near, 4 + int(h(p, near, "c") * 5), (p, near))
            if far != near:
                job(p, far, 4 + int(h(p, far, "c") * 5), (p, far))
        sig = s["signature"]
        days = days_between[(sig["from"], sig["to"])]
        entry = {"id": "j%d" % next_id, "from_port": sig["from"], "to_port": sig["to"], "type": sig["type"], "days_allowed": sig["days_allowed"],
                 "pay": sig["pay"], "crates": sig["crates"], "decision": sig["decision"]}
        next_id += 1
        new_jobs.append(entry)
        # the lane, both ways
        a, b, d = s["lane"]
        job(a, b, 6, (a, b, "lane"))
        job(b, a, 6, (b, a, "lane"))
    return new_ports, new_systems, new_jobs


def append(path, entries, pretty):
    """Adds entries to the end of a JSON list file, one compact line each, leaving the old text alone."""
    with open(path) as f:
        text = f.read().rstrip()
    assert text.endswith("]")
    body = text[:-1].rstrip()
    lines = [("\n " + json.dumps(e, separators=(", ", ": "))) for e in entries]
    return body + "," + ",".join(lines) + "\n]\n"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--out")
    ap.add_argument("--write", action="store_true")
    args = ap.parse_args()
    if bool(args.out) == bool(args.write):
        sys.exit("give exactly one of --out DIR or --write")
    base_ports, base_jobs, base_systems = load("ports"), load("jobs"), load("systems")
    clash = [s["id"] for s in spec.SYSTEMS if any(s["id"] == b["id"] for b in base_systems)]
    if clash:
        sys.exit("already in the data: %s (restore the files from git before building again)" % clash)
    new_ports, new_systems, new_jobs = build(base_ports, base_jobs)
    target = args.out or DATA
    if args.out:
        os.makedirs(args.out, exist_ok=True)
        for name in os.listdir(DATA):
            if name.endswith(".json"):
                with open(os.path.join(DATA, name)) as f, open(os.path.join(args.out, name), "w") as g:
                    g.write(f.read())
    for name, entries in (("ports", new_ports), ("systems", new_systems), ("jobs", new_jobs)):
        path = os.path.join(target, name + ".json")
        with open(path) as f:
            old = f.read()
        new = append(path, entries, False)
        json.loads(new)
        with open(path, "w") as f:
            f.write(new)
    print("added %d systems, %d places, %d jobs to %s" % (len(new_systems), len(new_ports), len(new_jobs), target))


if __name__ == "__main__":
    main()
