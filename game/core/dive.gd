# Silent Running: a hunter overhead. The numbers are in rules.json under "dive".
extends RefCounted

const Losses = preload("losses.gd")
const Peril = preload("peril.gd")

const Money = preload("money.gd")
const Duel = preload("duel.gd")
const Jobs = preload("jobs.gd")
const Faults = preload("faults.gd")
const Stations = preload("stations.gd")
const Gifts = preload("gifts.gd")
const After = preload("after.gd")
const Chord = preload("chord.gd")
const Troubles = preload("troubles.gd")
const Aboard = preload("aboard.gd")


static func start(game, intercept := false) -> void:
	var rules: Dictionary = game.data.rules.dive
	Aboard.saw(game)
	game.dive = {"turn": 0, "search": 0, "heat": 0, "offset": game.rng.between("events", 0, rules.cycle - 1), "known": 0}
	if Gifts.has(game, "mirror"):
		game.dive["known"] = 1         # Mirror's protocol: the hunter's sweep is read from the first turn
	if near_sun(game.data, game.voyage.get("from", ""), game.voyage.get("to", "")):
		game.dive["sun"] = 1       # the sun drowns the array: listening learns nothing
	if intercept:
		game.dive["drone"] = game.rng.between("events", 3, 7)     # the turn on which the courier passes
		game.dive["got"] = 0
		game.events.append({"kind": "deep"})
	else:
		game.events.append({"kind": "patrol" if game.voyage.has("patrol") else ("raider" if game.voyage.has("raider") else ("hired_hunter" if game.voyage.has("hired") else "hunter"))})
		if game.voyage.has("patrol") and game.voyage.has("blockade"):
			game.events[-1]["blockade"] = 1
		if game.voyage.has("to"):          # not a hold at a chord world, nor one of Part 2's: they have no journey
			game.voyage["past"] = 1        # it has come: no more scanning for it (Scanner.can_scan_hunters)
		if game.voyage.has("warned"):      # a scan heard it coming, or it heard the scan: the ship starts a step further off, or a step closer
			game.dive["away"] = game.voyage.warned
			game.events.append({"kind": "forewarned", "away": game.voyage.warned})
			game.voyage.erase("warned")
		if Peril.lingers(game):
			game.dive["turns"] = rules.turns * 2
			game.events.append({"kind": "hunter_lingers"})


# The heat after each turn under, for the graph. Keys are "0", "1", ... in order.
static func _record(under: Dictionary, heat: int) -> void:
	var trail: Dictionary = under.get("trail", {})
	trail[str(trail.size())] = heat
	under["trail"] = trail


static func trail(under: Dictionary) -> Array:
	var kept: Dictionary = under.get("trail", {})
	return range(kept.size()).map(func(i): return kept[str(i)])


static func near_sun(data, a: String, b: String) -> bool:
	return data.rules.sun_routes.any(func(pair): return a in pair and b in pair and a != b)


# The orders that mean something in this dive.
static func orders_now(game) -> Array:
	var orders: Dictionary = game.data.rules.dive.orders
	return orders.keys().filter(func(name):
		var only: String = orders[name].get("only", "")
		return only == "" or only == "sun" and game.dive.has("sun") or only == "intercept" and game.dive.has("drone"))


# Who is on the array: the watch cycles among those aboard, two turns each.
static func on_array(game) -> String:
	var aboard: Array = game.data.crew.keys().filter(func(p): return Losses.holder(game, p) != "")
	return aboard[(game.dive.turn / 2 + game.dive.offset + game.game_seed % aboard.size()) % aboard.size()]


# The hunters grow more interested; enough of it brings one to the next journey.
static func pursue(game) -> void:
	if After.on(game):              # nobody is hunting the ship any more
		return
	game.pursuit += 1
	if game.pursuit >= game.data.rules.pursuit_limit:
		game.pursuit = 0
		if game.dive_in == 0:
			game.dive_in = 1
		game.events.append({"kind": "pursued"})


static func sweeping(game) -> bool:
	return (game.dive.turn + game.dive.offset) % int(game.data.rules.dive.cycle) == 0


# What an order adds to the search: the one rule used both to decide and to warn.
static func _gain(order: Dictionary, sweep: bool, extra: int) -> int:
	return (order.sweep if sweep else order.gap) + extra


# How far the ship has crept from where the hunter thinks it is, up to away_most: a drift between sweeps takes it further.
# Anything loud during a sweep brings the hunter closer than it began (below 0, to -close_most). Bombs fall less often on a ship that is further off (Peril.bomb).
static func _distance(game, name: String, swept: bool) -> void:
	if not Troubles.possible(game):         # a hunter only, not a drone or a chord world
		return
	var away: int = game.dive.get("away", 0)
	if swept and name in ["drift", "vent", "active"]:
		away = maxi(mini(away, 0) - 1, -game.data.peril.bombs.close_most)
	elif swept and Troubles.noisy(game):        # nobody has mended it, and they can hear it
		away = maxi(away - 1, -game.data.peril.bombs.close_most)
	elif not swept and name == "drift":
		away = mini(away + 1, game.data.peril.bombs.away_most)
	game.dive["away"] = away


# What the hunter's place adds to a sweep: 1 when it is close, 1 less when the ship is as far off as it can get.
static func _near(game, sweep: bool) -> int:
	var away: int = game.dive.get("away", 0)
	return 0 if not sweep else (1 if away < 0 else (-1 if away >= game.data.peril.bombs.away_most else 0))


# How close the hunter is, in a hundred, for the bar on the Helm.
static func proximity(game) -> int:
	var b: Dictionary = game.data.peril.bombs
	return 100 * (b.away_most - game.dive.get("away", 0) + 1) / (b.away_most + b.close_most + 1)


# Least and most an order could do now, given what the player knows.
static func range_of(game, name: String, post := "") -> Vector2i:
	var order: Dictionary = game.data.rules.dive.orders[name]
	var phases: Array = [sweeping(game)] if game.dive.known else [true, false]
	var gains: Array = []
	var mended: bool = name == "send" and Troubles.fixes(game, post)      # a trouble mended this turn does not bite
	for sweep in phases:
		var bite: int = (0 if mended else Troubles.bite(game, sweep).x) + _near(game, sweep)
		gains.append(_gain(order, sweep, bite))
		gains.append(_gain(order, sweep, order.spread + bite))
	return Vector2i(gains.min(), gains.max())


static func band(game, name: String, post := "") -> String:
	var rules: Dictionary = game.data.rules.dive
	var most: int = range_of(game, name, post).y
	if most >= 3 or game.dive.search + most >= Gifts.search_max(game) or game.dive.heat + heat_of(game, name, post, true) >= Gifts.heat_max(game):
		return "Dangerous"
	return "Risky" if most >= 1 else "Safe"


# The heat an order adds now: its own, from the faults, and what a trouble aboard adds (none if this turn mends it).
static func heat_of(game, name: String, post: String, swept: bool) -> int:
	var rules: Dictionary = game.data.rules.dive
	var mended: bool = name == "send" and Troubles.fixes(game, post)
	return Faults.order_heat(game, name, rules.orders[name].heat, swept) + (0 if mended else Troubles.bite(game, swept).y)


# The orders to send someone: one for each post that may be sent.
static func sends(game) -> Array:
	return Troubles.sendable(game).map(func(p): return {"type": "order", "order": "send", "post": p})


static func give(game, name: Variant, post: Variant = "") -> String:
	if game.dive.is_empty():
		return "there is no hunter overhead"
	var rules: Dictionary = game.data.rules.dive
	if name == "send":
		var why: String = Troubles.send(game, post)       # decides it; the turn passes below either way
		if why != "":
			return why
	elif not name is String or not name in orders_now(game):
		return "no such order"
	var order: Dictionary = rules.orders[name]
	var first: bool = not game.dive.has("drone") and not Jobs.knows_drones(game)     # this order is not in history yet
	var swept := sweeping(game)
	var extra: int = game.rng.between("dice", 0, order.spread) if order.spread > 0 else 0
	var gain := _gain(order, swept, extra) + Troubles.bite(game, swept).x + _near(game, swept)
	game.dive.search = maxi(0, game.dive.search + gain)
	game.dive.heat = maxi(0, game.dive.heat + Faults.order_heat(game, name, order.heat, swept) + Troubles.bite(game, swept).y)
	_distance(game, name, swept)
	var fell: int = game.events.size()
	var shut: bool = Peril.bomb(game)
	if game.events.size() > fell and game.events[-1].kind == "warp_bomb":      # a bomb fell
		var more: int = Troubles.bomb_extra(game)
		if more > 0:
			game.dive.hole += more
			game.events[-1]["hole"] = game.dive.hole
			shut = game.dive.hole >= Peril.hole_most(game)
		if not shut:
			Troubles.after_bomb(game)
	Troubles.age(game)
	_record(game.dive, game.dive.heat)
	game.dive.turn += 1
	if name == "active" or (name == "listen" and not game.dive.has("sun") and not Faults.has_effect(game, "array_weak")):
		game.dive.known = 1
		if name == "listen":
			Stations.listen(game)
	game.events.append({"kind": "swept" if swept else "silence", "search": game.dive.search, "heat": game.dive.heat})
	if first:
		game.events.append({"kind": "drone_heard"})
	if name == "active":
		pursue(game)
	if name == "capture" and game.dive.turn - 1 == game.dive.drone:
		game.dive.got = 1
		game.events.append({"kind": "captured"})
	if shut or game.dive.search >= Gifts.search_max(game) or game.dive.heat >= Gifts.heat_max(game):
		_finish(game, "found")
	elif game.dive.turn >= game.dive.get("turns", rules.turns):
		_finish(game, "clean" if game.dive.search <= rules.clean_at_most else "costly")
	else:
		Troubles.after_turn(game)       # a fight can break out when spirits are lowest
	return ""


# A bad end costs money, spirit and time, never the game.
static func _finish(game, outcome: String) -> void:
	var rules: Dictionary = game.data.rules.dive
	Troubles.settle(game)               # what was left wrong aboard has its cost, however the dive ends
	if game.dive.has("window"):          # a hold at a chord world: found, or let out
		game.dive = {}
		game.events.append({"kind": "dive_over", "outcome": outcome, "duel": false})
		Chord.after(game, outcome != "found")
		return
	if game.dive.has("after"):           # Part 2: past people who listen
		game.dive = {}
		game.events.append({"kind": "dive_over", "outcome": outcome, "duel": false})
		After.dived(game, outcome != "found")
		return
	var intercept: bool = game.dive.has("drone")
	var got: bool = intercept and game.dive.got == 1 and outcome != "found"
	var mail: bool = game.dive.has("mail")
	game.dive = {}
	var fight: bool = outcome == "found" and not intercept and game.voyage.has("to") and not game.voyage.has("station")     # a hunter on a leg: a duel
	game.events.append({"kind": "dive_over", "outcome": outcome, "duel": fight})
	if outcome != "found" and not intercept and game.voyage.has("to") and game.voyage.get("dark", 0) != 1:
		game.voyage["surfaced"] = 1        # hidden from a hunter on an open trip: it's behind the ship now (Jobs.go_under)
	match outcome:
		"clean":
			game.change_morale(1)
		"costly":
			Money.pay(game, rules.costly_repairs)
		"found":
			game.voyage.erase("dark")      # seen coming: no unseen arrival this time
			if fight:
				game.voyage["surfaced"] = 1    # once it's dealt with, the ship may go back under (Jobs.go_under)
				Duel.start(game)           # a hunter: the jump duel decides what it costs (duel.gd)
				return
			Money.pay(game, rules.found_cost + rules.found_days * Jobs._day_cost(game, game.port))
			game.change_morale(-1)
			game.voyage.arrive += rules.found_days * game.WATCHES_PER_DAY
	if mail:                  # Mirror's, and nothing to do with the job in hand
		load("res://core/mail.gd").dived(game, got)
		pursue(game)
	elif intercept and not game.job.is_empty():
		if got:
			game.job["got"] = 1
			game.events.append({"kind": "report_got"})
		else:                     # the drone is gone, and the job with it
			game.change_standing({game.data.ports[game.data.jobs[game.job.id].from_port].faction: -game.data.rules.forfeit_standing})
			game.job = {}
			game.events.append({"kind": "intercept_lost"})
		pursue(game)
