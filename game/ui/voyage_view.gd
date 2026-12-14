# The picture shown on leaving port: the ship in one of a few places. Plain shapes, drawn here.
# Which one is decided by the game's number and the route alone, never by the game's dice.
extends Control

const Dive = preload("res://core/dive.gd")

const KINDS := ["planet", "rocks", "nebula", "station"]     # a way that passes a sun shows the sun

var kind := "planet"


static func pick(data, game_seed: int, from: String, to: String) -> String:
	if Dive.near_sun(data, from, to):
		return "sun"
	var ports: Array = data.ports.keys()
	return KINDS[(game_seed + ports.find(from) * ports.size() + ports.find(to)) % KINDS.size()]


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	var dots := RandomNumberGenerator.new()      # its own, so the stars sit still from one drawing to the next
	dots.seed = kind.hash()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.04, 0.08))
	for i in 160:
		draw_circle(Vector2(dots.randf() * w, dots.randf() * h), dots.randf_range(0.6, 1.8), Color(0.85, 0.88, 1.0, dots.randf_range(0.3, 0.9)))
	match kind:
		"planet":
			var at := Vector2(w * 0.74, h * 0.62)
			draw_circle(at, h * 0.34, Color(0.45, 0.3, 0.24))
			draw_circle(at + Vector2(-h * 0.07, -h * 0.07), h * 0.27, Color(0.62, 0.43, 0.3))
			draw_set_transform(at, -0.25, Vector2(1.0, 0.22))
			draw_arc(Vector2.ZERO, h * 0.56, 0.0, TAU, 96, Color(0.82, 0.74, 0.58, 0.8), 14.0)
			draw_set_transform(Vector2.ZERO)
		"rocks":
			for i in 46:
				var at := Vector2(dots.randf() * w, h * 0.5 + dots.randfn(0.0, h * 0.2))
				var r: float = dots.randf_range(4.0, 30.0)
				var rock := PackedVector2Array()
				for k in 7:
					rock.append(at + Vector2.from_angle(TAU * k / 7.0) * r * dots.randf_range(0.65, 1.15))
				draw_colored_polygon(rock, Color(0.36, 0.33, 0.31).darkened(dots.randf() * 0.4))
		"nebula":
			for i in 90:
				var at := Vector2(w * 0.6 + dots.randfn(0.0, w * 0.17), h * 0.45 + dots.randfn(0.0, h * 0.16))
				draw_circle(at, dots.randf_range(20.0, 80.0), Color(0.3 + dots.randf() * 0.4, 0.2, 0.6 + dots.randf() * 0.3, 0.05))
		"station":
			var at := Vector2(w * 0.76, h * 0.4)
			draw_arc(at, h * 0.24, 0.0, TAU, 72, Color(0.55, 0.62, 0.72), 16.0)
			for k in 4:
				draw_line(at, at + Vector2.from_angle(TAU * k / 4.0 + 0.3) * h * 0.24, Color(0.45, 0.52, 0.62), 6.0)
			draw_circle(at, h * 0.07, Color(0.7, 0.76, 0.84))
			for k in 12:
				draw_circle(at + Vector2.from_angle(TAU * k / 12.0) * h * 0.24, 3.0, Color(1.0, 0.86, 0.45))
		"sun":
			var at := Vector2(w * 0.95, h * 0.3)
			for i in 6:
				draw_circle(at, h * (0.62 - i * 0.07), Color(1.0, 0.55 + i * 0.06, 0.15, 0.12 + i * 0.05))
			draw_circle(at, h * 0.22, Color(1.0, 0.93, 0.6))
	_ship(Vector2(w * 0.33, h * 0.58), minf(w * 0.0009, h * 0.0024))


# The same hull as the deck plan: bow one way, two engines the other. Here it heads right.
func _ship(at: Vector2, scale_by: float) -> void:
	draw_set_transform(at, -0.08, Vector2(scale_by, scale_by))
	for y in [-34.0, 22.0]:
		draw_colored_polygon(PackedVector2Array([Vector2(-190, y), Vector2(-420, y + 6), Vector2(-190, y + 12)]), Color(0.95, 0.6, 0.25, 0.35))
		draw_rect(Rect2(-196, y, 16, 12), Color(0.95, 0.62, 0.28))
	var hull := PackedVector2Array([Vector2(-180, -52), Vector2(70, -52), Vector2(215, 0), Vector2(70, 52), Vector2(-180, 52)])
	draw_colored_polygon(hull, Color(0.17, 0.22, 0.31))
	hull.append(hull[0])
	draw_polyline(hull, Color(0.55, 0.66, 0.82), 3.0)
	draw_line(Vector2(-180, 0), Vector2(200, 0), Color(0.55, 0.66, 0.82, 0.4), 2.0)
	for k in 7:
		draw_circle(Vector2(-140 + k * 36, -22), 4.0, Color(1.0, 0.88, 0.5))
	draw_set_transform(Vector2.ZERO)
