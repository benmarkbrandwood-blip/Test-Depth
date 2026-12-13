# Rewrites tests/fixtures/save-v1.json. Run only when the save format changes on purpose.
extends "res://tests/run.gd"


func _init() -> void:
	data.load_from("res://data")
	var game = Game.new(data)
	game.new_game(2026)
	play(game, 2026, 0, 12)
	FileAccess.open("res://tests/fixtures/save-v1.json", FileAccess.WRITE).store_string(Save.to_text(game))
	quit()
