# The six ports. Clicking one picks it.
extends Control

signal picked(port: String)

const SPOTS := {"haven": Vector2(300, 200), "greenreach": Vector2(120, 80), "kilnholm": Vector2(470, 80),
	"rafe": Vector2(540, 290), "saltmere": Vector2(100, 320), "sanctum": Vector2(330, 370)}

var data
var at := ""
var chosen := ""


func _init() -> void:
	custom_minimum_size = Vector2(620, 420)


func _draw() -> void:
	var font := ThemeDB.fallback_font
	for p in SPOTS:
		if p != at and at != "":
			draw_line(SPOTS[at], SPOTS[p], Color(0.3, 0.35, 0.45), 1.5)
			draw_string(font, SPOTS[at].lerp(SPOTS[p], 0.62) + Vector2(4, -4), "%d d" % data.days_between(at, p),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.65, 0.7, 0.8))
	for p in SPOTS:
		draw_circle(SPOTS[p], 15.0, Color.GOLD if p == at else (Color.DEEP_SKY_BLUE if p == chosen else Color.GRAY))
		draw_string(font, SPOTS[p] + Vector2(-36, 34), data.ports[p].name, HORIZONTAL_ALIGNMENT_LEFT, -1, 15)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for p in SPOTS:
			if event.position.distance_to(SPOTS[p]) <= 20.0:
				picked.emit(p)
