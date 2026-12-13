# Drives the screens headless: every action must have a chip that does exactly what apply() does.
extends SceneTree

const Save = preload("res://core/save.gd")
const Rng = preload("res://core/rng.gd")
const Investigate = preload("res://core/investigate.gd")

var checks := 0
var failures := 0
var ui


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures < 30:
			printerr("FAIL: ", what)


func chips(node: Node, out: Array) -> Array:
	if node is Button and node.has_meta("action"):
		out.append(node)
	for child in node.get_children():
		chips(child, out)
	return out


# The chip for an action, on whichever tab has it, after choosing its person, room and watch.
func find_chip(action: Dictionary) -> Button:
	for pair in [["person", "person_pick"], ["room", "room_pick"], ["watch", "watch_pick"], ["to", "port_pick"]]:
		if action.has(pair[0]):
			ui.set(pair[1], action[pair[0]])
	for name in ui.TABS:
		ui.look_at("tab", name)
		for chip in chips(ui, []):
			if chip.get_meta("action") == action:
				return chip
	return null


func _visible_text(node: Node, bad: Array) -> Array:
	if (node is Label or node is Button or node is RichTextLabel) and node.is_visible_in_tree():
		if node.size.x < 10 or node.size.y < 10:
			bad.append("%s %s '%s'" % [node.get_class(), node.size, node.text.left(30)])
	for child in node.get_children():
		_visible_text(child, bad)
	return bad


func _save_buttons(node: Node, out: Array) -> void:
	if node is Button and node.text.begins_with("Save "):
		out.append(node)
	for child in node.get_children():
		_save_buttons(child, out)


func data_name(person: String) -> String:
	return ui.data.crew[person].name


func _labels(node: Node, out: Array) -> void:
	if node is Label:
		out.append(node.text)
	for child in node.get_children():
		_labels(child, out)


# Enough looking to bring a case: rooms, lockers, then accounts of the reported watches.
func detective_step(game) -> Dictionary:
	if Investigate.left_today(game) > 0:
		var wants: Array = []
		for note in game.notes.filter(func(n): return n.type == "report"):
			wants.append({"type": "inspect", "room": note.result.room})
			for w in note.result.window:
				for p in ui.data.crew:
					if w <= Investigate.last_watch(game):
						wants.append({"type": "ask_where", "person": p, "watch": w})
		for p in ui.data.crew:
			wants.append({"type": "search", "person": p})
		for want in wants:
			if not game.notes.any(func(n): return want.keys().all(func(k): return n.get(k) == want[k])):
				if not want.has("person") or want.type == "search" or Investigate.will_answer(game, want.person):
					return want
	return {"type": "wait", "watches": 4 - game.watch_of_day()}


func click(at: Vector2) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		event.position = at
		event.global_position = at
		root.push_input(event)
		await process_frame


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1280, 720)
	ui = load("res://ui/main.tscn").instantiate()
	ui.save_dir = "user://ui-test"
	DirAccess.make_dir_recursive_absolute(ui.save_dir)
	root.add_child(ui)
	await process_frame
	check(ui.game == null and ui.find_child("New", true, false) != null, "starts at the menu")
	for person in ui.data.crew.values():          # a failed import is only a plain ERROR line
		check(load("res://art/" + person.portrait) is Texture2D, "portrait loads: " + person.portrait)
	ui.start(5)

	var used := {}
	for seed_number in 12:
		ui.start(seed_number)
		var pick = Rng.new()
		pick.setup(seed_number)
		for step in 120:
			if not ui.game.ending.is_empty():
				break
			var legal: Array = ui.game.legal_actions()
			var action: Dictionary = legal[pick.between("events", 0, legal.size() - 1)]
			if action.has("watch"):
				action.watch = pick.between("events", 0, Investigate.last_watch(ui.game))
			if action.has("room") and action.type == "inspect":
				action.room = ui.data.rooms.keys()[pick.between("events", 0, ui.data.rooms.size() - 1)]
			var chip := find_chip(action)
			check(chip != null, "there is a chip for %s (game %d step %d)" % [action, seed_number, step])
			if chip == null:
				break
			var twin = Save.from_text(Save.to_text(ui.game), ui.data).game
			check(twin.apply(action) == "", "apply accepts %s" % [action])
			chip.pressed.emit()
			used[action.type] = true
			check(Save.to_text(ui.game) == Save.to_text(twin), "the chip does what apply does: %s" % [action])
			if step % 9 == 0 and ui.game.ending.is_empty() and ui.game.dive.is_empty():
				for name in ui.TABS:
					ui.look_at("tab", name)
					await process_frame
					await process_frame
					var bad := _visible_text(ui, [])
					check(bad.is_empty(), "%s: all text has a size %s" % [name, bad.slice(0, 3)])
					check(ui.find_child("Page", true, false).size.y > 300, name + ": the page is tall enough")
					var page: Node = ui.find_child("Page", true, false).get_child(0)
					check(page.get_child_count() > 0, "%s is never blank (game %d step %d)" % [name, seed_number, step])
	check(used.size() >= 18, "kinds of action driven through chips: %s" % [used.keys()])

	for seed_number in [11, 12, 13]:              # the end of a case, through the chips
		ui.start(seed_number)
		var game = ui.game
		var steps := 0
		while game.ending.is_empty() and steps < 400:
			steps += 1
			var legal: Array = game.legal_actions()
			var action: Dictionary = legal[0]
			if game.vacancy == "" and game.dive.is_empty():
				var charges: Array = legal.filter(func(a): return a.type == "accuse")
				if not charges.is_empty():
					action = charges.filter(func(a): return a.person == game.case.spy)[0] if charges.any(func(a): return a.person == game.case.spy) else charges[0]
				elif seed_number == 13:
					action = {"type": "wait", "watches": 4}
				else:
					action = detective_step(game)
			var chip := find_chip(action)
			check(chip != null, "there is a chip for %s" % [action])
			if chip == null:
				break
			chip.pressed.emit()
		check(not game.ending.is_empty(), "game %d ends" % seed_number)
		await process_frame
		await process_frame
		var shown: Array = []
		_labels(ui, shown)
		check(shown.any(func(t): return "THE CASE IS CLOSED" in t) and shown.any(func(t): return data_name(game.ending.spy) in t), "the end card names the spy")
		check(chips(ui, []).is_empty(), "nothing left to do")
		check(_visible_text(ui, []).is_empty(), "the end card's text has a size")

	ui.start(1)                                   # the dive's screen
	ui.game.dive_in = 1
	ui.act({"type": "travel", "to": "rafe"})
	ui.act({"type": "wait", "watches": 12})
	await process_frame
	await process_frame
	check(chips(ui, []).size() == 4 and _visible_text(ui, []).is_empty(), "four orders, all readable")
	var saves: Array = []
	_save_buttons(ui, saves)
	check(saves.size() == 3 and saves.all(func(b): return b.disabled), "no saving in the middle of a dive")
	var steps_taken := 0
	while not ui.game.dive.is_empty() and steps_taken < 20:
		steps_taken += 1
		var order := {"type": "order", "order": "quiet"}
		var button := find_chip(order)
		check(button != null, "there is a chip to run quiet")
		if button == null:
			break
		button.pressed.emit()
	check(ui.game.dive.is_empty() and steps_taken == 9, "nine turns, then back to the ship: %d" % steps_taken)

	ui.start(1)                                   # a choice shows the pay on offer, not the listed pay
	ui.game.standing.brokers = -1
	ui.game.fault["in"] = 0
	ui.game.dive_in = 0
	ui.act({"type": "accept", "job": "j02"})
	ui.act({"type": "travel", "to": "kilnholm"})
	ui.act({"type": "wait", "watches": 8})
	var said: Array = ui.find_child("Page", true, false).get_child(0).get_children().filter(func(c): return c is Label).map(func(c): return c.text)
	check(said.any(func(t): return "pays 800 cr" in t) and not said.any(func(t): return "pays 1000 cr" in t), "the scaled pay is shown: %s" % [said])

	ui.start(9)                                   # a click low on a long page does not jump to the top
	ui.look_at("tab", "Market")
	await process_frame
	await process_frame
	var long_page: ScrollContainer = ui.find_child("Page", true, false)
	long_page.scroll_vertical = 150
	var place: int = long_page.scroll_vertical      # the page may be shorter than that
	ui.act({"type": "buy", "good": "water", "crates": 1})
	for n in 3:
		await process_frame
	var now: int = ui.find_child("Page", true, false).scroll_vertical
	check(place > 0 and now == place, "the market keeps its place: %d then %d" % [place, now])

	ui.start(9)                                   # real clicks: the map, then a chip
	ui.look_at("tab", "Map")
	await process_frame
	await process_frame
	var view: Control = ui.find_child("Map", true, false)
	await click(view.get_global_position() + view.SPOTS["rafe"])
	check(ui.port_pick == "rafe", "clicking the map picks a port")
	await process_frame
	var go: Button = chips(ui, []).filter(func(c): return c.get_meta("action").type == "travel")[0]
	await click(go.get_global_rect().get_center())
	check(ui.game.voyage.get("to") == "rafe", "clicking the chip sets course")

	var before: String = Save.to_text(ui.game)     # save and load through the buttons' functions
	ui.save_slot(1)
	ui.act({"type": "wait", "watches": 1})
	ui.load_slot(1)
	check(Save.to_text(ui.game) == before, "a saved game comes back")
	DirAccess.remove_absolute(ui.save_path(1))

	for file in DirAccess.get_files_at("res://ui"):       # the screens never see the spy case
		if file.ends_with(".gd"):
			var code: String = FileAccess.get_file_as_string("res://ui/" + file)
			var reaches := RegEx.create_from_string("\\.case\\b")       # the only way to it
			check(reaches.search(code) == null, file + " does not read the spy case")

	print("%d screen checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
