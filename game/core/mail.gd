# Mirror's three orders (docs/plan-g89-the-moons-own-work.md): on the way from one world to another the ship hears a message drone
# go by with an order in it, and the Captain may go under and catch it. It's nobody's job and nobody pays: what's caught is the
# Moon's. One can pass on any open trip that has nothing else to meet on it, so one that gets away is followed by another.
extends RefCounted

const Moons = preload("moons.gd")


static func wanted(game) -> bool:
	return "orders_caught" in Moons.wants(game)


# On leaving. A hunter due on this trip waits for the next one, as it does for a ship that's to be boarded.
static func plan(game) -> void:
	var v: Dictionary = game.voyage
	if not wanted(game) or v.has("station") or ["dark", "deep", "board"].any(func(k): return v.has(k)):
		return
	if v.has("hunter"):
		v.erase("hunter")
		game.dive_in = 1
	v["mail"] = game.watch + maxi(1, (v.arrive - game.watch) / 2)


# Which of the three it is: 0, 1 or 2.
static func which(game) -> int:
	return mini(Moons.progress(game, "mirror"), game.data.moons.orders.size() - 1)


static func come(game) -> void:
	if not wanted(game):
		return
	game.voyage["mail_near"] = 1
	game.events.append({"kind": "orders_near", "n": which(game)})


static func can_catch(game) -> bool:
	return game.voyage.has("mail_near") and wanted(game) and game.dive.is_empty() and game.duel.is_empty() and game.hunt.is_empty() and game.fight.is_empty()


static func catch_it(game) -> String:
	if not can_catch(game):
		return "there's no drone to catch"
	game.voyage.erase("mail_near")
	load("res://core/dive.gd").start(game, true)
	game.dive["mail"] = 1
	return ""


# Time has passed, and it has gone by.
static func gone(game) -> void:
	if game.voyage.has("mail_near"):
		game.voyage.erase("mail_near")
		game.events.append({"kind": "orders_missed"})


# The end of the wait under: nothing here touches the job in hand.
static func dived(game, got: bool) -> void:
	game.events.append({"kind": "orders_caught", "n": which(game), "seen": game.matters.get("turning", 0)} if got else {"kind": "orders_missed"})
