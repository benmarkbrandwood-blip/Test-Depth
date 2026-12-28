# Two bars on one scale: what the Captain has, and what is owed. The words and figures are listed under them.
extends Control

const COLOURS := {"cash": Color(0.2, 0.65, 0.3), "saved": Color(0.15, 0.5, 0.5), "job": Color(0.56, 0.85, 0.52), "seen": Color(0.9, 0.72, 0.2),
	"usual": Color(0.35, 0.55, 0.95), "debt": Color(0.82, 0.22, 0.22), "late": Color(0.96, 0.6, 0.6)}
const WIDE := 640.0

var picture: Dictionary = {}


func _init() -> void:
	custom_minimum_size = Vector2(WIDE + 80, 66)


static func total(parts: Array) -> int:
	var out := 0
	for part in parts:
		out += part.amount
	return out


# The segments as drawn: {kind, rect}. Widths are in proportion to the amounts.
func segments() -> Array:
	var most: float = maxf(1.0, maxf(total(picture.have), total(picture.owe)))
	var out: Array = []
	for row in 2:
		var x := 70.0
		for part in picture[["have", "owe"][row]]:
			var wide: float = part.amount / most * WIDE
			out.append({"kind": part.kind, "rect": Rect2(x, 6 + row * 30, maxf(0.0, wide - 2.0), 22)})
			x += wide
	return out


func _draw() -> void:
	for row in 2:
		draw_string(ThemeDB.fallback_font, Vector2(0, 22 + row * 30), ["Have", "Owe"][row], HORIZONTAL_ALIGNMENT_LEFT, -1, 15)
	for segment in segments():
		draw_rect(segment.rect, COLOURS[segment.kind])
