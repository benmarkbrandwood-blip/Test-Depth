# Mining and gas skimming (core/rigs.gd): how things stand, what's been taken, and the turn's choices with the strain that each one adds.
extends RefCounted

const Rigs = preload("res://core/rigs.gd")
const Expedition = preload("res://core/expedition.gd")
const Market = preload("res://core/market.gd")
const Routes = preload("res://core/routes.gd")
const SIGNS := [Color(0.45, 0.85, 0.6), Color(0.95, 0.8, 0.4), Color(1.0, 0.45, 0.35)]


# The trip under way: it has the page to itself.
static func page(ui, box: Node) -> void:
	var P = load("res://ui/pages.gd")
	var W = load("res://ui/words.gd")
	var game = ui.game
	var rig: Dictionary = game.matters.rig
	var t: Dictionary = ui.data.rigs.kinds[rig.kind]
	P._text(box, "%s. Turn %d of %d" % [t.title, rig.turn + 1, ui.data.rigs.turns], true).name = "RigTurn"
	P._text(box, t.signs[Rigs.sign_of(game)]).add_theme_color_override("font_color", SIGNS[Rigs.sign_of(game)])
	var gauge: HBoxContainer = HBoxContainer.new()
	box.add_child(gauge)
	var label: Label = P._text(gauge, "%s: %d of %d" % [t.strain, rig.strain, ui.data.rigs.limit])
	label.name = "RigStrain"
	label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	var bar := ProgressBar.new()
	bar.max_value = ui.data.rigs.limit
	bar.value = rig.strain
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(320, 22)
	bar.modulate = SIGNS[0 if rig.strain < 4 else (1 if rig.strain < 7 else 2)]
	gauge.add_child(bar)
	P._text(box, t.limit_text % ui.data.rigs.limit)
	P._text(box, "Taken so far: %s. There's room for %d more." % [load_of(ui.data, rig.load), Market.space(game) - Rigs.loaded(game)]).name = "RigLoad"
	var row = P._row(box)
	for m in Rigs.moves(game):
		P._chip(ui, row, W.action(game, m), m).name = "Rig_" + m["do"]
	P._picture(box, t.picture if Rigs.fitted(game, rig.kind) else t.by_hand, 320)


static func load_of(data, crates: Dictionary) -> String:
	var said := PackedStringArray()
	for kind in data.rigs.kinds:
		for item in data.expeditions.kinds[kind]["items"]:
			if crates.get(item.id, 0) > 0:
				said.append("%d %s" % [crates[item.id], item.name.to_lower()])
	return ", ".join(said) if not said.is_empty() else "nothing yet"


# On the dock and in the market: what can be worked from here, what's aboard, and who buys it.
static func here(ui, box: Node) -> void:
	var P = load("res://ui/pages.gd")
	var W = load("res://ui/words.gd")
	var game = ui.game
	var data = ui.data
	var kind: String = Rigs.kind_at(data, game.port)
	var held: Array = game.finds.keys().filter(func(id): return Rigs.is_kind(data, Expedition.kind_of_item(data, id)))
	if kind == "" and held.is_empty() or game.at != "" or Rigs.out(game):
		return
	P._text(box, "Mining and gas", true).name = "RigHere"
	if kind != "":
		var t: Dictionary = data.rigs.kinds[kind]
		P._picture(box, t.picture if Rigs.fitted(game, kind) else t.by_hand, 180)
		P._text(box, t.sites[game.port].ground)
		var pod: Dictionary = data.pods[t.pod]
		if not Rigs.fitted(game, kind):
			P._text(box, "You can do a little of this by hand. With a %s you'd bring back two or three times as much, and better. Yards that fit one: %s." % [pod.name.to_lower(), nearest(game, pod.yards)])
		if Rigs.why_not(game) == "":
			P._chip(ui, P._row(box), W.action(game, {"type": "rig_out"}), {"type": "rig_out"}).name = "RigOut"
		else:
			P._text(box, "You can't go out now: %s." % Rigs.why_not(game))
	if held.is_empty():
		return
	var crates := {}
	for id in held:
		crates[id] = game.finds[id].raw
	P._text(box, "Aboard: %s." % load_of(data, crates)).name = "RigAboard"
	for k in data.rigs.kinds:
		if not held.any(func(id): return Expedition.kind_of_item(data, id) == k):
			continue
		var pays: int = Rigs.percent(game, k)
		if Rigs.kind_at(data, game.port) == k:
			P._text(box, "The office here buys %s, but it pays little, because there's so much of it." % data.rigs.kinds[k].need)
		elif pays == 0:
			P._text(box, "Nobody here buys %s." % data.rigs.kinds[k].need)
		if pays <= data.rigs.card_pays:
			var near: Array = Expedition.buyers_of(game, held.filter(func(id): return Expedition.kind_of_item(data, id) == k)[0]).filter(func(p): return Rigs.kind_at(data, p) != k)
			P._text(box, "They pay a proper price at: %s." % nearest(game, near))
		if Rigs.card(game, k):
			P._text(box, "You have a card for %s, so you can sell it at any market." % data.rigs.kinds[k].need)
	var row = P._row(box)
	for a in game.legal_actions():
		if a.type in ["sell_finds", "discard_finds"] and a.item in held:
			P._chip(ui, row, W.action(game, a), a)


# The three nearest of some places, by days on the way: "Rafe (Grenzstern), Tinker (...)".
static func nearest(game, places: Array) -> String:
	var W = load("res://ui/words.gd")
	var left: Array = places.duplicate()
	var said := PackedStringArray()
	while said.size() < 3 and not left.is_empty():
		var place: String = Routes.nearest(game, left)
		if place == "":
			break
		said.append("%s (%s)" % [W.port(game.data, place), game.data.systems[game.data.system_of(place)].name])
		left.erase(place)
	return ", ".join(said) if not said.is_empty() else "none that you can reach just now"
