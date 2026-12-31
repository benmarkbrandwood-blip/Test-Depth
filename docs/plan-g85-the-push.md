# G85: the push, the transducer and the web (spoilers: chapters 5 and 6)

Operator, 2026-12-31. For the next version; no build yet.

## What was asked for

- A lattice in step swallows sideways (transverse) waves, and that is why nobody hears Hollow. It can still send a push (a longitudinal
  wave, a squeeze) along the lattice. The other Moons, once they know to listen, go cold one by one, **for good**, and the five are linked.
- The ship starts a vibration at every world it visits with an **atomic resonance transducer**. When the Moons are linked in quiet
  running they push together, and the resonance beam makes the worlds join the web. Shown on the Ship map.
- Virtual particles line up with the waves of the lattice.
- At Scree, Hollow tells that one of ours worked it out by accident in ancient times, and that on one path the old world rang, with
  power for everybody. It gives a hint about coils and the speed of the electron, and promises the rest if it is linked to the others.
- The natural frequency is the last explanation, ending "This will revolutionise your worlds."

## What is told where

| Where | What |
|---|---|
| Scree, a new lesson before the last ("push") | Two lines of beads: from side to side is swallowed, a push gets through. Hollow has been pushing for a very long time; the ship felt it through the hull. |
| Scree, after the lessons (`moons.json` "after", three pages) | One of yours; the hint (2.188 and 1.094 million metres a second); the transducer. The rest is promised. |
| Each Moon's trial, when it is satisfied (`hand`) | That Moon goes cold for good, and its knock comes up through the deck. |
| Every dock after Scree (event `world_rung`, `moons.rung` in the save) | The world starts to ring. Words only: no reward and no cost. |
| All five together (`moons.json` "together", three pages, after the news card) | The five hear each other; the natural note and why it's pushed at twice; the small particles lining up; the web. |
| The seven worlds, and the wave (`chord.json`) | Each of the seven joins the web; the wave runs along it to every world. |
| Ship map | The transducer in the keel, with the worlds ringing and those in the web. What Hollow said can be read again there. |

**No Moon speaks during Hollow's lessons now except Hollow.** Hearth used to join in, which can't be if Hollow is cut off. The ship
says what it thinks instead. The rules, trials, prices and endings are unchanged. An older save past Scree has the transducer at once.

**The coil is pointed out** (operator, after playing it): the news card says where it is, and the coil and the Ship map's tab pulse until
it is clicked once (`coil_new` in `game/ui/main.gd`; kept in settings.cfg by the game's number, not in the save).

**The cold place and the errand to Cantor may be done in either order** (operator, after playing it). Cantor first: the elder sends the
Captain to the cold place. Hollow first: the elder has other answers (`choir.json` "replies_met", "close_met"), hears about the knocking,
and sends the Captain on to Mirror. What each Moon will want is told by Hollow, who knew them before it went cold, and the Dock page and
the Jobs page say where the proof is to be taken. The Captain isn't made to visit each Moon first.

## The physics, checked

**Ordinary physics:**
- Bohr's electron speed is v = 2.188 x Z / n million m/s (the fine structure constant times the speed of light, for Z = 1, n = 1). So
  hydrogen's second orbit and the fourth orbit of helium with one electron both give 1.094. The game says 1.094, not 1.0924.
- Solids have been made in which sideways waves are stopped and only squeezes pass ("fluid-like" elastic metamaterials, 2016).
- A swing, or any resonator, can be driven by pumping it at twice its own frequency (parametric pumping).

**The game's own (fiction, or a private claim that isn't established):**
- 1.094 million m/s is a speed, not a frequency. Hollow calls it "the speed to look for", never a frequency.
- Four pi times 1.094 million gives 13.75 million as a number, but a speed times a number is still a speed. Hollow states it as the
  lattice's note; that step is the story's.
- A natural note of space near 13.75 MHz, coils that draw power from it, and particles lining up along it are the story's. (Real
  equipment, such as card readers, works at 13.56 MHz, so a small peak near there on an instrument has ordinary causes too.)
- Virtual particles are a way of doing sums in quantum field theory. Seeing them line up like iron filings is a picture, not a result.

## Files

`game/data/moons.json`, `chord.json`, `comms.json`, `lore.json`; `game/core/moons.gd` (`_ring`), `game/core/save.gd`;
`game/ui/hollow_page.gd` (`tale`), `physics_view.gd` (push, wheel, orbits, note, align, and all the drawings now move), `deck_view.gd`,
`pages.gd` (`_transducer_told`). Pictures: `events/transducer`, `events/moons-web`, `deck/transducer`.
