# Short silent film clips over the game's pictures (plan: docs/plan-g43-cutscenes.md section 6).
# A picture that has a clip in data/videos.json plays it once, over the still, when the picture is on screen:
#  - one clip at a time (the next waits until the one playing has ended);
#  - a picture that has to be scrolled to plays only when it has been scrolled into view;
#  - scrolling away and back plays it again only if the setting "replay" is on (default off);
#  - a click skips it; several clips for one picture are shown in turn.
# The setting Videos is Always, First time only, or Off, kept in user://settings.cfg. Tests run headless and never play.
extends RefCounted

const SETTINGS := "user://settings.cfg"
const FOLDER := "res://art/video/"
const MODES := ["always", "first", "off"]

static var mode := "always"
static var replay := false
static var seen: Dictionary = {}       # clips the player has watched (for First time only)
static var _map: Dictionary = {}
static var _loaded := false
static var _last: Dictionary = {}      # picture name -> index of the clip shown last
static var current: Node = null        # the clip playing now


static func load_all() -> void:
	if _loaded:
		return
	_loaded = true
	if FileAccess.file_exists("res://data/videos.json"):
		var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/videos.json"))
		if data is Dictionary:
			_map = data.get("clips", {})
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS) == OK:
		mode = str(cfg.get_value("videos", "mode", "always"))
		if not mode in MODES:
			mode = "always"
		replay = bool(cfg.get_value("videos", "replay", false))
		seen = cfg.get_value("videos", "seen", {})
		_last = cfg.get_value("videos", "last", {})        # so that a rare picture shows its next clip the next time, even in another sitting


static func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS)
	cfg.set_value("videos", "mode", mode)
	cfg.set_value("videos", "replay", replay)
	cfg.set_value("videos", "seen", seen)
	cfg.set_value("videos", "last", _last)
	cfg.save(SETTINGS)


static func set_mode(value: String) -> void:
	load_all()
	mode = value if value in MODES else "always"
	save_settings()


static func set_replay(value: bool) -> void:
	load_all()
	replay = value
	save_settings()


# Which clip of a picture to play next, or "" for none. Pure: the tests call it with their own values.
static func choose(clips: Array, last_index: int, played: Dictionary, how: String) -> String:
	if how == "off" or clips.is_empty():
		return ""
	var start := (last_index + 1) % clips.size()
	for step in clips.size():
		var name: String = clips[(start + step) % clips.size()]
		if how == "always" or not played.has(name):
			return name
	return ""


static func clips_for(art_name: String) -> Array:
	load_all()
	var found: Array = []
	for name in _map.get(art_name, []):
		if Array(name.split("+")).all(func(part): return ResourceLoader.exists(FOLDER + part + ".ogv")):       # "a+b": a, then b
			found.append(name)
	return found


# Put a clip over a picture, if it has one and the player wants it.
static func attach(view: Control, art_name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var list := clips_for(art_name)
	if mode == "off" or list.is_empty():
		return
	var pick := choose(list, int(_last.get(art_name, -1)), seen, mode)
	if pick == "":
		return
	_last[art_name] = list.find(pick)
	var player: Node = load("res://ui/clip_player.gd").new()    # loaded here, not preloaded: the player uses this file
	player.clip = pick
	view.add_child(player)
