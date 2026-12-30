# Chapter 4, the Passenger (docs/plan-g31-passenger.md): a second bay, a host taken alive, and the assay.
extends RefCounted

const Money = preload("money.gd")
const Pods = preload("pods.gd")
const Yards = preload("yards.gd")
const Dossier = preload("dossier.gd")
const Bar = preload("bar.gd")
const Fight = preload("fight.gd")


static func done(game) -> bool:
	return game.passenger.has("done")


static func aboard(game) -> bool:
	return game.passenger.has("id") and not done(game)


static func _docked(game) -> bool:
	return game.voyage.is_empty() and game.at == "" and game.dive.is_empty()


# The liaison asks, at the next dock after the Waking.
static func settle(game) -> void:
	if not game.passenger.is_empty() or not game.waking.has("done") or not game.ending.is_empty() or not _docked(game):
		return
	game.passenger = {"asked": game.day()}
	game.events.append({"kind": "passenger_asked"})


static func can_add_bay(game) -> bool:
	return game.waking.has("done") and game.extra_bay == 0 and _docked(game) and not game.yard_busy() and Yards.full(game.data, game.port) and game.cash >= game.data.passenger.bay.cost


static func add_bay(game) -> String:
	if not can_add_bay(game):
		return "no yard here will open a second bay"
	var bay: Dictionary = game.data.passenger.bay
	Money.pay(game, bay.cost + bay.days * Money.wage(game))
	game.extra_bay = 1
	game.yard_work(bay.days, "", "bay")
	game.events.append({"kind": "bay_added", "by": game.visit.yard})
	return ""


# The leader who can be taken here: one whose file holds, at their own place.
static func here(game) -> String:
	for id in game.data.dossier.leaders:
		if game.data.dossier.leaders[id].port == game.port and Dossier.holds(game, id):
			return id
	return ""


# The leader kept at a place, if their file holds: the one a ship would come in dark to take.
static func waiting_at(game, place: String) -> String:
	if game.passenger.is_empty() or game.passenger.has("id") or not game.passenger.has("asked") or not "brig" in game.pods:
		return ""
	for id in game.data.dossier.leaders:
		if game.data.dossier.leaders[id].port == place and Dossier.holds(game, id):
			return id
	return ""


static func can_take(game, way: String) -> bool:
	if game.passenger.is_empty() or game.passenger.has("id") or not _docked(game) or not game.data.passenger.ways.has(way):
		return false
	var id := here(game)
	if id == "" or not "brig" in game.pods or not game.prisoner.is_empty() or game.visit.get("black", 0) != 1 or game.passenger.has("way"):
		return false
	var how: Dictionary = game.data.passenger.ways[way]
	return game.cash >= how.cash and (how.needs == "" or game.dossier.seen.any(func(f): return f.leader == id and Dossier.kind_of(game, f.way) == how.needs))


static func take(game, way: Variant) -> String:
	if not way is String or not can_take(game, way):
		return "nobody can be taken like that here"
	var how: Dictionary = game.data.passenger.ways[way]
	Money.pay(game, how.cash)
	game.passenger["way"] = way
	game.passenger["at"] = here(game)
	Bar.muster(game)
	var guards: int = mini(how.guards + game.passenger.get("alert", 0), 6)
	Fight.start(game, "home", Bar.party(game), guards, "host")
	game.fight["mark"] = game.fight.units.size() - guards      # the first of the guards stands between you and the one you came for
	return ""


# What the fight settles: won, and the host is in the brig; otherwise the ship is known and the way in is shut for this visit.
static func after(game, e: Dictionary) -> void:
	Bar.after(game, e)
	var how: Dictionary = game.data.passenger.ways[game.passenger.way]
	if e.result == "won" and game.ending.is_empty():
		game.notoriety.consortium = mini(4, game.notoriety.consortium + how.notoriety)
		game.change_morale(how.morale)
		game.passenger["id"] = game.passenger.at
		if how.days > 0:
			game.lay_up(how.days)
		game.events.append({"kind": "host_taken", "leader": game.passenger.id, "way": game.passenger.way})
	else:
		game.notoriety.consortium = mini(4, game.notoriety.consortium + 1)
		game.passenger["alert"] = mini(game.passenger.get("alert", 0) + 1, 3)      # they are ready for the next try
		game.events.append({"kind": "host_missed", "leader": game.passenger.at})
	game.passenger.erase("way")
	game.passenger.erase("at")


static func can_assay(game) -> bool:
	return aboard(game) and not game.passenger.has("assayed") and _docked(game) and "brig" in game.pods and Pods.ready(game, "lab")


static func assay(game) -> String:
	if not can_assay(game):
		return "the assay needs someone in the brig and the laboratory fitted"
	game.passenger["assayed"] = game.day()
	game.lay_up(1)
	game.events.append({"kind": "assayed", "leader": game.passenger.id})
	return ""


static func can_decide(game) -> bool:
	return aboard(game) and game.passenger.has("assayed") and _docked(game)


static func decide(game, choice: Variant) -> String:
	if not can_decide(game) or not choice is int or choice < 0 or choice >= game.data.passenger.fates.size():
		return "there's nothing to decide yet"
	var fate: Dictionary = game.data.passenger.fates[choice]
	game.change_standing({"haldmark": fate.haldmark})
	game.change_morale(fate.morale)
	game.notoriety.consortium = mini(4, game.notoriety.consortium + fate.notoriety)
	game.passenger["fate"] = choice
	game.passenger["done"] = game.day()
	game.events.append({"kind": "host_gone", "choice": choice})
	game.events.append({"kind": "passenger_closed"})
	game.events.append({"kind": "blockade_lifted"})
	return ""
