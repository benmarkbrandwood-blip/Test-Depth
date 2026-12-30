# Trade and war states (docs/plan-g15-e7-standing.md, E7c): timed records from data/states.json, one per system at most.
# They start only once the lanes are open. A blockade shuts a system's lanes, but never cuts the Captain or anyone else off.
extends RefCounted

const Moons = preload("moons.gd")
const Chord = preload("chord.gd")
const After = preload("after.gd")


# Called after every action: the days that have turned over since the last look.
static func tick(game) -> void:
	if not game.lanes_open():
		return
	if game.states_day == 0:
		game.states_day = game.day() - 1
	while game.states_day < game.day():
		game.states_day += 1
		_day(game, game.states_day)


static func active(game, system: String) -> Dictionary:
	var entry: Dictionary = game.states.get(system, {})
	return game.data.states[entry.id] if entry.get("id", "") != "" else {}


# After the wave the war runs down: war states end by the peace day, and no new one starts (docs/plan-g49-after-the-wave.md).
static func peace_day(game) -> int:
	return game.moons.chord.freed + game.data.chord.peace_days if Chord.freed(game) else 0


static func at_peace(game, today: int) -> bool:
	return Chord.freed(game) and today >= peace_day(game)


static func _day(game, today: int) -> void:
	var rules: Dictionary = game.data.rules.states
	var running := 0
	if at_peace(game, today) and not game.moons.has("peace"):
		game.moons["peace"] = today
		game.events.append({"kind": "war_over"})
	for system in game.states.keys():
		var entry: Dictionary = game.states[system]
		if entry.id == "":
			continue
		if today >= entry.until or (Chord.freed(game) and game.data.states[entry.id].get("war", false) and today >= peace_day(game)):
			game.events.append({"kind": "state_ended", "state": entry.id, "system": system})
			game.states[system] = {"id": "", "until": today + game.data.states[entry.id].cooldown}
		else:
			running += 1
	if running >= rules.at_once or game.rng.between("world", 1, 100) > rules.chance:
		return
	var calm: Array = game.data.systems.keys().filter(func(s): return not game.states.has(s) or (game.states[s].id == "" and today >= game.states[s].until))
	if calm.is_empty():
		return
	var system: String = calm[game.rng.between("world", 0, calm.size() - 1)]
	var ids: Array = game.data.states.keys().filter(func(k): return not (Chord.freed(game) and game.data.states[k].get("war", false)) and (After.on(game) or not game.data.states[k].get("new_world", false)))
	var id: String = ids[game.rng.between("world", 0, ids.size() - 1)]
	var record: Dictionary = game.data.states[id]
	if record.closes_lanes and not may_blockade(game, system):
		return
	game.states[system] = {"id": id, "until": today + game.rng.between("world", record.days_low, record.days_high)}
	game.events.append({"kind": "state_started", "state": id, "system": system})


# From the Waking until the host is dealt with, Haldmark's warships hold the lanes into its own systems (docs/plan-g32-five.md).
# Ships already inside come and go; ships from outside get in only by running silent.
static func cordon(game, a: String, b: String) -> bool:
	var to: String = game.data.system_of(b)
	return (game.waking.has("day") and not game.passenger.has("done") or Moons.blockaded(game)) and game.data.system_of(a) != to and game.data.systems[to].sovereign == "Haldmark"


static func blockaded(game, system: String) -> bool:
	return active(game, system).get("closes_lanes", false)


# A blockade by war state shuts the lanes into and out of a system; only a ship running silent gets through (docs/plan-g71-blockades-and-routes.md).
static func sealed(game, a: String, b: String) -> bool:
	var from: String = game.data.system_of(a)
	var to: String = game.data.system_of(b)
	return from != to and (blockaded(game, from) or blockaded(game, to))


# Is this leg one that only a silent ship can make, whoever is holding the lane?
static func picketed(game, a: String, b: String) -> bool:
	return cordon(game, a, b) or sealed(game, a, b)


# For the maps: is anyone holding the lanes into this system?
static func held(game, system: String) -> bool:
	return blockaded(game, system) or game.data.systems[system].ports.any(func(p): return game.data.lanes_from(p).any(func(l): return cordon(game, l.far, p)))


# The supply check: never the home system, never where the ship is or is bound, and never one whose closing would cut
# another open system off from home.
static func may_blockade(game, system: String) -> bool:
	var home: String = game.data.home_system().id
	var here: Array = [home, game.data.system_of(game.port)]
	if game.voyage.has("to"):
		here.append(game.data.system_of(game.voyage.to))
	if system in here:
		return false
	var shut: Array = game.data.systems.keys().filter(func(s): return s == system or blockaded(game, s))
	var reached: Array = [home]
	var next: Array = [home]
	while not next.is_empty():
		var from: String = next.pop_back()
		for other in game.data.systems:
			if other not in reached and other not in shut and _joined(game.data, from, other):
				reached.append(other)
				next.append(other)
	return reached.size() == game.data.systems.size() - shut.size()


static func _joined(data, a: String, b: String) -> bool:
	return data.systems[a].ports.any(func(p): return data.systems[b].ports.any(func(q): return data.linked(p, q)))
