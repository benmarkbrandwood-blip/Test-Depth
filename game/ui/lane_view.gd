# The chart of the lanes: every system, how they join, and where the Captain has business. Clicking one opens it.
extends Control

signal picked(system: String)

const MapView = preload("res://ui/map_view.gd")

var data
var game
var picked_port := ""      # the place being looked at: its system is ringed, and the way there from the ship is lit
var back: Texture2D


func _init() -> void:
	custom_minimum_size = Vector2(620, 420)
	back = load("res://art/pic/backdrops/galaxy.webp")


func spot(id: String) -> Vector2:
	return Vector2(data.systems[id].chart[0], data.systems[id].chart[1])


func own_system() -> String:
	return data.system_of(game.voyage.from if game.voyage.has("from") and data.ports.has(game.voyage.from) else game.port)


# Each lane once: {a, b, days}.
func lanes() -> Array:
	var out: Array = []
	var seen := {}
	for p in data.ports:
		for lane in data.lanes_from(p):
			var pair: Array = [data.system_of(p), data.system_of(lane.far)]
			pair.sort()
			if not seen.has(str(pair)):
				seen[str(pair)] = true
				out.append({"a": pair[0], "b": pair[1], "days": lane.days})
	return out


# system -> [text, colour] for what is wanted there.
func business() -> Dictionary:
	var out := {}
	for m in MapView.wanted(game):
		var id: String = data.system_of(m.port)
		if not out.has(id):
			out[id] = []
		out[id].append(m)
	var on_offer: Dictionary = MapView.offers(game)
	var sums := {}
	for p in on_offer:
		sums[data.system_of(p)] = sums.get(data.system_of(p), 0) + on_offer[p]
	for id in sums:              # first, so that a system with much business still shows it
		out[id] = [{"text": MapView.counted_from(game, sums[id]), "colour": MapView.OFFER}] + out.get(id, [])
	return out


# The systems the ship would pass through to the place picked, its own first. [] with none picked.
func way() -> Array:
	if picked_port == "" or not data.ports.has(picked_port):
		return []
	var goal: String = data.system_of(picked_port)
	var leg: Dictionary = MapView.lane_leg(game)
	var out: Array = [own_system()]
	if not leg.is_empty() and goal != own_system():      # under way: the lane it is on comes first
		out.append(data.system_of(leg.to))
	while out[-1] != goal:
		var next: String = MapView.next_system(data, out[-1], goal)
		if next == "":
			return []
		out.append(next)
	return out


# Where the ship is drawn, and which way it points: beside its system, or along the lane it is on.
func ship_at() -> Array:
	var leg: Dictionary = MapView.lane_leg(game)
	if leg.is_empty():
		return [spot(own_system()) + Vector2(0, -23), Vector2.DOWN]
	var a: Vector2 = spot(data.system_of(leg.from))
	var b: Vector2 = spot(data.system_of(leg.to))
	return [a.lerp(b, lerpf(0.15, 0.85, leg.share)), (b - a).normalized()]


func _draw() -> void:
	var font := ThemeDB.fallback_font
	var fit: float = maxf(size.x / back.get_width(), size.y / back.get_height())
	var crop := size / fit
	draw_texture_rect_region(back, Rect2(Vector2.ZERO, size), Rect2((back.get_size() - crop) / 2.0, crop), Color(0.6, 0.6, 0.65))
	for lane in lanes():
		draw_dashed_line(spot(lane.a), spot(lane.b), Color(0.55, 0.45, 0.8), 2.0, 6.0)
		draw_string(font, spot(lane.a).lerp(spot(lane.b), 0.5) + Vector2(4, -3), "%d d" % lane.days, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.65, 0.7, 0.8))
	var path := way()
	for i in range(1, path.size()):
		var a: Vector2 = spot(path[i - 1])
		var b: Vector2 = spot(path[i])
		draw_line(a, b, Color(1.0, 0.8, 0.35, 0.8), 3.0)
		MapView.arrowhead(self, a.lerp(b, 0.64), (b - a).normalized(), Color(1.0, 0.8, 0.35), 0.6)
	var wanted := business()
	for id in data.systems:
		var at: Vector2 = spot(id)
		draw_circle(at, 11.0, Color.GOLD if id == own_system() else Color.GRAY)
		draw_string(font, at + Vector2(-60, 27), data.systems[id].name, HORIZONTAL_ALIGNMENT_CENTER, 120, 13)
		if picked_port != "" and data.system_of(picked_port) == id:
			draw_arc(at, 16.0, 0.0, TAU, 32, Color.DEEP_SKY_BLUE, 2.5)
			draw_string(font, at + Vector2(-60, 41), data.ports[picked_port].name, HORIZONTAL_ALIGNMENT_CENTER, 120, 12, Color.DEEP_SKY_BLUE)
		var row := 0
		for m in wanted.get(id, []).slice(0, 4):
			var mark: Vector2 = at + Vector2(15, -10 + row * 14)
			draw_circle(mark, 4.0, m.colour)
			draw_string(font, mark + Vector2(7, 4), m.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, m.colour)
			row += 1
	var ship := ship_at()
	MapView.arrowhead(self, ship[0], ship[1])
	draw_string(font, ship[0] + Vector2(-94, 2), "your ship", HORIZONTAL_ALIGNMENT_RIGHT, 80, 12)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for id in data.systems:
			if event.position.distance_to(spot(id)) <= 22.0:
				picked.emit(id)
