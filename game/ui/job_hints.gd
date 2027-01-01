# Hints on the job offers: a job whose end lies on the route the ship is sailing, or just past its end.
# A setting kept with the others in user://settings.cfg: automatic (on, but off on the hard difficulty), on, or off.
extends RefCounted

const Fuel = preload("res://core/fuel.gd")
const Places = preload("res://core/places.gd")
const Routes = preload("res://core/routes.gd")
const SETTINGS := "user://settings.cfg"
const MODES := ["auto", "on", "off"]
const PAST := 2          # days on from the route's last stop that still count as "just past"

static var mode := "auto"
static var _loaded := false


static func load_settings() -> void:
	if _loaded:
		return
	_loaded = true
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS) == OK:
		var said := String(cfg.get_value("play", "job_hints", "auto"))
		mode = said if said in MODES else "auto"


static func set_mode(value: String) -> void:
	load_settings()
	mode = value
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS)
	cfg.set_value("play", "job_hints", mode)
	cfg.save(SETTINGS)


static func next_mode() -> String:
	load_settings()
	return MODES[(MODES.find(mode) + 1) % MODES.size()]


static func enabled(game) -> bool:
	load_settings()
	return mode == "on" or (mode == "auto" and game.difficulty.get("preset", "normal") != "hard")


static func label() -> String:
	load_settings()
	return {"auto": "automatic (on, off on the hard setting)", "on": "on", "off": "off"}[mode]


# "" or the words to add to a job: `route` is the stops still to sail after this one.
static func hint(game, route: Array, to_port: String) -> String:
	if route.is_empty() or not enabled(game):
		return ""
	var data = game.data
	var name: String = data.ports[to_port].name
	if to_port in route:
		return "Already on your route: %s is a stop." % name if to_port != route.back() else "Already on your route: %s is where you are going." % name
	var last: String = route.back()
	if to_port != last and game.can_sail(last, to_port) and Fuel.leg(game, last, to_port) <= PAST:
		return "Just past your route: %s is %s on from %s." % [name, "1 day" if Fuel.leg(game, last, to_port) == 1 else "%d days" % Fuel.leg(game, last, to_port), data.ports[last].name]
	return ""


# "In your direction": the job's end is where a job in hand or a task of the story goes, or a stop on the way there. `targets` are
# {port, label, path} for each such place (the screens gather them, with the way there from here). Off with the other hints (the hard setting, or the switch).
static func direction(game, to_port: String, targets: Array) -> String:
	if not enabled(game):
		return ""
	var data = game.data
	var name: String = data.ports[to_port].name
	for t in targets:
		if t.port == to_port:
			return "In your direction: at %s, %s." % [name, t.label]
	var ahead: Array = targets.filter(func(t): return to_port in t.path.slice(0, -1))
	if ahead.is_empty():
		return _through(game, to_port, targets)
	var names: Array = []
	for t in ahead:
		if not data.ports[t.port].name in names:
			names.append(data.ports[t.port].name)
	return "In your direction: %s is on the way to %s." % [name, Places.listed(names)]


# The other way about: the job goes further, and the way there passes a place the Captain has business at.
static func _through(game, to_port: String, targets: Array) -> String:
	if targets.is_empty():
		return ""
	var path: Array = targets[0].ways.get(to_port, []) if targets[0].has("ways") else Routes.plan(game, to_port)
	for stop in path.slice(0, -1):
		for t in targets:
			if t.port == stop:
				return "In your direction: the way to %s goes through %s, where %s." % [game.data.ports[to_port].name, game.data.ports[stop].name, t.label]
	return ""


# Bar work. One place to go: its own hint. Several (somebody in hiding, a ship to follow): only that it might be on the way, so that the
# places aren't given away. [] if none of them is.
const MIGHT := "Might be on the way to your location."


static func any_of(game, places: Array, route: Array, targets: Array) -> Array:
	for p in places:
		var line: String = hint(game, route, p)
		if line == "":
			line = direction(game, p, targets)
		if line != "":
			return [line if places.size() == 1 else MIGHT]
	return []
