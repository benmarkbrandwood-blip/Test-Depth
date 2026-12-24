# What the Moons' gifts do. A gift is held once its Moon has been met.
extends RefCounted


static func has(game, id: String) -> bool:
	return id in game.moons.get("met", [])


static func heat_max(game) -> int:
	return game.data.rules.dive.heat_max + (game.data.chord.heat_more if has(game, "hearth") else 0)


static func search_max(game) -> int:
	return game.data.rules.dive.search_max + (game.data.chord.search_more if has(game, "warden") else 0) - (game.data.scanner.patrol_search_less if game.voyage.has("patrol") else 0)


# How much less often a hunter guesses the ship's jump (Hollow: silence).
static func skill_less(game) -> int:
	return game.data.chord.skill_less if has(game, "hollow") else 0


static func recalls(game) -> int:
	return maxi(0, game.data.chord.recalls - game.moons.get("recalled", 0)) if has(game, "ledger") else 0


static func can_recall(game) -> bool:
	return recalls(game) > 0 and not game.job.is_empty() and game.voyage.is_empty() and game.at == "" and game.dive.is_empty() and game.fight.is_empty() \
		and game.ending.is_empty() and game.job.day + game.data.chord.recall_days <= game.day()


static func recall(game) -> String:
	if not can_recall(game):
		return "there is nothing to take back"
	game.job["day"] += game.data.chord.recall_days
	game.moons["recalled"] = game.moons.get("recalled", 0) + 1
	game.events.append({"kind": "recalled", "days": game.data.chord.recall_days})
	return ""
