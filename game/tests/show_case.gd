# Prints one case, spy included. SPOILS that game number.
# godot --headless --path game -s tests/show_case.gd -- <number>
extends SceneTree


func _init() -> void:
	var data = load("res://core/game_data.gd").new()
	data.load_from("res://data")
	var args := OS.get_cmdline_user_args()
	var made = load("res://core/spy_case.gd").generate(data, int(args[0]) if args else 1)
	print("spy: ", made.spy, " (left %s)" % made.used_item)
	for i in made.incidents.size():
		var e: Dictionary = made.incidents[i]
		var w: int = e.watch
		print("\nincident %d, day %d watch %d, %s: %s (told by %s)" % [i + 1, 1 + w / 4, w % 4 + 1, e.room, e.report, e.reporter])
		for p in made.crew:
			print("  %-7s was in %-8s says %-8s saw %s %s" % [p, made.schedule[p][w], made.ask_where(p, w, 30),
				made.ask_saw(p, w, 30).seen, made.ask_saw(p, w, 30).heard])
	quit()
