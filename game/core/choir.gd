# The Choir's law (docs/design-draft-endgame.md §5): relics may not be carried into Choir's Vigil. Command's errand to Cantor
# puts the Captain at the lock with one, and the Choir tells them what Command could not learn.
extends RefCounted


static func law(game, place: String) -> bool:
	return game.data.system_of(place) == game.data.choir.system


static func relics(game) -> Array:
	var kinds: Array = game.data.expeditions.kinds.relic.items.map(func(i): return i.id)
	return game.finds.keys().filter(func(id): return id in kinds and game.finds[id].raw + game.finds[id].tested > 0)


static func courier(game) -> Dictionary:
	return game.moons.get("courier", {})


static func carrying(game) -> bool:
	return not relics(game).is_empty() or (not courier(game).is_empty() and not courier(game).has("done"))


static func can_ask(game) -> bool:
	return game.passenger.has("done") and not game.moons.is_empty() and courier(game).is_empty() and not game.moons.get("chord", {}).has("freed") and game.voyage.is_empty() and game.at == "" and game.dive.is_empty()


static func ask(game) -> String:
	if not can_ask(game):
		return "Command has no errand for you now"
	game.moons["courier"] = {"day": game.day()}
	game.events.append({"kind": "courier_taken"})
	return ""


# Run at every arrival: the law takes what it forbids unless the ship came in unseen.
static func arrive(game) -> void:
	if not law(game, game.port):
		return
	var seen: bool = game.visit.get("black", 0) != 1
	var took: Array = relics(game)
	var errand: bool = not courier(game).is_empty() and not courier(game).has("done") and game.port == game.data.choir.place
	if took.is_empty() and not errand:
		return
	if seen:
		var n := 0
		for id in took:
			n += game.finds[id].raw + game.finds[id].tested
			game.finds.erase(id)
		game.events.append({"kind": "relics_seized", "n": n, "errand": 1 if errand else 0})
	if errand:
		game.moons.courier["done"] = game.day()
		game.moons.courier["seen"] = 1 if seen else 0
		game.cash += game.data.choir.pay
		game.moons["choir"] = game.day()
		game.moons["choir_talk"] = 0
		game.change_standing(game.data.choir.standing)          # they think well of whoever carried it
		game.events.append({"kind": "courier_done", "seen": 1 if seen else 0})



# The elder's talk at Cantor after the errand: two short scenes, two answers each.
static func talking(game) -> bool:
	return game.moons.get("choir_talk", -1) >= 0 and game.moons.choir_talk < game.data.choir.talk.size() and game.port == game.data.choir.place \
		and game.voyage.is_empty() and game.at == "" and game.dive.is_empty() and game.fight.is_empty()


static func stage(game) -> Dictionary:
	return game.data.choir.talk[game.moons.choir_talk] if talking(game) else {}


static func say(game, choice: Variant) -> String:
	if not talking(game) or not choice is int or choice < 0 or choice >= stage(game).choices.size():
		return "there is nobody to answer"
	var at: int = game.moons.choir_talk
	game.moons["choir_talk"] = at + 1
	var with: Array = game.moons.get("met", [])      # the errand and the cold place may be done in either order: 1 once Hollow is met, 2 once Mirror is too
	var met: int = 2 if "mirror" in with else 1 if "hollow" in with else 0
	game.events.append({"kind": "choir_said", "stage": at, "choice": choice, "met": met})
	if at + 1 >= game.data.choir.talk.size():
		game.events.append({"kind": "choir_closed", "met": met})
	return ""
