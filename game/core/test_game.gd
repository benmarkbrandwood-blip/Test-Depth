# A game ready for testing the later story: the spy case and the career choice are finished, the file on the leaders
# is closed, and the ship has just become aware (chapter 3 begins). Built in code, so it never goes stale against the data.
# It starts at Rafe, where the Snare job to board a freighter (j22) is on the board, with 3,000 cr to hire hands and fit pods.
extends RefCounted

const Waking = preload("waking.gd")
const Career = preload("career.gd")
const Moons = preload("moons.gd")


static func build(data, seed_number: int):
	var game = load("res://core/game.gd").new(data)
	game.new_game(seed_number)
	game.chapter = {"outcome": "sandbox", "spy": "", "day": 0, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0, "embed": 7, "embed_day": 0}
	game.watch = 60 * game.WATCHES_PER_DAY
	game.career = {"id": "freelance", "owed": 0, "day": 20}
	game.dossier = {"brief": "", "seen": [], "closed": 1, "orders": 0, "held": 0}
	game.cash = 3000
	game.port = "rafe"                # where the Snare job to Haven (a freighter to board) is offered; Saltmere, next door, has the courier
	game.voyage = {}
	game.visit = game.new_visit()
	Waking.settle(game)
	return game


# The same, further on: docked at Scree with Hollow's talk just over (docs/plan-g89-the-moons-own-work.md). The talk itself is played,
# so that the blockade and the rest come from the game's own rules.
static func after_hollow(data, seed_number: int):
	var game = build(data, seed_number)
	game.watch = 200 * game.WATCHES_PER_DAY
	game.cash = 8000
	game.extra_bay = 1
	game.pods = ["brig", "lab"]
	var leader: String = data.dossier.leaders.keys()[seed_number % data.dossier.leaders.size()]
	game.waking = {"day": 150, "stage": data.waking.stages.size(), "picked": [0, 0, 0, 0], "done": 150}
	game.passenger = {"asked": 150, "id": leader, "assayed": 190, "fate": 1, "done": 190}
	game.states_day = game.day()
	game.director.asked = game.day()
	game.next_treat = game.day() + data.rules.treat_every
	game.port = data.moons.moons.hollow.place
	game.visit = game.new_visit()
	game.events = []
	Moons.settle(game)
	game.apply({"type": "visit_moon"})
	for s in data.moons.stages:
		game.apply({"type": "moon_pick", "choice": s.right})
	return game
