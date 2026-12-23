# The long-range scanner's scope (docs/plan-g36-scanner.md), drawn by the game: rings, the ship at the middle, a wake
# if one was found, and pickets in real space if the leg crosses the blockade.
extends Control

const RING := Color(0.2, 0.55, 0.4)
const SHIP := Color(0.55, 0.9, 0.7)
const WAKE := Color(0.5, 0.85, 1.0)
const PICKET := Color(1.0, 0.4, 0.3)

var bearing := -1            # degrees of the wake, or -1 for none
var picket := false


func _init() -> void:
	custom_minimum_size = Vector2(300, 220)
	name = "Radar"


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.07, 0.06))
	var mid := size / 2.0
	var reach: float = minf(size.x, size.y) / 2.0 - 8.0
	for i in range(1, 4):
		draw_arc(mid, reach * i / 3.0, 0.0, TAU, 48, RING, 1.0)
	draw_line(mid - Vector2(reach, 0), mid + Vector2(reach, 0), RING, 1.0)
	draw_line(mid - Vector2(0, reach), mid + Vector2(0, reach), RING, 1.0)
	draw_circle(mid, 4.0, SHIP)
	if bearing >= 0:
		var at := mid + Vector2.from_angle(deg_to_rad(bearing)) * reach * 0.62
		draw_circle(at, 5.0, WAKE)
		draw_arc(at, 9.0, 0.0, TAU, 20, WAKE, 1.0)
	if picket:
		for i in 5:
			draw_circle(mid + Vector2(-reach * 0.6 + i * reach * 0.3, -reach * 0.7), 4.0, PICKET)
