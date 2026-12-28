# A captain ready for Part 2, for a player who starts there (docs/plan-g64-part-two.md): every chapter behind them, the wave gone out,
# a ship in good order and some money. Built in code from the seed, so the replay tool can build it again (matters.part2 marks the save).
extends RefCounted

const After = preload("after.gd")
const Diary = preload("diary.gd")
const Investigate = preload("investigate.gd")
const Rng = preload("rng.gd")

const DAY := 401


static func build(data, seed_number: int, chosen: Dictionary = {}):
	var game = load("res://core/game.gd").new(data)
	game.new_game(seed_number, chosen)
	game.watch = (DAY - 1) * game.WATCHES_PER_DAY
	game.voyage = {}
	game.port = "haven"
	game.visit = game.new_visit()
	game.cash = 5000 * game.difficulty.cash / 100      # and what the Fund puts in
	game.morale = 4
	game.debts = {}
	game.verdict = "removed"
	game.next_treat = DAY + data.rules.treat_every
	game.dive_in = 0
	game.states_day = DAY
	game.director.asked = DAY
	for id in game.faults:
		game.faults[id] = {"broken": 0, "patched": 0, "in": game.faults[id]["in"]}
	var spy: String = game.case.spy                # long gone, and somebody else does their work
	game.accused = [spy]
	game.gone = [spy]
	game.hired = {spy: data.replacements[spy].candidates[game.game_seed % 2].id}
	game.chapter = {"outcome": "removed", "spy": spy, "day": 24, "reason": data.spy_case.crew[spy].reason, "wrong": [], "hired": game.hired.duplicate(), "cash": 0, "owed": 0, "morale": 4, "embed": 7, "embed_day": 24}
	game.skill = {"captain": 12}
	for post in data.crew:
		game.skill[game.hired.get(post, post)] = 8
	game.extra_bay = 1
	game.pods = ["brig", "antenna"]
	game.career = {"id": "freelance", "owed": 0, "day": 30}
	game.dossier = {"brief": "", "seen": [], "closed": 130, "orders": 0, "held": 122}
	game.waking = {"day": 171, "stage": 4, "picked": [0, 0, 0, 0], "done": 171}
	var leaders: Array = data.dossier.leaders.keys()
	game.passenger = {"asked": 171, "id": leaders[Rng._fnv1a("%d:part2:taken" % game.game_seed) % leaders.size()], "assayed": 189, "fate": 1, "done": 190}
	var proof := {}
	for id in data.moons.order:
		proof[id] = data.moons.trials[id].stages.reduce(func(n, s): return n + int(s.need), 0)
	game.moons = {"day": 330, "back": -1, "choir": 214, "choir_talk": 2, "heard": data.moons.moons.keys(), "met": data.moons.moons.keys(), "proof": proof, "talk": {}, "courier": {"day": 200, "done": 214, "seen": 1},
		"chord": {"attention": 7, "consent": DAY - 10, "freed": DAY - 10, "released": data.chord.order.duplicate()}, "peace": DAY}
	game.matters["part2"] = 1
	Investigate.reports(game)          # the old case is in the notes, and nobody brings it up again
	Diary.join(game)
	game.events = []
	After.begin(game)
	Diary.tick(game, {"type": "carry_on"})
	return game
