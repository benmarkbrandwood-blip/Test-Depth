# Writes a game for trying the mood work: docked at the Kilnholm yard, day 40, 16,000 cr (a rich ship), the recycler broken,
# the lanes open, and no job in hand. Saves to saves/mood-test.json. Run: godot --headless --path game -s tests/make_mood_save.gd
extends "res://tests/run.gd"


func _init() -> void:
	data.load_from("res://data")
	var game = Game.new(data)
	game.new_game(4242)
	game.watch = 40 * game.WATCHES_PER_DAY
	game.cash = 16000
	game.voyage = {}
	game.port = "kilnholm"
	game.visit = game.new_visit()
	load("res://core/faults.gd").start(game, "recycler")
	game.events = []
	var text: String = Save.to_text(game)
	var back: Dictionary = Save.from_text(text, data)
	if back.game == null:
		push_error("the prepared game does not load: %s" % back.error)
		quit(1)
		return
	FileAccess.open("res://../saves/mood-test.json", FileAccess.WRITE).store_string(text)
	print("written; day %d at Kilnholm with %d cr" % [game.day(), game.cash])
	quit()
