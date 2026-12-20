# Chapter 4, the Passenger (docs/plan-g31-passenger.md): a second bay, a host taken alive, and the assay.
extends RefCounted

const Money = preload("money.gd")
const Pods = preload("pods.gd")
const Dossier = preload("dossier.gd")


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
	return game.waking.has("done") and game.extra_bay == 0 and _docked(game) and game.port in game.data.pods.brig.yards and game.cash >= game.data.passenger.bay.cost


static func add_bay(game) -> String:
	if not can_add_bay(game):
		return "no yard here will open a second bay"
	var bay: Dictionary = game.data.passenger.bay
	Money.pay(game, bay.cost + bay.days * Money.wage(game))
	game.extra_bay = 1
	game.lay_up(bay.days)
	game.events.append({"kind": "bay_added"})
	return ""


# The leader who can be taken here: one whose file holds, at their own place.
static func here(game) -> String:
	for id in game.data.dossier.leaders:
		if game.data.dossier.leaders[id].port == game.port and Dossier.holds(game, id):
			return id
	return ""


static func can_take(game, way: String) -> bool:
	if game.passenger.is_empty() or game.passenger.has("id") or not _docked(game) or not game.data.passenger.ways.has(way):
		return false
	var id := here(game)
	if id == "" or not "brig" in game.pods or not game.prisoner.is_empty():
		return false
	var how: Dictionary = game.data.passenger.ways[way]
	return game.cash >= how.cash and (how.needs == "" or game.dossier.seen.any(func(f): return f.leader == id and Dossier.kind_of(game, f.way) == how.needs))


static func take(game, way: Variant) -> String:
	if not way is String or not can_take(game, way):
		return "nobody can be taken like that here"
	var how: Dictionary = game.data.passenger.ways[way]
	var id := here(game)
	Money.pay(game, how.cash)
	game.notoriety.consortium = mini(4, game.notoriety.consortium + how.notoriety)
	game.change_morale(how.morale)
	game.passenger["id"] = id
	game.passenger["way"] = way
	if how.days > 0:
		game.lay_up(how.days)
	game.events.append({"kind": "host_taken", "leader": id, "way": way})
	return ""


static func can_assay(game) -> bool:
	return aboard(game) and not game.passenger.has("assayed") and _docked(game) and "brig" in game.pods and "lab" in game.pods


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
		return "there is nothing to decide yet"
	var fate: Dictionary = game.data.passenger.fates[choice]
	game.change_standing({"haldmark": fate.haldmark})
	game.change_morale(fate.morale)
	game.notoriety.consortium = mini(4, game.notoriety.consortium + fate.notoriety)
	game.passenger["fate"] = choice
	game.passenger["done"] = game.day()
	game.events.append({"kind": "host_gone", "choice": choice})
	game.events.append({"kind": "passenger_closed"})
	return ""
