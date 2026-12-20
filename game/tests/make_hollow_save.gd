# Writes a game docked at Scree with the Hollow conversation ready to begin: saves/hollow-ready.json.
# Copy it over a save slot to play it. Run: godot --headless --path game -s tests/make_hollow_save.gd
extends "res://tests/run.gd"


func _init() -> void:
	data.load_from("res://data")
	var game = Game.new(data)
	game.new_game(2026)
	game.chapter = _closed()
	game.watch = 90 * game.WATCHES_PER_DAY
	game.dossier = {"brief": "", "closed": 40, "orders": 0, "held": 0, "seen": [{"leader": "vant", "way": "bar", "day": 30, "told": true}, {"leader": "vant", "way": "dispatch", "day": 31, "told": true}]}
	game.waking = {"day": 50, "stage": data.waking.stages.size(), "picked": [0, 0, 0, 0], "done": 52}
	game.passenger = {"asked": 60, "id": "vant", "assayed": 70, "fate": 1, "done": 71}
	game.extra_bay = 1
	game.cash = 6000
	game.voyage = {}
	game.port = "hollow"
	game.visit = game.new_visit()
	load("res://core/moons.gd").settle(game)
	var text: String = Save.to_text(game)
	var back: Dictionary = Save.from_text(text, data)
	if back.game == null or not back.game.legal_actions().has({"type": "visit_moon"}):
		push_error("the prepared game does not reach the cold place: %s" % back.error)
		quit(1)
		return
	FileAccess.open("res://../saves/hollow-ready.json", FileAccess.WRITE).store_string(text)
	print("written; day %d, at Scree, Hollow heard of" % game.day())
	quit()
