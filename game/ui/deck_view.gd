# The Ship map: the ship cut open, with its rooms, the parts in it and the bays in its belly. One button for each room, for each part and
# for each bay. The hull and the rooms are one picture (art/pic/deck/ship, made by tools/pictures/deck_plan.py, which reads PLACES from
# here); without pictures it is a plain drawing. Parts are cut-outs, the ones it was built with or the better ones that were bought.
# Sensor marks come from the case data.
extends Control

const Words = preload("words.gd")
const Pods = preload("res://core/pods.gd")
const Faults = preload("res://core/faults.gd")
const Moons = preload("res://core/moons.gd")
const Gifts = preload("res://core/gifts.gd")

const SIZE := Vector2(1116, 406)
# Where each room sits, bow to the left, with the passage between the two rows.
const PLACES := {"control": Rect2(232, 125, 142, 83), "chart": Rect2(379, 125, 142, 83), "signals": Rect2(526, 125, 143, 83), "mess": Rect2(674, 125, 142, 83), "rec": Rect2(821, 125, 143, 83),
	"captain": Rect2(232, 218, 165, 83), "bunks": Rect2(402, 218, 185, 83), "cargo": Rect2(592, 218, 185, 83), "keel": Rect2(782, 218, 182, 83)}
const BAYS := [Rect2(400, 313, 180, 58), Rect2(600, 313, 180, 58)]
# Each part: the upgrade that replaces it, its cut-out, what it is called before that, and where it sits.
const PARTS := {
	"hardened_array": ["array", "Sensor array", Rect2(806, 0, 108, 76)], "sprung_fins": ["fin", "Radiator fins", Rect2(948, 44, 88, 44)],
	"lean_drive": ["engine", "Engines", Rect2(980, 194, 84, 34)], "steady_drive": ["harmonics", "Warp engine mounts", Rect2(880, 260, 80, 38)],
	"deep_scanner": ["scanner", "Long-range scanner", Rect2(604, 164, 62, 42)], "steady_dispenser": ["dispenser", "Ration dispenser", Rect2(768, 162, 46, 45)],
	"sealed_recycler": ["recycler", "Water recycler", Rect2(786, 256, 56, 44)], "proper_bunks": ["bunk", "Bunks", Rect2(518, 256, 66, 44)],
	"signals_jammer": ["jammer", "Radio set", Rect2(530, 164, 62, 42)],
	"strong_hatches": ["hatch", "Hatches", Rect2(184, 180, 36, 56)], "padded_vests": ["vest", "Crew's jackets", Rect2(236, 256, 40, 44)]}
const TRANSDUCER := Rect2(843, 256, 36, 44)      # wound by the ship itself once Hollow has shown it how (docs/plan-g85-the-push.md)
const OWNED := Color(1.0, 0.78, 0.3)
const PLAIN := Color(0.62, 0.72, 0.84)
const HULL := [Vector2(4, 214), Vector2(226, 84), Vector2(1036, 84), Vector2(1080, 150), Vector2(1080, 260), Vector2(1030, 396), Vector2(226, 372)]

var ui
var pictured := false
var stage: Control


static func art(name: String) -> Texture2D:
	var path: String = "res://art/pic/deck/%s.webp" % name
	return load(path) if ResourceLoader.exists(path) else null


# The picture of a room as it is now: the keel has another drive in it once Mirror has built one.
static func room_art(game, room: String) -> String:
	return "keel-mirror" if room == "keel" and Gifts.has(game, "mirror") else room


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
func _label(text: String, box: Rect2, size := 12, color := Color(0.95, 0.96, 0.98), wrap := false) -> Label:
	var label := Label.new()
	if wrap:                       # before the words: it is measured by them
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = box.size.x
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
	custom_minimum_size = SIZE
	stage = Control.new()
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
	if Moons.has_transducer(ui.game):
		var coil := TextureButton.new()
		coil.name = "Part_transducer"
		coil.texture_normal = art("transducer")
		coil.ignore_texture_size = true
		coil.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		coil.position = TRANSDUCER.position
		coil.size = TRANSDUCER.size
		coil.tooltip_text = "The transducer"
		coil.pressed.connect(ui.look_at.bind("part_pick", "transducer"))
		stage.add_child(coil)
		var ring := Panel.new()
		ring.position = TRANSDUCER.position
		ring.size = TRANSDUCER.size
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ring.add_theme_stylebox_override("panel", _box(Color(0.5, 0.9, 1.0), 2))
		stage.add_child(ring)
		if ui.coil_new():
			for node in [coil, ring]:
				load("res://ui/pages.gd")._flash(node)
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
		var now := room_art(ui.game, id)
		if now != id and ResourceLoader.exists("res://art/pic/rooms/%s.webp" % now):      # changed since the ship was drawn
			var view := TextureRect.new()
			view.name = "New_" + id
			view.texture = load("res://art/pic/rooms/%s.webp" % now)
			view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			view.position = PLACES[id].position
			view.size = PLACES[id].size
			view.mouse_filter = Control.MOUSE_FILTER_IGNORE
			stage.add_child(view)
			stage.move_child(view, room.get_index())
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
		pod.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pod.position = Vector2(2, 2)
		pod.size = Vector2(94, box.size.y - 4)
		pod.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_child(pod)
	if id != "":
		var go := Button.new()
		go.name = "Pod_" + id
		go.position = box.position
		go.size = box.size
		go.disabled = ui.part_pick == "pod:" + id
		go.tooltip_text = "Look inside"
		go.pressed.connect(ui.look_at.bind("part_pick", "pod:" + id))
		_glass(go, StyleBoxEmpty.new())
		stage.add_child(go)
	var said: String = "Bay %d: not opened" % (n + 1) if n >= Pods.bays(game) else "Bay %d: empty" % (n + 1) if id == "" else game.data.pods[id].name if Pods.ready(game, id) else "%s: being fitted" % game.data.pods[id].name
	var left: float = 98.0 if id != "" else 2.0        # a pod is shown whole, with its name beside it
	_label(said, Rect2(box.position + Vector2(left, 2), Vector2(box.size.x - left - 2, box.size.y - 4)), 12, Color(0.95, 0.96, 0.98), true)


func _draw() -> void:
	if pictured:
		return
	draw_colored_polygon(PackedVector2Array(HULL), Color(0.11, 0.15, 0.22))
	draw_polyline(PackedVector2Array(HULL + [HULL[0]]), Color(0.55, 0.68, 0.85), 2.0, true)
