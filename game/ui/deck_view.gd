# The deck plan: simple vector art, one button for each room. Sensor marks come from the case data.
extends Control

const Words = preload("words.gd")

const SIZE := Vector2(740, 300)
const ROOM := Vector2(118, 92)
# Where each room sits, bow to the left, with the passage between the two rows.
const PLACES := {"control": Vector2(92, 40), "chart": Vector2(214, 40), "signals": Vector2(336, 40), "mess": Vector2(458, 40), "rec": Vector2(580, 40),
	"captain": Vector2(92, 168), "bunks": Vector2(244, 168), "cargo": Vector2(396, 168), "keel": Vector2(548, 168)}
const HULL := [Vector2(4, 150), Vector2(84, 28), Vector2(702, 28), Vector2(736, 90), Vector2(736, 210), Vector2(702, 272), Vector2(84, 272)]


func build(ui) -> void:
	custom_minimum_size = SIZE
	for id in ui.data.rooms:
		var room := Button.new()
		room.name = "Room_" + id
		room.text = Words.room(ui.data, id) + ("\n(door sensor)" if id in ui.data.spy_case.door_sensor_rooms else "") \
			+ ("\n(logs who)" if id in ui.data.spy_case.logged_rooms else "")
		room.add_theme_font_size_override("font_size", 13)
		room.position = PLACES[id]
		room.size = ROOM
		room.disabled = ui.deck_pick == id
		room.pressed.connect(ui.look_at.bind("deck_pick", id))
		add_child(room)


func _draw() -> void:
	draw_colored_polygon(PackedVector2Array(HULL), Color(0.11, 0.15, 0.22))
	draw_polyline(PackedVector2Array(HULL + [HULL[0]]), Color(0.55, 0.68, 0.85), 2.0, true)
	draw_rect(Rect2(92, 136, 602, 28), Color(0.16, 0.2, 0.28))
	draw_string(ThemeDB.fallback_font, Vector2(330, 155), "central passage", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.6, 0.66, 0.75))
	for y in [96, 204]:                 # drive nozzles at the stern
		draw_rect(Rect2(718, y - 14, 18, 28), Color(0.95, 0.6, 0.25))
