# The duel as the array shows it: the ship in the middle, the hunter as a disturbance with its heading, distance in squares.
# The squares that can be jumped to are flat buttons over the drawing, coloured by what the jump may do.
extends Control

const Duel = preload("res://core/duel.gd")
const Hunt = preload("res://core/hunt.gd")
const HOLO := Color(0.35, 1.0, 0.85)
const CELL := 44           # the whole scope fits a 1280 by 720 window
const COLOURS := {"destroy": Color(0.25, 0.8, 0.35), "disable": Color(0.25, 0.6, 0.95), "exposed": Color(0.95, 0.3, 0.25)}
const HUNTER := Color(1.0, 0.55, 0.2)

var game
var ship: Texture2D
var time := 0.0


func setup(g, picture: Texture2D) -> void:
	game = g
	ship = picture
	var side: int = Duel.width(game.data) * CELL
	custom_minimum_size = Vector2(side, side)
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	clip_contents = true


static func square(index: int, wide: int) -> Vector2:
	return Vector2(index % wide, index / wide) * CELL


func _centre(at: Array) -> Vector2:
	var view: int = game.data.rules.duel.view
	var you: Array = game.duel.you if game.hunt.is_empty() else game.hunt.you
	return Vector2(at[0] - you[0] + view + 0.5, at[1] - you[1] + view + 0.5) * CELL


func _process(delta: float) -> void:
	time += delta
	queue_redraw()


func _draw() -> void:
	if game == null:
		return
	if not game.hunt.is_empty():
		_hologram()
		return
	if game.duel.is_empty():
		return
	var wide: int = Duel.width(game.data)
	var side: float = wide * CELL
	draw_rect(Rect2(0, 0, side, side), Color(0.02, 0.04, 0.08))
	for i in Duel.targets(game):
		var kinds: Array = Duel.outlook(game, i).values()
		var colour := Color(0.3, 0.45, 0.6, 0.16)
		for kind in ["destroy", "disable", "exposed"]:
			if kind in kinds:
				colour = Color(COLOURS[kind], 0.34 if kinds.all(func(k): return k == kind) else 0.2)
		draw_rect(Rect2(square(i, wide) + Vector2.ONE * 2, Vector2.ONE * (CELL - 4)), colour)
	for n in wide + 1:
		draw_line(Vector2(n * CELL, 0), Vector2(n * CELL, side), Color(0.3, 0.5, 0.7, 0.25))
		draw_line(Vector2(0, n * CELL), Vector2(side, n * CELL), Color(0.3, 0.5, 0.7, 0.25))
	var here: Vector2 = _centre(game.duel.you)
	var face: Array = game.duel.face
	var long := CELL * 2.3
	var size: Vector2 = Vector2(long, long * ship.get_height() / ship.get_width())
	draw_set_transform(here, Vector2(face[0], face[1]).angle())
	draw_texture_rect(ship, Rect2(-size / 2, size), false)
	draw_set_transform(Vector2.ZERO)
	if game.duel.crippled:
		_disturbance(_centre(game.duel.it), Color(0.55, 0.6, 0.65))
		return
	var there: Vector2 = _centre(game.duel.it)
	var way := Vector2(game.duel.heading[0], game.duel.heading[1])
	_disturbance(there, HUNTER)
	var reach: Array = Duel.distances(game)
	var tip: Vector2 = there + way * CELL * reach.max()
	draw_line(there + way * 14, tip, HUNTER, 3.0)
	draw_colored_polygon(PackedVector2Array([tip + way * 12, tip + way.orthogonal() * 8, tip - way.orthogonal() * 8]), HUNTER)
	for n in reach:                 # where it may come out, one square or two on
		var ghost: Vector2 = there + way * CELL * n
		draw_arc(ghost, CELL * 0.33, 0, TAU, 24, Color(HUNTER, 0.9), 2.0)
		draw_string(get_theme_default_font(), ghost + Vector2(-CELL * 0.42, -CELL * 0.22), str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, HUNTER)


# Rings spreading from a point: something is there bending space.
func _disturbance(at: Vector2, colour: Color) -> void:
	for ring in 3:
		var t: float = fmod(time * 0.7 + ring / 3.0, 1.0)
		draw_arc(at, 6 + t * CELL * 0.6, 0, TAU, 32, Color(colour, 1.0 - t), 2.0)
	draw_circle(at, 4, colour)


# Only what the array has told: the last fix, the heading last heard, and the guess at where it will be.
func _hologram() -> void:
	var wide: int = Duel.width(game.data)
	var side: float = wide * CELL
	draw_rect(Rect2(0, 0, side, side), Color(0.01, 0.07, 0.07))
	for i in Hunt.targets(game):
		var kind: String = Hunt.outlook(game, i)
		draw_rect(Rect2(square(i, wide) + Vector2.ONE * 2, Vector2.ONE * (CELL - 4)), Color(COLOURS[kind], 0.34) if kind != "" else Color(HOLO, 0.07))
	for n in wide + 1:
		draw_line(Vector2(n * CELL, 0), Vector2(n * CELL, side), Color(HOLO, 0.18))
		draw_line(Vector2(0, n * CELL), Vector2(side, n * CELL), Color(HOLO, 0.18))
	var here: Vector2 = _centre(game.hunt.you)
	for ring in [1, 2, 3, 4]:
		draw_arc(here, ring * CELL, 0, TAU, 64, Color(HOLO, 0.16), 1.0)
	var angle: float = fmod(time * 1.6, TAU)                      # the sweep going round
	for trail in 12:
		draw_line(here, here + Vector2.from_angle(angle - trail * 0.05) * side / 2, Color(HOLO, 0.4 * (1.0 - trail / 12.0)), 2.0)
	var long := CELL * 2.3
	var size: Vector2 = Vector2(long, long * ship.get_height() / ship.get_width())
	draw_texture_rect(ship, Rect2(here - size / 2, size), false, Color(0.75, 1.0, 0.95))
	var fix: Vector2 = _centre(game.hunt.seen)
	var guess: Vector2 = _centre(Hunt.estimate(game))
	_disturbance(fix, Color(HOLO, 0.8 if game.hunt.turn == game.hunt.seen_turn else 0.45))
	draw_line(fix, guess, Color(HUNTER, 0.8), 2.0)
	draw_arc(guess, CELL * 0.33, 0, TAU, 24, HUNTER, 2.0)
	draw_string(get_theme_default_font(), guess + Vector2(-4, 5), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, HUNTER)
