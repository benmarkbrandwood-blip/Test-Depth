# The hacking game's page (core/hack.gd): the map of somebody else's computer, drawn as lit rooms joined by lines, with what to do next
# above it and the turn's choices below. A room that the ship can go to is a button.
extends RefCounted

const Hack = preload("res://core/hack.gd")
const WIDE := Vector2(790, 300)
const ROOM := Vector2(150, 50)
const SHIP := Color(1.0, 0.78, 0.3)
const WATCH := Color(1.0, 0.36, 0.3)
const LINE := Color(0.3, 0.75, 0.85)


class Map extends Control:
	var plan := {}
	var at := 0
	var path: Array = []          # where the watchman is and goes next, while it's known

	static func spot(r: Array) -> Vector2:
		return Vector2(r[0] / 100.0 * (WIDE.x - ROOM.x) + ROOM.x / 2.0, r[1] / 100.0 * (WIDE.y - ROOM.y) + ROOM.y / 2.0)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, WIDE), Color(0.02, 0.05, 0.08))
		for l in plan.lines:
			var near: bool = at in l
			draw_line(spot(plan.rooms[l[0]]), spot(plan.rooms[l[1]]), Color(SHIP, 0.9) if near else Color(LINE, 0.45), 3.0 if near else 2.0, true)
		for i in range(path.size() - 1):
			if path[i] != path[i + 1]:
				draw_line(spot(plan.rooms[path[i]]) + Vector2(0, 7), spot(plan.rooms[path[i + 1]]) + Vector2(0, 7), Color(WATCH, 0.9 - 0.3 * i), 4.0, true)


static func page(ui, box: Node) -> void:
	var P = load("res://ui/pages.gd")
	var W = load("res://ui/words.gd")
	var game = ui.game
	var d: Dictionary = game.deciding
	var t: Dictionary = ui.data.hack.texts
	var map := Hack.plan(game)
	var heard := Hack.heard(game)
	var name := func(r: int) -> String: return Hack.room_name(game, r)
	if d.turn == 0:
		P._text(box, Hack.entry(game).situation, true)
		P._text(box, t.how)
	P._text(box, t.goal_out if d.got == 1 else (t.goal_record % name.call(map.record) if d.word == 1 else Hack.entry(game).get("goal", t.goal_word) % [name.call(map.record), name.call(map.word)]), true).name = "HackGoal"
	var where: String = t.unheard if heard.is_empty() else (t.held_line % name.call(heard[0]) if d.held > 0 else t.heard_line % [name.call(heard[0]), name.call(heard[1]), name.call(heard[2])])
	P._text(box, where).name = "HackWatch"
	var moves: Array = Hack.moves(game)
	var row = P._row(box)
	for m in moves:
		if m.do != "go":
			P._chip(ui, row, W.action(game, m), m).name = "Hack_" + m.do
	var view := Map.new()
	view.name = "HackMap"
	view.plan = map
	view.at = d.at
	view.path = heard
	view.custom_minimum_size = WIDE
	view.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	box.add_child(view)
	for r in map.rooms.size():
		view.add_child(_room(ui, game, map, heard, r, moves))
	P._picture(box, "events/hack-in" if heard.is_empty() else "events/hack-watchman", 200)
	if d.more == 0:
		P._text(box, t.archive_extra % [name.call(map.more), ui.data.hack.archive_extra] if d.has("moon") else t.more % [name.call(map.more), ui.data.hack.more_percent])
	if game.deciding.late > 0:
		P._text(box, "You're %d days late, so your pay is cut by %d%%." % [d.late, mini(100, d.late * ui.data.rules.late_percent_per_day)])


static func _room(ui, game, map: Dictionary, heard: Array, r: int, moves: Array) -> Button:
	var d: Dictionary = game.deciding
	var go := {"type": "hack", "do": "go", "room": r}
	var here: bool = r == d.at
	var tags: Array = []
	if here:
		tags.append("the ship")
	if not heard.is_empty() and heard[0] == r:
		tags.append("the watchman")
	elif not heard.is_empty() and heard[1] == r:
		tags.append("watchman next")
	if r == map.record and d.got == 0:
		tags.append("locked" if d.word == 0 else "the record")
	if r == map.word and d.word == 0:
		tags.append("the question" if Hack.entry(game).has("answer") else "the word")
	if r == map.more and d.more == 0:
		tags.append("extra")
	var b := Button.new()
	b.name = "Room_%d" % r
	b.text = Hack.room_name(game, r) + ("\n" + ", ".join(tags) if not tags.is_empty() else "")
	b.add_theme_font_size_override("font_size", 13)
	b.size = ROOM
	b.position = Map.spot(map.rooms[r]) - ROOM / 2.0
	b.clip_text = true
	b.disabled = not moves.has(go)
	var edge: Color = SHIP if here else (WATCH if "the watchman" in tags or "watchman next" in tags else LINE)
	var look := StyleBoxFlat.new()
	look.bg_color = Color(0.05, 0.13, 0.17) if not here else Color(0.25, 0.18, 0.05)
	look.border_color = edge
	look.set_border_width_all(3 if here or "the watchman" in tags else 1)
	look.set_corner_radius_all(6)
	for s in ["normal", "disabled", "pressed"]:
		b.add_theme_stylebox_override(s, look)
	var lit: StyleBoxFlat = look.duplicate()
	lit.bg_color = Color(0.12, 0.3, 0.36)
	b.add_theme_stylebox_override("hover", lit)
	b.add_theme_color_override("font_disabled_color", Color(0.72, 0.8, 0.85) if not here else Color(1, 0.9, 0.65))
	b.pressed.connect(func(): ui.act(go))
	return b
