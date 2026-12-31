# Plain drawings for Hollow's lessons (docs/design-draft-endgame.md §3), drawn by the game so the physics is exact.
# Modes: heat, step, waves, sink, push, wheel, orbits, note, align. They move, slowly.
extends Control

const ATOM := Color(0.62, 0.68, 0.8)
const HOT := Color(1.0, 0.45, 0.25)
const ELECTRON := Color(0.5, 0.85, 1.0)
const VOLT := Color(0.45, 0.7, 1.0)
const CURRENT := Color(1.0, 0.65, 0.25)
const POWER := Color(0.5, 0.9, 0.55)
const FRAME := Color(0.35, 0.4, 0.5)

var mode := "heat"
var time := 0.0


func _init() -> void:
	custom_minimum_size = Vector2(520, 200)
	clip_contents = true


func _process(delta: float) -> void:
	time += delta
	if is_visible_in_tree():
		queue_redraw()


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
		"push":
			_push()
		"wheel":
			_wheel()
		"orbits":
			_orbits()
		"note":
			_note()
		"align":
			_align()


# Three rows of atoms with electrons running through between them. Out of step the atoms are knocked off their places and glow.
func _lattice(in_step: bool) -> void:
	var w := size.x
	var rows := 3
	for r in rows:
		var y := 40.0 + r * 60.0
		for c in 10:
			var x := 40.0 + c * (w - 80.0) / 9.0
			var shake := sin(c * 0.9 - time * 2.0) * 6.0 if in_step else cos(time * 9.0 + c * 2.1 + r) * (6.0 if (c + r) % 2 == 0 else -6.0) * (1.0 if (c * 7 + r * 3) % 3 != 0 else 0.4)
			var at := Vector2(x, y + shake)
			if not in_step:
				draw_circle(at, 17.0, Color(HOT, 0.22))
			draw_circle(at, 9.0, HOT if not in_step else ATOM)
		var path_y := y + 30.0
		for k in 7:
			var ex := 30.0 + fposmod(k * (w - 60.0) / 7.0 + time * 40.0, w - 60.0)
			var ey := path_y + (sin((ex - 40.0) / (w - 80.0) * 9.0 * 0.9 - time * 2.0) * 6.0 if in_step else (-1.0 if k % 2 == 0 else 1.0) * 10.0)
			draw_circle(Vector2(ex, ey), 3.5, ELECTRON)
		draw_line(Vector2(20, path_y), Vector2(w - 20, path_y), Color(ELECTRON, 0.3), 1.0)
	if not in_step:
		for i in 6 if fmod(time, 0.8) < 0.5 else 0:      # knocks: short bright strokes where an electron meets an atom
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
		var t := float(i) / steps * TAU * 2.0 - time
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
		var out := fposmod(30.0 + i * 24.0 - time * 14.0 - 26.0, 144.0) + 26.0      # always inwards
		draw_arc(c, out, 0.0, TAU, 64, Color(VOLT, clampf(0.95 - out / 190.0, 0.05, 0.8)), 2.0)
	for k in 8:
		var dir := Vector2.from_angle(k * TAU / 8.0)
		draw_line(c + dir * 170.0, c + dir * 60.0, Color(CURRENT, 0.8), 2.0)
		draw_line(c + dir * 60.0, c + dir * 50.0 + dir.orthogonal() * 4.0, Color(CURRENT, 0.8), 2.0)
	draw_circle(c, 26.0, Color(0.1, 0.12, 0.2))
	draw_arc(c, 26.0, 0.0, TAU, 32, ATOM, 2.0)


func _say(at: Vector2, words: String, colour: Color) -> void:
	draw_string(ThemeDB.fallback_font, at, words, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, colour)


# Two lines of beads. Above, a side-to-side wave that the lattice swallows; below, a squeeze that runs all the way.
func _push() -> void:
	var n := 46
	var gap := (size.x - 60.0) / (n - 1)
	_say(Vector2(20, 20), "from side to side: swallowed", VOLT)
	_say(Vector2(20, 122), "a push: it gets through", POWER)
	for i in n:
		var x := 30.0 + i * gap
		var left := exp(-i / 7.0)
		draw_circle(Vector2(x, 66.0 + sin(i * 0.55 - time * 3.0) * 26.0 * left), 4.0, Color(VOLT, 0.35 + 0.65 * left))
		var squeeze := sin(i * 0.55 - time * 3.0)
		draw_circle(Vector2(x + squeeze * gap * 0.75, 158.0), 4.0 + 1.2 * cos(i * 0.55 - time * 3.0), POWER)


# The old world, ringing: rings of power through the ground, and lamps and wheels fastened to nothing but the ground.
func _wheel() -> void:
	var r := 520.0
	var c := Vector2(size.x * 0.5, 62.0 + r)
	draw_circle(c, r, Color(0.10, 0.17, 0.24))
	for i in 6:
		var ring := r - 150.0 + fposmod(i * 25.0 + time * 14.0, 150.0)
		draw_arc(c, ring, PI, TAU, 160, Color(POWER, 0.75 * (ring - r + 150.0) / 150.0), 2.0)
	draw_arc(c, r, PI, TAU, 160, ATOM, 2.0)
	for i in 13:
		var out := Vector2.from_angle(-PI / 2.0 + (i - 6) * 0.075)
		var top := c + out * (r + 24.0)
		draw_line(c + out * r, top, ATOM, 2.0)
		if i % 2 == 0:
			draw_circle(top, 13.0, Color(CURRENT, 0.16 + 0.08 * sin(time * 2.0 + i)))
			draw_circle(top, 5.0, Color(1.0, 0.9, 0.65))
		else:
			draw_arc(top, 10.0, 0.0, TAU, 24, ATOM, 1.5)
			for k in 4:
				draw_line(top, top + Vector2.from_angle(time * 1.6 + k * PI / 2.0) * 10.0, ATOM, 1.5)


# Bohr's atom: the speed in each orbit is the first one's, divided by the number of the orbit.
func _orbits() -> void:
	for side in 2:
		var helium := side == 1
		var c := Vector2(size.x * (0.2 + 0.5 * side), 104.0)
		_say(Vector2(c.x - 86.0, 18.0), "helium, one electron left" if helium else "hydrogen", FRAME.lightened(0.4))
		draw_circle(c, 9.0 if helium else 7.0, HOT)
		for n in range(1, 5):
			var here: bool = n == (4 if helium else 2)
			var r := 19.0 * n
			draw_arc(c, r, 0.0, TAU, 64, Color(POWER, 0.95) if here else Color(FRAME, 0.8), 2.0 if here else 1.0)
			var speed := 2.188 * (2.0 if helium else 1.0) / n
			draw_circle(c + Vector2.from_angle(time * speed * 40.0 / r + n) * r, 4.0, POWER if here else ELECTRON)
			_say(Vector2(c.x + 92.0, 44.0 + n * 27.0), "orbit %d: %.3f million m/s" % [n, speed], POWER if here else ATOM)


# The lattice's own note between its still points, and above it the push at twice the note.
func _note() -> void:
	var w := size.x - 60.0
	_say(Vector2(20, 18), "the push: 27.5 million a second", CURRENT)
	_say(Vector2(20, 92), "the lattice's own note: 13.75 million a second", POWER)
	draw_line(Vector2(30, 50), Vector2(30 + w, 50), FRAME, 1.0)
	draw_line(Vector2(30, 146), Vector2(30 + w, 146), FRAME, 1.0)
	var push := PackedVector2Array()
	var note := PackedVector2Array()
	var mirror := PackedVector2Array()
	for i in 201:
		var x := i / 200.0
		push.append(Vector2(30 + x * w, 50.0 - sin(x * TAU * 4.0) * cos(time * 3.0) * 18.0))
		var y := sin(x * TAU * 2.0) * 36.0
		note.append(Vector2(30 + x * w, 146.0 - y * cos(time * 1.5)))
		mirror.append(Vector2(30 + x * w, 146.0 - y))
	draw_polyline(mirror, Color(POWER, 0.2), 1.0)
	draw_polyline(push, CURRENT, 2.0)
	draw_polyline(note, POWER, 2.5)
	for k in 5:
		draw_circle(Vector2(30 + w * k / 4.0, 146.0), 5.0, ATOM)


# Short-lived specks in empty space: strewn anyhow at first, then lying along the wave.
func _align() -> void:
	var order := 0.5 - 0.5 * cos(minf(fmod(time, 14.0), 7.0) / 7.0 * PI) if fmod(time, 14.0) < 7.0 else 1.0
	for i in 150:
		var x := 20.0 + fposmod(i * 0.61803, 1.0) * (size.x - 40.0)
		var row := i % 5
		var wild := 18.0 + fposmod(i * 0.7548, 1.0) * (size.y - 36.0)
		var line := 30.0 + row * 35.0 + sin(x * 0.02 - time) * 11.0
		var lean := lerp_angle(i * 2.4, atan2(cos(x * 0.02 - time) * 0.22, 1.0), order)
		var at := Vector2(x, lerpf(wild, line, order))
		var live := 0.35 + 0.65 * absf(sin(time * 1.3 + i * 1.7))      # they come and go
		var arm := Vector2.from_angle(lean) * 7.0
		draw_line(at - arm, at + arm, Color(ELECTRON.lerp(POWER, order), live), 2.0)
