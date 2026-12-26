# G48 / E9: boarding headcount and the elimination deck (built 2026-12-26)

**Librarian type:** plan

From `docs/design-systems-expansion.md` O9 (headcount by ship size), R16 and R19 (fold the minigames into one engine; elimination cards for shadowing and decryption); FT2 in `docs/final_todo.md`.

## Boarding headcount
- `rules.json` `board_party`: how many may go across with the Captain by kind of ship boarded (default 4; freighter, liner, tanker, ferry 4; salvage tug, distress call, raider 3; courier 2). `Bar.limit(game)` reads it while a boarding is being mustered: a Snare job's `boarding.ship` (j22 freighter, j23 courier) or a crippled ship's `prey` kind. `Bar.bring`, `Bar.choosable` and the default party respect it; the Dock says when the ship is small. The data check refuses a boarding with no ship kind in the table.

## The elimination deck (`game/core/deck.gd`)
- One small puzzle for **decryption (M7)** and **shadowing (M2)**: a deck of three good and three bad cards, face down. Cards are struck until only good ones (paid, standing up) or only bad ones (a fine, standing down, no pay) remain.
  - **Strike** a card blind (random).
  - **Study** a day longer: a bad card goes, a day is laid up and paid for, and it counts against the deadline; twice at most.
  - **Talents:** each crew post the kind calls on (cipher: Engineer, First Officer; trail: Security, Navigator) strikes one bad card, once; offered only once the spy case is closed, as with every crew choice. A fitted **decryption core** pod lends one to a cipher.
  - The odds show as a band (slim, even, good, strong), never a number.
- Six new jobs, j213 to j218 (three ciphers, three trails), with a `deck` in place of a `decision`; flavour, heat profiles and the screen (`Pages._cards`, `DeckBand`) are in. The deck is kept flat in `game.deciding` so saves hold it.
- M1 (tracking), M3 (wreck rescue and raid), M5 (inspection) and M6 (blade fight) were already built as their own modules (`hunt.gd`, `boarding.gd` and `expedition.gd`, the Choir and notice checks, `fight.gd`); they were not moved onto a shared engine.

## Test Save
- `core/test_game.gd` now starts the ship at Rafe, where the Snare job to board a freighter is on the board; Saltmere, next door, has the courier job (limit of two).
