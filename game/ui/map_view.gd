# The six ports, the ship on its way, and dots for the job and the debts. Clicking a port picks it.
extends Control

signal picked(port: String)

const Jobs = preload("res://core/jobs.gd")

const JOB := Color(1.0, 0.6, 0.15)
const DEBT := Color(0.95, 0.3, 0.3)
const CENTRE := Vector2(310, 210)      # lanes leave the map away from this point
const REACH := 90.0                   # how far off a lane's stub sits from its head
const FAN := 0.75                     # the angle between two lanes from one head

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
		for port in data.rules.repay_at.get(who, []):
			out.append({"port": port, "text": "%s %dd" % [who.capitalize(), left], "colour": DEBT})
	var mine := system()
	var shown: Array = []
	for m in out:
		if data.system_of(m.port) != mine:       # across a lane: flag the lane head that leads there
			var heads: Array = data.systems[mine].ports.filter(func(p): return data.lanes_from(p).any(func(l): return data.system_of(l.far) == data.system_of(m.port)))
			if heads.is_empty():
				continue
			m = m.duplicate()
			m.port = heads[0]
			m.text += " over the lane"
		shown.append(m)
	return shown


# Which system's map is up: where the ship is, or where it left from if it is on a lane.
func system() -> String:
	var voyage: Dictionary = game.voyage
	if not voyage.is_empty() and voyage.has("from") and voyage.from != "wreck" and data.ports.has(voyage.from):
		return data.system_of(voyage.from)
	return data.system_of(game.port)


# Where the stub of the lane from a head to a far place ends: out from the head, away from the middle of the map,
# and a head with several lanes fans them out either side.
func stub_at(head: String, far: String) -> Vector2:
	var lanes: Array = data.lanes_from(head)
	var index := 0
	for i in lanes.size():
		if lanes[i].far == far:
			index = i
	var away: Vector2 = data.spots[head] - CENTRE
	if away.length() < 40.0:
		away = Vector2(1.0, -0.6)
	var spot: Vector2 = data.spots[head] + away.normalized().rotated((index - (lanes.size() - 1) / 2.0) * FAN) * REACH
	return Vector2(clampf(spot.x, 60.0, 560.0), clampf(spot.y, 30.0, 390.0))


# The places of this system, and for each lane from a head a stub off the edge: {head, far, days} at the stub's end.
func stubs() -> Array:
	var out: Array = []
	if not game.lanes_open():       # the lanes are not shown until the spy is off the ship
		return out
	for p in data.systems[system()].ports:
		for lane in data.lanes_from(p):
			out.append({"head": p, "far": lane.far, "days": lane.days, "at": stub_at(p, lane.far)})
	return out


# Where the ship is drawn: along the way, by the share of the journey gone.
func ship_at() -> Vector2:
	var voyage: Dictionary = game.voyage
	var adrift: bool = voyage.get("from", "") == "wreck"
	if voyage.is_empty() or not voyage.has("from") or (voyage.to == game.port and not adrift):
		return data.spots[game.port]
	var share: float = float(game.watch - voyage.left) / float(voyage.arrive - voyage.left)
	var goal: Vector2 = data.spots[voyage.to] if data.system_of(voyage.to) == system() else stub_at(voyage.from, voyage.to)     # a lane leaves the map
	return (data.wreck if adrift else data.spots[voyage.from]).lerp(goal, clampf(share, 0.0, 1.0))


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var fit: float = maxf(size.x / back.get_width(), size.y / back.get_height())     # fill the box, cropping the edges
	var crop := size / fit
	draw_texture_rect_region(back, Rect2(Vector2.ZERO, size), Rect2((back.get_size() - crop) / 2.0, crop), Color(0.75, 0.75, 0.8))
	var here: Array = data.systems[system()].ports
	for p in here:
		if p != at and at != "" and data.linked(at, p):
			draw_line(data.spots[at], data.spots[p], Color(0.3, 0.35, 0.45), 1.5)
			draw_string(font, data.spots[at].lerp(data.spots[p], 0.62) + Vector2(4, -4), "%d d" % data.days_between(at, p),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.65, 0.7, 0.8))
	for stub in stubs():      # a lane: a line off the edge of the map to the far end
		var tint := Color(0.55, 0.45, 0.8)
		draw_dashed_line(data.spots[stub.head], stub.at, tint, 2.0, 6.0)
		draw_circle(stub.at, 8.0, Color.DEEP_SKY_BLUE if stub.far == chosen else tint)
		var left: bool = stub.at.x > 400.0     # on the right of the map, the words go left of the dot so they stay on it
		var at: Vector2 = stub.at + (Vector2(-164, -3) if left else Vector2(14, -3))
		var side := HORIZONTAL_ALIGNMENT_RIGHT if left else HORIZONTAL_ALIGNMENT_LEFT
		draw_string(font, at, "lane to %s" % data.systems[data.system_of(stub.far)].name, side, 150, 13, tint)
		draw_string(font, at + Vector2(0, 16), "%s, %d d" % [data.ports[stub.far].name, stub.days], side, 150, 13, tint)
	for pair in data.rules.sun_routes:     # between the two places, a sun the way passes
		if not (pair[0] in here and pair[1] in here):
			continue
		var mid: Vector2 = data.spots[pair[0]].lerp(data.spots[pair[1]], 0.45)
		draw_circle(mid, 9.0, Color(1.0, 0.82, 0.25, 0.35))
		draw_circle(mid, 4.0, Color(1.0, 0.9, 0.4))
	if game.voyage.get("from", "") == "wreck":
		draw_line(data.wreck + Vector2(-7, -7), data.wreck + Vector2(7, 7), Color.ORANGE_RED, 2.0)
		draw_line(data.wreck + Vector2(-7, 7), data.wreck + Vector2(7, -7), Color.ORANGE_RED, 2.0)
		draw_string(font, data.wreck + Vector2(-40, 24), "wrecked station", HORIZONTAL_ALIGNMENT_LEFT, -1, 13)
	var stacked := {}
	for p in here:
		draw_circle(data.spots[p], 15.0, Color.GOLD if p == at else (Color.DEEP_SKY_BLUE if p == chosen else Color.GRAY))
		draw_string(font, data.spots[p] + Vector2(-36, 34), data.ports[p].name, HORIZONTAL_ALIGNMENT_LEFT, -1, 15)
	for mark in marks():
		var row: int = stacked.get(mark.port, 0)
		stacked[mark.port] = row + 1
		var spot: Vector2 = data.spots[mark.port] + Vector2(22, -12 + row * 16)
		draw_circle(spot, 5.0, mark.colour)
		draw_string(font, spot + Vector2(9, 5), mark.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, mark.colour)
	var ship := ship_at()
	draw_colored_polygon(PackedVector2Array([ship + Vector2(0, -11), ship + Vector2(9, 8), ship + Vector2(-9, 8)]), Color.WHITE)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for p in data.systems[system()].ports:
			if event.position.distance_to(data.spots[p]) <= 20.0:
				picked.emit(p)
		for stub in stubs():
			if event.position.distance_to(stub.at) <= 20.0:
				picked.emit(stub.far)
