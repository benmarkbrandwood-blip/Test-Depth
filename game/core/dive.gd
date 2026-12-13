# Silent Running: a hunter overhead. The numbers are in rules.json under "dive".
extends RefCounted

const Money = preload("money.gd")
const Jobs = preload("jobs.gd")


static func start(game) -> void:
	var rules: Dictionary = game.data.rules.dive
	game.dive = {"turn": 0, "search": 0, "heat": 0, "offset": game.rng.between("events", 0, rules.cycle - 1), "known": 0}
	game.events.append({"kind": "hunter"})


static func sweeping(game) -> bool:
	return (game.dive.turn + game.dive.offset) % int(game.data.rules.dive.cycle) == 0


# What an order adds to the search: the one rule used both to decide and to warn.
static func _gain(order: Dictionary, sweep: bool, extra: int) -> int:
	return (order.sweep if sweep else order.gap) + extra


# Least and most an order could do now, given what the player knows.
static func range_of(game, name: String) -> Vector2i:
	var order: Dictionary = game.data.rules.dive.orders[name]
	var phases: Array = [sweeping(game)] if game.dive.known else [true, false]
	var gains: Array = []
	for sweep in phases:
		gains.append(_gain(order, sweep, 0))
		gains.append(_gain(order, sweep, order.spread))
	return Vector2i(gains.min(), gains.max())


static func band(game, name: String) -> String:
	var rules: Dictionary = game.data.rules.dive
	var most: int = range_of(game, name).y
	if most >= 3 or game.dive.search + most >= rules.search_max or game.dive.heat + rules.orders[name].heat >= rules.heat_max:
		return "Dangerous"
	return "Risky" if most >= 1 else "Safe"


static func give(game, name: Variant) -> String:
	if game.dive.is_empty():
		return "there is no hunter overhead"
	var rules: Dictionary = game.data.rules.dive
	if not name is String or not rules.orders.has(name):
		return "no such order"
	var order: Dictionary = rules.orders[name]
	var swept := sweeping(game)
	var extra: int = game.rng.between("dice", 0, order.spread) if order.spread > 0 else 0
	var gain := _gain(order, swept, extra)
	game.dive.search = maxi(0, game.dive.search + gain)
	game.dive.heat = maxi(0, game.dive.heat + order.heat)
	game.dive.turn += 1
	if name == "listen":
		game.dive.known = 1
	game.events.append({"kind": "swept" if swept else "silence", "search": game.dive.search, "heat": game.dive.heat})
	if game.dive.search >= rules.search_max or game.dive.heat >= rules.heat_max:
		_finish(game, "found")
	elif game.dive.turn >= rules.turns:
		_finish(game, "clean" if game.dive.search <= rules.clean_at_most else "costly")
	return ""


# A bad end costs money, spirit and time, never the game.
static func _finish(game, outcome: String) -> void:
	var rules: Dictionary = game.data.rules.dive
	game.dive = {}
	game.events.append({"kind": "dive_over", "outcome": outcome})
	match outcome:
		"clean":
			game.change_morale(1)
		"costly":
			Money.pay(game, rules.costly_repairs)
		"found":
			Money.pay(game, rules.found_cost + rules.found_days * Jobs._day_cost(game, game.port))
			game.change_morale(-1)
			game.voyage.arrive += rules.found_days * game.WATCHES_PER_DAY
