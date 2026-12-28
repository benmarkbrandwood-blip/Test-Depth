#!/usr/bin/env python3
"""tools/diary/build.py [--write]   checks docs/diary/entries.txt (the Captain's diary, written by hand) and, with --write, makes
game/data/diary.json from it. Edit the text file, never the JSON. The form of an entry is explained in docs/plan-g63-captains-diary.md."""
import collections, glob, json, os, re, sys
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
BANNED = re.compile(r"\b(shore|ashore|offshore|sail\w*|harbou?r\w*|port|ports|boat\w*|cutter\w*|bosun|drydock|moor\w*|anchor\w*|voyage|under way|laid up|overboard|wharf|pier|sea|seas|convoy|slice|placeholder)\b", re.I)
SLOTS = {"first_officer", "engineer", "navigator", "security", "anyone", "who", "with", "name", "person", "at", "leader", "moon", "n", "system", "good", "cash", "amount"}
NEEDS = {"spy_open", "deadline_near", "job_decision", "pay_record", "dig_botanical", "dig_relic", "snag_risky", "travelling", "first_visit", "broke", "rich", "customs",
    "big_profit", "crew_post", "mercenary", "crew_hurt", "morale_low", "morale_high", "in_debt", "six_released", "war_over", "part_two_open", "part_two_done", "paid_late", "known_here"}
SPECIAL = {"start", "quiet", "tail", "confronted"}          # not events: the first day, a day with nothing else to tell, a closing line, a question put to one of the crew
code = "\n".join(open(f).read() for f in glob.glob(ROOT + "/game/core/*.gd"))
kinds = set(re.findall(r'"([a-z_]+)"', code)) | {"fault_started", "fault_patched", "fault_repaired"}
kinds |= {n for f in json.load(open(ROOT + "/game/data/faults.json")) for n in f.get("events", {}).values()}
out, faults, seen, now = [], [], {}, None


def value(v):
    return {"true": True, "false": False}.get(v, int(v) if re.fullmatch(r"\d+", v) else v)


for number, line in enumerate(open(ROOT + "/docs/diary/entries.txt"), 1):
    line = line.rstrip("\n")
    say = lambda what: faults.append("line %d: %s" % (number, what))
    if line.startswith("@"):
        parts = [p.strip() for p in line[1:].split(" | ")]
        now = {"id": parts[0], "weight": 1, "lines": []}
        for p in parts[1:]:
            key, _, v = p.partition("=")
            if key in ("on", "after", "needs"):
                now[key] = v.split(",")
            elif key == "if":
                now["if"] = {a.split(":")[0]: value(a.split(":")[1]) for a in v.split(";")}
            elif key == "w":
                now["weight"] = int(v)
            elif key == "days":
                now["days"] = [int(x) for x in v.split("-")]
            elif key in ("flash", "once"):
                now[key] = True
            elif key in ("ask", "tone"):
                now[key] = v
            else:
                say("unknown field " + key)
        for k in now.get("on", []):
            if k not in kinds | SPECIAL:
                say("no such event: " + k)
        for n in now.get("needs", []):
            if n not in NEEDS:
                say("no such need: " + n)
        if any(e["id"] == now["id"] for e in out):
            say("used twice: " + now["id"])
        out.append(now)
    elif line.startswith("- "):
        text = line[2:]
        own = text.startswith("~")          # only while the first holders of the posts it names are still aboard
        text = text.lstrip("~")
        entry = {"text": text, "original": True} if own else text
        if "ask" in now:
            m = re.match(r"\[(warm|hard|wry)\] (.*)", text)
            if m is None:
                say("a choice needs a tone")
                continue
            text, entry = m[2], {"tone": m[1], "text": m[2]}
        now["lines"].append(entry)
        for w in BANNED.findall(text):
            say("a banned word: " + w)
        for s in re.findall(r"\{(\w+)\}", text + now.get("ask", "")):
            if s not in SLOTS:
                say("no such slot: " + s)
        if text in seen:
            say("the same as line %d" % seen[text])
        seen[text] = number
ids = {e["id"] for e in out}
for e in out:
    if not e["lines"]:
        faults.append(e["id"] + ": nothing written")
    for a in e.get("after", []):
        if a not in ids | {"start"}:
            faults.append(e["id"] + ": after what? " + a)
print("%d entries, %d lines, %d words, %d faults" % (len(out), len(seen), sum(len(t.split()) for t in seen), len(faults)))
print("\n".join(faults))
if "--write" in sys.argv and not faults:
    json.dump({"entries": out}, open(ROOT + "/game/data/diary.json", "w"), indent=1, ensure_ascii=False)
sys.exit(1 if faults else 0)
