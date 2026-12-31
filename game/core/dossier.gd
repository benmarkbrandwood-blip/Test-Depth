# The file on the enemy's leaders (docs/plan-g29-cold-conduct.md): the liaison asks, the Captain watches, the file keeps it.
extends RefCounted

const Money = preload("money.gd")
const Career = preload("career.gd")


# The liaison's brief waits to be taken: the spy chapter is closed and some days have gone.
static func offered(game) -> bool:
	if not game.dossier.is_empty() or game.chapter.is_empty() or not game.ending.is_empty():
		return false
	if Career.quick:
		return game.day() >= game.chapter.day + game.data.dossier.after_days
	return not game.career.is_empty() and game.day() >= game.career.get("day", -100) + game.data.rules.pace.after_career


static func take(game) -> String:
	if not offered(game):
		return "there is no brief to take"
	game.dossier = {"brief": game.data.dossier.brief.leader, "seen": []}
	game.events.append({"kind": "brief_taken"})
	return ""


static func leader(game) -> Dictionary:
	return {} if game.dossier.is_empty() or _asked(game) == "" else game.data.dossier.leaders[game.dossier.brief]


# The one Brandt asked for first, until they have been watched, or until talk picked up elsewhere has made their file hold.
static func _asked(game) -> String:
	var id: String = game.dossier.brief
	return "" if id == "" or holds(game, id) else id


static func _has(game, id: String, ways: Array) -> bool:
	return game.dossier.seen.any(func(f): return f.leader == id and f.way in ways)


static func watched(game, id: String) -> bool:
	return _has(game, id, game.data.dossier.ways.keys())


# Who may be watched in person: the one asked for, and the others once the first has been filed.
static func open(game, id: String) -> bool:
	return not game.dossier.is_empty() and not watched(game, id) and (_asked(game) in ["", id])


static func here(game) -> String:
	for id in game.data.dossier.leaders:
		if game.data.dossier.leaders[id].port == game.port and open(game, id) and not closed(game):
			return id
	return ""


static func can_watch(game, way: String) -> bool:
	return here(game) != "" and game.data.dossier.ways.has(way) and game.cash >= game.data.dossier.ways[way].cash


static func watch(game, way: Variant) -> String:
	if not way is String or not can_watch(game, way):
		return "there is nobody to watch like that here"
	var how: Dictionary = game.data.dossier.ways[way]
	var who: String = here(game)
	Money.pay(game, how.cash)
	if how.noticed != "":
		game.notoriety[how.noticed] = mini(4, game.notoriety[how.noticed] + 1)
	game.dossier.seen.append({"leader": who, "way": way, "day": game.day()})
	game.dossier.brief = ""
	if how.days > 0:
		game.lay_up(how.days)
	game.events.append({"kind": "sighting", "leader": who, "way": way})
	return ""


static func _orders(game) -> int:
	return game.history.filter(func(a): return a.type == "order").size()


static func closed(game) -> bool:
	return game.dossier.has("closed")


# Once a file holds, the ship's records stop agreeing: the next time it has been under, or a few days on.
static func _close(game) -> void:
	if not game.dossier.has("held") or closed(game) or not game.voyage.is_empty() or not game.dive.is_empty() or not all_hold(game):
		return
	if _orders(game) <= game.dossier.orders and game.day() < game.dossier.held + game.data.dossier.wrong_after_days:
		return
	game.dossier["closed"] = game.day()
	game.dossier["orders"] = _orders(game)
	game.events.append({"kind": "conduct_closed"})


# Is there still something to collect? The Jobs page keeps the file until there isn't; after that it is in the Officers' Mess.
static func collecting(game) -> bool:
	return not game.dossier.is_empty() and not closed(game) and not all_hold(game)


# Is this leader still to be watched, for the Map and the file: not once their file holds, or the chapter is closed.
static func to_watch(game, id: String) -> bool:
	return open(game, id) and not closed(game) and not holds(game, id)


# A game from before 2026-12-27 could close the chapter on one file. Unless the next chapter has begun, it opens again until all four hold.
static func _reopen(game) -> void:
	if not closed(game) or not game.waking.is_empty() or all_hold(game):
		return
	for key in ["closed", "held", "orders"]:
		game.dossier.erase(key)
	game.events.append({"kind": "conduct_reopened", "leaders": remaining(game)})


# Run after every action: what the Captain's own work turns up about the leaders. At most one a day.
static func settle(game) -> void:
	if game.dossier.is_empty() or game.ending.size() > 0 or game.matters.has("after"):      # the leaders are themselves again, and the file is shut
		return
	_reopen(game)
	_close(game)
	if game.dossier.seen.any(func(f): return f.day == game.day() and game.data.dossier.passive.has(f.way)):
		return
	var ways: Array = []
	for e in game.events:
		if e.kind in ["bar_job", "bar_lead", "bar_relic", "bar_nothing"]:
			ways.append("bar")
		elif e.kind in ["intercepted", "captured"]:
			ways.append("dispatch")
		elif e.kind == "paid":
			ways.append("cargo")
		elif e.kind in ["sighted", "trail", "ship_sighted", "ship_trail"]:
			ways.append("tail")
		elif e.kind in ["prisoner_taken", "snatched"]:
			ways.append("statement")
		elif e.kind == "took" and not e.lost:
			ways.append("relic" if game.data.expeditions.kinds.relic.items.any(func(i): return i.id == e.item) else "sample")
	var order: Array = game.data.dossier.leaders.keys()
	var started: Array = order.filter(func(id): return game.dossier.seen.any(func(f): return f.leader == id))
	var enough := func(id): return game.dossier.seen.filter(func(f): return f.leader == id).map(func(f): return kind_of(game, f.way)).reduce(func(a, k): return a if k in a else a + [k], []).size() >= 2
	# proof goes first to a leader who has some but not yet enough, then to one with none, last to one already proved
	order = started.filter(func(id): return not enough.call(id)) + order.filter(func(id): return not id in started) + started.filter(func(id): return enough.call(id))
	for way in ways:
		for id in order:
			# talk and cargo speak of a leader near by; the rest may turn up anything on anyone
			if holds(game, id) and kind_of(game, way) != "message":      # finished: only a message is still worth keeping, to write one like it (passenger.gd)
				continue
			if not _has(game, id, [way]) and (not way in ["bar", "cargo"] or game.port in game.data.dossier.leaders[id].near):
				if holds(game, id):            # kept without a word: the file is finished
					game.dossier.seen.append({"leader": id, "way": way, "day": game.day(), "told": true})
					return
				game.dossier.seen.append({"leader": id, "way": way, "day": game.day()})
				game.events.append({"kind": "file_note", "leader": id, "way": way})
				return


# The leaders with something in the file the liaison has not heard. Once a file holds, nothing more is asked.
static func untold(game) -> Array:
	return [] if game.dossier.is_empty() or game.matters.has("after") else game.data.dossier.leaders.keys().filter(func(id): return not holds(game, id) and game.dossier.seen.any(func(f): return f.leader == id and not f.get("told", false)))


static func kind_of(game, way: String) -> String:
	return game.data.dossier.ways.get(way, game.data.dossier.passive.get(way, {})).kind


# The chapter closes only when the file holds on every leader (operator, 2026-12-27: a chapter had closed with two unchecked).
static func all_hold(game) -> bool:
	return game.data.dossier.leaders.keys().all(func(id): return holds(game, id))


static func remaining(game) -> Array:
	return game.data.dossier.leaders.keys().filter(func(id): return not holds(game, id))


# Two kinds of proof the liaison has heard make a file that holds.
static func holds(game, id: String) -> bool:
	var kinds := {}
	for f in game.dossier.get("seen", []):
		if f.leader == id and f.get("told", false):
			kinds[kind_of(game, f.way)] = true
	return kinds.size() >= 2


static func tell(game, id: Variant) -> String:
	if not id is String or not id in untold(game):
		return "there's nothing new to tell of them"
	var held := holds(game, id)
	var kinds: Array = []
	for f in game.dossier.seen:
		if f.leader == id and not f.get("told", false):
			f["told"] = true
			if not kind_of(game, f.way) in kinds:
				kinds.append(kind_of(game, f.way))
	if not game.dossier.has("held") and all_hold(game):
		game.dossier["held"] = game.day()
		game.dossier["orders"] = _orders(game)
	game.events.append({"kind": "told_brandt", "leader": id, "kinds": kinds, "verdict": "again" if held else "holds" if holds(game, id) else "thin", "n": game.data.dossier.leaders.size() - remaining(game).size()})
	return ""
