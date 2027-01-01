# Hearth's part of the case (docs/plan-g89-the-moons-own-work.md): samples from people on six worlds, in at least four systems, and
# from two animals; then the ship's laboratory puts them side by side; then one person is talked aboard, to be freed at the kiln.
# Nobody is sampled without being asked. It's nobody's job, and nobody pays. Kept in game.moons: people, animals, guest, guest_after.
extends RefCounted

const Moons = preload("moons.gd")
const Money = preload("money.gd")
const Pods = preload("pods.gd")


static func cfg(game) -> Dictionary:
	return game.data.moons.samples


static func people(game) -> Array:
	return game.moons.get("people", [])


static func _systems(game) -> Array:
	var out := {}
	for p in people(game):
		out[game.data.system_of(p)] = 1
	return out.keys()


# ---- Samples ----

static func sampling(game) -> bool:
	return "sampled" in Moons.wants(game)


# Why nobody can be asked at this place, or "": "done" (six already), "asked", "near" (this system has given enough), or "unfree".
# Two of the six may come from a system that's been asked already, so that the six are always from four systems or more.
static func why_not_people(game, port: String) -> String:
	var c: Dictionary = cfg(game)
	if people(game).size() >= c.people:
		return "done"
	if port in people(game):
		return "asked"
	if port in c.unfree:
		return "unfree"
	var systems: Array = _systems(game)
	return "near" if game.data.system_of(port) in systems and people(game).size() - systems.size() >= c.people - c.systems else ""


static func animals_left(game) -> Array:
	return cfg(game).animals.keys().filter(func(p): return not p in game.moons.get("animals", []))


# Where a sample could still be had: the two animals, and any place whose people haven't been asked.
static func places(game) -> Array:
	if not sampling(game):
		return []
	var out := animals_left(game)
	for p in game.data.ports:
		if not p in out and why_not_people(game, p) == "":
			out.append(p)
	return out


static func can_sample(game, what: Variant) -> bool:
	if not sampling(game) or not Moons._docked(game) or not game.deciding.is_empty() or not game.expedition.is_empty():
		return false
	return why_not_people(game, game.port) == "" if what is String and what == "people" else what is String and what == "animal" and game.port in animals_left(game)


static func sample(game, what: Variant) -> String:
	if not can_sample(game, what):
		return "there's nothing to sample here"
	var key: String = "people" if what == "people" else "animals"
	var n: int = game.moons.get(key, []).size()
	game.moons[key] = game.moons.get(key, []) + [game.port]
	game.events.append({"kind": "sampled", "of": what, "at": game.port, "n": n})
	return ""


# ---- The laboratory ----

# The ship's own, or one that's in the place where the ship is docked.
static func laboratory(game) -> bool:
	return Pods.ready(game, "lab") or game.data.ports[game.port].kind in cfg(game).laboratories


static func comparing(game) -> bool:
	return "compared" in Moons.wants(game)


static func can_compare(game) -> bool:
	return comparing(game) and Moons._docked(game) and laboratory(game) and game.deciding.is_empty() and game.expedition.is_empty()


static func compare(game) -> String:
	if not can_compare(game):
		return "that needs a laboratory"
	game.lay_up(1)
	game.events.append({"kind": "compared"})
	return ""


# ---- The inspector at Umbra ----

static func inviting(game) -> bool:
	return "guest_aboard" in Moons.wants(game)


static func waits_until(game) -> int:
	var day: int = game.moons.get("guest_after", 0)
	return day if day > game.day() else 0


static func can_invite(game, way: Variant) -> bool:
	return inviting(game) and way is String and cfg(game).ways.has(way) and game.port == cfg(game).guest.at and waits_until(game) == 0 and Moons._docked(game) \
		and game.deciding.is_empty() and game.expedition.is_empty() and game.cash >= cfg(game).ways[way].cash


# Each way tells its chance first. One that fails costs a day, and can be tried again, or another way can.
static func invite(game, way: Variant) -> String:
	if not can_invite(game, way):
		return "they can't be reached like that now"
	var how: Dictionary = cfg(game).ways[way]
	Money.pay(game, how.cash)
	if game.rng.between("events", 1, 100) > how.chance:
		game.moons["guest_after"] = game.day() + 1
		game.events.append({"kind": "guest_missed", "way": way})
		return ""
	game.change_standing(how.standing, true)
	game.change_morale(how.morale)
	game.moons["guest"] = 1
	game.events.append({"kind": "guest_aboard", "way": way})
	return ""


static func moves(game) -> Array:
	var out: Array = []
	for what in ["people", "animal"]:
		if can_sample(game, what):
			out.append({"type": "sample", "of": what})
	if can_compare(game):
		out.append({"type": "compare"})
	for way in cfg(game).ways:
		if can_invite(game, way):
			out.append({"type": "invite", "way": way})
	return out


# ---- Saves ----

# The proof is what has been done, and nothing else: a ship followed or a prisoner taken under the old rules doesn't count, and nobody
# is sent to Hearth ahead of Ledger.
static func settle(moons: Dictionary) -> void:
	moons.erase("ahead")
	if moons.get("met") is Array and "hearth" in moons.met or not moons.get("proof") is Dictionary or not moons.proof.get("hearth") is int:
		return
	var n: int = ["people", "animals"].reduce(func(sum, k): return sum + (moons.get(k).size() if moons.get(k) is Array else 0), 0)
	moons.proof["hearth"] = 10 if moons.get("guest") is int else mini(moons.proof.hearth, n + 1) if n == 8 else n


static func good(moons: Dictionary, data) -> bool:
	return (not moons.has("people") or moons.people is Array and moons.people.all(func(p): return data.ports.has(p))) \
		and (not moons.has("animals") or moons.animals is Array and moons.animals.all(func(p): return data.moons.samples.animals.has(p))) \
		and ["guest", "guest_after"].all(func(k): return not moons.has(k) or moons[k] is int)
