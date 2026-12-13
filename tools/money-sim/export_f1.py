# Wrote the slice data (game/data/) and the test fixture from the money simulator.
# The data is now edited by hand: running this again OVERWRITES it.
# Usage, from anywhere:  python3 export_f1.py <repo root>             (data and fixture)
#                        python3 export_f1.py <repo root> --fixture   (fixture only)
import json, os, sys
repo = os.path.abspath(sys.argv[1])
fixture_only = "--fixture" in sys.argv
os.chdir(repo + "/tools/money-sim"); exec(open('confirm.py').read().split('def point')[0])
cfg = PRESET["medium"]
pid = lambda p: p.lower()
gid = lambda g: g.lower()
ports = [dict(id=pid(p), name=p, kind=KIND[p], faction=STAND[p].lower(),
              fuel_per_day=int(FUEL[p]*cfg["fuel"]), mooring=int(MOOR[p]*cfg["moor"]),
              buy={gid(g): buy(p, i) for i, g in enumerate(GOODS)},
              sell={gid(g): sell(p, i) for i, g in enumerate(GOODS)}) for p in PORTS]
travel = [[pid(a), pid(b), days(a, b)] for n, a in enumerate(PORTS) for b in PORTS[n+1:]]
goods = [dict(id=gid(g), name=g, crates_per_visit=depth(i), legal=LEGAL.get(g, "legal")) for i, g in enumerate(GOODS)]
keep = ["J01","J02","J03","J04","J05","J07","J08","J11","J13","J16"]
jobs = []
for j in J:
    if j[0] not in keep: continue
    job = dict(id=j[0].lower(), from_port=pid(j[1]), to_port=pid(j[3]), type=j[2], days_allowed=j[4], pay=j[5], crates=j[6])
    if j[0] in D:
        text, opts = D[j[0]]
        job["decision"] = dict(situation=text, options=[dict(text=o[0], pay=o[1], roll_needed=o[2], fail_cost=o[3],
            standing_pass={k.lower(): v for k, v in o[4].items()}, standing_fail={k.lower(): v for k, v in o[5].items()},
            morale=o[6], extra_days=o[7], up_front_cost=o[8], paid_on_fail=(j[0], n) in PAID_ON_FAIL) for n, o in enumerate(opts)])
    jobs.append(job)
rooms = [dict(id=i, name=n) for i, n in [("control","Control Room"),("chart","Chart Room"),("keel","Keel"),("mess","Mess"),("bunks","Bunks"),("cargo","Cargo Hold"),("rec","Rec Room"),("captain","Captain's Cabin")]]
crew = [dict(id=i, name=n, role=r, portrait=f"crew-{i}.svg") for i, n, r in [("rauth","Anselm Rauth","First Officer"),("teller","Mara Teller","Chief Engineer"),("kovac","Ilya Kovac","Navigator"),("okoye","Bram Okoye","Security")]]
rules = dict(start_cash=cfg["start"], start_port="haven", wage_per_day=cfg["wage"], hold_crates=HOLD, start_morale=4, other_factions=[])
def out(name, value):
    if not fixture_only: open(f"{repo}/game/data/{name}.json", "w").write(json.dumps(value, indent=1, ensure_ascii=False) + "\n")
for n, v in [("ports",ports),("goods",goods),("jobs",jobs),("rooms",rooms),("crew",crew),("travel",travel),("rules",rules)]: out(n, v)
# independent fixture for the data test
fx = dict(journey_cost={f"{pid(a)}>{pid(b)}": days(a,b)*(cfg["wage"]+int(FUEL[a]*cfg["fuel"]))+int(MOOR[b]*cfg["moor"]) for a in PORTS for b in PORTS if a != b},
          trade_margin={f"{pid(a)}>{pid(b)}": sum(sell(b,i)-buy(a,i) for i in range(len(GOODS))) for a in PORTS for b in PORTS if a != b})
# splitmix32 reference, written independently of the GDScript
M = 0xFFFFFFFF
def fnv(s):
    h = 0x811C9DC5
    for b in s.encode(): h = ((h ^ b) * 0x01000193) & M
    return h
def step(s):
    s = (s + 0x9E3779B9) & M; z = s
    z = ((z ^ (z >> 16)) * 0x85EBCA6B) & M; z = ((z ^ (z >> 13)) * 0xC2B2AE35) & M
    return s, z ^ (z >> 16)
ref = {}
for seed, name in [(1, "spy"), (1, "events"), (987654321, "dice")]:
    s = fnv(f"{seed}:{name}"); vals = []
    for _ in range(5): s, v = step(s); vals.append(v)
    ref[f"{seed}:{name}"] = vals
fx["rng"] = ref
open(f"{repo}/game/tests/fixtures/expected.json", "w").write(json.dumps(fx, indent=1) + "\n")
print("jobs", len(jobs), "with decision", sum("decision" in j for j in jobs))
