# Plan: boarding and loot (row 7)

**Audit 2026-12-29:** built; the two Snare jobs and the three choices stand. The new job turns and wages (95 cr a day) don't alter a boarding. Newer: catching a stalked ship picks the usual two to go across, as a duel does; ordered prizes, and better scanning and prizes with Haldmark's letter (G61); padded vests and reinforced hatches from the yard, and danger that follows the setting (G62).

**Audit 2026-12-27:** built. Newer: the people robbed are remembered by client; a client is warm for 20 days (pay x110%) after good service and cold for 12 days (x85%) after a forfeit (`game/data/rules.json`, `client_*`). The price in the line below stands.

**Audit 2026-12-24 (night):** the design here is unchanged. Since it was written the game gained rooms to sit in at every place, a letter of marque, grouped career offers and varied crew talk (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24 (evening):** the design here is unchanged. Since it was written the game gained a Signals tab, shift reports, pirate-hunt jobs, a piracy career, a freelance start and a night out in the bar (`plan-g40-playtest-fixes.md`).

**Audit 2026-12-24:** built, with fights in boardings (`plan-g22-brawl.md`). Newer: what a boarding yields now depends on the kind of ship (freighter cargo, courier cash, liner ransom, raider bounty), and robbing a merchant counts against standing with its faction (`plan-g38-piracy.md`). (Earlier audit: 2026-12-20:** built; fights in boardings followed (`plan-g22-brawl.md`).)

The operator asked for this later-chapter item on 2026-12-14.

- **Two new "Snare" jobs.** On the way to the job's destination the Navigator jumps across the target's bow, its drive stops, and the crew go over. No gunnery.
- **Three choices, using the screen that arrival choices use:** how to get in (talk, which needs a die roll; cut the lock, which always works and takes a day; or let them go and lose the job), what to take (only what you came for, or fill your hold too), and how to leave them (air and a working beacon, or silent).
- **Loot never exceeds the free hold.** It costs nothing, so selling it is all gain.
- **It has a price:** morale, standing with the people robbed, pursuit, and (since E7a) notoriety with them. A hunter due on the same journey waits for the next one.
- **Not covered:** the money simulator does not model loot or these jobs, so there is no balance evidence.

## Results, 2026-12-14
Built; full tests pass. The case and save recorded for game 2026 are unchanged, so the save version stays 12. A job that runs out on the watch of its boarding (or of its drone wait, a fault found from step 6) now drops the scene.
