# Rewrites the kept save and case in tests/fixtures. Run only when a change to them is intended.
extends "res://tests/run.gd"


func _init() -> void:
	data.load_from("res://data")
	data.matters.daily_percent = 0       # as the tests run
	data.rules.start_adrift = false      # as the tests run
	var game = Game.new(data)
	game.new_game(2026)
	play(game, 2026, 0, 12)
	FileAccess.open("res://tests/fixtures/save-v36.json", FileAccess.WRITE).store_string(Save.to_text(game))
	FileAccess.open("res://tests/fixtures/case-2026.json", FileAccess.WRITE).store_string(
		JSON.stringify(case_summary(load("res://core/spy_case.gd").generate(data, 2026)), "\t", true) + "\n")
	quit()
