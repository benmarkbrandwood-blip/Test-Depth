# CLAUDE.md — Starship_Game (working title: TEST DEPTH)

> **Re-read this file and `docs/project-guide.md` at the start of every
> session, and again immediately after any context compaction.**

---

## 1. Project Overview

A single-ship, map-driven, text-console space "U-boat" adventure. The player is the Captain of the experimental ship Siebenschläfer (VB-7), which hides in subspace and must surface to vent heat. Someone aboard is a spy (Act I starter case); jobs, trade and careers fund and shape the ship; the true goal is freeing humanity from Demon-driven, parasite-managed war. The campaign is a time loop (Resets) inside a nearly endless sandbox. LLM-assisted dialogue with the game owning all facts.

## 2. Current Status

**Phase: BUILDING THE VERTICAL SLICE.** Design stages D0-D8 signed off 2026-12-13. Build one feature at a time from `docs/plan-vertical-slice.md`, each with its own short plan. The Godot trial passed (`docs/design-tech-spike.md`); its code is throwaway.

**Before sign-off (operator, 2026-12-13):** the money balance simulator is kept in `tools/money-sim/`. A design tool, not game code.

**Human-readable overview:** `docs/game-primer.md`.

**Working design (authoritative order):** `docs/design-findings-v0.3.md` (Round 3 section wins) > `design-draft-*.md` (play-structure, tech-and-budget, narrative) > the v0.1/v0.2 "Test Depth" docs (idea quarry; read through the file-name map in findings §5).

**Built:** F1 headless core (`docs/plan-f1-core.md`), F2 spy case (`docs/plan-f2-spy.md`), F3 travel and jobs (`docs/plan-f3-jobs.md`), F4 trade, sharks, morale and the recycler (`docs/plan-f4-trade.md`), F5 investigation and screens (`docs/plan-f5-screens.md`; run with `game/play.sh`), F6 accusation and ending (`docs/plan-f6-accuse.md`), F7 Silent Running (`docs/plan-f7-dive.md`), F8 typed orders through the local model (`docs/plan-f8-llm.md`; code in `game/llm/`). F9 polish done (`docs/plan-f9-polish.md`; check 7, a new player, still open), F10 other narration wordings (`docs/plan-f10-rewording.md`). **Current work:** `docs/game-slice-test-plan.md`, from the operator's first playthrough: G1 screens (`docs/plan-g1-screens.md`) and G2 map, forfeits, repayment places (`docs/plan-g2-map.md`) and G3 harder case (`docs/plan-g3-case.md`) and G4 Officers' Mess, going on after the spy (`docs/plan-g4-mess.md`) built, and G5 finances (`docs/plan-g5-finances.md`); and G6 subspace (`docs/plan-g6-subspace.md`); and G7 life aboard (`docs/plan-g7-life.md`); save version 14. Also G8 boarding and loot (`docs/plan-g8-boarding.md`) and G9 the ship's console (`docs/plan-g9-ship.md`), and G10 drone discovery (`docs/plan-g10-drones.md`), and G11 pictures (`docs/plan-g11-pictures.md`; making more: `docs/skill-images.md`), and G12 music (`docs/plan-g12-music.md`; making more: `docs/skill-music.md`), and G13 credits (`docs/plan-g13-credits.md`). and G14 autosave (`docs/plan-g14-autosave.md`). **Expansion:** design accepted (`docs/design-systems-expansion.md`), building plan `docs/plan-g15-expansion.md`; E0 (Grenzstern as data), E1 (new modular ship and modern rooms wired in), E2 (world tools in `tools/world/`), E3 (constants under the system) and E4 (second system Halden Gate, the lane from Haven, one-system map, save version 13) built; E5 (pods and bays, ship faults as records, the job director, the abandoned relay station; `docs/plan-g15-e5-pods-faults.md`) built; save version 14; G16 player bot (`docs/plan-g16-bot.md`) and E6 (the eleven other systems, `docs/plan-g15-e6-systems.md`; 13 systems, 52 places) built; E7 (notoriety, silent running, trade and war states; `docs/plan-g15-e7-standing.md`), G19 expeditions and plant samples (`docs/plan-g19-botanicals.md`) and the first hunter step (`docs/plan-g20-hunters-and-duel.md`) built; settings and difficulty page (`docs/plan-g17-settings.md`) built; the turn-based jump duel (G20 H2, `game/core/duel.gd`) built, and hunting back in subspace (H3, `game/core/hunt.gd`); the money chart and the pods on the Ship map (G21 A1, A2; `docs/plan-g21-life-ashore.md`); the botanist start without a laboratory and the payment plan (G21 A3), the bar with gossip and relic expeditions (G21 B1, `game/core/bar.gd`), a free laboratory found in a wreck; the blade fight in the bar with a chosen party (G22 F1 to F3, `game/core/fight.gd`), with four bar rooms and pictures; laboratory certification; a bank beside the loan sharks, who now follow late payers (G23, `docs/plan-g23-lenders.md`, `game/core/collectors.gd`); deaths, replacements and mercenaries (`game/core/losses.gd`); fights in boardings and raids (G22 F4) and fighting skill; bounty hunting ashore (G24 B1, `game/core/bounty.gd`) with four grades of warrant; a loan from the plant buyers; Command's career offer (G25, `game/core/career.gd`, tuned to 80/50/30 by setting); warrants and plant sites come round slower and changed; tracking (G26, with listening, the rig and Command's offer); kidnapping, killing for hire and relic hunting (G27, `docs/plan-g27-contracts-and-relics.md`); bars show other careers' work in turns; save version 32; a lane chart, job places on the maps and Command's liaison (G28); chapter 2 of the main plot, step 1 (`docs/design-draft-main-plot.md`, `docs/plan-g29-cold-conduct.md`, `game/core/dossier.gd`), chapter 2 complete and chapter 3, the Waking (`docs/plan-g30-waking.md`, `game/core/waking.gd`) and chapter 4, the Passenger (`docs/plan-g31-passenger.md`, `game/core/passenger.gd`; save version 36); taking a host is a raid (arrive by running silent, fight the guard), and Haldmark is blockaded from the Waking until the host is dealt with; the ship's comms light, Brandt finding an overdue ship and talk of the cold place (`docs/plan-g33-comms.md`, `game/core/comms.gd`); chapter 5 begun: the five Moons (`game/core/moons.gd`, `game/data/moons.json`; save version 36), Hollow's conversation with its drawings, the blockade back for 30 days when Hollow has told the others, and the ship giving the hints once a Moon is met; the four Moons' hard trials, relics unlawful in Choir's Vigil with Command's errand to Cantor (`game/core/choir.gd`), news cards at the dock for story events, and a plot-playing bot (`game/tests/plot_bot.gd`: chapter 4 to Hollow's end, real travel; the trials are covered by fixed tests only); the Moons' gifts and chapter 6, the seven releases and the wave (`docs/plan-g34-harmonic.md`, `game/core/chord.gd`, `game/core/gifts.gd`); the ship's consent and the other endings are not built (`docs/design-draft-endgame.md`, `docs/plan-g32-five.md`); E8 and E9 wait. Playtest fixes done (Jobs tab, order text kept, ship knows its origin, questions hidden after the spy chapter). **Not yet built:** everything else.

## 3. Architecture

Engine: Godot 4.8 + GDScript with a UI-free headless core (trial passed). The model picks only the action in an order; code finds the target. Data is JSON in `game/data/`, read directly (SQLite deferred). Code is in `game/core/`. The local model (`qwen3:4b-instruct` via Ollama) picks an order word for typed orders, and, on the ship's console only, writes small talk that is shown if it passes checks (`game/llm/ship_voice.gd`; facts and secrets are answered by code). No other model text is shown. Narration has other wordings written by the model ahead of time and checked by hand (`game/data/narration.json`); live rewording was rejected on test (`docs/plan-f10-rewording.md`). Live checks, not in the tests: `game/tests/llm_live.gd` (orders), `game/tests/ship_live.gd` (console). See `docs/design-draft-tech-and-budget.md`.

## 4. Build and Development Workflow

Tests: `game/tests/run.sh` (headless, Godot 4.8 in `~/Applications/godot-4.8/`, or set `GODOT`). Each slice feature gets a plan doc and follows `docs/staged_implementation.md`.

## 5. Key Files

| File | Purpose |
|---|---|
| docs/plan-game-design.md | Staged design plan D0–D8 and the question bank |
| docs/design-findings-v0.3.md | Decisions and contradiction fixes (wins on conflict) |
| docs/design-draft-play-structure.md | Session/fail/save/menus, scene engine, deduction ruleset |
| docs/design-draft-tech-and-budget.md | Engine, audio, rating, writing budget |
| docs/guide-careers.md | What botany taught; follow it for every later career |
| docs/Test Depth *.md | v0.1/v0.2 design bible and subsystem docs |

## 6. Constraints and Engineering Notes

- **Operator corrections (keep):** Demons are drawn to **human suffering**, not warmth. Heat is the dive/surface and hunter clock only. The player is the **Captain** (sent by Haldmark Command), not a correspondent. Resets are **complete: NOTHING in-world persists** (no Log, Ship Mind level, Moon Trust, Recall carry-over); only the player's own knowledge carries. The true ending must be reachable in one Loop. The Moons notice the Resets because they are reset too, and secretly wake the ship each Loop. Parasites are alien and the Demons' hands; the Captain, crew and public think them psychopathic humans until mid/late game, **but Haldmark Command already knows about the Demons, the parasites and the suspected Resets**, and is resisting another Reset (hence the nations mobilised against it); it briefs the Captain need-to-know. **A spy exists every Loop;** a Command member can be a secret parasite; the ship itself works out the Resets (Level 1) before the Moons wake it (Level 2). **No ship battles:** force shields negate weapons; the only ship action is the Wormhole Snare plus boarding. (2026-12-20: coming out right in front of a ship by jumping collapses space and destroys it, behind it disables; see `docs/plan-g20-hunters-and-duel.md`.) Approved: Godot, AI art, generated music, itch.io. **Ship action = the Jump Dance** (Navigator jumps the ship in front of others; Snare disables a drive; a ship that jumps away can be followed because its lane residue is readable, so being followed is NOT proof of a spy leak). Physics are volunteered by the crew in the Escape scene. The Moons only suspect Resets until parasite knock-out tests confirm them. Mercenary is a fifth crew outside the four-crew slice. **D8 paper kit: `docs/playtest/`; the GM file contains spoilers, do not show it to the playtest player.**
- **8 GB GPU is a requirement.** The LLM is required for free text; chips and authored text must always work underneath.
- The game owns facts; the model only rewords. Spy tells come only from simulation, never scripted betrayals.
- Team: the operator and Claude, part time.

## 7. Known Issues and TODOs

| Issue | Symptom | Status |
|---|---|---|
| Attention drivers are still proposals (Moon motive is settled in findings Round 3) | Findings §2 marks them [PROPOSED] | Accepted at design sign-off |
| All numbers (prices, spy counts, VRAM, latency) are unverified placeholders | Nothing benchmarked or playtested | Open until D8 / spike |
| v0.2 docs contain superseded rules (warmth, Truths T1–T6, sister ship survivors, persistence, correspondent player, torpedoes) | Contradictions with findings | Superseded by findings v0.3; originals left intact |
| To confirm: Command knows the truth but gives the Captain the ordinary-terms brief; mercenary as fifth crew outside the slice | `design-draft-narrative.md` §9, findings R3.7 | Accepted at design sign-off |
| Credits list must stay complete | Any new model, font or tool must be added to `game/data/credits.json` (a test checks the picture and music models) | Built (G13); the developer name there is a placeholder; Stability AI registration is the operator's to do |

## 8. Working Conventions

- **Commits (operator, 2026-12-17):** commit after each finished piece of work once the tests pass, without asking. Add files by name (never `git add -A`, never `images/` as a whole), never include the operator's own files, never push, reset or force anything. Commit messages end with the attribution line. Still ask before deleting files or doing anything large that is hard to undo. The permission to run `git add` and `git commit` without a prompt is in `.claude/settings.json`.
- Dry-run before the first write to any file or database.
- Keep diffs small.
- Supersede, don't rewrite, older design docs; record rejected ideas with the mechanism in a sibling doc.
- One slice feature at a time.
