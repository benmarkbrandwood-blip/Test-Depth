# G52: packaging and a first beta (operator, 2026-12-27)

Goal: Test Depth installable on Windows, Linux and macOS, and a first group of outside testers.

## What is built
- `game/export_presets.cfg`: three presets (Linux, Windows Desktop, macOS). Each single-file build (Linux and Windows embed the data;
  macOS is one `.app`). Included besides resources: every `*.json` (the game reads its data and picture and clip tables as files) and
  `legal/*` (the credits screen reads the Stability AI licence as a file). Left out: `tests/*`, `play.sh`.
- `tools/release/build.sh [linux|windows|macos|all]`: imports, exports, adds the licence files, `PLAYING.txt` (per system) and
  `FEEDBACK.txt`, packs one file per system into `dist/` (git-ignored) named from `VERSION`, and writes `SHA256SUMS.txt`.
- `VERSION` (`0.1.0-beta1`), `docs/beta/` (the notes that go into each pack; the tester call and the page text are below).
- The Godot 4.8 export templates are downloaded from the official release page into `~/.local/share/godot/export_templates/4.8.stable/`.

## What cannot be done from this machine
- **Signing.** Windows builds are unsigned (SmartScreen says "Windows protected your PC": More info, Run anyway). macOS builds are
  unsigned and not notarized (Gatekeeper refuses a double-click: right-click, Open; the notes say how). Real signing needs a Windows
  code-signing certificate and an Apple Developer account (US $99 a year) on a Mac. For a first beta with a few dozen people the notes are enough;
  for a public release, buy both.
- **Running the Windows and macOS builds.** Only the Linux build can be started here, headless, as a smoke test (`--headless --quit-after`).
  Windows and macOS builds are checked only by their packaging; a tester on each system is the first real test. Ask for one of each.
- **Testing on the operator's screen.** No windows were opened.

## Things to know about the game for testers
- It needs no installer and no internet. Saves and settings are in the user folder (named in `PLAYING.txt`).
- Typing orders and the ship's small talk use a local model through Ollama (`qwen3:4b-instruct`). Without Ollama the buttons do everything, so
  the build ships without it; testers who want free typing install Ollama and run `ollama pull qwen3:4b-instruct`. A graphics card with 8 GB is
  recommended only for that. (Say this plainly on the page: it is a requirement for free typing only.)
- Rendering is OpenGL compatibility, so old machines work.
- The download is about 300 to 330 MB per system (the pictures, clips and music are most of it).

## The beta plan (suggested; the operator decides and posts)
1. **Where:** itch.io, as a restricted draft page with a password, or unlisted. Upload the three files with `butler` (itch's command-line uploader),
   one channel per system (`linux`, `windows`, `mac`), so testers are told of updates. Alternative: a private cloud folder and a link. Do not
   upload anything with the operator's own name in the file properties.
2. **Who:** 10 to 20 people, not family only: a few who like text adventures and strategy games, a few who have never played one (the new-player check,
   `docs/final_todo.md` FT15), at least one on each of Windows and Linux (the Mac build is for family only).
3. **What to ask them to do:** play at least an hour; try the first days (the spy case), then a loan, a hunter, a fight; say where they got lost or
   bored; report anything broken. Questions in `docs/beta/FEEDBACK.txt`. Spoilers are fine in their notes.
4. **Where to ask:** friends and colleagues first; then the Godot, text-adventure and strategy forums or Discord servers that allow asking for
   testers, and the itch.io devlog. Read each place's rules before posting. Never put the operator's real name or email in a public post unless they choose to.
5. **Before the first invite:** the operator plays a full build from a fresh folder on their own machine; fixes the licence-file steps
   (`docs/final_todo.md` FT13 to FT15: legal files, the two waking stings); decides the game's public name (the working title is Test Depth) and the
   bundle id (`com.testdepth.game`, in the macOS preset).

## Call for testers (draft for the operator to edit and post)

> **Looking for testers: a text-and-map space adventure about a ship that hides in subspace**
> You command an experimental ship that must hide from hunters and surface to vent heat. Someone aboard is a spy. Take jobs, trade, run silent, board
> ships, and slowly find out what the war is really for. It plays with buttons and a map; optionally, you can type orders to a local language
> model on your own computer (nothing is sent anywhere).
> Early build for Windows and Linux. About 300 to 380 MB. The Windows version is not signed yet, so Windows will warn you: instructions come in the pack.
> I need people to play at least an hour and tell me where they got stuck, bored or annoyed, and anything broken. A short list of questions comes with the game.
> Reply here or send a message and I will send the link.

## Done check
- [x] Templates installed (2026-12-27); all three exports succeed (`tools/release/build.sh`, 20 seconds each, about 300 to 330 MB packed); the Linux build starts headless without errors (`tools/release/smoke.sh`: SMOKE OK) and its pack holds the data, legal files and clips.
- [ ] The operator has played the Linux pack from an unpacked folder.
- [ ] A tester each on Windows and macOS has started it.


## Decision (operator, 2026-12-27): no public Mac release
The Mac build costs too much to sign and notarize (Apple Developer account, US $99 a year, and a Mac to do it on), so it is **not** offered publicly.
The preset and build stay (`tools/release/build.sh macos`) so family can play it. The preset now signs ad hoc (`codesign/codesign=1`): Godot's own
docs say fully unsigned arm64 code is refused on Apple Silicon, and an ad-hoc signature fixes that, though it is still not notarized, so the
first start needs **System Settings > Privacy & Security > Open Anyway** (`docs/beta/PLAYING-macos.txt`; the older right-click Open
may not work on recent macOS). Windows and Linux are the public releases. The call for testers and the itch page therefore name only Windows and Linux.
See `docs/plan-itch-page.md` for the page and the upload plan, and `docs/tuning-deaths.md` for the settings to change if testers die too easily.
