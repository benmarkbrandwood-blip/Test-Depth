# G50: a warship for the pirate who works one area too long (built 2026-12-27)

**Librarian type:** plan

Asked for by the operator: "make the warship response for a player that pirates the same area too long".

- **Count:** every action that ends in a boarding (`boarded`) or a looting (`looted`) adds one to the **system** the ship is in (`Scanner.note_piracy`, saved in `game.matters.piracy`, no version change). The count falls by one for every 12 quiet days (`scanner.json` `area.forget_days`). A boarding and a looting in one action count once.
- **Warning:** at 2 a news card (`area_watch`, level 1): the authorities there are watching for a ship like yours.
- **Warship:** at 3 a second card with the warship's picture (`things/warship`): a warship is posted for the pirate. From then on, every run into or out of that system meets it 80 times in 100 (`area.percent`), whoever's ships were robbed. It is the same warship as the faction patrol (`Scanner.patrol`): it opens the silent-running scene, is shielded (disabled rather than destroyed if the jump duel is won) and is harder to hide from. The scene shows the warship picture instead of the plain patrol ship (`voyage.area = 1`).
- **Way out:** stop robbing in that system; the count fades in 12 days a step (36 days from 3 to 0). Other systems are not affected.
- The faction patrol (notoriety 4 with one faction) is unchanged.
- Tests: `test_area_warship`. A clip of the warship (`ship_warship`) and the seven release clips are also in the game (see `docs/skill-video-clips.md`).
- Not done: a warship that follows into the next system; a way to pay it off.
