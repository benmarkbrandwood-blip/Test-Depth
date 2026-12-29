#!/usr/bin/env python3
"""File a generated picture under images/ and record its recipe in game/art/pictures.json.

record.py [--dry-run] new  DEST SOURCE_WEBP SEED PROMPT
record.py [--dry-run] local DEST SOURCE_WEBP SEED PROMPT      (drawn with draw_local.py)
record.py [--dry-run] edit DEST SOURCE_WEBP SEED FROM 'camera settings'
SOURCE_WEBP is the file the image tool saved, or the last few characters of its name.
"""
import glob, json, os, shutil, struct, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
BOOK = os.path.join(ROOT, "game/art/pictures.json")
SAVED = os.path.expanduser("~/.claude/projects/*/*/tool-results")


def find(source):
    if os.path.isfile(source):
        return source
    hits = glob.glob(os.path.join(SAVED, "*%s.webp" % source))
    if len(hits) != 1:
        sys.exit("%d saved pictures match %s" % (len(hits), source))
    return hits[0]


def size(path):
    b = open(path, "rb").read(32)
    kind = b[12:16]
    if kind == b"VP8 ":
        return [v & 0x3FFF for v in struct.unpack("<HH", b[26:30])]
    if kind == b"VP8L":
        v = struct.unpack("<I", b[21:25])[0]
        return [(v & 0x3FFF) + 1, ((v >> 14) & 0x3FFF) + 1]
    return [int.from_bytes(b[24:27], "little") + 1, int.from_bytes(b[27:30], "little") + 1]


args = sys.argv[1:]
dry = "--dry-run" in args
args = [a for a in args if a != "--dry-run"]
kind, dest, source, seed = args[:4]
source = find(source)
width, height = size(source)
entry = {"file": dest, "seed": int(seed), "width": width, "height": height}
if kind in ("new", "local"):
    entry.update(model="Tongyi-MAI/Z-Image-Turbo (Apache 2.0)", steps=8, shift=3, prompt=args[4],
                 tool="tools/pictures/draw_local.py, on our own computer" if kind == "local" else "Space mcp-tools/Z-Image-Turbo, gr1_z_image_turbo_generate")
elif kind == "edit":
    entry.update(model="Qwen-Image-Edit-2509 + dx8152 Multiple-angles (Apache 2.0)", steps=4,
                 source=args[4], camera=json.loads(args[5]),
                 tool="Space mcp-tools/Qwen-Image-Edit-Angles, infer_camera_edit")
else:
    sys.exit("first argument is new, local or edit")
book = json.load(open(BOOK)) if os.path.exists(BOOK) else []
book = [e for e in book if e["file"] != dest] + [entry]
if dry:
    print("would copy %s\n  to %s (%dx%d); %d records" % (source, dest, width, height, len(book)))
    sys.exit()
os.makedirs(os.path.dirname(os.path.join(ROOT, dest)), exist_ok=True)
shutil.copyfile(source, os.path.join(ROOT, dest))
os.chmod(os.path.join(ROOT, dest), 0o644)
json.dump(book, open(BOOK, "w"), indent=1)
print("saved %s (%dx%d); %d records" % (dest, width, height, len(book)))
