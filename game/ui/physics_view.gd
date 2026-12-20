# Plain drawings for Hollow's lessons (docs/design-draft-endgame.md §3), drawn by the game so the physics is exact.
# Modes: heat, step, waves, sink.
extends Control

const ATOM := Color(0.62, 0.68, 0.8)
const HOT := Color(1.0, 0.45, 0.25)
const ELECTRON := Color(0.5, 0.85, 1.0)
const VOLT := Color(0.45, 0.7, 1.0)
const CURRENT := Color(1.0, 0.65, 0.25)
const POWER := Color(0.5, 0.9, 0.55)
const FRAME := Color(0.35, 0.4, 0.5)

var mode := "heat"


func _init() -> void:
	custom_minimum_size = Vector2(520, 200)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.06, 0.09))
	draw_rect(Rect2(Vector2.ZERO, size), FRAME, false)
	match mode:
		"heat":
			_lattice(false)
		"step":
			_lattice(true)
		"waves":
			_waves()
		"sink":
			_sink()


# Three rows of atoms with electrons running through between them. Out of step the atoms are knocked off their places and glow.
func _lattice(in_step: bool) -> void:
	var w := size.x
	var rows := 3
	for r in rows:
		var y := 40.0 + r * 60.0
		for c in 10:
			var x := 40.0 + c * (w - 80.0) / 9.0
			var shake := sin(c * 0.9) * 6.0 if in_step else (6.0 if (c + r) % 2 == 0 else -6.0) * (1.0 if (c * 7 + r * 3) % 3 != 0 else 0.4)
			var at := Vector2(x, y + shake)
			if not in_step:
				draw_circle(at, 17.0, Color(HOT, 0.22))
			draw_circle(at, 9.0, HOT if not in_step else ATOM)
		var path_y := y + 30.0
		for k in 7:
			var ex := 30.0 + k * (w - 60.0) / 6.0
			var ey := path_y + (sin(k * 1.1 + r) * 5.0 if in_step else (-1.0 if k % 2 == 0 else 1.0) * 10.0)
			draw_circle(Vector2(ex, ey), 3.5, ELECTRON)
		draw_line(Vector2(20, path_y), Vector2(w - 20, path_y), Color(ELECTRON, 0.3), 1.0)
	if not in_step:
		for i in 6:      # knocks: short bright strokes where an electron meets an atom
			var kx := 60.0 + i * (w - 120.0) / 5.0
			draw_line(Vector2(kx - 6, 56 + (i % 3) * 60), Vector2(kx + 6, 46 + (i % 3) * 60), Color(1.0, 0.9, 0.5), 2.0)


# Voltage and current half a turn apart, and below them the power that is delivered: it never changes sign.
func _waves() -> void:
	var w := size.x
	var top := 62.0
	var low := 158.0
	var amp := 38.0
	draw_line(Vector2(16, top), Vector2(w - 16, top), FRAME, 1.0)
	draw_line(Vector2(16, low), Vector2(w - 16, low), FRAME, 1.0)
	var volts := PackedVector2Array()
	var amps := PackedVector2Array()
	var power := PackedVector2Array()
	var steps := 160
	for i in steps + 1:
		var t := float(i) / steps * TAU * 2.0
		var x := 16.0 + float(i) / steps * (w - 32.0)
		var v := sin(t)
		var a := -sin(t)             # half a turn apart
		volts.append(Vector2(x, top - v * amp))
		amps.append(Vector2(x, top - a * amp))
		power.append(Vector2(x, low - (-v * a) * 2 * amp * 0.5))     # power delivered: never below the line
	draw_polyline(volts, VOLT, 2.0)
	draw_polyline(amps, CURRENT, 2.0)
	draw_polyline(power, POWER, 2.5)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(20, 18), "voltage", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, VOLT)
	draw_string(font, Vector2(100, 18), "current", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, CURRENT)
	draw_string(font, Vector2(20, 112), "power delivered", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, POWER)


# Rings of signal reaching a lattice that takes them all in: they thin out and nothing comes back.
func _sink() -> void:
	var c := Vector2(size.x * 0.5, size.y * 0.5)
	for i in 6:
		draw_arc(c, 30.0 + i * 24.0, 0.0, TAU, 64, Color(VOLT, 0.8 - i * 0.12), 2.0)
	for k in 8:
		var dir := Vector2.from_angle(k * TAU / 8.0)
		draw_line(c + dir * 170.0, c + dir * 60.0, Color(CURRENT, 0.8), 2.0)
		draw_line(c + dir * 60.0, c + dir * 50.0 + dir.orthogonal() * 4.0, Color(CURRENT, 0.8), 2.0)
	draw_circle(c, 26.0, Color(0.1, 0.12, 0.2))
	draw_arc(c, 26.0, 0.0, TAU, 32, ATOM, 2.0)
