# Chapter 5, the Moons (docs/design-draft-endgame.md): the cold place is heard of when the host is gone, Hollow is met at its own
# place and leads the Captain, step by step, to see why it went cold and quiet. Code owns every step; nothing a model says moves it.
extends RefCounted


static func begun(game) -> bool:
	return not game.moons.is_empty()


static func met(game, id: String) -> bool:
	return id in game.moons.get("met", [])


static func settle(game) -> void:
	if not game.moons.is_empty() or not game.passenger.has("done") or not game.ending.is_empty():
		return
	game.moons = {"day": game.day(), "heard": ["hollow"], "met": [], "talk": {}, "back": 0}
	game.events.append({"kind": "moon_heard", "moon": "hollow"})


# The day the blockade came back lasts so long, then goes.
static func blockaded(game) -> bool:
	return game.moons.get("back", 0) > 0 and game.day() < game.moons.back + game.data.moons.blockade_days


static func tick(game) -> void:
	var back: int = game.moons.get("back", 0)
	if back > 0 and game.day() >= back + game.data.moons.blockade_days:
		game.moons["back"] = -1
		game.events.append({"kind": "blockade_lifted"})


static func _docked(game) -> bool:
	return game.voyage.is_empty() and game.at == "" and game.dive.is_empty() and game.fight.is_empty()


# The Moon whose place this is, if the Captain has heard of it and not yet been through its talk.
static func here(game) -> String:
	if not begun(game) or not _docked(game):
		return ""
	for id in game.moons.heard:
		if game.data.moons.moons[id].place == game.port and not met(game, id):
			return id
	return ""


static func docked_at(game) -> bool:
	return _docked(game) and game.port == game.data.moons.moons.hollow.place


static func talking(game) -> bool:
	return not game.moons.get("talk", {}).is_empty()


static func can_visit(game) -> bool:
	return here(game) == "hollow" and not talking(game)


static func visit(game) -> String:
	if not can_visit(game):
		return "there is nobody here to speak with"
	game.moons["talk"] = {"stage": 0, "misses": 0}
	game.moons["day"] = game.day()
	game.events.append({"kind": "moon_visit", "moon": "hollow"})
	return ""


static func stage(game) -> Dictionary:
	return game.data.moons.stages[game.moons.talk.stage] if talking(game) else {}


# Which of this stage's answers a typed line is closest to: the right one if it has the idea in it, else -1.
static func match_text(game, text: String) -> int:
	var now := stage(game)
	var said := text.to_lower()
	if now.is_empty() or said.strip_edges() == "":
		return -1
	for w in now.words:
		if said.contains(w):
			return now.right
	return -1


static func can_chime(game) -> bool:
	return talking(game) and game.moons.talk.misses >= 2


static func answer(game, choice: Variant) -> String:
	if not talking(game) or not choice is int or choice < -1 or choice >= stage(game).choices.size():
		return "there is nothing to answer"
	var at: int = game.moons.talk.stage
	if choice == stage(game).right:
		game.moons.talk.stage += 1
		game.moons.talk.misses = 0
		game.events.append({"kind": "moon_said", "stage": at, "right": 1})
		_finish(game)
	else:
		game.moons.talk.misses += 1
		game.events.append({"kind": "moon_said", "stage": at, "right": 0})
	game.moons["day"] = game.day()
	return ""


# The others speak instead, and the Captain listens: the stage is passed.
static func chime(game) -> String:
	if not can_chime(game):
		return "nobody else has anything to add yet"
	var at: int = game.moons.talk.stage
	game.moons.talk.stage += 1
	game.moons.talk.misses = 0
	game.events.append({"kind": "moon_chimed", "stage": at})
	game.moons["day"] = game.day()
	_finish(game)
	return ""


static func _finish(game) -> void:
	if game.moons.talk.stage < game.data.moons.stages.size():
		return
	game.moons["talk"] = {}
	game.moons.met.append("hollow")
	for id in game.data.moons.ids:
		if not id in game.moons.heard:
			game.moons.heard.append(id)
	game.moons["back"] = game.day()
	game.events.append({"kind": "moon_met", "moon": "hollow"})
	game.events.append({"kind": "blockade_returned"})
