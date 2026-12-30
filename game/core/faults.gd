# Ship faults. Each is a record in data/faults.json; the state of all of them is game.faults: id -> {broken, patched, in}.
# A new fault is a new record there. What a fault does while broken is its "effects", read by the few places that ask:
#   arrival_morale (added to morale on each docking), no_jobs (job types not offered), dive_heat (added to every
#   Silent Running order's heat), sweep_heat (added to it only on a turn when the hunter sweeps), order_heat ({order: extra heat}),
#   array_weak (listening learns nothing). tools/world/dive_faults.py checks that a dive can still be survived.
# "wear": journeys until it first fails by itself (0: it only starts when something starts it, such as the director).
extends RefCounted
const Upgrades = preload("upgrades.gd")
const Yards = preload("yards.gd")

const Money = preload("money.gd")


static func blank() -> Dictionary:
	return {"broken": 0, "patched": 0, "in": 0}


static func broken_ids(game) -> Array:
	return game.data.faults.keys().filter(func(id): return game.faults[id].broken)


static func active_ids(game) -> Array:
	return game.data.faults.keys().filter(func(id): return game.faults[id].broken or game.faults[id].patched)


static func is_broken(game, id: String) -> bool:
	return game.faults[id].broken == 1


# The sum of a numeric effect over the faults now broken.
static func total(game, key: String) -> int:
	var n := 0
	for id in broken_ids(game):
		n += int(game.data.faults[id].effects.get(key, 0))
	return n


static func has_effect(game, key: String) -> bool:
	return total(game, key) > 0


# What a Silent Running order adds to the ship's heat now.
static func order_heat(game, name: String, base: int, swept := false) -> int:
	var n: int = base + total(game, "dive_heat") + (total(game, "sweep_heat") if swept else 0)
	for id in broken_ids(game):
		n += int(game.data.faults[id].effects.get("order_heat", {}).get(name, 0))
	return n


static func blocks_job(game, entry: Dictionary) -> bool:
	return broken_ids(game).any(func(id): return entry.type in game.data.faults[id].effects.get("no_jobs", []))


static func start_wear(game) -> void:
	for id in game.data.faults:
		var wear: int = game.data.faults[id].wear
		game.faults[id] = blank()
		if wear > 0:
			game.faults[id]["in"] = game.rng.between("events", 1, wear)


# Docking: a broken fault wears on the crew; a fault with a countdown draws nearer.
static func on_arrival(game) -> void:
	for id in game.data.faults:
		var state: Dictionary = game.faults[id]
		if state.broken:
			game.change_morale(int(game.data.faults[id].effects.get("arrival_morale", 0)))
		elif state["in"] > 0:
			state["in"] -= 1
			if state["in"] == 0:
				start(game, id)


# The fault begins: from wear, or from the director, or a test.
static func start(game, id: String) -> void:
	if Upgrades.proofed(game, id):
		return
	var record: Dictionary = game.data.faults[id]
	game.faults[id] = {"broken": 1, "patched": 0, "in": 0}
	game.change_morale(int(record.start_morale))
	game.events.append(_event(record, "started", id))


static func _event(record: Dictionary, what: String, id: String) -> Dictionary:
	return {"kind": record.events.get(what, "fault_" + what), "fault": id}


static func patch(game, id: Variant) -> String:
	if not id is String or not game.data.faults.has(id) or not is_broken(game, id):
		return "nothing needs a patch"
	var record: Dictionary = game.data.faults[id]
	Money.pay(game, record.patch.cost)
	if record.patch.roll > 0:
		var total: int = game.roll()
		if total < record.patch.roll:
			game.events.append({"kind": "fault_patch_failed", "fault": id, "total": total, "needed": record.patch.roll})
			return ""
	game.faults[id] = {"broken": 0, "patched": 1, "in": record.patch.journeys}
	game.events.append(_event(record, "patched", id))
	return ""


# Where a fault can be mended and for what: the yard mends all; some are also mended by a mechanic drinking in a bar.
static func repair_cost(game, id: String) -> int:
	var record: Dictionary = game.data.faults[id]
	if Yards.mends(game.data, game.port) and game.voyage.is_empty() and not game.yard_busy():
		return record.repair.cost
	if record.has("bar_repair") and in_bar(game):
		return record.bar_repair.cost
	return -1


static func in_bar(game) -> bool:
	return game.voyage.is_empty() and game.at == "" and game.data.ports[game.port].kind in game.data.bar.kinds


static func repair(game, id: Variant) -> String:
	if not id is String or not game.data.faults.has(id) or not (game.faults[id].broken or game.faults[id].patched):
		return "nothing needs repair"
	var cost: int = repair_cost(game, id)
	if cost < 0:
		return "no one here can do that"
	var record: Dictionary = game.data.faults[id]
	game.faults[id] = blank()
	Money.pay(game, cost)
	game.events.append(_event(record, "repaired", id))
	return ""


# The words for the fault named in an order: by its name or its id, else every fault that could be dealt with.
static func named(game, said: String, ids: Array, has: Callable) -> Array:
	var hits: Array = ids.filter(func(id): return has.call(said, id) or Array(game.data.faults[id].name.to_lower().split(" ")).any(func(w): return w.length() > 3 and has.call(said, w)))
	return hits if not hits.is_empty() else ids
