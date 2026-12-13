# Saving and loading. The text is canonical: the same state gives the same bytes.
extends RefCounted

const Game = preload("game.gd")
const Num = preload("num.gd")

const VERSION := 1


static func to_text(game) -> String:
	var state := {
		"version": VERSION,
		"seed": game.game_seed,
		"watch": game.watch,
		"port": game.port,
		"cash": game.cash,
		"rng": game.rng.states,
		"history": game.history,
	}
	return JSON.stringify(state, "\t", true, true) + "\n"


# Returns {"game": Game or null, "error": String}.
static func from_text(text: String, data) -> Dictionary:
	var json := JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		return _refuse("the save file is damaged")
	var state: Dictionary = Num.whole(json.data)
	if state.get("version") != VERSION:
		return _refuse("this save is version %s; this game reads version %d" % [state.get("version"), VERSION])
	for key in ["seed", "watch", "cash"]:
		if not state.get(key) is int:
			return _refuse("the save file is damaged: " + key)
	if not data.ports.has(state.get("port")):
		return _refuse("the save file is damaged: port")
	if not state.get("history") is Array or not state.get("rng") is Dictionary:
		return _refuse("the save file is damaged")
	var game = Game.new(data)
	game.new_game(state.seed)
	for stream in game.rng.STREAMS:
		if not state.rng.get(stream) is int:
			return _refuse("the save file is damaged: random stream " + stream)
		game.rng.states[stream] = state.rng[stream]
	game.watch = state.watch
	game.cash = state.cash
	game.port = state.port
	game.history = state.history
	return {"game": game, "error": ""}


# Writes to a temporary file first, so a crash cannot leave half a save.
static func write(game, path: String) -> String:
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return "cannot write " + temp
	file.store_string(to_text(game))
	var failed := file.get_error() != OK
	file.close()
	if failed or DirAccess.rename_absolute(temp, path) != OK:
		return "cannot write " + path
	return ""


static func read(path: String, data) -> Dictionary:
	if not FileAccess.file_exists(path):
		return _refuse("no save at " + path)
	return from_text(FileAccess.get_file_as_string(path), data)


static func _refuse(why: String) -> Dictionary:
	return {"game": null, "error": why}
