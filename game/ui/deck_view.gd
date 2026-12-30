# The Ship map: the ship cut open, with its rooms, the parts in it and the bays in its belly. One button for each room, for each part and
# for each bay. The hull and the rooms are one picture (art/pic/deck/ship, made by tools/pictures/deck_plan.py, which reads PLACES from
# here); without pictures it is a plain drawing. Parts are cut-outs, the ones it was built with or the better ones that were bought.
# Sensor marks come from the case data.
extends Control

const Words = preload("words.gd")
const Pods = preload("res://core/pods.gd")
const Faults = preload("res://core/faults.gd")

const SIZE := Vector2(820, 450)
const SHOWN := 0.96       # the page has room for a little less
# Where each room sits, bow to the left, with the passage between the two rows.
const PLACES := {"control": Rect2(131, 139, 109, 90), "chart": Rect2(245, 139, 109, 90), "signals": Rect2(359, 139, 109, 90), "mess": Rect2(473, 139, 109, 90), "rec": Rect2(587, 139, 108, 90),
	"captain": Rect2(131, 238, 125, 90), "bunks": Rect2(261, 238, 140, 90), "cargo": Rect2(406, 238, 140, 90), "keel": Rect2(551, 238, 144, 90)}
const BAYS := [Rect2(232, 344, 170, 76), Rect2(418, 344, 170, 76)]
# Each part: the upgrade that replaces it, its cut-out, what it is called before that, and where it sits.
const PARTS := {
	"hardened_array": ["array", "Sensor array", Rect2(470, 0, 120, 100)], "sprung_fins": ["fin", "Radiator fins", Rect2(600, 48, 92, 46)],
	"lean_drive": ["engine", "Engines", Rect2(700, 252, 74, 36)], "steady_drive": ["harmonics", "Warp engine mounts", Rect2(616, 284, 76, 42)],
	"deep_scanner": ["scanner", "Long-range scanner", Rect2(410, 184, 56, 42)], "steady_dispenser": ["dispenser", "Ration dispenser", Rect2(538, 176, 42, 52)],
	"sealed_recycler": ["recycler", "Water recycler", Rect2(554, 282, 54, 44)], "proper_bunks": ["bunk", "Bunks", Rect2(340, 276, 60, 50)],
	"strong_hatches": ["hatch", "Hatches", Rect2(84, 196, 40, 62)], "padded_vests": ["vest", "Crew's jackets", Rect2(136, 280, 38, 46)]}
const OWNED := Color(1.0, 0.78, 0.3)
const PLAIN := Color(0.62, 0.72, 0.84)
const HULL := [Vector2(4, 232), Vector2(120, 118), Vector2(700, 118), Vector2(770, 190), Vector2(770, 300), Vector2(700, 440), Vector2(120, 440)]

var ui
var pictured := false
var stage: Control


static func art(name: String) -> Texture2D:
	var path: String = "res://art/pic/deck/%s.webp" % name
	return load(path) if ResourceLoader.exists(path) else null


static func owned(game, id: String) -> bool:
	return id in game.matters.get("upgrades", [])


# "sealed_recycler" -> its cut-out, as built or as bought.
static func part_art(game, id: String) -> Texture2D:
	return art("%s-%s" % [PARTS[id][0], "new" if owned(game, id) else "old"])


static func part_name(game, id: String) -> String:
	return game.data.rules.upgrades[id].name if owned(game, id) else PARTS[id][1]


static func _box(line: Color, width: int, fill := Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = line
	box.set_border_width_all(width)
	box.set_corner_radius_all(4)
	return box


# A button that shows the picture under it: only its edge is drawn.
static func _glass(button: Button, rest: StyleBox) -> void:
	button.add_theme_stylebox_override("normal", rest)
	button.add_theme_stylebox_override("hover", _box(Color(0.75, 0.92, 1.0), 2, Color(0.6, 0.85, 1.0, 0.12)))
	button.add_theme_stylebox_override("pressed", _box(Color.WHITE, 2))
	button.add_theme_stylebox_override("disabled", _box(Color(1.0, 0.92, 0.7), 3))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


# Words over a picture, on a dark strip so that they can be read.
func _label(text: String, box: Rect2, size := 12, color := Color(0.95, 0.96, 0.98)) -> Label:
	var label := Label.new()
	label.text = text
	label.position = box.position
	label.size = box.size
	label.clip_text = true
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("line_spacing", -3)
	label.add_theme_stylebox_override("normal", _box(Color(0, 0, 0, 0), 0, Color(0.03, 0.05, 0.08, 0.78)))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(label)
	label.size = box.size
	return label


func build(from) -> void:
	ui = from
	custom_minimum_size = SIZE * SHOWN
	stage = Control.new()
	stage.scale = Vector2(SHOWN, SHOWN)
	stage.size = SIZE
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	pictured = art("ship") != null
	if pictured:
		var ship := TextureRect.new()
		ship.texture = art("ship")
		ship.set_meta("art", "deck/ship")
		ship.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ship.size = SIZE
		ship.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage.add_child(ship)
	for id in ui.data.rooms:
		_room(id)
	for id in PARTS:
		_part(id)
	for n in BAYS.size():
		_bay(n)


func _room(id: String) -> void:
	var marks: String = "door sensor" if id in ui.data.spy_case.door_sensor_rooms else "logs who" if id in ui.data.spy_case.logged_rooms else ""
	var room := Button.new()
	room.name = "Room_" + id
	room.position = PLACES[id].position
	room.size = PLACES[id].size
	room.disabled = ui.deck_pick == id and ui.part_pick == ""
	room.pressed.connect(func():
		ui.part_pick = ""
		ui.look_at("deck_pick", id))
	stage.add_child(room)
	if pictured:
		_glass(room, StyleBoxEmpty.new())
	var strip := Rect2(PLACES[id].position + Vector2(2, 2), Vector2(PLACES[id].size.x - 4, 18))
	_label(Words.room(ui.data, id), strip, 13)
	if marks != "":
		strip.position.y += 18
		strip.size.y = 16
		_label(marks, strip, 11, Color(0.72, 0.84, 0.95)).name = "Marks_" + id


func _part(id: String) -> void:
	var part := TextureButton.new()
	part.name = "Part_" + id
	part.texture_normal = part_art(ui.game, id)
	part.ignore_texture_size = true
	part.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	part.position = PARTS[id][2].position
	part.size = PARTS[id][2].size
	part.tooltip_text = "%s: %s" % [part_name(ui.game, id), "bought" if owned(ui.game, id) else "as built"]
	part.pressed.connect(ui.look_at.bind("part_pick", id))
	stage.add_child(part)
	if owned(ui.game, id):
		var ring := Panel.new()
		ring.position = part.position
		ring.size = part.size
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ring.add_theme_stylebox_override("panel", _box(OWNED, 2))
		stage.add_child(ring)


# A bay in the belly: a pod, a pod being fitted, empty, or not opened yet.
func _bay(n: int) -> void:
	var game = ui.game
	var box: Rect2 = BAYS[n]
	var using: Array = game.pods.filter(func(id): return game.data.pods[id].bays > 0)
	var id: String = using[n] if n < using.size() else ""
	var frame := Panel.new()
	frame.name = "Bay_%d" % (n + 1)
	frame.position = box.position
	frame.size = box.size
	frame.clip_contents = true
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", _box(OWNED if id != "" else PLAIN, 2, Color(0.03, 0.05, 0.08, 0.85 if n < Pods.bays(game) else 0.35)))
	stage.add_child(frame)
	if id != "" and ResourceLoader.exists("res://art/pic/pods/%s.webp" % id):
		var pod := TextureRect.new()
		pod.texture = load("res://art/pic/pods/%s.webp" % id)
		pod.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pod.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pod.position = Vector2(2, 2)
		pod.size = box.size - Vector2(4, 4)
		pod.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_child(pod)
	var said: String = "Bay %d: not opened" % (n + 1) if n >= Pods.bays(game) else "Bay %d: empty" % (n + 1) if id == "" else game.data.pods[id].name if Pods.ready(game, id) else "%s: being fitted" % game.data.pods[id].name
	_label(said, Rect2(box.position + Vector2(2, box.size.y - 20), Vector2(box.size.x - 4, 18)))


func _draw() -> void:
	if pictured:
		return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(SHOWN, SHOWN))
	draw_colored_polygon(PackedVector2Array(HULL), Color(0.11, 0.15, 0.22))
	draw_polyline(PackedVector2Array(HULL + [HULL[0]]), Color(0.55, 0.68, 0.85), 2.0, true)
