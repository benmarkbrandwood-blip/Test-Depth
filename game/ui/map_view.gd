# The six ports, the ship on its way, and dots for the job and the debts. Clicking a port picks it.
extends Control

signal picked(port: String)

const Jobs = preload("res://core/jobs.gd")

const SPOTS := {"haven": Vector2(300, 200), "greenreach": Vector2(120, 80), "kilnholm": Vector2(470, 80),
	"rafe": Vector2(540, 290), "saltmere": Vector2(100, 320), "sanctum": Vector2(330, 370)}
const WRECK := Vector2(190, 245)
const JOB := Color(1.0, 0.6, 0.15)
const DEBT := Color(0.95, 0.3, 0.3)

var data
var game
var at := ""
var chosen := ""
var back: Texture2D     # the galaxy behind the map; kept here or it would show white


func _init() -> void:
	custom_minimum_size = Vector2(620, 420)
	back = load("res://art/pic/backdrops/galaxy.webp")


# What to flag: {port, text, colour}. The job where it is going; each debt wherever it can be paid.
func marks() -> Array:
	var out: Array = []
	if not game.job.is_empty():
		var left: int = Jobs.last_day(game) - game.day()
		out.append({"port": data.jobs[game.job.id].to_port, "text": "job %dd" % left, "colour": JOB})
	for who in game.debts:
		var left: int = game.debts[who].due - game.day()
		for port in data.rules.repay_at[who]:
			out.append({"port": port, "text": "%s %dd" % [who.capitalize(), left], "colour": DEBT})
	return out


# Where the ship is drawn: along the way, by the share of the journey gone.
func ship_at() -> Vector2:
	var voyage: Dictionary = game.voyage
	var adrift: bool = voyage.get("from", "") == "wreck"
	if voyage.is_empty() or not voyage.has("from") or (voyage.to == game.port and not adrift):
		return SPOTS[game.port]
	var share: float = float(game.watch - voyage.left) / float(voyage.arrive - voyage.left)
	return (WRECK if adrift else SPOTS[voyage.from]).lerp(SPOTS[voyage.to], clampf(share, 0.0, 1.0))


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var fit: float = maxf(size.x / back.get_width(), size.y / back.get_height())     # fill the box, cropping the edges
	var crop := size / fit
	draw_texture_rect_region(back, Rect2(Vector2.ZERO, size), Rect2((back.get_size() - crop) / 2.0, crop), Color(0.75, 0.75, 0.8))
	for p in SPOTS:
		if p != at and at != "":
			draw_line(SPOTS[at], SPOTS[p], Color(0.3, 0.35, 0.45), 1.5)
			draw_string(font, SPOTS[at].lerp(SPOTS[p], 0.62) + Vector2(4, -4), "%d d" % data.days_between(at, p),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.65, 0.7, 0.8))
	for pair in data.rules.sun_routes:     # between the two places, a sun the way passes
		var mid: Vector2 = SPOTS[pair[0]].lerp(SPOTS[pair[1]], 0.45)
		draw_circle(mid, 9.0, Color(1.0, 0.82, 0.25, 0.35))
		draw_circle(mid, 4.0, Color(1.0, 0.9, 0.4))
	if game.voyage.get("from", "") == "wreck":
		draw_line(WRECK + Vector2(-7, -7), WRECK + Vector2(7, 7), Color.ORANGE_RED, 2.0)
		draw_line(WRECK + Vector2(-7, 7), WRECK + Vector2(7, -7), Color.ORANGE_RED, 2.0)
		draw_string(font, WRECK + Vector2(-40, 24), "wrecked station", HORIZONTAL_ALIGNMENT_LEFT, -1, 13)
	var stacked := {}
	for p in SPOTS:
		draw_circle(SPOTS[p], 15.0, Color.GOLD if p == at else (Color.DEEP_SKY_BLUE if p == chosen else Color.GRAY))
		draw_string(font, SPOTS[p] + Vector2(-36, 34), data.ports[p].name, HORIZONTAL_ALIGNMENT_LEFT, -1, 15)
	for mark in marks():
		var row: int = stacked.get(mark.port, 0)
		stacked[mark.port] = row + 1
		var spot: Vector2 = SPOTS[mark.port] + Vector2(22, -12 + row * 16)
		draw_circle(spot, 5.0, mark.colour)
		draw_string(font, spot + Vector2(9, 5), mark.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, mark.colour)
	var ship := ship_at()
	draw_colored_polygon(PackedVector2Array([ship + Vector2(0, -11), ship + Vector2(9, 8), ship + Vector2(-9, 8)]), Color.WHITE)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for p in SPOTS:
			if event.position.distance_to(SPOTS[p]) <= 20.0:
				picked.emit(p)
