#!/usr/bin/env python3
"""tools/diary/build.py [--write]   checks docs/diary/entries.txt (the Captain's diary, written by hand) and, with --write, makes
game/data/diary.json from it. Edit the text file, never the JSON. The form of an entry is explained in docs/plan-g63-captains-diary.md."""
import collections, glob, json, os, re, sys
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
BANNED = re.compile(r"\b(shore|ashore|offshore|sail\w*|harbou?r\w*|port|ports|boat\w*|cutter\w*|bosun|drydock|moor\w*|anchor\w*|voyage|under way|laid up|overboard|wharf|pier|sea|seas|convoy|slice|placeholder)\b", re.I)
SLOTS = {"first_officer", "engineer", "navigator", "security", "anyone", "who", "with", "name", "person", "at", "leader", "moon", "n", "system", "good", "cash", "amount",
    "here", "ahead", "target", "tried", "tried_last"}
NEEDS = {"spy_open", "deadline_near", "job_decision", "pay_record", "dig_botanical", "dig_relic", "snag_risky", "travelling", "first_visit", "broke", "rich", "customs",
    "big_profit", "crew_post", "mercenary", "crew_hurt", "morale_low", "morale_high", "in_debt", "six_released", "war_over", "part_two_open", "part_two_done", "paid_late", "known_here",
    "docked", "returned", "morale_fair", "morale_poor", "debt_heavy", "broken", "wanted", "tailing", "spy_closed", "spy_just_gone", "brandt_known", "file_open", "ship_odd", "ship_secret",
    "ship_known", "moon_met", "moons_far", "war_on", "mourning"}
SPECIAL = {"start", "quiet", "aside", "tail", "confronted"}          # not events: the first day, a day with nothing else to tell, a closing line, a question put to one of the crew
code = "\n".join(open(f).read() for f in glob.glob(ROOT + "/game/core/*.gd"))
kinds = set(re.findall(r'"([a-z_]+)"', code)) | {"fault_started", "fault_patched", "fault_repaired"}
kinds |= {n for f in json.load(open(ROOT + "/game/data/faults.json")) for n in f.get("events", {}).values()}
load = lambda name: json.load(open(ROOT + "/game/data/%s.json" % name))
ports = load("ports")
CHOICE = {"at": {p["id"] for p in ports}, "to": {p["id"] for p in ports}, "faction": {p["faction"] for p in ports}, "state": {s["id"] for s in load("states")},      # need:a/b, and what may stand after the colon
    "job": {j["type"] for j in load("jobs")}, "hunting": {"warrant", "snatch", "mark"}, "aboard": {c["id"] for r in load("replacements") for c in r["candidates"]}}
LATER = re.compile(r"\b(Resets?|[Pp]arasites?|[Dd]emons?|Hollow|Hearth|Ledger|Warden|Mirror)\b")      # what the Captain doesn't know at first
STORY = {"ship_secret", "ship_known", "moon_met", "six_released", "war_over", "part_two_open", "part_two_done"}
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
            elif key in ("ask", "tone", "thread"):
                now[key] = v
            else:
                say("unknown field " + key)
        for k in now.get("on", []):
            if k not in kinds | SPECIAL:
                say("no such event: " + k)
        for n in now.get("needs", []):
            need, _, choices = n.partition(":")
            if need in CHOICE and choices:
                for c in choices.split("/"):
                    if c not in CHOICE[need]:
                        say("no such %s: %s" % (need, c))
            elif need in ("career", "recent", "since", "until") and choices:
                pass                        # careers and entries are checked at the end
            elif n not in NEEDS:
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
careers = set(re.findall(r'if=id:(\w+)', open(ROOT + "/docs/diary/entries.txt").read()))
named = collections.Counter()
for e in out:
    needs = e.get("needs", [])
    musing = {"quiet", "aside"} & set(e.get("on", []))
    text = " ".join(l["text"] if isinstance(l, dict) else l for l in e["lines"])
    for n in needs:
        need, _, choices = n.partition(":")
        for c in choices.split("/"):
            if need == "recent" and c not in ids or need == "career" and c not in careers:
                faults.append("%s: no such %s: %s" % (e["id"], need, c))
    if musing and LATER.search(text) and not STORY & set(needs):
        faults.append("%s: %s, before the Captain can know of it" % (e["id"], LATER.search(text)[0]))
    if musing and not (STORY | {"spy_closed", "spy_just_gone", "brandt_known", "file_open", "ship_odd"}) & set(needs):       # while the spy may be aboard, all four are written of alike
        for l in e["lines"]:
            named.update(set(re.findall(r"\{(first_officer|engineer|navigator|security)\}", l["text"] if isinstance(l, dict) else l)))
print("lines naming each post while the spy may be aboard:", dict(named))
if max(named.values()) - min(named.values()) > 4:
    faults.append("one of the crew is written of much more than another before the verdict: that would look like a clue")
print("%d entries, %d lines, %d words, %d faults" % (len(out), len(seen), sum(len(t.split()) for t in seen), len(faults)))
print("\n".join(faults))
if "--write" in sys.argv and not faults:
    json.dump({"entries": out}, open(ROOT + "/game/data/diary.json", "w"), indent=1, ensure_ascii=False)
sys.exit(1 if faults else 0)
