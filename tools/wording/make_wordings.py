#!/usr/bin/env python3
"""Asks the local model for other wordings of the game's narration lines, for a person to choose from.

Writes candidates only; game/data/narration.json is edited by hand. Run under the GPU lock:
  flock -x ~/.cache/llm-gpu.lock timeout 600 python3 tools/wording/make_wordings.py /tmp/candidates.json [key ...]
"""
import json
import pathlib
import re
import sys
import urllib.request

ROOT = pathlib.Path(__file__).resolve().parents[2]
URL = "http://127.0.0.1:11434/api/generate"
MODEL = "qwen3:4b-instruct"
SEEDS = range(1, 9)

# Several wordings of one meaning each: this is what gets the model to use synonyms and reorder.
# The names here are not the game's, so nothing from an example can pass as fact.
EXAMPLES = [
    ["We have arrived at the station.", "Our journey ends here, at the station.", "The station: we have reached our destination.", "At last the station is ours to walk."],
    ["The water filter is broken.", "The water filter has stopped working.", "We have lost the water filter.", "Something in the water filter has given out."],
    ["You sold 2 Grain for 40 cr.", "2 Grain sold, and 40 cr earned.", "40 cr is yours for 2 Grain.", "The 2 Grain fetched 40 cr."],
    ["Orlo lends you 500 cr.", "You borrow 500 cr from Orlo.", "500 cr, on loan from Orlo.", "Orlo hands over 500 cr as a loan."],
    ["The guard did not see you.", "You went unseen by the guard.", "The guard never noticed you.", "You slipped past without the guard noticing."],
]
HEAD = ("Each group below says one thing in several ways, with different words in a different order. "
        "Say the last line in one new way of your own: use synonyms and change the word order. Keep every name and number. "
        "Add no new facts. Reply with one line only.\n\n")


def prompt(line):
    groups = "".join("Line: %s\n" % g[0] + "".join("Another way: %s\n" % w for w in g[1:]) + "\n" for g in EXAMPLES)
    return HEAD + groups + "Line: %s\nAnother way:" % line


def ask(line, seed):
    body = {"model": MODEL, "prompt": prompt(line), "stream": False, "keep_alive": "60s",
            "options": {"temperature": 0.9 if seed < 5 else 1.1, "num_predict": 50, "num_ctx": 2048, "seed": seed}}
    request = urllib.request.Request(URL, json.dumps(body).encode(), {"Content-Type": "application/json"})
    with urllib.request.urlopen(request, timeout=60) as reply:
        return json.load(reply)["response"].split("\n")[0].strip().strip('"')


def templatize(text, holes):
    """Puts {placeholders} where the sample values stood; None if one was lost. Whole words only,
    so that the "3" of "3 days" is not found inside "350"."""
    for value, name in holes.items():
        text, found = re.subn(r"(?<![\w{])%s(?![\w}])" % re.escape(value), "{%s}" % name, text)
        if not found:
            return None
    return text


def main():
    if len(sys.argv) < 2 or sys.argv[1].startswith("-"):
        sys.exit(__doc__)
    out_path = pathlib.Path(sys.argv[1]).resolve()
    if out_path.is_relative_to(ROOT / "game"):
        sys.exit("write candidates outside the game folder")
    patterns = json.loads((ROOT / "tools/wording/patterns.json").read_text())
    out = {}
    for key in sys.argv[2:] or patterns:
        line, holes = patterns[key]["line"], patterns[key]["holes"]
        kept = []
        for seed in SEEDS:
            version = templatize(ask(line, seed), holes)
            if version and version != templatize(line, holes) and version not in kept:
                kept.append(version)
        out[key] = {"line": line, "versions": kept}
        print("\n%s: %s" % (key, line))
        for version in kept:
            print("   " + version)
    out_path.write_text(json.dumps(out, indent=1))


if __name__ == "__main__":
    main()
