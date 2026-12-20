# The file on the enemy's leaders (docs/plan-g29-cold-conduct.md): the liaison asks, the Captain watches, the file keeps it.
extends RefCounted

const Money = preload("money.gd")


# The liaison's brief waits to be taken: the spy chapter is closed and some days have gone.
static func offered(game) -> bool:
	return game.dossier.is_empty() and not game.chapter.is_empty() and game.ending.is_empty() and game.day() >= game.chapter.day + game.data.dossier.after_days


static func take(game) -> String:
	if not offered(game):
		return "there is no brief to take"
	game.dossier = {"brief": game.data.dossier.brief.leader, "seen": []}
	game.events.append({"kind": "brief_taken"})
	return ""


static func leader(game) -> Dictionary:
	return {} if game.dossier.is_empty() or game.dossier.brief == "" else game.data.dossier.leaders[game.dossier.brief]


static func _has(game, id: String, ways: Array) -> bool:
	return game.dossier.seen.any(func(f): return f.leader == id and f.way in ways)


static func watched(game, id: String) -> bool:
	return _has(game, id, game.data.dossier.ways.keys())


# Who may be watched in person: the one asked for, and the others once the first has been filed.
static func open(game, id: String) -> bool:
	return not game.dossier.is_empty() and not watched(game, id) and (game.dossier.brief in ["", id])


static func here(game) -> String:
	for id in game.data.dossier.leaders:
		if game.data.dossier.leaders[id].port == game.port and open(game, id):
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


# Run after every action: what the Captain's own work turns up about the leaders. At most one a day.
static func settle(game) -> void:
	if game.dossier.is_empty() or game.ending.size() > 0 or game.dossier.seen.any(func(f): return f.day == game.day() and game.data.dossier.passive.has(f.way)):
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
	for way in ways:
		for id in game.data.dossier.leaders:
			# talk and cargo speak of a leader near by; the rest may turn up anything on anyone
			if not _has(game, id, [way]) and (not way in ["bar", "cargo"] or game.port in game.data.dossier.leaders[id].near):
				game.dossier.seen.append({"leader": id, "way": way, "day": game.day()})
				game.events.append({"kind": "file_note", "leader": id, "way": way})
				return


# The leaders with something in the file the liaison has not heard.
static func untold(game) -> Array:
	return [] if game.dossier.is_empty() else game.data.dossier.leaders.keys().filter(func(id): return game.dossier.seen.any(func(f): return f.leader == id and not f.get("told", false)))


static func kind_of(game, way: String) -> String:
	return game.data.dossier.ways.get(way, game.data.dossier.passive.get(way, {})).kind


# Two kinds of proof the liaison has heard make a file that holds.
static func holds(game, id: String) -> bool:
	var kinds := {}
	for f in game.dossier.get("seen", []):
		if f.leader == id and f.get("told", false):
			kinds[kind_of(game, f.way)] = true
	return kinds.size() >= 2


static func tell(game, id: Variant) -> String:
	if not id is String or not id in untold(game):
		return "there is nothing new to tell of them"
	var held := holds(game, id)
	var kinds: Array = []
	for f in game.dossier.seen:
		if f.leader == id and not f.get("told", false):
			f["told"] = true
			if not kind_of(game, f.way) in kinds:
				kinds.append(kind_of(game, f.way))
	game.events.append({"kind": "told_brandt", "leader": id, "kinds": kinds, "verdict": "again" if held else "holds" if holds(game, id) else "thin"})
	return ""
