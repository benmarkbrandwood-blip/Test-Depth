# CLAUDE.md — Starship_Game (working title: TEST DEPTH)

> **Re-read this file and `docs/project-guide.md` at the start of every
> session, and again immediately after any context compaction.**

---

## 1. Project Overview

A single-ship, map-driven, text-console space "U-boat" adventure. The player is the Captain of the experimental ship Siebenschläfer (VB-7), which hides in subspace and must surface to vent heat. Someone aboard is a spy (Act I starter case); jobs, trade and careers fund and shape the ship; the true goal is freeing humanity from Demon-driven, parasite-managed war. The campaign is a time loop (Resets) inside a nearly endless sandbox. LLM-assisted dialogue with the game owning all facts.

## 2. Current Status

**Phase: DESIGN ONLY. No code is to be written until design stage D8 is signed off** (see `docs/plan-game-design.md`).

**Working design (authoritative order):** `docs/design-findings-v0.3.md` > `design-draft-*.md` > the v0.1/v0.2 "Test Depth" docs (idea quarry; read through the file-name map in findings §5).

**Not yet built:** everything.

## 3. Architecture

Not decided. Proposed (unverified): Godot 4 + GDScript, UI-free headless sim core, YAML/JSON content compiled to SQLite, local 4B-class LLM behind a validator. See `docs/design-draft-tech-and-budget.md`.

## 4. Build and Development Workflow

None yet. After D8, each slice feature gets a plan doc and follows `docs/staged_implementation.md`.

## 5. Key Files

| File | Purpose |
|---|---|
| docs/plan-game-design.md | Staged design plan D0–D8 and the question bank |
| docs/design-findings-v0.3.md | Decisions and contradiction fixes (wins on conflict) |
| docs/design-draft-play-structure.md | Session/fail/save/menus, scene engine, deduction ruleset |
| docs/design-draft-tech-and-budget.md | Engine, audio, rating, writing budget |
| docs/Test Depth *.md | v0.1/v0.2 design bible and subsystem docs |

## 6. Constraints and Engineering Notes

- **Operator corrections (keep):** Demons are drawn to **human suffering**, not warmth. Heat is the dive/surface and hunter clock only. The player is the **Captain** (sent by Haldmark Command), not a correspondent. Resets are **complete** (no Strongbox). The *player* learns of the Loop, not the character.
- **8 GB GPU is a requirement.** The LLM is required for free text; chips and authored text must always work underneath.
- The game owns facts; the model only rewords. Spy tells come only from simulation, never scripted betrayals.
- Team: the operator and Claude, part time.

## 7. Known Issues and TODOs

| Issue | Symptom | Status |
|---|---|---|
| Moon motive and Attention drivers after the "suffering" correction are proposals | Findings §2 marks them [PROPOSED] | Awaiting operator (findings §7 F1) |
| All numbers (prices, spy counts, VRAM, latency) are unverified placeholders | Nothing benchmarked or playtested | Open until D8 / spike |
| v0.2 docs contain superseded rules (warmth, Truths T1–T6, sister ship survivors) | Contradictions with findings | Superseded by findings v0.3; originals left intact |

## 8. Working Conventions

- Do not commit unless asked.
- Dry-run before the first write to any file or database.
- Keep diffs small.
- Supersede, don't rewrite, older design docs; record rejected ideas with the mechanism in a sibling doc.
- No code before D8 sign-off.
