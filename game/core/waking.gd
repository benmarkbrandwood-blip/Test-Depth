# Chapter 3, the Waking (docs/plan-g30-waking.md): the ship speaks, a few scenes, and the crew go on.
extends RefCounted


static func begun(game) -> bool:
	return not game.waking.is_empty()


static func done(game) -> bool:
	return game.waking.has("done")


static func stage(game) -> Dictionary:
	return {} if not begun(game) or done(game) else game.data.waking.stages[game.waking.stage]


# It comes once chapter 2 has closed, to a docked ship: after long enough under, over a relic, or in time.
static func _due(game) -> bool:
	if not game.dossier.has("closed"):
		return false
	if game.history.filter(func(a): return a.type == "order").size() >= game.dossier.orders + game.data.waking.under_orders:
		return true
	if game.events.any(func(e): return e.kind == "took" and game.data.expeditions.kinds.relic.items.any(func(i): return i.id == e.item)):
		return true
	return game.day() >= game.dossier.closed + game.data.waking.after_days


static func settle(game) -> void:
	if begun(game) or not game.ending.is_empty() or not game.voyage.is_empty() or not game.dive.is_empty() or not _due(game):
		return
	game.waking = {"day": game.day(), "stage": 0, "picked": []}
	game.events.append({"kind": "waking"})
	game.events.append({"kind": "blockade_started"})


static func answer(game, choice: Variant) -> String:
	var now := stage(game)
	if now.is_empty() or not choice is int or choice < 0 or choice >= now.choices.size():
		return "there is nothing to answer"
	var at: int = game.waking.stage
	game.waking.picked.append(choice)
	game.waking.stage += 1
	game.events.append({"kind": "waking_said", "stage": at, "choice": choice})
	if game.waking.stage >= game.data.waking.stages.size():
		game.waking["done"] = game.day()
		game.events.append({"kind": "waking_closed"})
	return ""
