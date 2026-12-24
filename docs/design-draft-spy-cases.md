# Ship rooms and the seven spy cases (draft)

**Audit 2026-12-24 (night):** the design here is unchanged. Since it was written the game gained rooms to sit in at every place, a letter of marque, grouped career offers and varied crew talk (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24 (evening):** the design here is unchanged. Since it was written the game gained a Signals tab, shift reports, pirate-hunt jobs, a piracy career, a freelance start and a night out in the bar (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24:** the evidence was checked by simulation (`game/tests/evidence_sim.gd`, `plan-g37-lenders-and-last-call.md`): with unlimited looks every case is solvable at level 3 against the spy alone, and a budgeted Captain reaches the right accusation by day 15 at six looks a day (raised from five), equally for all four spies. If the deadline passes with nobody named, the Captain is now asked to name the spy (the last call) before the game ends. The cases below are otherwise as drafted.

**Audit 2026-12-24 (later):** rechecked after the later changes (raiders, crew matters, faults): the cases, rooms and evidence are unchanged.

**Librarian type:** plan
**Status:** DRAFT, 2026-12-13. **Spoilers for any future paper play.** Untested except where noted. Names marked (new) are suggestions. Builds on Design Bible §3.4 and §9, `design-draft-play-structure.md` §9, `game-primer.md` §4.

## 1. Rooms

The Design Bible already lists **13 rooms**; the paper plays used a cut-down 7. Real submarines also have a wardroom, captain's stateroom, heads (washrooms) and escape trunk ([PBS NOVA](https://www.pbs.org/wgbh/nova/subsecrets/spriberlortber.html)); NASA habitat studies group galley, quarters, hygiene, exercise and recreation, with airlock and medical areas ([NASA study](https://ntrs.nasa.gov/api/citations/20210020781/downloads/Habitable%20Working%20and%20Living%20Spaces%20in%20the%20Deep%20Space%20Science%20Vessel.pdf)).

| # | Room | Source | What it does in a case | Logs or traces |
|---|---|---|---|---|
| 1 | Control Room | Bible | Command console, intercom | Control watch log, intercom, integrity |
| 2 | Chart Room | Bible | Lanes and route | Chart console |
| 3 | Keel | Bible | Drive core | Door, power draw, drive-log cartridges |
| 4 | Lung | Bible | Heat management | Heat sensors, door |
| 5 | Mess and Galley | Bible | Meals, cold locker | Dispenser, cold-locker door |
| 6 | Bunks | Bible | Lockers, sleep | Bunk monitor |
| 7 | Sick Bay | Bible | Treatment | Dispensary log |
| 8 | Signals Room | Bible | Only outward link | Transmission log |
| 9 | Cargo Hold and Smuggler's Void | Bible | Freight, hiding places | Door |
| 10 | Workshop and Stores | Bible | Parts, tools, armoury cage | Tool and armoury ledger |
| 11 | Core Locker | Bible | Ship Mind hardware | Power, telemetry store |
| 12 | Boat Bay (with airlock) | Bible | Tender, boarding, leaving the ship | Lock cycles |
| 13 | Aft Compartment | Bible | Opens by story | none until opened |
| 14 | **Rec Room** (new, operator) | new | Off-watch talk, games, gossip; where "about another person" questions come from | Game scoreboard with timestamps (soft alibi) |
| 15 | **Captain's Cabin** (new) | research | Player's desk; the evidence board screen lives here; private conversations | none |
| 16 | **Head** (toilet; new) | operator, research | The one place with no record of who | none |
| 17 | **Brig** (new) | needed by the escort | Holds the accused until the station | Door |
| 18 | **Sensor Room** (new) | operator | Listening: what is out there (Signals is for talking) | Contact log, sensor settings |
| 19 | **Body Hygiene Unit** (showers; new) | operator | Where residue is washed off; wet towels, clogged drain | Water use per watch |
| 20 | **Water Recycling** (new) | operator | The water loop for the whole ship | Filter changes, purity, flow |
| 21 | **Life Support** (new) | operator | Air, scrubbers (the Lung is heat; this is breathing) | Air quality by deck, scrubber load |
| 22 | **Fuel Pods** (new) | operator | Accelerant for thrust in normal space | Pod levels, valve log |

**Is it enough?** Easily: 22 rooms for 7 crew and a mercenary. The first slice should open about 8: Control, Chart, Keel, Mess, Bunks, Cargo, Rec Room, Captain's Cabin. Small systems rooms (20-22) can be inspect-only, with no schedule, to save art and text. The "Officers' Cabin" of the paper plays can merge into the Captain's Cabin or become Rauth's cabin.

**Fuel pods give fuel a place.** Findings §5.1 already lists Fuel/Charge as a hidden variable. With pods aboard, decide in the trade-loop work whether the player sees it and pays to refuel.

Deck plan: `ship-map.svg`.

## 2. Logic shared by all seven cases

1. The spy is at every incident. Four incidents, each in a different room that fits the spy's skill.
2. **Four-suspect slice** (verified by script in Case B): three suspects open at the first two incidents, two at the last two.
3. **Seven suspects** (checked arithmetically, not played): open sets of 4, 4, 4 and 3. Call the six innocents a-f. Incidents clear {a,b,c}, {c,d,e}, {a,b,f}, {c,d,e,f}. The first two do not solve it, the last two do, and dropping any one still does.
4. Four evidence types: TEL (log against claim), PHY (trace plus a matching item, with a second innocent owner), TES (sighting or habit), BEH (confrontation).
5. Every innocent secret is present in every case, so the secret never identifies the innocent.
6. Every report, gossip item and opinion is spread so that who speaks does not mark the spy.
7. All ship records exist and may waste an attempt (play-structure §9.9).

## 3. The seven cases

Incident 4 in every case is an attempt to cover the trail or to deliver the ship.

| Spy | Why | Incidents (room) | Trace (innocent who shares it) | Lies typically about | Own innocent-looking secret |
|---|---|---|---|---|---|
| **Rauth** | Family held as leverage | Surfacing order altered (Control); lane to a "convenient" site (Chart); sealed-order safe copied (Captain's Cabin); boat lock readied (Boat Bay) | Seal wax and black polish (Okoye) | Being on watch | Scuttling orders |
| **Teller** | Believes sharing the drive ends the war | Heat sensor offset (Lung); drive log copied (Keel); schematics packed (Workshop); core readout sent (Core Locker) | Blue thread sealant (Kovac) | Being asleep | Private second drive log |
| **Kovac** | Gambling debt | Route edited (Chart); beacon hidden in freight (Cargo); transmission window booked (Signals); telemetry wiped (Control) | Pencil graphite (Rauth) | Being in the Mess | Sells private charts |
| **Vass** | The Combine holds Vass's daughter | Medical record altered (Sick Bay); sedative in the meal (Galley); infection assays sent (Signals); a crew member kept unfit for watch (Sick Bay) | Antiseptic residue (Marsh) | Treating a patient | Secret assays and stimulants |
| **Lindqvist** | Believes Lindqvist is ending the war | Burst at surfacing (Signals); intercom tapped (Control); route overheard and sent (Chart); receiver rewired (Core Locker) | Copper offcuts and contact cleaner (Teller) | Checking the equipment | Messages to a lover (look identical to bursts) |
| **Okoye** | Still on Combine retainer | Weapon or tool missing (Workshop); cartridge stolen (Keel); door sensor disabled (Cargo); override used (Control) | Gun solvent (Rauth) | Doing rounds | Prayer and an unlisted sidearm |
| **Marsh** | Infected, not fully in control | Cold-locker contamination (Galley); water supply dosed (Water Recycling); heat vents blocked (Lung); hatch unsealed at night (Aft) | Frost and cold-case residue (Vass) | Cooking; often cannot remember | The stowaway child in stores |

**Case notes**
- **Rauth:** the strongest moral case. Confronted with proof, Rauth can be offered help for the family.
- **Teller:** the ship needs its engineer to reach the station. The Captain must choose between the brig and Teller working under guard.
- **Kovac:** the same, for the navigator: no Jump Dance from the brig.
- **Vass:** with the medic confined, injuries and infections go untreated until the replacement.
- **Lindqvist:** with signals dark, no port clearance and no warnings.
- **Okoye:** the Captain has no security officer to guard Okoye. Who holds the key is a scene.
- **Marsh:** parasites are not yet known to the Captain at this point, so it reads as a breakdown. The child stays aboard after Marsh leaves. If Marsh is innocent, the child is the best red herring.

## 4. After the accusation: escort and replacement

**Operator decision (2026-12-13): the spy is escorted off the ship in every case, and a replacement is needed at the first station or soon after.** This narrows Bible §9.3: flight, hostage, attack and plea remain as **how the confrontation plays**, but every ending removes the spy. A spy who flees in the boat leaves no escort scene and also no boat.

**The handover.** At the first station the spy goes to Liaison Brandt, Deep Office. Brandt may be clean or a parasite host this Loop, so the spy may vanish, or return later working for the other side.

**Until the replacement arrives** the post is empty: the matching station in scenes runs at a penalty, and the Captain may assign another crew member at a worse skill.

| Post lost | Candidate A (new) | Candidate B (new) |
|---|---|---|
| First Officer | **Leutnant Ines Haro**: sent by Command, young, by the book. Writes reports to Brandt on the Captain | **Old Matthis Krol**: retired bosun found on a station, knows every trick. Drinks |
| Engineer | **Joris Bakker**: drydock hand who has never seen a drive like this. Forged a certificate | **Ume Castell**: Foundry drive designer, brilliant and proud. Wants the drive's secrets for the Foundry |
| Navigator | **Sefa Anand**: Free Ports lane pilot. Owes the Syndicates a run | **Piet Varga**: ex-fleet navigator, slow and exact. Will not fly lanes that are not on a chart |
| Medic | **Dr. Oren Tal**: struck-off station surgeon, very good. Why the licence went | **Medic Lio Ferran**: young field medic, honest, limited. Faints at surgery |
| Signals | **Nils Quist**: bored, brilliant relay operator. Keeps copies of everything | **Ada Morrow**: careful ex-customs listener. Informs when the law is broken |
| Security | **Hedda Brun**: ex-station marshal. Still wanted in one system | **Dov Rennick**: dock enforcer, strong and cheap. Loyal to the best offer |
| Quartermaster and Cook | **Pim Oduya**: cheerful trader steward. Skims a little | **Mother Sel**: Cold Choir galley sister, thrifty. Brings the Choir's opinions |

**The Captain chooses one of two** (operator decision, 2026-12-13). Each pairing trades skill against trouble, and each candidate has a private thing that can matter later.

**Jessa Reck** still joins at the first station as the extra hand (mercenary). She is not a replacement, though she can stand in for Security until Brun is found. Two strangers arriving together raises Exposure sharply, which is worth a scene.

**Replacements** cannot be the Act I spy. Any of them may be a later plant (findings R3.7). Each needs a voice card, portrait and bio, though only one appears per Loop: that is fourteen candidates to write, though a Loop meets two at most per post. Ship one post (two candidates) in the slice.

## 5. Open questions

1. Is a 17-room ship right, or should Washroom and Brig be scenery, not rooms with actions?
2. **Settled:** after a wrong accusation there is a **50% chance** the accused also leaves at the station, and the Captain then chooses a replacement for that post too. Otherwise they stay, with Trust broken. The real spy is still aboard.
3. If no accusation is made by the deadline, what happens to the spy and the post?
4. Can the Captain keep the spy aboard (turn them into a double agent)? The decision above says no for now.
5. **Settled:** a choice of two candidates.

## 6. Crew strengths (parked for later design)

The operator wants strengths for tense scenes like silent running, as a crew system of our own. For reference only: *Silent Hunter III* tracks crew morale, fatigue and qualifications ([preview](https://www.simhq.com/_naval/naval_016p.html)), and *Silent Hunter 5* has officers spend morale on unlockable abilities ([forum](https://www.subsim.com/radioroom/showthread.php?p=1507528)). **Do not copy either.** Search summaries only; pages not opened.

Directions to choose from, none decided:
1. **Strengths are what a person notices.** Teller hears the drive change, Lindqvist hears a ping before the instruments, Okoye spots a weapon. The reward is information, which also feeds deduction.
2. **Each person has one thing only they can do in a crisis, at a personal price** (a secret risked, a rule broken, an injury).
3. **Trust decides what they volunteer**, so looking after people is the upgrade path.
4. **Strain is a story state** ("shaken", "hasn't slept"), not a bar, cleared by time in the Rec Room, a meal or a talk.

My suggestion: combine 1, 2 and 3.
