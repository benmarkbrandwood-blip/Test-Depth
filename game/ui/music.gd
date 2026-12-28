# The background music. It never changes the game: it reads what is on screen and what just happened.
# Tracks live in res://audio/music (each loops); short sounds in res://audio/sting. music.json says which tracks go with which mood.
extends Node

const DIR := "res://audio/"
const FADE := 2.5          # seconds to cross from one track to the next
const DUCK_DB := -9.0      # the bed sits lower under a short sound
const Boarding = preload("res://core/boarding.gd")
const Bar = preload("res://core/bar.gd")

# The room in the Bar tab picks the mood: the bar is the liveliest, the cafe lighter, the garden and the watch room the calmest.
const ROOMS := {"bar": "room_bar", "cafe": "room_cafe", "garden": "room_garden", "watch": "room_watch"}

# What happened -> which short sound. Several events at once play the first one listed.
const STINGS := {"chapter": "victory", "ended": "game_over", "snared": "ambush_emerge", "hunter": "alert", "deep": "alert",
	"assassin": "alert", "overdue": "alert", "looted": "discover", "handed_over": "objective_progress", "repaid": "objective_progress",
	"captured": "objective_solved", "after_right": "objective_solved", "after_over": "victory", "after_wrong": "defeat", "hired_hunter": "alert", "duel": "alert", "fight_start": "alert", "hunt": "alert", "duel_destroyed": "objective_solved", "duel_crippled": "objective_solved",
	"duel_lost": "defeat", "seized": "defeat", "forfeited": "defeat", "released": "defeat",
	"paid": "coins", "distress_real": "coins", "distress_trick": "lure", "lure_sprung": "lure", "thief": "lure", "stalk_begin": "fold", "waking": "waking"}

var on := true                      # the player's switch; kept in user://music.cfg
var volume_db := -6.0
var plan: Dictionary = {}           # mood -> [track names]
var now := ""                       # the mood playing
var _track := ""
var _a := AudioStreamPlayer.new()
var _b := AudioStreamPlayer.new()
var _sting := AudioStreamPlayer.new()
var _front: AudioStreamPlayer
var _turn := 0                      # rotates which track of a mood comes next
var _stings := 0
var _cache: Dictionary = {}
var _tweens: Dictionary = {}        # player -> the fade now running on it: only one at a time, or an old fade stops a new track


func _ready() -> void:
	for p in [_a, _b, _sting]:
		add_child(p)
	_front = _a
	_load_plan()
	_load_choice()
	if DisplayServer.get_name() == "headless":      # the tests and servers make no sound
		on = false


func _load_plan() -> void:
	var path := DIR + "music.json"
	if FileAccess.file_exists(path):
		var read = JSON.parse_string(FileAccess.get_file_as_string(path))
		if read is Dictionary:
			plan = read


func _load_choice() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://music.cfg") == OK:
		on = cfg.get_value("music", "on", true)
		volume_db = cfg.get_value("music", "volume_db", volume_db)


func set_on(value: bool) -> void:
	on = value
	var cfg := ConfigFile.new()
	cfg.set_value("music", "on", on)
	cfg.set_value("music", "volume_db", volume_db)
	cfg.save("user://music.cfg")
	if not on:
		for p in _tweens.values():
			if p.is_valid():
				p.kill()
		_a.stop()
		_b.stop()
		_sting.stop()
		now = ""
		_track = ""


# Which mood the screen calls for. Pure: it reads the game and the tab and changes nothing.
static func mood_for(ui) -> String:
	var game = ui.game
	if ui.credits or game == null or ui.intro:
		return "title"
	if not game.ending.is_empty():
		return "title"
	if ui.card:
		return "docking"
	if not game.dive.is_empty():
		return "dive"
	if not game.hunt.is_empty():
		return "stalk"
	if not game.fight.is_empty() or not game.duel.is_empty() or game.deciding.has("step"):
		return "battle"                      # the jump duel, and alongside a ship that was stopped
	if not game.voyage.is_empty() and game.voyage.get("to", "") != game.port:
		return "stalk" if Boarding.due(game, game.voyage.to) else "warp_travel"
	var broke: bool = game.faults.values().any(func(f): return f.broken)
	var trouble: bool = game.cash <= 0
	for debt in game.debts.values():
		if game.cash < debt.owed and debt.due - game.day() <= 3:
			trouble = true
	match ui.tab:
		"Map":
			return "warp_map"
		"Bar":
			return "risk" if trouble else ROOMS.get(Bar.venue(game), "jobs")
		"Market":
			return "risk" if trouble else "market"
		"Jobs":
			return "risk" if trouble else "jobs"
		"Money":
			return "risk" if trouble else "jobs"
		"Crew", "Officers' Mess":
			return "crew_bed"
		"Ship", "Ship map":
			return "damage" if broke else "bridge_idle"
		"Dock", "Shipyard":
			if trouble:
				return "risk"
			if not game.held.is_empty():
				return "tension"
			return "docking" if not game.job.is_empty() else "jobs"
		"Helm":
			return "dive"
	return "bridge_idle"


# Called after every redraw: change the track only when the mood changes.
func follow(ui) -> void:
	if not on or plan.is_empty():
		return
	var mood := mood_for(ui)
	if mood != now:
		play(mood, ui.game.game_seed if ui.game != null else 0)


func play(mood: String, salt: int = 0) -> void:
	var tracks: Array = plan.get(mood, [])
	if tracks.is_empty():
		return
	now = mood
	_turn += 1
	var pick: String = tracks[(salt + _turn) % tracks.size()]
	if pick == _track:
		return
	var stream := _stream("music/" + pick, true)
	if stream == null:
		return
	_track = pick
	var out := _front
	_front = _b if _front == _a else _a
	_front.stream = stream
	_front.volume_db = -60.0
	_front.play(randf() * maxf(0.0, stream.get_length() - 30.0))     # begin part-way in, so no scene always opens the same
	_fade(_front, volume_db, FADE)
	if out.playing:
		_fade(out, -60.0, FADE, true)


# The short sound for what has just happened.
func react(events: Array) -> void:
	if not on or plan.is_empty():
		return
	if events.any(func(e): return e.get("kind", "") == "scan_contact" and e.get("ship", "") == "distress"):
		sting("distress")
		return
	for kind in STINGS:
		if events.any(func(e): return e.get("kind", "") == kind):
			sting(STINGS[kind])
			return


func sting(name: String) -> void:
	var versions: Array = plan.get("sting_" + name, [])
	if versions.is_empty():
		return
	_stings += 1
	var stream := _stream("sting/" + versions[_stings % versions.size()], false)
	if stream == null:
		return
	_sting.stream = stream
	_sting.volume_db = volume_db + 2.0
	_sting.play()
	var bed := _front
	var tween := _new_tween(bed)
	tween.tween_property(bed, "volume_db", volume_db + DUCK_DB, 0.4)
	tween.tween_interval(maxf(0.0, stream.get_length() - 2.0))
	tween.tween_property(bed, "volume_db", volume_db, 1.5)


# A new fade on a player ends any fade it had, so an old one can never stop or mute what plays now.
func _new_tween(player: AudioStreamPlayer) -> Tween:
	if _tweens.has(player) and _tweens[player].is_valid():
		_tweens[player].kill()
	var tween := create_tween()
	_tweens[player] = tween
	return tween


func _fade(player: AudioStreamPlayer, to_db: float, seconds: float, then_stop := false) -> void:
	var tween := _new_tween(player)
	tween.tween_property(player, "volume_db", to_db, seconds)
	if then_stop:
		tween.tween_callback(player.stop)


func _stream(path: String, loops: bool) -> AudioStream:
	var file := DIR + path + ".ogg"
	if not _cache.has(file):
		_cache[file] = load(file) if ResourceLoader.exists(file) else null
	var s = _cache[file]
	if s is AudioStreamOggVorbis:
		s.loop = loops
	return s
