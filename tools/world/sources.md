# Real-system data the builder follows (design 4.3)

The operator decided (2026-12-17) that systems are made from **real planetary-system data**, not from a rule about gas giants and belts. A system may have a giant, a belt, both or neither.

## Sources chosen

1. **Our own solar system.** The pattern: rocky planets inside, a belt near the frost line, giants outside it, an icy belt beyond. Facts of this kind are not owned by anyone; no licence needed.
2. **NASA Exoplanet Archive, "Planetary Systems" table** (DOI 10.26133/NEA12), for the mix and spacing of bodies in published multi-planet systems. The archive asks that use is acknowledged with the standard wording and by citing its current paper (Christiansen and others, 2025; see <https://exoplanetarchive.ipac.caltech.edu/docs/acknowledge.html>, last updated August 2025: check the live page before the credits are final). Individual datasets inside it may ask for their own wording.

## What is taken, and what is not
- Taken: how many bodies, their order from the star, which are giants, rocky, icy or belts, and rough spacing (as bands: hot, temperate, cold, far).
- Not taken: names (the game's systems have their own), exact numbers, any text.
- The archive is not copied into the repository. The builder will hold only the small pattern table it made from it, with the archive row names as references.

## Still to do
- [ ] Pick the systems to follow (for the 12 systems after Grenzstern). Needs the operator's taste: for each, a real system with the wanted mix (design section 8).
- [ ] When the first one is used, add the archive acknowledgement to `game/data/credits.json` (a test checks the credits list; see `docs/plan-g13-credits.md`).

## Proposed systems (2026-12-17, awaiting the operator's veto)
`real_systems.json` lists the twelve proposals with the real system each follows and why; `system_art.py` draws them (SVG per system in `art/`, and `art/sheet.png`). The planet distances and counts are **from memory and approximate**; check each against the archive before a system is built. Moon counts for Ashfall and the 'belt' at Choir's Vigil are invented.
