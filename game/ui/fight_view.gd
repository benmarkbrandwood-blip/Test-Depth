# The blade fight as a small map. Click one of your own, then a lit square; the orders are carried out together.
# Rooms and faces are pictures (art/pic/fight); the blows are drawn here: two enemies side by side trade feints,
# and what each blow did floats up after the orders are carried out.
extends Control

const Fight = preload("res://core/fight.gd")
const CELL := 62           # nine by seven fits a 1280 by 720 window beside the notes
const OURS := Color(0.35, 0.65, 1.0)
const THEIRS := Color(1.0, 0.5, 0.25)
const SHOWN := 1600        # how long, in thousandths of a second, the last blows are shown

var game
var picked := -1
var hits: Array = []       # the fight_hit events of the orders just carried out
var hit_at := 0
var faces: Array = []      # a picture for each fighter, in the fight's order
var room := {}             # floor, high, wall and door pictures


static func art(name: String) -> Texture2D:
	return load("res://art/pic/fight/%s.webp" % name)


# The picture that stands for a fighter: whoever holds the post now, or one of four strangers' faces.
static func face(state, id: String) -> String:
	if id.begins_with("foe"):
		return "foe%d" % ((id.trim_prefix("foe").to_int() - 1) % 4 + 1)
	return state.hired.get(id, id)


func setup(ui) -> void:
	game = ui.game
	picked = ui.fight_pick
	hits = ui.fight_hits
	hit_at = ui.fight_hit_at
	var map: Dictionary = game.data.fight.maps[game.fight.map]
	custom_minimum_size = Vector2(map.rows[0].length(), map.rows.size()) * CELL
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	for key in ["floor", "high", "wall", "door"]:
		room[key] = art(map[key])
	faces = game.fight.units.map(func(u): return art(face(game, u.id)))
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


# Neighbouring wall squares join up: a counter runs on along its row (or turned, down its column); rock and pipes are
# windows into one picture laid over the whole room.
func _wall(map: Dictionary, x: int, y: int) -> void:
	var box := Rect2(Vector2(x, y) * CELL, Vector2.ONE * CELL)
	var light: float = map.get("wall_light", 0.62)
	var shade := Color(light, light, light)
	var size: Vector2 = room.wall.get_size()
	if not map.get("strip", false):
		var part: Vector2 = size / Vector2(map.rows[0].length(), map.rows.size())
		draw_texture_rect_region(room.wall, box, Rect2(Vector2(x, y) * part, part), shade)
		return
	var piece := size.y
	var pieces := int(size.x / piece)
	var across: bool = x > 0 and map.rows[y][x - 1] == "#" or x + 1 < map.rows[y].length() and map.rows[y][x + 1] == "#"
	var down: bool = not across and (y > 0 and map.rows[y - 1][x] == "#" or y + 1 < map.rows.size() and map.rows[y + 1][x] == "#")
	if down:
		draw_set_transform(box.position + Vector2(CELL, 0), PI / 2)
		draw_texture_rect_region(room.wall, Rect2(Vector2.ZERO, box.size), Rect2((y % pieces) * piece, 0, piece, piece), shade)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_texture_rect_region(room.wall, box, Rect2((x % pieces) * piece, 0, piece, piece), shade)


# Pairs of enemies standing side by side, as [ours, theirs].
func _clashes() -> Array:
	var out: Array = []
	var units: Array = game.fight.units
	for i in units.size():
		for j in units.size():
			if units[i].side == "us" and units[j].side == "them" and Fight.up(units[i]) and Fight.up(units[j]) and Fight.distance(units[i].pos, units[j].pos) == 1:
				out.append([i, j])
	return out


func _process(_delta: float) -> void:
	if game != null and not game.fight.is_empty() and (not _clashes().is_empty() or Time.get_ticks_msec() - hit_at < SHOWN + 100):
		queue_redraw()


func _draw() -> void:
	if game == null or game.fight.is_empty():
		return
	var map: Dictionary = game.data.fight.maps[game.fight.map]
	var font := get_theme_default_font()
	var tint := Color(map.tint)
	draw_texture_rect(room.floor, Rect2(Vector2.ZERO, Vector2(map.rows[0].length(), map.rows.size()) * CELL), false, tint)     # one floor, not a stamp per square
	for y in map.rows.size():
		for x in map.rows[y].length():
			var box := Rect2(Vector2(x, y) * CELL, Vector2.ONE * CELL)
			match map.rows[y][x]:
				"#": _wall(map, x, y)
				"h": draw_texture_rect(room.high, box.grow(-3), false, Color(map.get("high_tint", "ffffff")))
				"D": draw_texture_rect(room.door, box, false)
			draw_rect(box, Color(0, 0, 0, 0.25), false, 1.0)
	for cell in Fight.moves(game, picked):
		var box := Rect2(Vector2(cell[0], cell[1]) * CELL, Vector2.ONE * CELL).grow(-4)
		draw_rect(box, Color(OURS, 0.3))
		draw_rect(box, Color(OURS, 0.8), false, 1.0)
	var now := Time.get_ticks_msec()
	var clashes := _clashes()
	var shift: Array = []
	for u in game.fight.units:
		shift.append(Vector2.ZERO)
	for pair in clashes:       # they feint at each other, in turn
		var way: Vector2 = (_mid(game.fight.units[pair[1]].pos) - _mid(game.fight.units[pair[0]].pos)).normalized()
		shift[pair[0]] = way * 9.0 * pow(maxf(0.0, sin(now * 0.007 + pair[0])), 2)
		shift[pair[1]] = -way * 9.0 * pow(maxf(0.0, sin(now * 0.007 + pair[0] + PI)), 2)
	for i in game.fight.units.size():     # the fallen lie under everyone
		var u: Dictionary = game.fight.units[i]
		if u.hp == 0:
			draw_texture_rect(faces[i], Rect2(_mid(u.pos) - Vector2(15, 15), Vector2(30, 30)), false, Color(0.35, 0.3, 0.3, 0.75))
	for i in game.fight.units.size():
		var u: Dictionary = game.fight.units[i]
		if not Fight.up(u):
			continue
		var colour: Color = OURS if u.side == "us" else THEIRS
		var at: Vector2 = _mid(u.pos) + shift[i] + Vector2(-5, -5)
		if not u.plan.is_empty():
			draw_line(at, _mid(u.plan), Color(OURS, 0.9), 3.0)
			draw_arc(_mid(u.plan), 14, 0, TAU, 20, OURS, 2.0)
		draw_circle(at + Vector2(2, 3), 23, Color(0, 0, 0, 0.45))
		draw_circle(at, 23, Color.WHITE if i == picked else colour)
		if i == picked:
			draw_circle(at, 21, colour)
		draw_texture_rect(faces[i], Rect2(at - Vector2(20, 20), Vector2(40, 40)), false)
		if i == game.fight.get("mark", -1):      # the one to be taken
			draw_arc(at, 26, 0, TAU, 32, Color(1.0, 0.82, 0.25), 3.0)
		var badge := at + Vector2(25, -8)
		draw_circle(badge, 8, Color(0.05, 0.07, 0.1, 0.92))
		draw_arc(badge, 8, 0, TAU, 16, colour, 1.5)
		draw_string(font, badge + Vector2(-8, 5), u.style.substr(0, 1).to_upper(), HORIZONTAL_ALIGNMENT_CENTER, 16, 13, Color.WHITE)
		var bar := Rect2(at + Vector2(-20, 26), Vector2(40, 5))
		var share: float = float(u.hp) / u.max
		draw_rect(bar.grow(1), Color(0, 0, 0, 0.85))
		draw_rect(Rect2(bar.position, Vector2(40.0 * share, 5)), Color(0.9, 0.3, 0.25).lerp(Color(0.35, 0.9, 0.4), share))
	for pair in clashes:       # blades meet between them
		var strength: float = pow(maxf(0.0, sin(now * 0.014 + pair[0] * 2)), 6)
		if strength > 0.05:
			var spot: Vector2 = (_mid(game.fight.units[pair[0]].pos) + _mid(game.fight.units[pair[1]].pos)) / 2 + Vector2(-3, -5)
			for n in 5:
				var ray := Vector2.from_angle(n * TAU / 5 + floor(now / 220.0))
				draw_line(spot + ray * 3, spot + ray * (6 + 9 * strength), Color(1.0, 0.95, 0.7, strength), 2.0)
			draw_arc(spot, 11, -0.9, 0.9, 10, Color(0.8, 0.9, 1.0, strength), 3.0)
	var age := now - hit_at
	if age < SHOWN:
		var seen := {}
		for hit in hits:
			for u in game.fight.units:
				if u.id == hit.at and hit.n > 0:
					var stack: int = seen.get(u.id, 0)
					seen[u.id] = stack + 1
					var at := _mid(u.pos)
					if age < 300:
						draw_circle(at + Vector2(-5, -5), 22, Color(1.0, 0.2, 0.15, 0.6 * (1.0 - age / 300.0)))
					var up_by := at + Vector2(-22 + stack * 20, -8 - 20.0 * age / SHOWN)
					draw_string_outline(font, up_by, "-%d" % hit.n, HORIZONTAL_ALIGNMENT_CENTER, 44, 22, 6, Color.BLACK)
					draw_string(font, up_by, "-%d" % hit.n, HORIZONTAL_ALIGNMENT_CENTER, 44, 22, Color(1.0, 0.45, 0.35))
