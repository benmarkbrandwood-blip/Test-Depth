# The director: once a day it may let a ship fault begin. Gentle at the start, and never two at once.
# A fault gives an omen first (a sign the crew can see) and starts a day later. It has its own random stream, "director",
# so nothing else's draws move. Numbers are in rules.json under "director".
extends RefCounted

const Faults = preload("faults.gd")


static func blank(day: int) -> Dictionary:
	return {"asked": day, "omen": "", "due": 0, "last": 0}


# The first day a fault may begin: from the sixth day, and not while the spy's sabotage is still to come.
static func first_day(game) -> int:
	var first: int = game.data.rules.director.first_day
	if game.chapter.is_empty() and game.verdict == "":
		first = maxi(first, game.case.incidents[-1].report_day + 1)
	return first


# Ask once for each new day. Not in the middle of a choice or a dive: those days are asked afterwards.
static func tick(game) -> void:
	if not game.ending.is_empty() or not game.deciding.is_empty() or not game.dive.is_empty():
		return
	var state: Dictionary = game.director
	while state.asked < game.day():
		state.asked += 1
		_ask(game, state)


static func _ask(game, state: Dictionary) -> void:
	var rules: Dictionary = game.data.rules.director
	var today: int = state.asked
	if state.omen != "":
		if today >= state.due:
			var id: String = state.omen
			state.omen = ""
			state.last = today
			Faults.start(game, id)
		return
	if today < first_day(game) or not Faults.broken_ids(game).is_empty():
		return
	var young: bool = today <= rules.young_until
	var gap: int = rules.young_gap if young else rules.gap
	if state.last > 0 and today - state.last < gap:
		return
	var chance: int = rules.young_chance
	if not young:
		chance = mini(rules.chance_max, rules.chance + rules.chance_step * maxi(0, today - maxi(state.last, rules.young_until) - gap))
	if game.rng.between("director", 1, 100) > chance * game.difficulty.faults / 100:
		return
	var sound: Array = game.data.faults.keys().filter(func(id): return game.data.faults[id].wear == 0 and not game.faults[id].broken and not game.faults[id].patched)
	if sound.is_empty():
		return
	var id: String = sound[game.rng.between("director", 0, sound.size() - 1)]
	state.omen = id
	state.due = today + rules.omen_days
	game.events.append({"kind": "fault_omen", "fault": id})
