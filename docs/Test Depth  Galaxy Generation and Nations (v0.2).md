# 04. Generating Thousands of Systems and Assigning Worlds (v0.2)

Status: brainstorm. Counts and percentages are placeholders for tuning. Claims from research carry links; the rest is my design suggestion.

---

## 1. The answer in one paragraph

Do not hand-make thousands of systems. Make a deterministic generator that turns one galaxy seed into every system, lane, nation border and market, then hand-author the places the story needs (anchors) over the top. Store only what the player changes. This is the same recipe as Elite: a single seed run through a fixed algorithm creates each planet's position, prices, name and description, so no extra memory is needed to store the planets ([Wikipedia](https://en.wikipedia.org/wiki/Elite_(video_game))). Elite Dangerous layers handcrafted overrides on top of its procedural galaxy, including 160,000 known stars ([Elite Dangerous Wiki](https://elite-dangerous.fandom.com/wiki/Galaxy)). That hybrid is what we want.

---

## 2. Scale targets

| Tier | Systems | Purpose |
|---|---|---|
| Prototype | 300 to 400 | Prove the loop, the economy and the job engine |
| Release target | 2,000 to 3,000 | The "thousands" in your brief |
| Architecture limit | 5,000 | Make sure nothing breaks if you decide to grow |

A player visits perhaps 100 to 200 systems per Loop. The rest is a living backdrop, so the generator creates a system's detail only when first needed (lazy generation), then caches it.

Rough storage: at about 3 KB of structured data per system, 3,000 systems is under 10 MB. The cost is not data; it is art and testing.

---

## 3. The hierarchy

```
Galaxy (seed)
  Region (about 12 to 16, each with a nation or bloc)
    Cluster (about 20 to 40 systems, a local trade neighbourhood)
      System (one sun, 1 to 9 locations on the ray)
        Location (world, moon, station, relic, wreck, field)
          Market + Job board + Hooks + Image card
```

Seeds are derived by hashing: `system_seed = hash(galaxy_seed, system_id)`, and `location_seed = hash(system_seed, slot)`. Every property is a pure function of the seed, so a reload or a Reset can reproduce or deliberately re-roll it.

---

## 4. The generation pipeline

1. **Anchors first.** Place hand-authored systems: Haldmark's home, the five Moons, the prologue yard, key relic sites. These are the constants in 02 and are never re-rolled by a Reset.
2. **Positions.** Sample points with Poisson-disk (blue-noise) sampling, so systems are evenly spread and no two sit on top of each other. Purely random placement leaves odd clusters and gaps; the original Elite had systems more than 7 light years from any neighbour, and a trapped traveller with no way out ([Wikipedia](https://en.wikipedia.org/wiki/Elite_(video_game))).
3. **Lane graph (the web).** Compute a Delaunay triangulation, then keep the Gabriel-graph edges (which gives an average of about three lanes per system and a web-like look). Add 5 to 10 percent long express lanes. Finally, run a minimum spanning tree pass to guarantee the whole network is connected. No unreachable islands.
4. **Lane properties.** Each lane gets length (dive days), heat per day, stability and age. Old lanes are cheap but unstable. Chokepoints (bridges in the graph) are flagged for border gates and war fronts.
5. **Territory.** See section 6.
6. **Bodies on the ray.** Each system gets 1 to 9 locations ordered from the sun. Plausibility rules: ocean and garden worlds only in the habitable band, gas giants beyond it, stations near populated bodies, relics anywhere, wrecks near contested lanes.
7. **Economy.** Pick an archetype per populated location from body type, nation preference and tech level (file 03). Then check every commodity has a producer within about six lane hops, and nudge if not.
8. **Hooks.** Attach zero to three hook tags to each system (for example "dormant relay", "famine", "defector rumours"), drawn from tag tables and tied to the director in 03.
9. **Names.** Use a name grammar per culture (section 7).
10. **Validate.** Run the checks in section 9. Generation fails loudly if any check fails.

---

## 5. The nations and peoples

You asked how to apportion worlds to races and nations. I suggest humanity only, with genetic and cultural variants, because the story is about demons and AI, not aliens, and it keeps the art budget manageable. It also fits your gene-altered water-world people.

### 5.1 Territorial powers (allocation at 3,000 systems)

| Power | Share | Systems | Tech (1 to 7) | Character | Economy tendency |
|---|---|---|---|---|---|
| Haldmark Union (the besieged "U-boat" nation) | 8% | 240 | 5 | Disciplined, outnumbered, flawed | Military yards, industrial |
| Arc Concord (the coalition fighting Haldmark) | 22% | 660 | 4 to 6 | A bloc of member states, many with Combine concessions | Mixed, service heavy |
| Free Ports League | 12% | 360 | 4 | Merchants and neutral stations | Hubs, service, luxury |
| Meridian Reaches (independent mid-tech states) | 10% | 300 | 4 | Wary neutrals | Mixed |
| Verdant Compact | 10% | 300 | 3 to 4 | Agriculture and bio-engineering | Agricultural, pharma |
| Foundry Houses | 9% | 270 | 6 | Industry and high technology | High-tech, foundry |
| Tidal Reach | 7% | 210 | 4 | Gene-altered ocean peoples, sealed habitats | Marine, drugs, seafood |
| Dustborn Clans | 8% | 240 | 2 to 3 | Frontier, mining and salvage | Mining, salvage, outposts |
| Deepfolk | 4% | 120 | 3 | Dark-world miners, low-light adapted | Extraction, ceramics |
| Ungoverned frontier | 6% | 180 | 1 to 3 | Lawless, hungry | Frontier outposts |
| Cold Choir enclaves | 3% | 90 | 4 to 6 (cybernetic) | Pilgrim and monastery sites | Cold Choir monastery |
| Moon anchors and relic fields | 1% | 30 | Special | Five Moons plus relic clusters | None |

The first row is the player's side. Keep its flaws: it is not the hero by default (see the tone note in 02).

### 5.2 Overlays (not territory)

Some groups should not occupy a region; they should appear inside others. That also solves the problem of a shadowy group "controlling most governments", which I suggested treating carefully in v0.1.

| Overlay | Presence | Effect |
|---|---|---|
| The Combine | Concession stations and offices in about 25% of systems, concentrated in the Arc Concord | Corporate markets, inspection posts, hunters |
| Syndicates | Cells in about 15% of systems | Contraband markets, cheap parts, spy risk |
| Cold Choir shrines | About 10% of systems | Pilgrim routes, resonance trade |
| Salvage Fleets | Mobile; anchor in about 4% of systems | Wreck and relic jobs, rival crews |

### 5.3 How the borders are drawn

1. Place capitals by farthest-point sampling, with hand-placed ones first (Haldmark in a besieged corner, Free Ports in the centre on the trade lanes).
2. Grow territory from each capital with a multi-source Dijkstra expansion where the cost of a lane combines its length, a cultural friction term and seeded noise. Each power has a target count, and growth stops at the quota.
3. Smooth: remove one-system enclaves, then deliberately add a few enclaves for flavour.
4. Mark frontier and contested zones where two powers meet; these carry higher risk and war events.
5. Place Free Port hubs at graph chokepoints, so neutral trade sits where the lanes force traffic.
6. Set tech level by distance from the capital, plus the power's baseline, plus noise.
7. Resolve overlays (Combine, Syndicates, Choir) as a separate pass, using their own density rules.

Border crossings: each border system has a customs gate. Entering by lane means inspection; staying under reduces inspection but increases heat at the next surfacing. Tolls and tariffs vary by your standing with each power, from -5 to +5.

### 5.4 The living war

Do not simulate each system's war. Keep a region-level front: about 40 to 60 "front nodes" (groups of systems) with a control value that shifts every 15 days from the director's events and the player's actions. A shifting front changes tariffs, blockades, refugee jobs and market events in affected systems. After a Reset, non-anchor borders are re-rolled slightly, which supports the loop story.

---

## 6. Hand-authored versus generated

| Layer | Share (suggested) | Count at 3,000 | How made |
|---|---|---|---|
| Anchors | 5% | about 150 | Fully authored, art and text; never re-rolled |
| Semi-authored | 20% | about 600 | Generated skeleton, with one hand-written hook or relic |
| Pure procedural | 75% | about 2,250 | Seed and templates only |

Writing budget check: 150 anchors at one to two pages each is a manageable project. The 600 semi-authored systems can use a hook library of about 300 hooks reused with different parameters. Everything else comes from templates and the job engine.

---

## 7. Names and text

- Each power has a name grammar of syllables and patterns (for example, Haldmark names are consonant-heavy and compound; Tidal Reach names are vowel-heavy and soft).
- Run every generated name against a blocklist in your build tests. Elite's creators had to remove an entire galaxy after a planet turned out to be named "Arse" ([Wikipedia](https://en.wikipedia.org/wiki/Elite_(video_game))). With thousands of systems and name grammars, this will happen. Test all seeds, not a sample.
- Planet descriptions can be built from grammar templates like Elite's text assembly, then reworded by the local model on request only, never as the source of facts.

---

## 8. Images at scale

You said every location has its own image, so thousands are needed. The honest numbers:

| Item | Count |
|---|---|
| Locations at 3,000 systems (average 6 each) | about 18,000 |
| Time to review 18,000 unique images at 1 minute each | about 300 hours |

That is not practical for a small team, so I suggest tiers:

| Tier | Count | Method |
|---|---|---|
| Hero art | 150 to 300 | Anchors and key relics, individually made and reviewed |
| Archetype pool | about 1,000 | 40 location types x 25 variants each, generated and curated |
| Variants | Unlimited | Palette shift, faction banner overlay, weather, time of day and sky tint applied at load |

Each location stores an image card (type, climate, palette, nation, tech, mood). The loader picks a pool image by seed and applies the overlays. The player sees what looks like a unique place, and the review work is about 1,300 images. Check the platform disclosure rules for AI-generated art before shipping; Steam's content survey is the place to look ([Steamworks](https://partner.steamgames.com/doc/gettingstarted/contentsurvey)).

---

## 9. Validation suite (run on every build)

| Check | Pass condition |
|---|---|
| Connectivity | One connected lane graph; every system has at least 1 lane and most have 2 or more |
| Reachability | Every populated location can reach a Free Port within 8 hops |
| Territory | Each power is contiguous except for deliberate enclaves; quotas within 5 percent |
| Economy | Every good has a producer within about 6 hops of every market |
| Jobs | Every board can generate at least three valid jobs |
| Names | No blocklist hits across all seeds |
| Anchors | All anchors present, unchanged between seeds |
| Determinism | The same seed produces byte-identical output |
| Performance | Lazy generation of a system in under 50 ms on a mid-range PC (my target, untested) |

---

## 10. Tooling

- A command-line world generator that writes JSON (or SQLite) and a preview image of the lane web with colour-coded nations.
- An inspector that opens a system and shows its markets, jobs and hooks, so you can see problems before any art exists.
- A seed explorer: type a galaxy seed and see the map. Players can share seeds and designers can find good ones.
- The prototype of 300 to 400 systems comes first. Scale up only after the simulator in 03 passes.

---

## 11. Managing the worlds over time

| Concern | Approach |
|---|---|
| Keeping 3,000 worlds alive | Level-of-detail simulation (file 03, 4.3) and lazy catch-up |
| Reputation | Standing per power (-5 to +5) affects tariffs, access, jobs and hunter behaviour |
| Plot-critical worlds | Anchors list with flags that block re-rolls and edits |
| Loops | Constants are anchors; variables are re-seeded each Loop using a Loop number in the seed |
| Mods or content updates | Version the generator; save the generator version in the save file so old saves stay valid |
