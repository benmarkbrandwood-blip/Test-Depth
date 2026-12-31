# Hollow's scene, filling the screen (docs/plan-g84-hollow-on-the-ice.md): the walk over the ice, who has been waiting, and then its
# questions one at a time. The talk itself is the game's (core/moons.gd); the page only knows how far along the walk the Captain is.
extends RefCounted

const Moons = preload("res://core/moons.gd")
const Jobs = preload("res://core/jobs.gd")
const PhysicsView = preload("res://ui/physics_view.gd")


static func page(ui, box: Node) -> void:
	var P = load("res://ui/pages.gd")
	var game = ui.game
	var scroll := ScrollContainer.new()
	scroll.name = "HollowPage"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 8)
	scroll.add_child(page)
	var walk: Array = game.data.moons.walk
	if ui.hollow_step < walk.size():
		var now: Dictionary = walk[ui.hollow_step]
		P._text(page, now.title, true)
		P._picture(page, now.picture, 420)
		for line in now.lines:
			P._text(page, told(game, line))
		P._button(P._row(box), now.go, ui.hollow_on).name = "HollowOn"
	else:
		_question(ui, P, page)
	P._button(box.get_child(box.get_child_count() - 1) if ui.hollow_step < walk.size() else P._row(box), "Walk back to the ship", ui.look_at.bind("hollow", false)).name = "HollowLeave"


# The way out to one of the other four, with its proof (docs/plan-g86-five-meetings.md): a page or two, an answer to give, and then the
# last button hands it over. What the Captain answers changes only what is said back.
static func visit(ui, box: Node) -> void:
	var P = load("res://ui/pages.gd")
	var game = ui.game
	var now: Dictionary = game.data.moons.trials[ui.moon_walk].walk[ui.moon_step]
	var page := VBoxContainer.new()
	page.name = "MoonPage"
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 8)
	box.add_child(page)
	P._text(page, now.title, true)
	P._picture(page, now.picture, 360)
	if ui.moon_said < 0:
		for line in now.lines:
			P._text(page, told(game, line))
	else:
		P._text(page, now.choices[ui.moon_said])
		P._text(page, told(game, now.replies[ui.moon_said])).name = "MoonReply"
	var row = P._row(box)
	if now.has("choices") and ui.moon_said < 0:
		for i in now.choices.size():
			P._button(row, now.choices[i], ui.walk_say.bind(i)).name = "MoonSay%d" % i
	else:
		P._button(row, told(game, now.go), ui.walk_on).name = "MoonOn"
	P._button(row, "Go back to the ship", ui.look_at.bind("moon_walk", "")).name = "MoonLeave"


# What is told once the questions are over ("after"), or once all five Moons are together: one page at a time.
static func tale(ui, box: Node) -> void:
	var P = load("res://ui/pages.gd")
	var pages: Array = ui.data.moons[ui.tale]
	var now: Dictionary = pages[ui.tale_at]
	var page := VBoxContainer.new()
	page.name = "TalePage"
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 10)
	box.add_child(page)
	P._text(page, now.title, true)
	if now.has("diagram"):
		var view := PhysicsView.new()
		view.name = "Drawing"
		view.mode = now.diagram
		page.add_child(view)
	else:
		P._picture(page, now.picture, 380)
	for line in now.lines:
		P._text(page, line)
	P._button(P._row(box), now.go, ui.tale_on).name = "TaleOn"


# A line of the scene, with the names of the one who was examined, the one in the brig and the Navigator.
static func told(game, line: String) -> String:
	var id: String = game.passenger.get("id", "")
	var pilot: String = Jobs.navigator(game)
	return line.format({"prisoner": Moons.carrier(game), "navigator": load("res://ui/words.gd").person(game.data, pilot) if pilot != "" else "Whoever's flying", "name": game.data.dossier.leaders[id].name.split(" ")[-1] if game.data.dossier.leaders.has(id) else "The one you took"})


static func _question(ui, P, page: Node) -> void:
	var game = ui.game
	var now: Dictionary = Moons.stage(game)
	var at: int = game.moons.talk.stage
	P._text(page, "%s (%d of %d)" % [now.title, at + 1, game.data.moons.stages.size()], true)
	var pair := HBoxContainer.new()
	pair.add_theme_constant_override("separation", 10)
	page.add_child(pair)
	P._picture(pair, "mood/moon-hollow", 200, 356)
	if now.diagram != "none":
		var view := PhysicsView.new()
		view.name = "Drawing"
		view.mode = now.diagram
		view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pair.add_child(view)
	if at > 0 and game.moons.talk.misses == 0:      # what the last answer has to do with the parasites
		for line in ui.hollow_said:
			P._text(page, line)
		P._text(page, told(game, game.data.moons.stages[at - 1].so)).name = "HollowSo"
	var lines: Array = now.lines.duplicate()
	if ui.moon_line.get(now.id, "") != "":
		lines[0] = ui.moon_line[now.id]
	if game.moons.talk.misses > 0:
		lines = [lines[-1], now.back]
	for line in lines:
		P._text(page, line)
	P._text(page, now.ask, true)
	for a in game.legal_actions():
		if a.type == "moon_pick":
			P._chip(ui, page, now.choices[a.choice], a).alignment = HORIZONTAL_ALIGNMENT_LEFT
	if Moons.can_chime(game):
		P._chip(ui, page, "Ask the ship what it thinks", {"type": "moon_chime"}).alignment = HORIZONTAL_ALIGNMENT_LEFT
	var line := LineEdit.new()
	line.name = "AnswerHollow"
	line.placeholder_text = "Or answer in your own words"
	line.max_length = 200
	line.text_submitted.connect(func(t: String): ui.moon_type(t))
	page.add_child(line)
