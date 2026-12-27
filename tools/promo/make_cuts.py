#!/usr/bin/env python3
"""Builds the promo cuts from the game's own clips: python3 tools/promo/make_cuts.py [A|B|C ...]
Renders go to dist/promo/ (git-ignored). Clips are the mp4 masters in ~/spaceship_test/outputs/clips, music is from game/audio/music.
A shot is (clip, start, seconds, caption). A clip name starting with "SLOT:" is a card marking a screen capture still to be made."""
import subprocess, sys, os, pathlib, shutil
ROOT = pathlib.Path(__file__).resolve().parents[2]
CLIPS = pathlib.Path.home() / "spaceship_test/outputs/clips"
FONT = ROOT / "game/art/fonts/VT323-Regular.ttf"
MUSIC = ROOT / "game/audio/music"
OUT = ROOT / "dist/promo"
W, H, FPS = 1280, 720, 24

CUTS = {
 "A": {"title": "A: hunted (30 s teaser)", "music": "dive.ogg", "shots": [
   ("passage_scan", 0, 4, "Something is out there."),
   ("passage_silent-running", 0, 4, "Run silent."),
   ("passage_hunter-closing", 0, 4, "Hide in subspace."),
   ("ship_hunter", 0, 4, "Surface to vent heat..."),
   ("passage_collapse_hunter", 0, 4, "...and they are waiting."),
   ("story_ending-vanished", 0, 4, "Neglect the ship, and it may not come out."),
   ("title_loop", 0, 4, "TEST DEPTH"),
 ]},
 "B": {"title": "B: the story (about 80 s)", "music": "title_1.ogg", "shots": [
   ("intro_04-haldmark", 0, 4, "Nations at war."),
   ("intro_07-declaration", 0, 4, "One experimental ship left."),
   ("intro_08-jump", 0, 4, "It hides in subspace."),
   ("intro_12-under", 0, 4, "You are its Captain."),
   ("face_kovac_nod", 0, 3, "An untested crew."),
   ("face_sato_smile", 0, 3, "A frightening remit."),
   ("room_mess", 0, 3, "Someone aboard is a spy."),   # never put this caption on a crew face
   ("job_j03", 0, 3, "Trader. Bounty hunter. Botanist."),
   ("come_haven", 0, 3, "Tracker. Privateer. Your own way."),
   ("still_events_scanner-room", 0, 3, "Scan the lanes."),
   ("passage_silent-running", 0, 3, "Run silent. Be hunted."),
   ("loop_bar-den", 0, 3, "Listen in the bars."),
   ("loop_dock-brokers", 0, 3, "Trade at the docks."),
   ("story_moon-hollow", 0, 4, "An unlikely ally."),
   ("story_reel-1", 0, 4, "An ancient foe."),
   ("story_reel-4", 0, 4, ""),
   ("story_reel-7", 0, 4, "How will it end?"),
   ("story_ending-vanished", 0, 3, ""),
   ("story_ending-boarded", 0, 3, ""),
   ("story_wave", 0, 4, ""),
   ("still_events_ending-ascended", 0, 4, ""),
   ("title_loop", 0, 4, "TEST DEPTH"),
 ]},
 "C": {"title": "C: play first (screen captures from the game)", "music": "tension.ogg", "shots": [
   ("title_loop", 0, 3, "TEST DEPTH"),
   ("CAP:ship", 0.5, 4, "Command the ship."),
   ("CAP:map", 3.5, 4, "Chart your course."),
   ("CAP:jobs", 0.5, 4, "Take the work."),
   ("CAP:market", 0.5, 4, "Make it pay."),
   ("CAP:bar", 0.5, 4, "Listen in bars."),
   ("CAP:scanner", 3.5, 4, "Watch them. Follow them."),
   ("CAP:silent", 1.0, 4, "Run silent."),
   ("CAP:duel", 0.5, 4, "Fight the jump."),
   ("CAP:boarding", 2.5, 4, "Board them."),
   ("CAP:fight", 2.5, 4, "Keep the crew in heart."),
   ("story_moon-warden", 0, 3, "Find out what the war is for."),
   ("story_wave", 0, 4, ""),
   ("title_loop", 0, 3, "TEST DEPTH"),
 ]},
}

def _derived():
    A = CUTS["A"]["shots"]; C = CUTS["C"]["shots"]; B = list(CUTS["B"]["shots"])
    i = [x[0] for x in B].index("story_reel-7")      # the third Demon clip goes; its caption moves to the next shot
    B.pop(i)
    B[i] = (B[i][0], B[i][1], B[i][2], "How will it end?")
    CUTS["ACB"] = {"title": "A then C then B (third Demon clip removed from B)", "music": None, "parts": [
        ("dive.ogg", A[:-1]), ("tension.ogg", C[:-1]), ("title_1.ogg", B)]}

def run(cmd):
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode: print(" ".join(map(str, cmd))[:300]); print(r.stderr[-800:]); sys.exit(1)

def esc(t): return t.replace("\\", "").replace(":", "\\:").replace("'", "")

def shot(i, clip, start, secs, cap, tmp):
    out = tmp / f"s{i:02d}.mp4"
    dt = ""
    if cap:
        dt = f",drawtext=fontfile={FONT}:text='{esc(cap)}':fontcolor=white:fontsize=54:borderw=3:bordercolor=black@0.8:x=(w-text_w)/2:y=h-110:enable='between(t,0.4,{secs-0.2})'"
    fades = f",fade=t=in:st=0:d=0.3,fade=t=out:st={secs-0.3}:d=0.3"
    vf = f"scale={W}:{H}:flags=lanczos:force_original_aspect_ratio=decrease,pad={W}:{H}:(ow-iw)/2:(oh-ih)/2,fps={FPS},format=yuv420p{dt}{fades}"
    if clip.startswith("CAP:"):
        src = OUT / "cap" / f"{clip[4:]}.avi"
        run(["ffmpeg","-y","-loglevel","error","-ss",str(start),"-i",str(src),"-vf",vf,"-t",str(secs),"-an",str(out)])
    elif clip.startswith("SLOT:"):
        label = esc("CAPTURE SLOT: " + clip[5:])
        vf = f"drawtext=fontfile={FONT}:text='{label}':fontcolor=0xe8c060:fontsize=44:x=(w-text_w)/2:y=(h-text_h)/2,fps={FPS},format=yuv420p{dt}{fades}"
        run(["ffmpeg","-y","-loglevel","error","-f","lavfi","-i",f"color=c=0x101820:s={W}x{H}:d={secs}","-vf",vf,"-t",str(secs),"-an",str(out)])
    else:
        src = CLIPS / f"{clip}.mp4"
        run(["ffmpeg","-y","-loglevel","error","-ss",str(start),"-i",str(src),"-vf",vf,"-t",str(secs),"-an",str(out)])
    return out

def build(name):
    cut = CUTS[name]
    if "parts" in cut:
        files = []
        for k, (music, shots) in enumerate(cut["parts"]):
            CUTS[f"{name}_{k}"] = {"title": "part", "music": music, "shots": shots}
            build(f"{name}_{k}"); files.append(OUT / f"promo-{name}_{k}.mp4")
        lst = OUT / f"list_{name}.txt"; lst.write_text("".join(f"file '{f}'\n" for f in files))
        run(["ffmpeg","-y","-loglevel","error","-f","concat","-safe","0","-i",str(lst),"-c","copy",str(OUT / f"promo-{name}.mp4")])
        for f in files: f.unlink()
        lst.unlink(); print("made", OUT / f"promo-{name}.mp4", "-", cut["title"]); return
    tmp = OUT / f"tmp_{name}"; shutil.rmtree(tmp, ignore_errors=True); tmp.mkdir(parents=True)
    parts = [shot(i, *s, tmp) for i, s in enumerate(cut["shots"])]
    lst = tmp / "list.txt"; lst.write_text("".join(f"file '{p}'\n" for p in parts))
    silent = tmp / "silent.mp4"
    run(["ffmpeg","-y","-loglevel","error","-f","concat","-safe","0","-i",str(lst),"-c","copy",str(silent)])
    total = sum(s[2] for s in cut["shots"])
    final = OUT / f"promo-{name}.mp4"
    run(["ffmpeg","-y","-loglevel","error","-i",str(silent),"-stream_loop","-1","-i",str(MUSIC / cut["music"]),
         "-filter_complex",f"[1:a]atrim=0:{total},loudnorm=I=-18:TP=-2:LRA=7,afade=t=in:d=1.5,afade=t=out:st={total-2.5}:d=2.5[a]",
         "-map","0:v","-map","[a]","-c:v","libx264","-crf","20","-c:a","aac","-b:a","160k","-t",str(total),str(final)])
    shutil.rmtree(tmp)
    print("made", final, total, "s -", cut["title"])

if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    _derived()
    for n in (sys.argv[1:] or ["A", "B", "C", "ACB"]): build(n)
