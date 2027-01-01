# The crew's morale and inspections. Ship faults are in faults.gd.
extends RefCounted

const Money = preload("money.gd")
const Market = preload("market.gd")
const Faults = preload("faults.gd")
const Peril = preload("peril.gd")
const Pods = preload("pods.gd")


# What happens on the way in, before any job is settled.
static func inspect_and_wear(game) -> void:
	var rules: Dictionary = game.data.rules
	var hidden: Array = game.cargo.keys().filter(func(g): return game.data.goods[g].legal != "legal")
	var crates := 0
	for g in hidden:
		crates += game.cargo[g]
	var liner: bool = Pods.ready(game, "void_liner") and crates > 0 and crates <= game.data.pods.void_liner.hold      # what doesn't fit behind it is out in the open
	if liner and not game.visit.has("black"):      # hidden behind the lining: hardly ever found, and worse when it is
		if game.rng.between("events", 1, rules.liner.found_one_in) == 1:
			_seize(game, hidden, rules.inspection_fine * rules.liner.fine_percent / 100)
		Faults.on_arrival(game)
		Peril.on_arrival(game)
		return
	if not game.visit.has("black") and not hidden.is_empty() and game.rng.between("events", 1, rules.inspection_one_in) == 1:
		if game.roll() < rules.inspection_hide_roll:
			_seize(game, hidden, rules.inspection_fine)
	if not game.visit.has("black") and game.port == rules.elixir_port and game.cargo.has("elixir") and game.roll() < rules.elixir_hide_roll:
		_seize(game, ["elixir"], rules.elixir_fine)
	Faults.on_arrival(game)
	Peril.on_arrival(game)


static func _seize(game, goods: Array, fine: int) -> void:
	for good in goods:
		Market.remove(game, good, game.cargo[good])
	game.events.append({"kind": "seized", "goods": goods, "fine": fine})
	Money.pay(game, fine)


# Days the crew will go between nights on the town: more if they sleep well.
static func treat_every(game) -> int:
	return game.data.rules.treat_every + (game.data.rules.upgrades.proper_bunks.treat_days if "proper_bunks" in game.matters.get("upgrades", []) else 0)


static func missed_treats(game) -> void:
	while game.day() > game.next_treat:
		game.next_treat += treat_every(game)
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
		game.next_treat += treat_every(game)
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
