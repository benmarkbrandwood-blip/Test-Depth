# The crew's morale, the recycler and inspections.
extends RefCounted

const Money = preload("money.gd")
const Market = preload("market.gd")


# What happens on the way in, before any job is settled.
static func inspect_and_wear(game) -> void:
	var rules: Dictionary = game.data.rules
	var hidden: Array = game.cargo.keys().filter(func(g): return game.data.goods[g].legal != "legal")
	if not hidden.is_empty() and game.rng.between("events", 1, rules.inspection_one_in) == 1:
		if game.roll() < rules.inspection_hide_roll:
			_seize(game, hidden, rules.inspection_fine)
	if game.port == rules.elixir_port and game.cargo.has("elixir") and game.roll() < rules.elixir_hide_roll:
		_seize(game, ["elixir"], rules.elixir_fine)
	if game.fault.broken:
		game.change_morale(-1)
	elif game.fault["in"] > 0:
		game.fault["in"] -= 1
		if game.fault["in"] == 0:
			game.fault.broken = 1
			game.fault.patched = 0
			game.change_morale(-1)
			game.events.append({"kind": "recycler_failed"})


static func _seize(game, goods: Array, fine: int) -> void:
	for good in goods:
		Market.remove(game, good, game.cargo[good])
	game.events.append({"kind": "seized", "goods": goods, "fine": fine})
	Money.pay(game, fine)


static func missed_treats(game) -> void:
	while game.day() > game.next_treat:
		game.next_treat += game.data.rules.treat_every
		game.change_morale(-1)
		game.events.append({"kind": "treat_missed"})


static func accident(game) -> void:
	if game.morale <= 2 and game.roll() <= 2:
		game.events.append({"kind": "accident"})
		Money.pay(game, game.data.rules.accident_cost)


static func treat_is_due(game) -> bool:
	return game.day() >= game.next_treat - game.data.rules.treat_early


static func treat(game) -> String:
	var rules: Dictionary = game.data.rules
	if game.cash < rules.treat_cost:
		return "not enough cash"
	if treat_is_due(game):
		game.next_treat += rules.treat_every
	elif game.visit.extra_treat > 0 or game.morale >= 5:
		return "a night on the town would do no good now"
	else:
		game.visit.extra_treat = 1
		game.change_morale(1)
	game.cash -= rules.treat_cost
	for person in game.trust:
		game.change_trust(person, 1)
	game.events.append({"kind": "treat"})
	return ""


static func patch(game) -> String:
	if not game.fault.broken:
		return "nothing needs a patch"
	game.fault = {"broken": 0, "patched": 1, "in": game.data.rules.patch_journeys}
	Money.pay(game, game.data.rules.patch_cost)
	game.events.append({"kind": "patched"})
	return ""


static func repair(game) -> String:
	if game.port != game.data.rules.repair_port:
		return "no one here can do that"
	if not (game.fault.broken or game.fault.patched):
		return "nothing needs repair"
	game.fault = {"broken": 0, "patched": 0, "in": 0}
	Money.pay(game, game.data.rules.repair_cost)
	game.events.append({"kind": "repaired"})
	return ""
