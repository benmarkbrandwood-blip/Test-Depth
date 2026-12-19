# Cash and debt day by day, so the Captain can see whether the methods are working. Two lines on one scale of credits.
extends Control

const CASH := Color(0.35, 0.7, 1.0)
const OWED := Color(1.0, 0.6, 0.25)
const INK := Color(0.82, 0.85, 0.9)
const LEFT := 64.0

var ledger: Array = []          # [day, cash, owed], oldest first


func setup(rows: Array) -> void:
	ledger = rows
	custom_minimum_size = Vector2(0, 190)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _draw() -> void:
	if ledger.is_empty():
		return
	var top := 0
	for row in ledger:
		top = maxi(top, maxi(row[1], row[2]))
	top = maxi(500, int(ceil(top / 500.0)) * 500)
	var area := Rect2(LEFT, 24, size.x - LEFT - 12, size.y - 48)
	var first: int = ledger[0][0]
	var span: float = maxf(1.0, ledger[-1][0] - first)
	var at := func(day: int, value: int) -> Vector2:
		return Vector2(area.position.x + area.size.x * (day - first) / span, area.end.y - area.size.y * value / top)
	var font := get_theme_default_font()
	for step in 3:
		var value: int = top * step / 2
		var y: float = at.call(first, value).y
		draw_line(Vector2(area.position.x, y), Vector2(area.end.x, y), Color(INK, 0.15))
		draw_string(font, Vector2(0, y + 5), str(value), HORIZONTAL_ALIGNMENT_RIGHT, LEFT - 8, 13, INK)
	draw_string(font, Vector2(area.position.x, size.y - 6), "day %d" % first, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, INK)
	draw_string(font, Vector2(area.end.x - 80, size.y - 6), "day %d" % ledger[-1][0], HORIZONTAL_ALIGNMENT_RIGHT, 80, 13, INK)
	var x: float = area.position.x
	for series in [["Cash %d cr" % ledger[-1][1], CASH, 1], ["Owed %d cr" % ledger[-1][2], OWED, 2]]:
		draw_rect(Rect2(x, 6, 12, 12), series[1])
		draw_string(font, Vector2(x + 18, 17), series[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, INK)
		x += 160
		var points := PackedVector2Array()
		for row in ledger:
			points.append(at.call(row[0], row[series[2]]))
		if points.size() > 1:
			draw_polyline(points, series[1], 2.0, true)
		draw_circle(points[-1], 4, series[1])
