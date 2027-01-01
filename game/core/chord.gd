# Chapter 6: seven releases. Each world is a silent hold under a hunter; seven give the wave. Attention rises with each
# release and more with each failure; at the limit the day is closed over the ship (a Reset, here an ending card).
extends RefCounted

const Moons = preload("moons.gd")


static func state(game) -> Dictionary:
	return game.moons.get("chord", {})


static func begun(game) -> bool:
	var met: Array = game.moons.get("met", [])
	return "hollow" in met and game.data.moons.trials.keys().all(func(k): return k in met)


static func released(game) -> Array:
	return state(game).get("released", [])


static func attention(game) -> int:
	return state(game).get("attention", 0)


static func freed(game) -> bool:
	return state(game).has("freed")


static func tight(game) -> bool:
	return begun(game) and not freed(game) and attention(game) >= game.data.chord.tight_at


# The worlds still to do, in order.
static func left(game) -> Array:
	return game.data.chord.order.filter(func(p): return not p in released(game))


static func next(game) -> String:
	var rest := left(game)
	return "" if not begun(game) or freed(game) or rest.is_empty() else rest[0]


# Any unreleased world may be taken in any order; this is the one a hint names first.
static func world(game, place: String) -> bool:
	return begun(game) and not freed(game) and place in left(game)


static func here(game) -> String:
	return game.port if world(game, game.port) and game.voyage.is_empty() and game.at == "" and game.dive.is_empty() and game.fight.is_empty() and game.ending.is_empty() else ""


static func final(game) -> bool:
	return released(game).size() == game.data.chord.order.size() - 1


static func consented(game) -> bool:
	return state(game).has("consent")


# The seventh world asks the Captain what the ship is to them first.
static func can_choose(game) -> bool:
	return here(game) != "" and final(game) and not consented(game) and game.visit.get("black", 0) == 1 and game.deciding.is_empty()


static func choose(game, choice: Variant) -> String:
	if not can_choose(game) or not choice is int or choice < 0 or choice >= game.data.chord.last.choices.size():
		return "nobody asks"
	var outcome: String = game.data.chord.last.choices[choice].outcome
	if outcome == "":
		var s: Dictionary = state(game).duplicate(true)
		s["consent"] = game.day()
		game.moons["chord"] = s
		game.events.append({"kind": "chord_consent"})
	else:
		_close(game, outcome)
	return ""


static func can_release(game) -> bool:
	return here(game) != "" and game.visit.get("black", 0) == 1 and game.cash >= game.data.chord.cost and game.deciding.is_empty() and (not final(game) or consented(game))


# Turns to hold still while the note goes out: fewer where half the worlds of the system, or more, are ringing already.
static func hold(game) -> int:
	return game.data.chord.ringing_turns if rings(game, game.port) else game.data.rules.dive.turns


static func rings(game, place: String) -> bool:
	var near: Array = game.data.systems[game.data.system_of(place)].ports
	return near.filter(func(p): return p in Moons.ringing(game)).size() * 2 >= near.size()


# The dive is started by the caller (Dive.start); this pays, and marks the dive as a hold.
static func open(game) -> String:
	if not can_release(game):
		return "the window can't be held here"
	game.cash -= game.data.chord.cost
	game.events.append({"kind": "chord_open", "world": game.port, "turns": hold(game)})
	return ""


# Called once the dive has been started.
static func mark(game) -> void:
	game.dive["window"] = 1
	game.dive["turns"] = hold(game)
	game.dive["search"] = attention(game) / 2      # the more that look this way, the nearer the hunter starts


# The hold is over. Released if the ship was not found.
static func after(game, ok: bool) -> void:
	var s: Dictionary = state(game).duplicate(true)
	var rel: Array = s.get("released", [])
	var world: String = game.port
	if ok:
		rel.append(world)
		s["attention"] = s.get("attention", 0) + 1
		game.events.append({"kind": "chord_released", "world": world, "n": rel.size()})
		game.lay_up(1)
	else:
		s["attention"] = s.get("attention", 0) + game.data.chord.failed_attention
		s["failed"] = s.get("failed", 0) + 1
		game.events.append({"kind": "chord_failed", "world": world})
	s["released"] = rel
	game.moons["chord"] = s
	game.moons["day"] = game.day()          # the last day anything moved: only comms.gd reads it
	if ok and rel.size() >= game.data.chord.order.size():
		s["freed"] = game.day()
		game.moons["chord"] = s
		game.events.append({"kind": "chord_free"})
	elif s.attention >= game.data.chord.limit:
		_close(game, "surrendered")


static func _close(game, outcome: String) -> void:
	if not game.ending.is_empty():
		return
	var owed := 0
	for debt in game.debts.values():
		owed += debt.owed
	game.ending = {"outcome": outcome, "day": game.day(), "cash": game.cash, "owed": owed, "morale": game.morale}
	game.deciding = {}
	game.fight = {}
	game.duel = {}
	game.hunt = {}
	game.expedition = {}
	game.events.append({"kind": "ended", "outcome": outcome})
