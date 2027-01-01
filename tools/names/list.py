#!/usr/bin/env python3
"""Lists every named person, ship and Moon in the game's data and writes docs/names.md, so new names can be checked against them.

  python3 tools/names/list.py           write docs/names.md
  python3 tools/names/list.py --check   say whether it is out of date, and list surnames used twice

The notes at the top of the document are in HEAD below; edit them here, not in the document.
"""
import collections, json, pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "docs/names.md"
HEAD = """# Names used in the game

**Librarian type:** reference
**CONTAINS SPOILERS** (the leaders, the Moons). Don't show it to playtest players.

Made by `tools/names/list.py` from `game/data/`. Don't edit the lists by hand: change the data and run the tool again.

## Before inventing a name

- Look here first. Don't reuse a surname, and don't use a crew member's first name (Anselm, Mara, Ilya, Bram) for anyone else.
- Don't name a person after a place (Tarn, Pall, Harrow...) or a Moon (Hollow, Hearth, Ledger, Warden, Mirror). "Warden" as a job title is used at Saltmere and Tether; avoid adding more.
- How each people talks, and so what sort of name fits, is in `guide-voices.md`. What each place is like is in `game/data/places.json` (`plan-g60-places.md`).
- Give nobody's pronouns unless the text already does; otherwise use they.
- Orrey, Vant, Sennet and Pry carry the main plot (`design-draft-main-plot.md`). Everyone else in charge of a place is only colour, and can be changed freely.
- Nothing may confirm or rule out Orla Brandt as a host. Kaspar Brandt, a wanted man at Rafe, is no relation and is not explained; don't connect them.
- Ship names are dry phrases ("Kind Offices", "Fair Measure"), never sea words.
"""


def load(name):
    return json.loads((ROOT / f"game/data/{name}.json").read_text())


def by_id(x):
    return x if isinstance(x, dict) else {i["id"]: i for i in x}


def gather():
    ports, crew = by_id(load("ports")), by_id(load("crew"))
    systems = load("systems")
    place = {i: p["name"] for i, p in ports.items()}
    out = []
    out.append(("The crew", ["Name", "Post"], [[c["name"], c["role"]] for c in crew.values()]))
    repl = load("replacements")
    rows = []
    for post in repl if isinstance(repl, list) else repl.values():
        for c in post["candidates"]:
            rows.append([c["name"], c["about"]])
    out.append(("Replacement crew", ["Name", "About"], rows))
    out.append(("Mercenaries", ["Name", "About"], [[m["name"], m["about"]] for m in load("bar")["mercs"]]))
    out.append(("Command", ["Name", "Part"], [["Orla Brandt", "Command's liaison (`liaison.json`)"]] + [[n, "One of the six whose orders are laid beside the calendar (`comms.json`)"] for n in load("comms")["command"]["people"]]))
    out.append(("The four leaders (main plot)", ["Name", "Place"], [[l["name"], place[l["port"]]] for l in load("dossier")["leaders"].values()]))
    after = load("after")
    out.append(("Part 2: people who could be behind it", ["Name", "Place"], [[p["name"], place[p["port"]]] for p in after["people"].values()]))
    out.append(("Part 2: the Mending Fund", ["Name", "About"], [[p["name"], p["about"]] for p in after["friends"].values()]))
    out.append(("The Moons (main plot)", ["Name", "Place"], [[m["name"], place[m["place"]]] for m in load("moons")["moons"].values()]))
    guest = load("moons")["samples"]["guest"]
    out.append(("Met on the Moons' work", ["Name", "Place"], [[guest["name"], place[guest["at"]]]]))
    told = load("places")["places"]
    home = {p: s["name"] for s in systems for p in s["ports"]}
    out.append(("Who is in charge of each place", ["System", "Place", "Who"], [[home[p], place[p], told[p]["ruler"]] for s in systems for p in s["ports"]]))
    kinds = {"": "Wanted", "snatch": "Kidnapping", "mark": "Killing for hire"}
    out.append(("People in warrants and contracts", ["Name", "Kind", "Offered at"], [[w["name"], kinds[w.get("kind", "")], place[w["from"]]] for w in load("bounty")["warrants"]]))
    out.append(("Ships to follow (tracking)", ["Ship", "Offered at"], [[t["ship"], place[t["from"]]] for t in load("tracking")["traces"]]))
    out.append(("Ships on prize orders", ["Ship", "Kind", "Between"], [[o["ship"], o["kind"], " and ".join(place[p] for p in o["between"])] for o in load("orders")["orders"]]))
    out.append(("Part 2: people in the work around the mystery (spoilers)", ["Name", "Part"], load("work")["names"]))
    out.append(("Ships in Part 2's work", ["Ship", "Part"], load("work")["ships"]))
    return out, place


def people(groups):
    """Surnames, with where each is used."""
    seen = collections.defaultdict(list)
    for title, _, rows in groups:
        if "Ship" in title or "Moons" in title:
            continue
        for row in rows:
            text = row[2] if title.startswith("Who is") else row[0]
            for m in re.findall(r"(?:[A-Z][\w'-]+ )+([A-Z][\w-]+)", text):
                seen[m].append((title, text[:60]))
    return seen


def main():
    groups, place = gather()
    text = HEAD
    for title, heads, rows in groups:
        text += f"\n## {title}\n\n| " + " | ".join(heads) + " |\n|" + "---|" * len(heads) + "\n"
        text += "".join("| " + " | ".join(str(c) for c in r) + " |\n" for r in rows)
    twice = {k: v for k, v in people(groups).items() if len(v) > 1}
    text += "\n## Surnames used more than once\n\nAlready in the game; don't add to them.\n\n"
    text += "".join(f"- {k}: {len(v)}\n" for k, v in sorted(twice.items())) or "None.\n"
    if "--check" in sys.argv:
        same = OUT.exists() and OUT.read_text() == text
        print("docs/names.md is up to date" if same else "docs/names.md is out of date: run tools/names/list.py")
        for k, v in twice.items():
            print("twice:", k, v)
        clash = set(people(groups)) & set(place.values())
        print("named after a place:", clash or "none")
        sys.exit(0 if same else 1)
    OUT.write_text(text)
    print("wrote", OUT, len(text))


main()
