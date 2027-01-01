# The six ports, the ship on its way, and dots for the job and the debts. Clicking a port picks it.
extends Control

signal picked(port: String)

const Rigs = preload("res://core/rigs.gd")
const Blood = preload("res://core/blood.gd")
const Jobs = preload("res://core/jobs.gd")
const Dossier = preload("res://core/dossier.gd")
const Bounty = preload("res://core/bounty.gd")
const Tracking = preload("res://core/tracking.gd")
const Moons = preload("res://core/moons.gd")
const After = preload("res://core/after.gd")
const Orders = preload("res://core/orders.gd")
const Chord = preload("res://core/chord.gd")
const World = preload("res://core/world.gd")

const JOB := Color(1.0, 0.6, 0.15)
const DEBT := Color(0.95, 0.3, 0.3)
const SHUT := Color(1.0, 0.4, 0.35)     # a blockaded lane or system
const WORK := Color(0.45, 0.9, 0.55)
const MOON := Color(0.6, 0.75, 1.0)
const OFFER := Color(1.0, 0.95, 0.6)  # where the jobs on offer here go
const REACH := 90.0                   # how far off a lane's stub sits from its head
const FAN := 40.0                     # the least angle, in degrees, between two lanes from one head

var data
var game
var at := ""
var chosen := ""
var shown := ""          # another system to look at; "" for the ship's own
var back: Texture2D     # the galaxy behind the map; kept here or it would show white


func _init() -> void:
	custom_minimum_size = Vector2(620, 420)
	back = load("res://art/pic/backdrops/galaxy.webp")


# What to flag: {port, text, colour}. Every place the Captain has business: the job, the bar work in hand, the debts.
static func wanted(game) -> Array:
	var data = game.data
	var out: Array = []
	for job in Jobs.held(game):
		var near: String = Rigs.source(game, data.jobs[job.id])
		if near != "":
			out.append({"port": near, "text": data.rigs.kinds[data.jobs[job.id].fetch.kind].tag, "colour": WORK})
		out.append({"port": data.jobs[job.id].to_port, "text": "job %dd" % (Jobs.last_day(game, job) - game.day()), "colour": JOB})
	if not game.warrant.is_empty():
		var w: Dictionary = Bounty.entry(game, game.warrant.id)
		for i in ([game.warrant.seen_a] if game.warrant.seen_a == game.warrant.seen_b else [game.warrant.seen_a, game.warrant.seen_b]):
			out.append({"port": w.hides[i], "text": "seen?", "colour": WORK})
	if not game.prisoner.is_empty():
		out.append({"port": Bounty.entry(game, game.prisoner.id).from, "text": "hand in", "colour": WORK})
	if not game.trace.is_empty():
		var t: Dictionary = Tracking.entry(game, game.trace.id)
		if game.trace.heard == 1:
			out.append({"port": t.from, "text": "report", "colour": WORK})
		else:
			for p in (t.stops if game.trace.seen < 0 else [t.stops[game.trace.seen]]):
				out.append({"port": p, "text": "ship?", "colour": WORK})
	for p in After.places(game):
		out.append({"port": p.port, "text": "look into", "colour": WORK})
	if not Orders.held(game).is_empty():
		for p in Orders.held(game).between:
			out.append({"port": p, "text": "prize order", "colour": WORK})
	for id in data.dossier.leaders:
		if Dossier.to_watch(game, id):
			out.append({"port": data.dossier.leaders[id].port, "text": "watch", "colour": WORK})
	if game.passenger.has("asked") and not game.passenger.has("id"):
		for id in data.dossier.leaders:
			if Dossier.holds(game, id):
				out.append({"port": data.dossier.leaders[id].port, "text": "take", "colour": WORK})
	for id in game.moons.get("heard", []):     # the Moons, once heard of; the first is not yet named
		if not Moons.met(game, id):
			out.append({"port": data.moons.moons[id].place, "text": "the cold place" if id == "hollow" else data.moons.moons[id].name.to_lower(), "colour": MOON})
	if Blood.sampling(game):
		for p in Blood.animals_left(game):
			out.append({"port": p, "text": "animal", "colour": MOON})
	if Blood.inviting(game):
		out.append({"port": data.moons.samples.guest.at, "text": "inspector", "colour": MOON})
	for p in load("res://core/hack.gd").unread(game):
		out.append({"port": p, "text": "archive", "colour": MOON})
	if Chord.begun(game) and not Chord.freed(game):
		for p in Chord.left(game):
			out.append({"port": p, "text": "release", "colour": MOON})
	for who in game.debts:
		var left: int = game.debts[who].due - game.day()
		for port in data.rules.repay_at.get(who, []):
			out.append({"port": port, "text": "%s %dd" % [who.capitalize(), left], "colour": DEBT})
	return out


# The first system on the shortest run of lanes from one system to another; "" if there is none.
static func next_system(data, from: String, to: String) -> String:
	var via := {from: ""}
	var open: Array = [from]
	while not open.is_empty():
		var at: String = open.pop_front()
		for p in data.systems[at].ports:
			for lane in data.lanes_from(p):
				var next: String = data.system_of(lane.far)
				if not via.has(next):
					via[next] = next if at == from else via[at]
					open.append(next)
	return via.get(to, "")


# How many of the jobs on offer where the ship is docked go to each place: {port: count}.
static func offers(game) -> Dictionary:
	var out := {}
	if game.at != "" or not game.voyage.is_empty():
		return out
	for o in Jobs.candidates(game):
		out[o.to_port] = out.get(o.to_port, 0) + 1
	return out


static func counted(n: int) -> String:
	return "1 job" if n == 1 else "%d jobs" % n


# On a map the jobs stand beside the place they go to, so they say where they start.
static func counted_from(game, n: int) -> String:
	return "%s from %s" % [counted(n), game.data.ports[game.port].name]


# The leg in hand, if it crosses from one system to another: {from, to, share of the way gone}. {} otherwise.
static func lane_leg(game) -> Dictionary:
	var v: Dictionary = game.voyage
	if v.is_empty() or not game.data.ports.has(v.get("from", "")) or v.to == game.port or game.data.system_of(v.from) == game.data.system_of(v.to):
		return {}
	return {"from": v.from, "to": v.to, "share": clampf(float(game.watch - v.left) / float(v.arrive - v.left), 0.0, 1.0)}


# The ship: a white arrowhead, pointing the way it is going.
static func arrowhead(on: CanvasItem, at: Vector2, way := Vector2.UP, colour := Color.WHITE, big := 1.0) -> void:
	var side := way.orthogonal() * 8.0 * big
	on.draw_colored_polygon(PackedVector2Array([at + way * 11.0 * big, at - way * 8.0 * big + side, at - way * 8.0 * big - side]), colour)


func marks() -> Array:
	var mine := system()
	var out: Array = []
	var on_offer := offers(game)
	var beyond := {}
	for p in on_offer:
		if data.system_of(p) == mine:
			out.append({"port": p, "text": counted_from(game, on_offer[p]), "colour": OFFER})
		elif mine == own_system() and game.lanes_open():
			var way: String = next_system(data, mine, data.system_of(p))
			for head in data.systems[mine].ports.filter(func(q): return data.lanes_from(q).any(func(l): return data.system_of(l.far) == way)).slice(0, 1):
				beyond[head] = beyond.get(head, 0) + on_offer[p]
	for head in beyond:
		out.append({"port": head, "text": counted_from(game, beyond[head]) + ", over the lane", "colour": OFFER})
	for m in wanted(game):
		if data.system_of(m.port) != mine:       # elsewhere: flag the lane head that leads that way
			var step: String = next_system(data, mine, data.system_of(m.port))
			var heads: Array = data.systems[mine].ports.filter(func(p): return data.lanes_from(p).any(func(l): return data.system_of(l.far) == step))
			if heads.is_empty():
				continue
			m = m.duplicate()
			m.port = heads[0]
			m.text += " over the lane"
		out.append(m)
	var merged: Array = []           # the same thing twice at one place is told once, with how many
	for m in out:
		var same: Array = merged.filter(func(x): return x.port == m.port and x.text == m.text)
		if same.is_empty():
			merged.append(m.merged({"times": 1}))
		else:
			same[0].times += 1
	for m in merged:
		if m.times > 1:
			m.text += " (%d)" % m.times
	return merged


# Marks stand to the right of a place, unless a lane runs off that way and none to the left.
func marks_left(port: String) -> bool:
	var ways: Array = stubs().filter(func(s): return s.head == port).map(func(s): return (s.at - data.spots[port]).normalized().x)
	return ways.any(func(x): return x > 0.9) and not ways.any(func(x): return x < -0.7) and data.spots[port].x > 170.0


# The system the ship is in, or left from if it is on a lane.
func own_system() -> String:
	var voyage: Dictionary = game.voyage
	if not voyage.is_empty() and voyage.has("from") and voyage.from != "wreck" and data.ports.has(voyage.from):
		return data.system_of(voyage.from)
	return data.system_of(game.port)


# Which system's map is up.
func system() -> String:
	return shown if shown != "" else own_system()


# Where the stub of the lane from a head to a far place ends. It points the way that system lies on the lane chart,
# and two lanes from one head are spread apart.
func stub_at(head: String, far: String) -> Vector2:
	var here: Vector2 = _charted(data.system_of(head))
	var bearings: Array = data.lanes_from(head).map(func(l): return [rad_to_deg((_charted(data.system_of(l.far)) - here).angle()), l.far])
	bearings.sort()
	for n in 40:
		for i in range(1, bearings.size()):
			var gap: float = bearings[i][0] - bearings[i - 1][0]
			if gap < FAN:
				bearings[i - 1][0] -= (FAN - gap) / 2.0
				bearings[i][0] += (FAN - gap) / 2.0
	for pair in bearings:
		if pair[1] == far:
			var spot: Vector2 = data.spots[head] + Vector2.from_angle(deg_to_rad(pair[0])) * REACH
			return Vector2(clampf(spot.x, 30.0, 590.0), clampf(spot.y, 30.0, 390.0))
	return data.spots[head]


func _charted(id: String) -> Vector2:
	return Vector2(data.systems[id].chart[0], data.systems[id].chart[1])


# The places of this system, and for each lane from a head a stub off the edge: {head, far, days} at the stub's end.
func stubs() -> Array:
	var out: Array = []
	if not game.lanes_open():       # the lanes are not shown until the spy is off the ship
		return out
	for p in data.systems[system()].ports:
		for lane in data.lanes_from(p):
			out.append({"head": p, "far": lane.far, "days": lane.days, "at": stub_at(p, lane.far)})
	return out


# On another system's map, the lane that leads to the ship: {at, way, text}. {} if there is none, or the lanes are not shown.
func ship_beyond() -> Dictionary:
	if system() == own_system():
		return {}
	var leg := lane_leg(game)
	for stub in stubs():
		if not leg.is_empty() and stub.head == leg.to and stub.far == leg.from:       # coming in along it now
			var goal: Vector2 = data.spots[stub.head]
			return {"at": stub.at.lerp(goal, leg.share * 0.75), "way": (goal - stub.at).normalized(), "text": "your ship"}
	var step: String = next_system(data, system(), own_system())
	for stub in stubs():
		if data.system_of(stub.far) == step:
			return {"at": stub.at, "way": (stub.at - data.spots[stub.head]).normalized(), "stub": stub.far}
	return {}


# Which way it is heading, for the arrowhead; up when it is docked.
func ship_way() -> Vector2:
	var voyage: Dictionary = game.voyage
	if voyage.is_empty() or not voyage.has("from") or (voyage.to == game.port and voyage.from != "wreck"):
		return Vector2.UP
	var start: Vector2 = data.wreck if voyage.from == "wreck" else data.spots[voyage.from]
	var goal: Vector2 = data.spots[voyage.to] if data.system_of(voyage.to) == system() else stub_at(voyage.from, voyage.to)
	return (goal - start).normalized() if goal != start else Vector2.UP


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
		if p != at and at in here and data.linked(at, p):
			draw_line(data.spots[at], data.spots[p], Color(0.3, 0.35, 0.45), 1.5)
			draw_string(font, data.spots[at].lerp(data.spots[p], 0.62) + Vector2(4, -4), "%d d" % (load("res://core/fuel.gd").leg(game, at, p) if game != null else data.days_between(at, p)),
				HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.65, 0.7, 0.8))
	var beyond := ship_beyond()
	for stub in stubs():      # a lane: a line off the edge of the map to the far end
		var back_way: bool = beyond.get("stub", "") == stub.far
		var tint := Color.WHITE if back_way else Color(0.62, 0.53, 0.88)
		var shut: bool = World.picketed(game, stub.head, stub.far) or World.picketed(game, stub.far, stub.head)
		if shut:
			tint = SHUT
		draw_dashed_line(data.spots[stub.head], stub.at, tint, 2.0, 6.0)
		if not back_way:                  # the arrowhead goes there
			draw_circle(stub.at, 8.0, Color.DEEP_SKY_BLUE if stub.far == chosen else tint)
		var above: bool = stub.at.y < data.spots[stub.head].y      # the words go on the far side of the dot from the head
		var at: Vector2 = Vector2(clampf(stub.at.x - 75.0, 4.0, 466.0), clampf(stub.at.y + (-28.0 if above else 24.0), 14.0, 396.0))
		draw_string(font, at, ("to your ship: %s" if back_way else "lane to %s") % data.systems[data.system_of(stub.far)].name, HORIZONTAL_ALIGNMENT_CENTER, 150, 11, tint)
		draw_string(font, at + Vector2(0, 14), ("%s, %d d" % [data.ports[stub.far].name, stub.days]) + (": blockade" if shut else ""), HORIZONTAL_ALIGNMENT_CENTER, 150, 11, tint)
	for pair in data.rules.sun_routes:     # between the two places, a sun the way passes
		if not (pair[0] in here and pair[1] in here):
			continue
		var mid: Vector2 = data.spots[pair[0]].lerp(data.spots[pair[1]], 0.45)
		draw_circle(mid, 9.0, Color(1.0, 0.82, 0.25, 0.35))
		draw_circle(mid, 4.0, Color(1.0, 0.9, 0.4))
	if game.voyage.get("from", "") == "wreck" and system() == own_system():
		draw_line(data.wreck + Vector2(-7, -7), data.wreck + Vector2(7, 7), Color.ORANGE_RED, 2.0)
		draw_line(data.wreck + Vector2(-7, 7), data.wreck + Vector2(7, -7), Color.ORANGE_RED, 2.0)
		draw_string(font, data.wreck + Vector2(-40, 24), "wrecked station", HORIZONTAL_ALIGNMENT_LEFT, -1, 13)
	var stacked := {}
	for p in here:
		draw_circle(data.spots[p], 15.0, Color.GOLD if p == at else (Color.DEEP_SKY_BLUE if p == chosen else Color.GRAY))
		draw_string(font, data.spots[p] + Vector2(-70, 33), data.ports[p].name, HORIZONTAL_ALIGNMENT_CENTER, 140, 15)
	for mark in marks():
		var row: int = stacked.get(mark.port, 0)
		stacked[mark.port] = row + 1
		var spot: Vector2 = data.spots[mark.port] + Vector2(22, -12 + row * 16)
		if marks_left(mark.port):
			spot = data.spots[mark.port] + Vector2(-22, -12 + row * 16)
			draw_circle(spot, 5.0, mark.colour)
			draw_string(font, spot + Vector2(-209, 5), mark.text, HORIZONTAL_ALIGNMENT_RIGHT, 200, 12, mark.colour)
			continue
		draw_circle(spot, 5.0, mark.colour)
		draw_string(font, spot + Vector2(9, 5), mark.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, mark.colour)
	if system() != own_system():
		if not beyond.is_empty():
			arrowhead(self, beyond.at, beyond.way)
			if beyond.has("text"):
				draw_string(font, beyond.at + Vector2(12, 4), beyond.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
		return
	arrowhead(self, ship_at(), ship_way())


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		for p in data.systems[system()].ports:
			if event.position.distance_to(data.spots[p]) <= 20.0:
				picked.emit(p)
		for stub in stubs():
			if event.position.distance_to(stub.at) <= 20.0:
				picked.emit(stub.far)
