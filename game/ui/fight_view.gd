# The blade fight as a small map. Click one of your own, then a lit square; the orders are carried out together.
extends Control

const Fight = preload("res://core/fight.gd")
const CELL := 52           # nine by seven fits a 1280 by 720 window beside the notes
const OURS := Color(0.35, 0.65, 1.0)
const THEIRS := Color(1.0, 0.5, 0.25)

var game
var picked := -1
var names: Array = []       # a short label for each fighter, in the fight's order


func setup(ui, labels: Array) -> void:
	game = ui.game
	picked = ui.fight_pick
	names = labels
	var rows: Array = game.data.fight.maps[game.fight.map].rows
	custom_minimum_size = Vector2(rows[0].length(), rows.size()) * CELL
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var lit: Array = Fight.moves(game, picked)
	for i in game.fight.units.size():
		var u: Dictionary = game.fight.units[i]
		if u.side == "us" and Fight.up(u):
			_square(u.pos, "Pick_%d" % i, ui.look_at.bind("fight_pick", i))
	for cell in lit:
		var action := {"type": "fight_move", "who": picked, "cell": cell}
		var button := _square(cell, "Go_%d_%d" % [cell[0], cell[1]], ui.act.bind(action))
		button.set_meta("action", action)


func _square(cell: Array, id: String, pressed: Callable) -> Button:
	var button := Button.new()
	button.name = id
	button.flat = true
	button.position = Vector2(cell[0], cell[1]) * CELL
	button.size = Vector2(CELL, CELL)
	button.pressed.connect(pressed)
	add_child(button)
	return button


func _mid(cell: Array) -> Vector2:
	return (Vector2(cell[0], cell[1]) + Vector2(0.5, 0.5)) * CELL


func _draw() -> void:
	if game == null or game.fight.is_empty():
		return
	var rows: Array = game.data.fight.maps[game.fight.map].rows
	var font := get_theme_default_font()
	for y in rows.size():
		for x in rows[y].length():
			var box := Rect2(Vector2(x, y) * CELL, Vector2.ONE * CELL).grow(-1)
			match rows[y][x]:
				"#": draw_rect(box, Color(0.04, 0.05, 0.08))
				"h":
					draw_rect(box, Color(0.16, 0.19, 0.26))
					draw_rect(box.grow(-6), Color(0.42, 0.33, 0.22))
				"D":
					draw_rect(box, Color(0.16, 0.19, 0.26))
					draw_rect(box.grow(-4), Color(0.3, 0.8, 0.45), false, 3.0)
				_: draw_rect(box, Color(0.16, 0.19, 0.26))
	for cell in Fight.moves(game, picked):
		draw_rect(Rect2(Vector2(cell[0], cell[1]) * CELL, Vector2.ONE * CELL).grow(-4), Color(OURS, 0.3))
	for i in game.fight.units.size():
		var u: Dictionary = game.fight.units[i]
		if not Fight.up(u):
			continue
		var at := _mid(u.pos)
		var colour: Color = OURS if u.side == "us" else THEIRS
		if not u.plan.is_empty():
			draw_line(at, _mid(u.plan), Color(OURS, 0.9), 3.0)
			draw_arc(_mid(u.plan), 12, 0, TAU, 20, OURS, 2.0)
		if i == picked:
			draw_arc(at, 23, 0, TAU, 32, Color.WHITE, 2.0)
		draw_circle(at, 18, Color(colour, 0.9))
		draw_string(font, at + Vector2(-18, 1), names[i], HORIZONTAL_ALIGNMENT_CENTER, 36, 14, Color.BLACK)
		draw_string(font, at + Vector2(-18, 14), u.style.substr(0, 1).to_upper(), HORIZONTAL_ALIGNMENT_CENTER, 36, 12, Color.BLACK)
		var bar := Rect2(at + Vector2(-18, 20), Vector2(36, 4))
		draw_rect(bar, Color(0, 0, 0, 0.7))
		draw_rect(Rect2(bar.position, Vector2(36.0 * u.hp / u.max, 4)), Color(0.4, 0.9, 0.4))
