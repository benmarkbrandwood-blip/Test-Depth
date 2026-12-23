# G40: the ship as an encyclopedia (to-do T8)

**Librarian type:** plan
**Status:** built 2026-12-24.

## What it does
Asked about the world on the console ("what is the Combine?", "what are the Moons?", "who are the Choir?", "tell me about Haldmark"), the ship answers from `data/lore.json`: 19 entries (Haldmark, Command, the Concord, the Combine, the Moons and each Moon by name, the Demons, the parasites, the Resets, the Choir, relics, the blockade, Attention, the harmonic, resonance and cold electricity). The answer is written by code, ahead of the model, so the model never writes lore; the model's small talk and the earlier topics are unchanged.

The ship answers as far as it understands, in four stages: **plain** (an instrument; it knows what the Admiralty told the crew and what the charts say), **stirring** (once it has been under; it notices its records disagree), **woken** (after the Waking: the enemy's leaders are hosts of parasites, the Demons stand outside time and reset the world, the Moons are minds that woke it), and **moons** (woken, and a Moon has been met). An entry answers from the latest stage it has, up to the ship's own. The console shows a line "You may ask me about: ..." listing only the subjects it can speak of now.

## Rules kept
The facts are the game's own, from the design (`docs/game-primer.md`, `design-findings-v0.3.md`). Before the Waking nothing is said of parasites as aliens, Demons as beings outside time, the harmonic, or Attention. No seafaring words, nothing of the making of the game (tests check every answer). Asking changes nothing in the game state.

## Not done
Entries for single worlds and places; subjects of the later endings; answers that change after the ship's consent. New subjects are a new record in `lore.json` and cost nothing in code.
