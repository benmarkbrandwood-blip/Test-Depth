# The ship's heat, turn by turn while under, with the line at which it must come up.
extends Control

const HEAT := Color(1.0, 0.6, 0.25)
const LIMIT := Color(1.0, 0.35, 0.35)
const INK := Color(0.82, 0.85, 0.9)
const LEFT := 40.0

var trail: Array = []          # heat after each turn, oldest first
var top := 10


func setup(values: Array, limit: int) -> void:
	trail = values
	top = limit
	custom_minimum_size = Vector2(0, 150)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_PASS


func _at(turn: int, value: int) -> Vector2:
	var area := Rect2(LEFT, 26, size.x - LEFT - 12, size.y - 46)
	return Vector2(area.position.x + area.size.x * turn / maxf(1.0, maxi(8, trail.size() - 1)), area.end.y - area.size.y * mini(value, top) / top)


func _draw() -> void:
	var font := get_theme_default_font()
	var now: int = trail[-1] if not trail.is_empty() else 0
	draw_string(font, Vector2(LEFT, 16), "Heat %d of %d, turn by turn" % [now, top], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)
	for value in [0, top / 2, top]:
		var y: float = _at(0, value).y
		draw_line(Vector2(LEFT, y), Vector2(size.x - 12, y), Color(LIMIT, 0.8) if value == top else Color(INK, 0.15), 2.0 if value == top else 1.0)
		draw_string(font, Vector2(0, y + 5), str(value), HORIZONTAL_ALIGNMENT_RIGHT, LEFT - 8, 13, INK)
	draw_string(font, Vector2(size.x - 132, _at(0, top).y + 14), "must come up", HORIZONTAL_ALIGNMENT_RIGHT, 120, 12, LIMIT)
	var points := PackedVector2Array()
	for turn in trail.size():
		points.append(_at(turn, trail[turn]))
	if points.size() > 1:
		draw_polyline(points, HEAT, 2.0, true)
	for point in points:
		draw_circle(point, 4, HEAT)


func _get_tooltip(at: Vector2) -> String:
	for turn in trail.size():
		if _at(turn, trail[turn]).distance_to(at) <= 10:
			return "Turn %d: heat %d" % [turn + 1, trail[turn]]
	return ""
