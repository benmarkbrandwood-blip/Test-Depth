# Sends typed lines to the real local model. Not part of run.sh: it needs Ollama and the GPU.
#   flock -x ~/.cache/llm-gpu.lock timeout 600 godot --headless --path game -s tests/llm_live.gd
extends SceneTree

const GameData = preload("res://core/game_data.gd")
const Game = preload("res://core/game.gd")
const Reader = preload("res://llm/reader.gd")
const Model = preload("res://llm/model.gd")


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var data = GameData.new()
	data.load_from("res://data")
	data.rules.start_adrift = false      # the dive below is reached from a docked start
	var lines: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/llm_lines.json"))
	var model = Model.new()
	model.keep_alive = "20s"
	model.limit = 60.0
	root.add_child(model)
	var began := Time.get_ticks_msec()
	var first = Game.new(data)
	first.new_game(1)
	await model.ask(Reader.prompt(first, ""))
	print("first call, loading: %d ms" % (Time.get_ticks_msec() - began))
	var times: Array = []
	var right := {"ship": 0, "dive": 0}
	var wrong_offers := 0
	for kind in lines:
		var game = Game.new(data)
		game.new_game(1)
		if kind == "dive":
			game.dive_in = 1
			game.apply({"type": "travel", "to": "rafe"})
			game.apply({"type": "wait", "watches": 12})
			assert(not game.dive.is_empty(), "no dive to measure")
		for row in lines[kind]:
			began = Time.get_ticks_msec()
			var reply: Variant = await model.ask(Reader.prompt(game, row[0]))
			times.append(Time.get_ticks_msec() - began)
			var word: String = Reader.verb(game, str(reply))
			if word == row[1]:
				right[kind] += 1
			else:
				if word != "none":
					wrong_offers += 1
				print("miss: \"%s\" wanted %s, got %s" % [row[0], row[1], word])
	times.sort()
	var total: int = lines.ship.size() + lines.dive.size()
	print("right: ship %d of %d, dive %d of %d, all %d of %d" % [right.ship, lines.ship.size(), right.dive, lines.dive.size(), right.ship + right.dive, total])
	print("wrong button offered (not just 'none'): %d" % wrong_offers)
	print("ms: median %d, 95th %d, worst %d, over 1500: %d" % [times[times.size() / 2], times[times.size() * 95 / 100], times[-1], times.filter(func(t): return t > 1500).size()])
	quit()
