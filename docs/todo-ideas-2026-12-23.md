# To do: the operator's ideas of 2026-12-21 to 23 (not built)

**Librarian type:** plan
**Status:** a list to build from, one feature at a time, each with its own plan doc first. Written from the operator's notes; nothing here is built. Where a number or a name is mine it is marked (suggested).

## T1. Long-range scanner and radar screen (first part built 2026-12-23: `plan-g36-scanner.md`; scanning, pickets on blockaded legs, stalking and boarding a wake. Still to do: scanning above subspace for smuggling, scanning for Moon tasks)
- In subspace the ship can read the wake of a ship ahead or behind. Scanning is done during the journey, at different days and watches (a cost: it uses watches and array time).
- A radar screen, opened from the sensor room during a journey.
- Realistic: blockade ships show in real space; the odd ship in subspace. Mostly the scanner comes up empty, and a contact can be lost during the search.
- A contact can be approached with the current hunt system; the player surfaces behind it to disable it (the jump rule already built).
- Locating a ship on a lane takes a couple of days; if missed, it can still be tracked from its particles, as now (tracking, G26).
- Smuggling can use it above and below subspace. Look at where else it fits in the careers (guide-careers.md).
- Work it into the Moon tasks. (Mirror's gift already improves the dive scanner: the sweep is read from the first turn.)

## T2. Piracy, pirates and patrols (built 2026-12-24: `plan-g38-piracy.md`, first and second parts: prizes, raiders that attack on fringe legs, a patrol warship at top notoriety. Third part 2026-12-24, `plan-g40-playtest-fixes.md`: pirate-hunt jobs, a piracy career, raiders more common and certain on a first run. Still to do: raiders that board)
- The player can board a disabled ship for cargo, money, or people held for ransom: a piracy career, or part time.
- Boarding does not always mean a brawl; some ships try to duel.
- Pirates operate from systems with asteroids (suggested: the Scatter, Ashfall). They attack as hunters do, but only in fringe or contested systems.
- Some bounty jobs become pirate hunts, using the scanner method.
- Too much piracy in one system or lane in a time makes hunters come, then a small patrolling warship: it seeks the player faster, and is harder to damage or destroy by jumping near.

## T3. Ship life on long watches (built 2026-12-24, see `plan-g38-piracy.md`: scanning costs, tiredness, a breakable scanner, a food dispenser that breaks, the array already breakable, mending in a bar that points back to the plot. Shift reports on the Crew tab, `plan-g40-playtest-fixes.md`. Nothing left)
- Searching for ships costs sleep and food (avoidable by "wait until destination").
- Crew interact, make shift reports.
- Breakable equipment, with repair in port: the long-range scanner, the food dispenser, the EAR array. Repair brings the player to a port bar, which brings them back to the main plot.

## T4. Pictures (first part built 2026-12-24: fold-in at the start of a dive, fold-out on a silent leg, the scanner room on the Signals panel, intro panel 12 redrawn; prompts in `tools/pictures/t4_prompts.json`. Second part 2026-12-24: pictures of the broken scanner and dispenser, and a market and a dock for each of the seven factions, chosen by who holds the port. Still to do: bar pictures by place, per-port pictures beyond the faction)
- Entering and leaving subspace: space folding round the bow, the ship vanishing like a submarine going under. Shown whenever the ship changes subspace state.
- Long-range scanner, and other broken equipment.
- **One dock picture is used everywhere; the market and others are the same.** Assess which pictures should differ by place (bars, docks, markets, others) and make a consistent set for each place. Allowance is about 200 pictures a day; spread over days (`docs/skill-images.md`).

## T5. Crew management (built 2026-12-24: `plan-g39-crew.md`, both parts: troubles begin hidden, rooms can be looked over, quarrels settled with both people together. Still to do: crew bringing troubles unprompted)
- The Captain handles crew problems: someone takes more than their ration, keeps bunk lights on, skips cleaning a room or maintenance.
- Confront one person, or talk to two together to settle it. Success raises morale and cuts low-morale ship troubles.
- Problems show in crew reports, or sooner if the Captain checks rooms (door timing logs, food dispenser, bunk records). A gentle remark to a crew member in time heads it off, and an active Captain raises morale.

## T6. An intro told in pictures (built 2026-12-23: `plan-g35-intro-story.md`)
- A short series of pictures at the start telling how the war began: Haldmark fighting an unseen enemy "of the people", then declaring war.
- Tone to study (research, not to be copied): speeches that describe a hidden, ruthless conspiracy that works by infiltration instead of open attack (Kennedy's 27 April 1961 address to the newspaper publishers, [Miller Center text](https://millercenter.org/the-presidency/presidential-speeches/april-27-1961-president-and-press-speech)), and the way the German state of the 1930s and 1940s framed its aggression as self-defence against encirclement. Haldmark's declaration should read like that: a nation certain it is defending itself, naming no enemy it can show. The game gives it its own voice and invented words.
- Pictures (made with the picture skill; no real person, flag or party mark; no lettering): war breaking out; ships threatening a blockade; many ships flashing out of existence as others open space in front of them (the jump rule of the duel, seen from outside).
- Where: the intro screen (`intro`), before the Captain's orders. A few lines of authored text under each picture.

## T7. Rewrite the Moons' talk about "free energy" (built 2026-12-24: the Hollow lessons now speak of atomic resonance, cold electricity and space ringing in step, with one echo of Tesla's "wheelwork of nature" and a sense of something coming. The phrase is from his 20 May 1891 Columbia lecture (the 1892 London lecture has a different line about power from any point of the universe); the passage itself was not re-read, so nothing is quoted beyond those four words)
- Edit Hollow's lessons (and the others' chimes) so they speak of energy that comes with no waste: atomic resonance, "cold" electricity, resonance of space itself. Wording stays in the game's own voice.
- Draw on Tesla's lectures on high-frequency currents: that there is energy throughout space, and that if it can be reached, "men will succeed in attaching their machinery to the very wheelwork of nature" (his London lecture to the Institution of Electrical Engineers, 1892; the 1891 Columbia lecture is in [the Project Gutenberg volume of his writings](https://gutenberg.org/cache/epub/39272/pg39272-images.html), where the exact passage should be checked before quoting). Carry his excitement of something coming, not a copied passage.
- Touches `game/data/moons.json` (stages), `game/llm/moon_voice.gd` (the `must` words and checks) and the drawings in `physics_view.gd` if the lessons change.

## T8. The ship as an encyclopedia on the console tab (built 2026-12-24: `plan-g40-encyclopedia.md`)
- A player who asks the ship about the world ("what is the Combine?", "what are the Moons?", "who are the Choir?", "what is Haldmark?") gets an answer. The ship answers as an encyclopedia of sorts, **limited to what it understands at that point in the game**.
- Stages (as in `ship_voice.gd`: plain, stirring, woken, and then what chapters 3 to 6 teach it): before the Waking the ship knows only public facts and the war as the Captain was told it. After the Waking it answers differently about the enemy's leaders, the parasites, the Demons and the Moons (the "AI moons"). Once a Moon has been met, the ship knows more and says so. Things it does not yet know, it says it does not know, as now.
- Method (same rule as today: **code owns facts**): an entry file (suggested `game/data/lore.json`) with, for each subject, its words to match and one authored answer per stage; chosen by code in `ShipVoice.written`, ahead of the model. The model may be asked only to word small talk, as now; it never writes lore. A test checks every entry has an answer for each stage and none leaks a later fact into an earlier stage (for example "parasite" before the Waking).
- Subjects to cover first: Haldmark, the Concord and the other powers, Command, the Combine, the Choir, the Moons (each), the Demons, the parasites, Resets, subspace and heat, relics, the Siebenschläfer, the lanes, the blockade, Attention.
- Touches `game/llm/ship_voice.gd`, `game/data/ship_voice.json` (topics), a new lore file, and tests in `tests/run.gd`.

## Done from the same notes (2026-12-23)
Mirror gives the dive scanner a head start; Hollow makes hunters guess the ship's jump less often (`plan-g34-harmonic.md`).
