# Replays a game from a fault report or a save: a new game from the seed and settings, every recorded action given in order.
#   godot --headless --path game -s tests/replay.gd -- file=<report or save> [verbose=1] [stop=N]
# Says whether each action was accepted, whether the replayed game ends up the same as the saved one (and the first thing
# that differs if not), and what the game offers at the end. A game that began from a test save or had its settings changed
# part way cannot replay exactly: the tool says so rather than guessing. (docs/plan-g58-report-and-journey.md)
extends SceneTree

const GameData = preload("res://core/game_data.gd")
const Game = preload("res://core/game.gd")
const Save = preload("res://core/save.gd")
const Report = preload("res://core/report.gd")


func _init() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	if not args.has("file"):
		print("usage: -s tests/replay.gd -- file=<report or save> [verbose=1] [stop=N]")
		quit(2)
		return
	var data = GameData.new()
	data.load_from("res://data")
	var text := FileAccess.get_file_as_string(args.file)
	if text == "":
		print("REPLAY cannot read ", args.file)
		quit(2)
		return
	if text.begins_with("TEST DEPTH FAULT REPORT"):
		for line in text.split("\n").slice(0, 3):
			if line.begins_with("version:"):
				print("REPLAY report ", line)
		text = Report.save_of(text)
	var back: Dictionary = Save.from_text(text, data)
	if back.game == null:
		print("REPLAY the save does not load: ", back.error)
		quit(1)
		return
	var saved = back.game
	var made := Game.new(data)
	if saved.matters.has("part2"):         # it began at Part 2
		made = load("res://core/part_two.gd").build(data, saved.game_seed, saved.difficulty)
	else:
		made.new_game(saved.game_seed, saved.difficulty)
	var steps: int = saved.history.size()
	if args.has("stop"):
		steps = mini(steps, int(args.stop))
	print("REPLAY seed %d, %d actions recorded, replaying %d" % [saved.game_seed, saved.history.size(), steps])
	var refused := 0
	for i in steps:
		var action: Dictionary = saved.history[i]
		var why: String = made.apply(action.duplicate(true))
		if args.has("verbose") or why != "":
			print("REPLAY %3d day %2d %s%s" % [i + 1, made.day(), JSON.stringify(action), ("  REFUSED: " + why) if why != "" else ""])
		if why != "":
			refused += 1
	if steps < saved.history.size():
		print("REPLAY stopped early at action %d of %d" % [steps, saved.history.size()])
	else:
		print("REPLAY actions refused: %d" % refused)
		if refused == steps and steps > 0:
			print("REPLAY every action was refused: this game most likely began from a test save, not a new game, so it cannot be replayed from the start")
		var a: Dictionary = JSON.parse_string(Save.to_text(made))
		var b: Dictionary = JSON.parse_string(Save.to_text(saved))
		var differ: Array = []
		for key in b:
			if JSON.stringify(a.get(key), "", true, true) != JSON.stringify(b[key], "", true, true):
				differ.append(key)
		if differ.is_empty():
			print("REPLAY the replayed game is exactly the saved game")
		else:
			print("REPLAY the replay differs from the save in: ", ", ".join(differ), "  (a game begun from a test save, or with settings changed part way, cannot replay exactly)")
			for key in differ.slice(0, 6):
				print("REPLAY   %s: replay %s | save %s" % [key, JSON.stringify(a.get(key)).substr(0, 160), JSON.stringify(b[key]).substr(0, 160)])
	var offered: Array = made.legal_actions().map(func(x): return x.type)
	var kinds := {}
	for k in offered:
		kinds[k] = int(kinds.get(k, 0)) + 1
	print("REPLAY at the end: day %d, port %s, voyage %s, offers %s" % [made.day(), made.port, JSON.stringify(made.voyage), JSON.stringify(kinds)])
	quit(0)
