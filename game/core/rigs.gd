# Mining and gas skimming (docs/plan-g90-command-and-the-rigs.md): a day out from a place with rock or gas near it, then a few turns of
# taking what's there while the strain builds. Anybody can do a little of it by hand; the rig does it properly. What's brought back rides
# in the hold as finds (expedition.gd sells it), or fills a contract (Jobs: "fetch"). One set of rules, two kinds: "ore" and "gas".
#
# The trip under way is game.matters.rig {kind, turn, strain, load}; game.matters.dug is the day each place was last worked.
extends RefCounted

const Jobs = preload("jobs.gd")
const Market = preload("market.gd")
const Matters = preload("matters.gd")
const Money = preload("money.gd")
const Pods = preload("pods.gd")
const Routes = preload("routes.gd")


static func cfg(game) -> Dictionary:
	return game.data.rigs


# What can be worked from a place: "ore", "gas" or "".
static func kind_at(data, port: String) -> String:
	for kind in data.rigs.kinds:
		if data.rigs.kinds[kind].sites.has(port):
			return kind
	return ""


static func out(game) -> bool:
	return game.matters.has("rig")


static func fitted(game, kind: String) -> bool:
	return Pods.ready(game, game.data.rigs.kinds[kind].pod)


static func rested(game, port: String) -> int:
	return maxi(0, int(game.matters.get("dug", {}).get(port, -1000)) + cfg(game).rest_days - game.day())


static func why_not(game) -> String:
	if kind_at(game.data, game.port) == "" or game.at != "" or not game.voyage.is_empty():
		return "there's nothing to work here"
	if out(game):
		return "the crew are already out"
	if Market.space(game) < 1:
		return "the hold is full"
	if rested(game, game.port) > 0:
		return "the last of it has to settle first: come back in %d day%s" % [rested(game, game.port), "" if rested(game, game.port) == 1 else "s"]
	return ""


static func start(game) -> String:
	var why := why_not(game)
	if why != "":
		return why
	var kind: String = kind_at(game.data, game.port)
	if not game.matters.has("dug"):
		game.matters["dug"] = {}
	game.matters.dug[game.port] = game.day()
	_time(game, game.WATCHES_PER_DAY)
	game.matters["rig"] = {"kind": kind, "turn": 0, "strain": 0, "load": {}}
	game.events.append({"kind": "rig_out", "of": kind, "rig": 1 if fitted(game, kind) else 0})
	return ""


# How things stand this turn: 0 quiet, 1 as usual, 2 restless. It is shown before the choice is made.
static func sign_of(game) -> int:
	var roll: int = Matters.roll(game, "rig:%s:%d" % [game.port, game.matters.rig.turn], game.matters.dug.get(game.port, 0))
	return 0 if roll <= 30 else (1 if roll <= 70 else 2)


static func loaded(game) -> int:
	var n := 0
	for id in game.matters.rig.load:
		n += game.matters.rig.load[id]
	return n


# The choices: how each is done, and the strain it adds, as [least, most]. By hand there is only the easy way.
static func ways(game) -> Array:
	return cfg(game).ways.keys().filter(func(w): return cfg(game).ways[w].hand == 1 or fitted(game, game.matters.rig.kind))


static func strain_of(game, way: String) -> Array:
	var w: Dictionary = cfg(game).ways[way]
	var more: int = 0 if w.crates == 0 else cfg(game).sign_strain[sign_of(game)]
	return [w.strain[0] + more, w.strain[1] + more]


static func moves(game) -> Array:
	var found: Array = ways(game).filter(func(w): return cfg(game).ways[w].crates == 0 and game.matters.rig.strain > 0 or cfg(game).ways[w].crates > 0 and Market.space(game) > loaded(game))
	return found.map(func(w): return {"type": "rig", "do": w}) + [{"type": "rig", "do": "back"}]


static func act(game, what: Variant) -> String:
	if not out(game) or not what is String or not moves(game).has({"type": "rig", "do": what}):
		return "that can't be done now"
	if what == "back":
		_home(game, false)
		return ""
	var rig: Dictionary = game.matters.rig
	var way: Dictionary = cfg(game).ways[what]
	var bounds: Array = strain_of(game, what)
	rig.strain = maxi(0, rig.strain + game.rng.between("dice", bounds[0], bounds[1]))
	_time(game, 1)
	if rig.strain >= cfg(game).limit:
		_home(game, true)
		return ""
	var got := {}
	for i in mini(way.crates, Market.space(game) - loaded(game)):
		var id: String = _grade(game, rig.kind, way.grade)
		got[id] = got.get(id, 0) + 1
	for id in got:
		rig.load[id] = rig.load.get(id, 0) + got[id]
	rig.turn += 1
	game.events.append({"kind": "rig_turn", "of": rig.kind, "way": what, "got": got, "strain": rig.strain})
	if rig.turn >= cfg(game).turns or Market.space(game) <= loaded(game):
		_home(game, false)
	return ""


static func _grade(game, kind: String, more: int) -> String:
	var it: Dictionary = cfg(game).kinds[kind]
	var roll: int = game.rng.between("dice", 1, 100) + it.sites[game.port].rich
	var at := 0
	for step in cfg(game).grades:
		if roll > step:
			at += 1
	var items: Array = game.data.expeditions.kinds[kind]["items"]
	return items[mini(at + more, items.size() - 1 if fitted(game, kind) else 1)].id      # the best of it is out of reach by hand


# Back to the dock: with all of it, or, when something gave way, with half and a repair to pay for.
static func _home(game, broke: bool) -> void:
	var rig: Dictionary = game.matters.rig
	var lost := 0
	if broke:
		for id in rig.load.keys():
			var gone: int = (rig.load[id] + 1) / 2
			rig.load[id] -= gone
			lost += gone
	var n := loaded(game)
	for id in rig.load:
		if rig.load[id] > 0:
			var have: Dictionary = game.finds.get(id, {"raw": 0, "tested": 0})
			have.raw += rig.load[id]
			game.finds[id] = have
			game.known[id] = load("res://core/expedition.gd").tier(game.data, id)
	game.matters.erase("rig")
	if broke:
		Money.pay(game, cfg(game).repair)
		game.change_morale(-1)
	game.events.append({"kind": "rig_home", "of": rig.kind, "crates": n, "broke": 1 if broke else 0, "lost": lost, "cost": cfg(game).repair if broke else 0})


static func _time(game, watches: int) -> void:
	var since: int = game.watch
	game.watch += watches
	Jobs.expire(game)
	game.port_days(since)


# ---- Selling it, and contracts for it ----

static func is_kind(data, kind: String) -> bool:
	return data.rigs.kinds.has(kind)


# What a place pays, in a hundred of its worth: the office beside the diggings pays little, and somewhere that needs it pays well. Once
# the buyers know the ship (the card), any open market takes it.
static func percent(game, kind: String) -> int:
	if kind_at(game.data, game.port) == kind:
		return cfg(game).site_pays
	var pays: int = game.data.expeditions.kinds[kind].buyers.get(game.data.ports[game.port].kind, {}).get("raw", 0)
	return maxi(pays, cfg(game).card_pays) if card(game, kind) else pays


static func card(game, kind: String) -> bool:
	return game.matters.get("rig_sales", {}).get(kind, 0) >= cfg(game).card_after


# One selling visit to somewhere other than the diggings, however much is sold.
static func sold(game, kind: String) -> void:
	if kind_at(game.data, game.port) == kind or game.visit.sold.has("rig_counted"):
		return
	game.visit.sold["rig_counted"] = 1
	var was := card(game, kind)
	if not game.matters.has("rig_sales"):
		game.matters["rig_sales"] = {}
	game.matters.rig_sales[kind] = game.matters.rig_sales.get(kind, 0) + 1
	if card(game, kind) and not was:
		game.events.append({"kind": "rig_card", "of": kind})


# The crates in the hold that would do for a contract: the plainest first.
static func suits(game, fetch: Dictionary) -> Array:
	var items: Array = game.data.expeditions.kinds[fetch.kind]["items"]
	return items.slice(fetch.grade).map(func(i): return i.id).filter(func(id): return game.finds.has(id) and game.finds[id].raw > 0)


static func held_for(game, fetch: Dictionary) -> int:
	var n := 0
	for id in suits(game, fetch):
		n += game.finds[id].raw
	return n


# Where an order's ore or gas is still to be found: the nearest place for it that isn't settling. "" once there's enough, and for any other job.
static func source(game, entry: Dictionary) -> String:
	if not entry.has("fetch") or held_for(game, entry.fetch) >= entry.fetch.crates:
		return ""
	var sites: Array = cfg(game).kinds[entry.fetch.kind].sites.keys()
	var ready: Array = sites.filter(func(p): return rested(game, p) == 0)
	var near: String = Routes.nearest(game, ready if not ready.is_empty() else sites)
	return near if near != "" else sites[0]


static func hand_over(game, fetch: Dictionary) -> bool:
	if held_for(game, fetch) < fetch.crates:
		return false
	var left: int = fetch.crates
	for id in suits(game, fetch):
		var n: int = mini(left, game.finds[id].raw)
		game.finds[id].raw -= n
		left -= n
		if game.finds[id].raw + game.finds[id].tested == 0:
			game.finds.erase(id)
	return true


static func good(matters: Dictionary, data) -> bool:
	var days: Variant = matters.get("dug", {})
	if not days is Dictionary or not days.keys().all(func(p): return data.ports.has(p) and days[p] is int):
		return false
	var sales: Variant = matters.get("rig_sales", {})
	if not sales is Dictionary or not sales.keys().all(func(k): return data.rigs.kinds.has(k) and sales[k] is int):
		return false
	if not matters.has("rig"):
		return true
	var rig: Variant = matters.rig
	if not rig is Dictionary or not data.rigs.kinds.has(rig.get("kind")) or not rig.get("turn") is int or not rig.get("strain") is int or not rig.get("load") is Dictionary:
		return false
	var ids: Array = data.expeditions.kinds[rig.kind]["items"].map(func(i): return i.id)
	return rig.load.keys().all(func(id): return id in ids and rig.load[id] is int and rig.load[id] >= 0)
