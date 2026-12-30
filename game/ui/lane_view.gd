# The chart of the lanes: every system, how they join, and where the Captain has business. Clicking one opens it.
extends Control

signal picked(system: String)

const MapView = preload("res://ui/map_view.gd")
const World = preload("res://core/world.gd")

var data
var game
var picked_port := ""      # the place being looked at: its system is ringed, and the way there from the ship is lit
var back: Texture2D
var over := ""             # the system the mouse is on: a panel lists its places


func _init() -> void:
	custom_minimum_size = Vector2(620, 420)
	back = load("res://art/pic/backdrops/galaxy.webp")
	mouse_exited.connect(point_at.bind(""))


func spot(id: String) -> Vector2:
	return Vector2(data.systems[id].chart[0], data.systems[id].chart[1])


func own_system() -> String:
	return data.system_of(game.voyage.from if game.voyage.has("from") and data.ports.has(game.voyage.from) else game.port)


# Each lane once: {a, b, days, shut}; shut if a blockade is across it, one way or both.
func lanes() -> Array:
	var out: Array = []
	var seen := {}
	for p in data.ports:
		for lane in data.lanes_from(p):
			var pair: Array = [data.system_of(p), data.system_of(lane.far)]
			pair.sort()
			if not seen.has(str(pair)):
				seen[str(pair)] = true
				out.append({"a": pair[0], "b": pair[1], "days": lane.days, "shut": World.picketed(game, p, lane.far) or World.picketed(game, lane.far, p)})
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
		draw_dashed_line(spot(lane.a), spot(lane.b), MapView.SHUT if lane.shut else Color(0.55, 0.45, 0.8), 3.0 if lane.shut else 2.0, 6.0)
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
		if World.held(game, id):
			draw_arc(at, 20.0, 0.0, TAU, 32, MapView.SHUT, 2.5)
			draw_string(font, at + Vector2(-60, 55 if picked_port != "" and data.system_of(picked_port) == id else 41), "blockade", HORIZONTAL_ALIGNMENT_CENTER, 120, 13, MapView.SHUT)
		var row := 0
		for m in wanted.get(id, []).slice(0, 4):
			var mark: Vector2 = at + Vector2(15, -10 + row * 14)
			draw_circle(mark, 4.0, m.colour)
			draw_string(font, mark + Vector2(7, 4), m.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, m.colour)
			row += 1
	var ship := ship_at()
	MapView.arrowhead(self, ship[0], ship[1])
	draw_string(font, ship[0] + Vector2(-94, 2), "your ship", HORIZONTAL_ALIGNMENT_RIGHT, 80, 12)
	if over != "":
		_panel(over)


# The places of a system, each [name, note, colour]: where the ship is, the place picked, and what the Captain wants there.
func places_in(id: String) -> Array:
	var out: Array = []
	var marks: Array = MapView.wanted(game)
	var on_offer: Dictionary = MapView.offers(game)
	for p in data.systems[id].ports:
		var notes: Array = []
		var colour := Color(0.85, 0.9, 1.0)
		if on_offer.has(p):
			notes.append(MapView.counted_from(game, on_offer[p]))
			colour = MapView.OFFER
		for m in marks.filter(func(x): return x.port == p):
			if not m.text in notes:
				notes.append(m.text)
			colour = m.colour
		if p == picked_port:
			colour = Color.DEEP_SKY_BLUE
		if p == game.port and game.voyage.is_empty():
			notes.push_front("your ship")
			colour = Color.GOLD
		out.append([data.ports[p].name, ", ".join(notes), colour])
	return out


func point_at(id: String) -> void:
	if id != over:
		over = id
		queue_redraw()


func system_at(at: Vector2) -> String:
	for id in data.systems:
		if at.distance_to(spot(id)) <= 22.0:
			return id
	return ""


# The panel's box: beside its system, and always whole on the chart.
func panel_box(id: String) -> Rect2:
	var font := ThemeDB.fallback_font
	var wide: float = font.get_string_size(data.systems[id].name, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	for row in places_in(id):
		wide = maxf(wide, font.get_string_size(row[0] + ("" if row[1] == "" else "  " + row[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x)
	var box := Vector2(wide + 20.0, 30.0 + 16.0 * data.systems[id].ports.size())
	var at: Vector2 = spot(id) + Vector2(20, -box.y / 2.0)
	if at.x + box.x > size.x - 4.0:
		at.x = spot(id).x - 20.0 - box.x
	return Rect2(Vector2(maxf(4.0, at.x), clampf(at.y, 4.0, maxf(4.0, size.y - box.y - 4.0))), box)


func _panel(id: String) -> void:
	var font := ThemeDB.fallback_font
	var box := panel_box(id)
	draw_rect(box, Color(0.03, 0.09, 0.15, 0.95))
	draw_rect(box, Color(0.45, 0.85, 1.0, 0.8), false, 1.0)
	draw_string(font, box.position + Vector2(10, 18), data.systems[id].name, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.45, 0.85, 1.0))
	var y := 36.0
	for row in places_in(id):
		draw_string(font, box.position + Vector2(10, y), row[0] + ("" if row[1] == "" else "  " + row[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, row[2])
		y += 16.0


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		point_at(system_at(event.position))
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var id := system_at(event.position)
		if id != "":
			picked.emit(id)
