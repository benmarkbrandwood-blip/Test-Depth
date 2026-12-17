"""The hand-written part of the eleven new systems (plan-g15-e6-systems.md). build_systems.py turns this into game data.

Everything here is a choice a person made; everything the builder works out (legs, prices, plain jobs, map spots) is not.
A place: (id, name, location type L1..L23, trade faction, kind text, au from the star).
au is only used to order the places and to size the legs; it is a rough real-system distance (tools/world/real_systems.json).
"""


def opt(text, pay, roll=0, fail=0, sp=None, sf=None, morale=0, days=0, cost=0, paid_fail=False):
    return {"text": text, "pay": pay, "roll_needed": roll, "fail_cost": fail, "standing_pass": sp or {}, "standing_fail": sf or {},
            "morale": morale, "extra_days": days, "up_front_cost": cost, "paid_on_fail": paid_fail}


# Where each location type sits in a market: price multipliers on the Haven base (design 6.3). Missing goods are 1.0.
TYPES = {
    "L1": {"fuel": 30, "mooring": 84, "mult": {"luxuries": 0.9, "stimulants": 0.9, "elixir": 0.95}},
    "L2": {"fuel": 28, "mooring": 90, "mult": {"luxuries": 1.3, "staples": 1.25, "electronics": 0.85, "medicine": 1.1}},
    "L3": {"fuel": 24, "mooring": 56, "mult": {"staples": 0.55, "water": 0.8, "parts": 1.35, "medicine": 1.4, "electronics": 1.3}},
    "L5": {"fuel": 27, "mooring": 66, "mult": {"elixir": 0.6, "stimulants": 0.7, "staples": 0.8, "parts": 1.3, "electronics": 1.3}},
    "L6": {"fuel": 33, "mooring": 60, "mult": {"alloys": 0.6, "water": 1.8, "staples": 1.5, "electronics": 1.4, "medicine": 1.3}},
    "L7": {"fuel": 36, "mooring": 50, "mult": {"alloys": 0.65, "coolant": 0.8, "staples": 1.5, "water": 1.4, "luxuries": 1.2}},
    "L8": {"fuel": 25, "mooring": 77, "mult": {"parts": 0.6, "electronics": 0.7, "alloys": 0.75, "staples": 1.4, "luxuries": 1.3, "water": 1.2}},
    "L9": {"fuel": 22, "mooring": 98, "mult": {"parts": 1.15, "alloys": 1.2, "coolant": 0.9, "medicine": 1.1}},
    "L10": {"fuel": 38, "mooring": 52, "mult": {"coolant": 0.55, "staples": 1.5, "parts": 1.4, "water": 1.3}},
    "L11": {"fuel": 30, "mooring": 46, "mult": {"water": 0.5, "coolant": 0.8, "parts": 1.3, "staples": 1.3}},
    "L12": {"fuel": 35, "mooring": 48, "mult": {"alloys": 0.7, "water": 1.6, "staples": 1.4, "parts": 1.3}},
    "L13": {"fuel": 29, "mooring": 64, "mult": {"electronics": 0.8, "medicine": 0.85, "staples": 1.2}},
    "L14": {"fuel": 38, "mooring": 40, "mult": {"staples": 1.4, "water": 1.4, "medicine": 1.4, "parts": 1.4}},
    "L15": {"fuel": 33, "mooring": 38, "mult": {"parts": 0.8, "electronics": 0.85, "medicine": 1.4, "staples": 1.4, "water": 1.3}},
    "L16": {"fuel": 31, "mooring": 44, "mult": {"medicine": 1.1, "luxuries": 0.8, "electronics": 1.3, "alloys": 1.25, "staples": 1.2}},
    "L17": {"fuel": 34, "mooring": 70, "mult": {"parts": 0.7, "electronics": 0.75, "stimulants": 0.7, "elixir": 0.75, "luxuries": 0.8, "medicine": 1.5, "staples": 1.4}},
    "L18": {"fuel": 32, "mooring": 40, "mult": {"staples": 1.5, "medicine": 1.4, "parts": 1.2, "water": 1.3}},
    "L19": {"fuel": 26, "mooring": 92, "mult": {"staples": 1.3, "medicine": 1.25, "parts": 1.1, "alloys": 1.1}},
    "L20": {"fuel": 36, "mooring": 45, "mult": {"staples": 1.4, "coolant": 1.2, "water": 1.2}},
    "L21": {"fuel": 26, "mooring": 42, "mult": {"staples": 1.5, "water": 1.5, "medicine": 1.6}},
    "L22": {"fuel": 24, "mooring": 36, "mult": {"coolant": 0.95, "staples": 1.15, "water": 1.15, "parts": 1.15, "alloys": 1.1, "medicine": 1.15}},
}

SYSTEMS = [
    {
        "id": "cairn", "name": "Cairn", "meaning": "a stone heap that marks the way", "sovereign": "Haldmark", "real": "55 Cancri",
        "spread": 0.6, "cap": 5, "shape": "Ray",
        "ports": [
            ("anvil", "Anvil", "L8", "consortium", "foundry works", 0.015),
            ("kettle", "Kettle", "L9", "haldmark", "Haldmark deep yard", 0.24),
            ("tarn", "Tarn", "L22", "brokers", "fuel waystation", 0.78),
            ("skimmer", "Skimmer", "L10", "union", "gas platform", 5.8),
        ],
        "lane": ["bulwark", "kettle", 4],
        "signature": {
            "from": "kettle", "to": "skimmer", "type": "cargo", "crates": 6, "pay": 900, "days_allowed": 8,
            "decision": {"situation": "Sealed coolant and rig parts from the yard, for the platform's overdue skimmers. The yard seal says: no stops, no sales. The platform foreman says the rigs are closing one by one.",
                         "options": [opt("Deliver it sealed, as the yard asks", 900, sp={"haldmark": 1}),
                                     opt("Sell the foreman half at his price. On a fail the yard fines you 250", 1150, roll=3, fail=250, sp={"union": 1}, sf={"haldmark": -1}),
                                     opt("Break the seal and lend the rigs a day's fuel (1 extra day)", 1000, sp={"union": 1, "haldmark": -1}, morale=1, days=1)]},
        },
    },
    {
        "id": "vossens_gap", "name": "Vossen's Gap", "meaning": "a toll gate on the Arc side of the border", "sovereign": "Arc Concord", "real": "Kepler-16",
        "spread": 0.0, "cap": 2, "shape": "Twin",
        "ports": [
            ("tollhouse", "Tollhouse", "L19", "consortium", "customs gate", 0.7),
            ("tally", "Tally", "L1", "brokers", "free trade post", 0.7),
            ("pennant", "Pennant", "L22", "brokers", "waystation", 0.7),
        ],
        "legs": {("tollhouse", "tally"): 1, ("tollhouse", "pennant"): 2, ("tally", "pennant"): 2},
        "lane": ["kilnholm", "tollhouse", 4],
        "signature": {
            "from": "tally", "to": "tollhouse", "type": "cargo", "crates": 4, "pay": 450, "days_allowed": 6,
            "decision": {"situation": "Four crates for the customs gate, marked as spares. The packing list says electronics. The gate officer reads every list twice.",
                         "options": [opt("Declare it as it is and pay the duty (100)", 450, sp={"consortium": 1}, cost=100),
                                     opt("Let the 'spares' stand. On a fail the gate keeps the cargo and fines you 300", 580, roll=3, fail=300, sf={"consortium": -1}),
                                     opt("Pay the officer 150 to read it once", 580, sp={"consortium": -1}, cost=150)]},
        },
    },
    {
        "id": "ceder", "name": "Ceder", "meaning": "the capital, named for the old cedar forests", "sovereign": "Arc Concord", "real": "Our solar system",
        "spread": 0.6, "cap": 5, "shape": "Ray",
        "ports": [
            ("citadel", "Citadel", "L2", "consortium", "capital city", 1.0),
            ("oxide", "Oxide", "L6", "union", "desert mining world", 1.52),
            ("tinker", "Tinker", "L12", "union", "belt outpost", 2.8),
            ("farside", "Farside", "L10", "union", "gas platform", 5.2),
            ("rime", "Rime", "L11", "brokers", "ice moon station", 19.2),
        ],
        "lane": ["tollhouse", "citadel", 4],
        "signature": {
            "from": "citadel", "to": "rime", "type": "espionage", "crates": 2, "pay": 1100, "days_allowed": 9,
            "decision": {"situation": "A sealed ledger from the Combine's capital offices, for a quiet station far out. A clerk presses it into your hands and does not say why it must leave the city on a free ship.",
                         "options": [opt("Carry it to Rime unopened", 1100, sp={"consortium": 1}),
                                     opt("Copy it first. On a fail the clerk's watchers take the ship's papers and fine you 300", 1500, roll=3, fail=300, sp={"syndicates": 1}, sf={"consortium": -1}),
                                     opt("Let the Syndicates' man on the dock look first, for a fee", 700, sp={"syndicates": 1, "consortium": -1})]},
        },
    },
    {
        "id": "terrace", "name": "Terrace", "meaning": "the farmed steps of a world", "sovereign": "Verdant Compact", "real": "Kepler-186",
        "spread": 0.7, "cap": 4, "shape": "Ray",
        "ports": [
            ("cinder", "Cinder", "L12", "union", "hot rock outpost", 0.034),
            ("sill", "Sill", "L21", "guild", "relief station", 0.043),
            ("seedvault", "Seedvault", "L13", "guild", "research station", 0.11),
            ("harrow", "Harrow", "L3", "guild", "farm world", 0.43),
        ],
        "lane": ["greenreach", "harrow", 5],
        "signature": {
            "from": "harrow", "to": "sill", "type": "rescue", "crates": 5, "pay": 640, "days_allowed": 7,
            "decision": {"situation": "Grain for the relief station, with the quota stamped on every crate. The station queue is longer than the quota, and a trader on the dock is offering twice the price for the same crates.",
                         "options": [opt("Deliver the full quota to the station", 640, sp={"guild": 1}, morale=1),
                                     opt("Sell the trader two crates. On a fail the Guild stamps your papers and fines you 200", 900, roll=3, fail=200, sp={"guild": -1}, sf={"guild": -1}),
                                     opt("Hold back a crate for the station's clinic, off the books", 640, sp={"guild": 1}, morale=1, days=1)]},
        },
    },
    {
        "id": "gloam", "name": "Gloam", "meaning": "the half-dark", "sovereign": "Deepfolk", "real": "Barnard's Star",
        "spread": 1.5, "cap": 3, "shape": "Dark",
        "ports": [
            ("umbra", "Umbra", "L7", "union", "deep mine", 0.0188),
            ("ember", "Ember", "L7", "union", "ceramics works", 0.0229),
            ("pall", "Pall", "L22", "brokers", "unlit waystation", 0.0274),
            ("hush", "Hush", "L20", "syndicates", "listening post", 0.038),
        ],
        "lane": ["rafe", "pall", 6],
        "signature": {
            "from": "ember", "to": "hush", "type": "espionage", "crates": 3, "pay": 700, "days_allowed": 7,
            "decision": {"situation": "Ceramic cases for the listening post. The Deepfolk ask that the ship runs unlit, and the post asks that it arrives on time. Both cannot be had, and the post's people are watching the lane for the ship's heat.",
                         "options": [opt("Run unlit and slow (2 extra days)", 700, sp={"union": 1}, days=2),
                                     opt("Run on time and warm. On a fail the post turns you away and the Deepfolk think less of you", 900, roll=3, fail=0, sf={"union": -1}, sp={"syndicates": 1}),
                                     opt("Dive and drift in. The cases are fine; the crew grumble", 700, sp={"union": 1}, morale=-1, days=1)]},
        },
    },
    {
        "id": "ashfall", "name": "Ashfall", "meaning": "the grey fall of dust", "sovereign": "Dustborn Clans", "real": "47 Ursae Majoris",
        "spread": 0.35, "cap": 3, "shape": "Stack",
        "ports": [
            ("slag", "Slag", "L6", "union", "desert mining moon", 2.1),
            ("dune", "Dune", "L6", "union", "desert mining moon", 3.6),
            ("rigg", "Rigg", "L10", "union", "gas platform", 3.6),
            ("hollow", "Hollow", "L11", "brokers", "ice moon station", 11.6),
        ],
        "lane": ["rafe", "slag", 5],
        "signature": {
            "from": "dune", "to": "rigg", "type": "cargo", "crates": 6, "pay": 430, "days_allowed": 5,
            "decision": {"situation": "The pickers on Dune are out on strike. The platform at Rigg needs its parts and its water. The clan on the dock says no ship moves a crate until the strike ends; the platform says they will pay double.",
                         "options": [opt("Honour the picket and wait out two days", 430, sp={"union": 1}, days=2),
                                     opt("Slip out in the night. On a fail the pickets mark the ship and fine you 250", 600, roll=3, fail=250, sp={"union": -1}, sf={"union": -1}),
                                     opt("Pay the strike fund 100 for the right to go", 430, sp={"union": 1}, cost=100)]},
        },
    },
    {
        "id": "brine", "name": "Brine", "meaning": "salt water", "sovereign": "Tidal Reach", "real": "Kepler-22",
        "spread": 0.0, "cap": 2, "shape": "Ray",
        "ports": [
            ("spindrift", "Spindrift", "L5", "syndicates", "elixir dens", 0.85),
            ("brinehall", "Brinehall", "L5", "brokers", "sealed habitats", 0.85),
            ("fathom", "Fathom", "L13", "guild", "marine laboratory", 0.85),
            ("buoy", "Buoy", "L22", "brokers", "waystation", 0.85),
        ],
        "legs": {("spindrift", "brinehall"): 1, ("spindrift", "fathom"): 2, ("spindrift", "buoy"): 2,
                 ("brinehall", "fathom"): 1, ("brinehall", "buoy"): 1, ("fathom", "buoy"): 2},
        "lane": ["haven", "brinehall", 4],
        "signature": {
            "from": "spindrift", "to": "brinehall", "type": "smuggling", "crates": 4, "pay": 550, "days_allowed": 5,
            "decision": {"situation": "Elixir for a buyer in the habitats, packed as medicine. The Tidal harbour wardens search every ship that comes in loaded. The buyer is already waiting.",
                         "options": [opt("Run it past the wardens. On a fail they seize the crates and fine you 300", 800, roll=4, fail=300, sf={"syndicates": -1}, sp={"syndicates": 1}),
                                     opt("Hand it to the dens' own runner and take a small fee", 330, sp={"syndicates": 1}),
                                     opt("Carry only the medicine and leave the elixir on the dock", 330, sp={"brokers": 1})]},
        },
    },
    {
        "id": "meridian_cross", "name": "Meridian Cross", "meaning": "where two suns' roads meet", "sovereign": "Meridian Reaches", "real": "Alpha Centauri",
        "spread": 0.0, "cap": 4, "shape": "Twin",
        "ports": [
            ("crossing", "Crossing", "L1", "brokers", "free market", 0.049),
            ("envoy", "Envoy", "L2", "consortium", "embassy city", 0.049),
            ("quad", "Quad", "L13", "guild", "research station", 0.049),
        ],
        "legs": {("crossing", "envoy"): 1, ("crossing", "quad"): 4, ("envoy", "quad"): 4},
        "lane": ["haven", "crossing", 5],
        "signature": {
            "from": "crossing", "to": "envoy", "type": "cargo", "crates": 1, "pay": 450, "days_allowed": 4,
            "decision": {"situation": "A sealed letter for the embassy. Two courtiers asked you to carry one each: one from the Haldmark side, one from the Arc side. Both pay, and both say theirs must arrive first.",
                         "options": [opt("Carry the Haldmark letter", 450, sp={"haldmark": 1, "consortium": -1}),
                                     opt("Carry the Arc letter", 450, sp={"consortium": 1, "haldmark": -1}),
                                     opt("Carry both and deliver them at once. On a fail neither side forgives it", 700, roll=4, fail=0, sp={"brokers": 1}, sf={"haldmark": -1, "consortium": -1})]},
        },
    },
    {
        "id": "the_scatter", "name": "The Scatter", "meaning": "a spread of wreck and rubble", "sovereign": "Frontier", "real": "Beta Pictoris",
        "spread": 0.55, "cap": 5, "shape": "Scatter",
        "ports": [
            ("gutter", "Gutter", "L17", "syndicates", "smugglers' moon", 2.7),
            ("hulk", "Hulk", "L15", "union", "derelict yard", 9.9),
            ("tether", "Tether", "L18", "consortium", "penal colony", 15.0),
            ("skerry", "Skerry", "L22", "brokers", "waystation", 30.0),
        ],
        "lane": ["rafe", "gutter", 6],
        "signature": {
            "from": "tether", "to": "gutter", "type": "rescue", "crates": 6, "pay": 600, "days_allowed": 8,
            "decision": {"situation": "The colony's contract workers ask passage out. The colony says they are bound for another two years. The ship has room for a few, and the gate watch is lazy.",
                         "options": [opt("Refuse, and take the colony's own cargo to Gutter", 600, sp={"consortium": 1}),
                                     opt("Carry the workers out. On a fail the colony takes the ship's papers and fines you 300", 900, roll=3, fail=300, sp={"syndicates": 1}, sf={"consortium": -1}, morale=1),
                                     opt("Carry them and the cargo, and bribe the watch 150", 900, sp={"syndicates": 1}, cost=150, morale=1)]},
        },
    },
    {
        "id": "choirs_vigil", "name": "Choir's Vigil", "meaning": "the watch the Choir keeps", "sovereign": "Cold Choir", "real": "Epsilon Eridani",
        "spread": 0.55, "cap": 5, "shape": "Ray",
        "ports": [
            ("verger", "Verger", "L12", "union", "belt outpost", 3.0),
            ("cantor", "Cantor", "L16", "choir", "monastery", 3.5),
            ("antiphon", "Antiphon", "L20", "consortium", "listening post", 14.0),
            ("reliquary", "Reliquary", "L14", "choir", "relic site", 65.0),
        ],
        "lane": ["sanctum", "cantor", 7],
        "signature": {
            "from": "cantor", "to": "reliquary", "type": "cargo", "crates": 2, "pay": 900, "days_allowed": 10,
            "decision": {"situation": "Two sealed boxes of liturgy for the relic site at the edge of the system. A buyer on the dock offers triple, no questions, for what is in them.",
                         "options": [opt("Deliver them sealed", 900, sp={"choir": 1}),
                                     opt("Sell one to the buyer. On a fail the Choir learns of it", 1500, roll=3, fail=0, sp={"syndicates": 1}, sf={"choir": -2}),
                                     opt("Deliver them and stay for the vigil (2 extra days)", 900, sp={"choir": 1}, morale=1, days=2)]},
        },
    },
    {
        "id": "lantern", "name": "Lantern", "meaning": "a small bright light in the dark", "sovereign": "Free Ports", "real": "Teegarden's Star",
        "spread": 0.7, "cap": 3, "shape": "Stack",
        "ports": [
            ("beacon", "Beacon", "L1", "brokers", "Free Ports hub", 0.025),
            ("gaslight", "Gaslight", "L2", "brokers", "pleasure city", 0.044),
            ("glimmer", "Glimmer", "L13", "guild", "research station", 0.044),
            ("wick", "Wick", "L22", "brokers", "waystation", 0.079),
        ],
        "lane": ["haven", "beacon", 4],
        "signature": {
            "from": "gaslight", "to": "beacon", "type": "cargo", "crates": 1, "pay": 650, "days_allowed": 4,
            "decision": {"situation": "A stranger in the bar slides over a sealed envelope. 'For the hub's harbour office. Say nothing of who gave it to you.' He pays well and he looks over his shoulder.",
                         "options": [opt("Deliver it to the harbour office", 650, sp={"brokers": 1}),
                                     opt("Read it first. On a fail the stranger's friends find you", 850, roll=3, fail=200, sp={"syndicates": 1}, sf={"brokers": -1}),
                                     opt("Turn it in to the harbour office unopened, with the stranger's description", 350, sp={"brokers": 1})]},
        },
    },
]
