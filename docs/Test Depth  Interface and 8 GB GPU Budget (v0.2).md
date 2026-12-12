# 05. Interface, Menus and the 8 GB GPU Budget (v0.2)

Status: brainstorm. Wireframes are layout sketches, not final art. VRAM figures are estimates unless a source is linked, and none have been benchmarked on target hardware.

---

## 1. Interface principles

1. **One frame, many pages.** Every page has the same frame: a status bar, a location image, a content area and the text console. This keeps thousands of locations consistent and cheap to build.
2. **The console is always there.** It is the Leisure Suit Larry-style text line you asked for, at the bottom of every page. Typing is optional; the content area always offers selectable phrases (chips) that fill the console.
3. **Heat is always visible.** The heat gauge is the clock of the game and sits in the top bar on every screen.
4. **Facts are clickable.** Any name, good, person or place in text opens its card. Everything the player learns is saved to the Ship Log.
5. **Nothing top-down except the map.** The map and system ray are the only top-down views, as you specified.

---

## 2. Screen inventory

| # | Screen | Purpose | How reached |
|---|---|---|---|
| 1 | Galaxy map (web) | Choose lanes between systems | Map tab |
| 2 | System ray | Locations from the sun outward | Arrive or open a system |
| 3 | Location page | Image, description, actions, console | Select a location |
| 4 | Market | Buy and sell goods | Location action |
| 5 | Job board | Browse and accept jobs | Location action |
| 6 | Ship overview | Rooms, systems, parts | Ship tab |
| 7 | Room page | One of the ship's rooms | Ship overview |
| 8 | Crew screen | Seven dossiers, schedule, morale | Crew tab |
| 9 | Evidence board | Suspicion matrix and clues | Crew tab, sub-page |
| 10 | Cargo and hold | Hold, cold locker, hidden void | Ship tab |
| 11 | Ledger | Money in and out, forecast | Ledger tab |
| 12 | Ship Log | Everything the player has learned, by Loop | Log tab |
| 13 | Notebook | Free text notes (the Demons can read it in some Loops) | Log tab |
| 14 | Engineering | Heat schematic, venting, gas | Ship tab |
| 15 | Dive planner | Plan a route: heat, days, gas, deadlines | Map |
| 16 | Settings | Storyteller preset, LLM tier, accessibility | Menu |

---

## 3. Layout sketches

### 3.1 The standard frame

```
+----------------------------------------------------------------------+
| Day 41  Cr 4,380  HEAT [#####-----]  Hull 82%  Gas 61%  Crew OK  Loop 1|
+---------------------------------+------------------------------------+
|                                 |  KESTREL DEEP / Dock 3             |
|        LOCATION IMAGE           |  Tidal Reach, tech 4, Marine       |
|                                 |  Mooring 120 cr/day                |
|                                 |------------------------------------|
|                                 |  [Market] [Job board] [Repair]     |
|                                 |  [Talk to dockmaster] [Leave]      |
+---------------------------------+------------------------------------+
| MAP | SHIP | CREW | CARGO | LEDGER | LOG                              |
+----------------------------------------------------------------------+
| > The dockmaster looks at your hull and says nothing.                  |
| > _                                                                    |
|   [ask about jobs] [ask about the strike] [buy gas] [say nothing]      |
+----------------------------------------------------------------------+
```

### 3.2 Market

```
+--------------------------------------------------------------+
| MARKET: Kestrel Deep (Marine)        Hold 31/48  Void 2/6    |
+---------------------+-------+-------+-------+----+----+------+
| Good                | Buy   | Sell  | Stock | Tr | Lg | Heat |
+---------------------+-------+-------+-------+----+----+------+
| Seafood             |  17   |  14   |  60   | v  | OK | 0    |
| Tidal elixirs       |  96   |  80   |  14   | -  | !! | 0    |
| Technology          | 450   | 410   |   3   | ^  | OK | 0    |
| Chemicals           |  58   |  52   |  22   | -  | OK | 1    |
+---------------------+-------+-------+-------+----+----+------+
| Selected: Seafood. Fresh, needs cold locker (8 free).         |
| [Buy 5] [Buy 10] [Max] [Sell all] [Compare nearby]            |
+--------------------------------------------------------------+
```

The Compare nearby button shows prices at systems you have visited, from the Ship Log. It never reveals unvisited markets.

### 3.3 Job board

```
+------------------------------------------------------------------+
| JOB BOARD: Kestrel Deep                                          |
+------------------------------------------------------------------+
| Category   | Brief                    | To          | Due   | Pay  |
| Rescue     | Survivor, drifting relic | Ward 12     | 11 d  | 3,380|
| Cargo      | Medicine x20             | Hallow Quay | 12 d  | 2,632|
| Quiet pass | A witness needs to vanish| Free Port 9 | 14 d  | 4,100|
| Spying     | Watch a dock for 5 days  | Ryke        | 9 d   | 1,900|
+------------------------------------------------------------------+
| Selected: Quiet pass. Secrecy 2, Exposure risk HIGH.             |
| Patron: Mira Vane (met before: yes). Reputation +1.              |
| [Accept] [Ask the patron] [Negotiate] [Back]                     |
+------------------------------------------------------------------+
```

Each row displays the numbers computed by the game. Only the free-text "brief" and any conversation are produced by the language model, and a validator checks them against the job's facts.

### 3.4 Crew screen and evidence board

```
+---------------------------------------------------------------+
| CREW (7)             Morale  Trust  Fear  Suspicion (you)     |
| Rauth   Commander     ####    ###    #     ##                 |
| Teller  Engineer      ###     ####   #     #                  |
| Kovac   Navigator     ##      ##     ##    ####               |
| Vass    Medic         ###     ##     ###   ###                |
| Lindq.  Signals       ###     ###    #     ##                 |
| Okoye   Security      ####    ####   #     #                  |
| Marsh   Quarter.      ###     ###    ##    ##                 |
+---------------------------------------------------------------+
| [Dossier] [Talk] [Duty roster] [Shore leave] [Evidence board] |
+---------------------------------------------------------------+
```

The evidence board shows leaks, canary results and timelines as linked cards. It never says who the spy is; it only records what the player has actually observed.

### 3.5 Ledger

```
+--------------------------------------------------+
| LEDGER  Day 41                                   |
| Income this loop: 28,400      Spent: 24,020      |
| Gas 3,100 | Mooring 2,400 | Parts 6,800          |
| Wages 4,100 | Rations 1,400 | Shore leave 1,600  |
| Forecast: 18 days of cash at current burn        |
+--------------------------------------------------+
```

### 3.6 The Ship Log

| Section | Content |
|---|---|
| Facts | Everything the player has verified, with the source and the day |
| Anchors | Things that did not change between Loops (unlocks after the first Reset) |
| Moons | Trust and trial notes per Moon |
| People | Everyone met, with their persistent job history |
| Loops | What was learned in each Loop and why it ended |

This is the main progression tool. Outer Wilds uses its ship log the same way: the log records discoveries but never solves the puzzles, and it organises information spatially so players can link clues ([H5 Locus](https://h5locus.com/blog/outer-wilds--when-knowledge-becomes-the-only-form-of-progress)).

---

## 4. The console

| Mode | Use |
|---|---|
| Phrase mode (default) | Pick from standard phrases; wording is varied by the model |
| Free text | Type anything; the intent parser maps it to a known action or says it did not understand |
| Command mode | Short verbs (go, buy, accept, look) for fast play |
| Ship mode | Talk to the Ship Mind once it speaks (Level 2 or higher) |
| No-LLM fallback | Fixed phrases and authored text only |

A reminder of the safety design from v0.1: the model parses intent into a structured action, the game decides what is true, and the model rewords the result. A validator rejects any line that states a fact not in the fact list. Ollama's structured outputs support this, because the model can be constrained to return JSON that matches a schema ([Ollama docs](https://docs.ollama.com/capabilities/structured-outputs)).

---

## 5. Accessibility and comfort

- Text size, high contrast and colour-blind palettes.
- Dyslexia-friendly font option.
- Console typing speed and a skip key.
- Full keyboard play; mouse optional.
- All meters have numbers and icons, not only colour.
- A pause-anywhere rule: the game runs in turns and days, not real time.

---

## 6. The 8 GB GPU budget

You said the game requires an 8 GB GPU. The important point is that 8 GB is shared between the game's rendering and the language model, so the model cannot take the whole card.

### 6.1 What the sources say about models

- Qwen3.5-9B at Q4 is about 6.6 GB and is described as the model that stays entirely on an 8 GB GPU at 32K context; Qwen3.5-4B is about 3.4 GB and scores only one point lower on the index used in that comparison ([Pinggy](https://pinggy.io/blog/small_llms_that_fit_in_8gb_memory/)).
- The same source lists smaller options: Nemotron 3 Nano 4B at 2.8 GB and Phi-4 Mini at 2.5 GB ([Pinggy](https://pinggy.io/blog/small_llms_that_fit_in_8gb_memory/)).
- It also lists Granite 4.1 8B at 5.3 GB, where the weights fit but the context does not ([Pinggy](https://pinggy.io/blog/small_llms_that_fit_in_8gb_memory/)).
- Qwen3.5-4B has a cache cost of about 32 KB per token ([Pinggy](https://pinggy.io/blog/small_llms_that_fit_in_8gb_memory/)). At an 8,000-token context that is only about 256 MB.

Model rankings change within months, so treat these as a starting list. The design should be model-agnostic and pinned to a tested version at release.

### 6.2 My suggested budget (estimates, not measurements)

| Component | VRAM (estimate) |
|---|---|
| Desktop and OS | 0.4 to 0.8 GB |
| Game renderer (2D art streamed, UI) | 0.5 to 1.0 GB |
| LLM weights (4B-class, Q4) | about 3.4 GB |
| LLM cache at 8K context | about 0.25 GB |
| Runtime overhead and headroom | 0.5 to 1.0 GB |
| Total | about 5.1 to 6.5 GB |

This fits an 8 GB card with room to spare. A 9B model (6.6 GB) plus the renderer would not leave a safe margin, so I recommend it only as an optional tier for players with more VRAM.

### 6.3 Tiers

| Tier | Hardware | Model | Behaviour |
|---|---|---|---|
| Fallback | No GPU or under 6 GB | None | Fixed phrases, authored text, no free text |
| Standard (the requirement) | 8 GB | 4B-class, one model resident | Intent parsing, rewording, short chat |
| High | 12 GB or more | 9B-class | Richer wording and longer memory |

### 6.4 Rules to keep it within budget

1. One model resident at a time. Use different prompts and JSON schemas for the intent parser, the realiser and the Ship Mind, not different models.
2. Short context: send the current scene's fact list, the last few turns and the persona; not whole histories. Keep history in the game database.
3. No image generation at runtime. All art is pre-generated, so the GPU is not contended.
4. Cache realisations by (beat ID, speaker, mood, seed) so repeated lines cost nothing.
5. Stream text and use a typing animation to hide latency. I have not measured latency, so build a benchmark early and set a time budget per call (for example, intent parse under about 1 second and a line under about 3 seconds on the minimum card).
6. Use a regression suite of scripted conversations. Run it on every model change to catch hallucinated facts.
7. Keep a "no-LLM" mode working at all times; it is also your test baseline.
8. Check each model's licence for redistribution before bundling. Ship through Ollama or embed llama.cpp; embedding avoids asking players to install anything else, but supporting an Ollama endpoint by configuration is the cheapest first step.

### 6.5 Disclosure

If the game ships on Steam with generative AI for content or live-generated text, there are disclosure requirements ([Steamworks](https://partner.steamgames.com/doc/gettingstarted/contentsurvey)). Plan the pre-generated art and the live text as two separate disclosures.

---

## 7. Build order (updated)

1. Economy and job simulator, no graphics (03).
2. World generator with 300 to 400 systems and the map view (04).
3. The standard frame with market, job board and console, no LLM.
4. Ship rooms, crew and spy logic.
5. LLM layer on top, with the fallback preserved.
6. Reset and Ship Log (02).
7. Art pipeline and anchors.
8. Scale to 3,000 systems.
