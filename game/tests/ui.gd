# Drives the screens headless: every action must have a chip that does exactly what apply() does.
extends SceneTree

const Save = preload("res://core/save.gd")
const Bar = preload("res://core/bar.gd")
const Rng = preload("res://core/rng.gd")
const Words = preload("res://ui/words.gd")
const Jobs = preload("res://core/jobs.gd")
const Pages = preload("res://ui/pages.gd")
const Clips = preload("res://ui/clips.gd")
const Crt = preload("res://ui/crt_console.gd")
const Investigate = preload("res://core/investigate.gd")

var checks := 0
var failures := 0
var ui


class Stub extends Node:
	signal let_go
	var reply: Variant = "none"
	var hold := false
	var asked: Array = []
	var warmed := 0

	func ask(prompt: String) -> Variant:
		asked.append(prompt)
		var said: Variant = reply
		if hold:
			await let_go
		return said

	var talk: Variant = null       # what the model would say on the console

	func chat(_prompt: String) -> Variant:
		return talk

	func warm(prompts: Array) -> void:
		warmed += prompts.size()


var stub


class Slow extends "res://llm/model.gd":
	signal go
	var sent: Array = []

	func _post(body: Dictionary, _seconds: float) -> Variant:
		sent.append(body.prompt)
		await go
		return {"response": "none"}


class Counting extends "res://llm/model.gd":
	var posts := 0
	var answer: Variant = {"response": "none"}

	func _post(_body: Dictionary, _seconds: float) -> Variant:
		posts += 1
		return answer


func offered() -> Array:
	var box: Node = ui.find_child("Offered", true, false)
	return chips(box, []) if box != null else []


# Every word now on screen. This is a star ship: nothing should speak of the sea.
const SEA := "\\b(shore|ashore|offshore|sail\\w*|harbou?r\\w*|port|ports|boat\\w*|cutter\\w*|bosun|drydock|moor\\w*|anchor\\w*|voyage|under way|laid up|overboard|wharf|pier|sea|seas|convoy)\\b"
var sea := RegEx.create_from_string(SEA)
var at_sea := {}


func scan(node: Node) -> void:
	if (node is Label or node is Button or node is RichTextLabel) and sea.search(node.text.to_lower().replace("free ports", "")) != null:       # a faction's name
		at_sea[node.text] = true
	for child in node.get_children():
		scan(child)


func other_wordings() -> void:
	var Words = load("res://ui/words.gd")
	var samples := [{"kind": "arrived", "at": "rafe"}, {"kind": "decision"}, {"kind": "paid", "amount": 731, "late": 0}, {"kind": "paid", "amount": 731, "late": 4},
		{"kind": "bought", "good": "water", "crates": 7, "cost": 913}, {"kind": "sold", "good": "parts", "crates": 7, "got": 913},
		{"kind": "borrowed", "shark": "vell", "got": 913}, {"kind": "repaid", "shark": "dace", "cost": 913}, {"kind": "rolled_over", "shark": "dace", "owed": 913},
		{"kind": "overdue", "shark": "vell", "owed": 913, "taken": 7}, {"kind": "seized", "goods": ["elixir", "stimulants"], "fine": 913},
		{"kind": "assassin", "wounded": true}, {"kind": "assassin", "wounded": false}, {"kind": "recycler_failed"}, {"kind": "patched"}, {"kind": "repaired"},
		{"kind": "treat"}, {"kind": "treat_missed"}, {"kind": "accident"}, {"kind": "accused", "person": "teller"}, {"kind": "handed_over", "person": "teller"},
		{"kind": "released", "person": "teller"}, {"kind": "left", "person": "teller"}, {"kind": "hired", "post": "rauth", "candidate": "krol"},
		{"kind": "hunter"}, {"kind": "swept", "search": 7, "heat": 4}, {"kind": "silence", "search": 7, "heat": 4},
		{"kind": "dive_over", "outcome": "clean"}, {"kind": "dive_over", "outcome": "costly"}, {"kind": "dive_over", "outcome": "found", "duel": true}]
	var digits := RegEx.create_from_string("\\d+")
	var figures := func(text: String) -> Array:
		var out: Array = digits.search_all(text).map(func(m): return m.get_string())
		out.sort()
		return out
	var used := {}
	var told: int = 0
	for e in samples:
		var plain: String = Words.event(ui.data, e)
		var key: String = e.outcome if e.kind == "dive_over" else (("wounded" if e.wounded else "missed") if e.kind == "assassin" else e.kind)
		used[key] = true
		for salt in Words.others().get(key, []).size() + 1:
			var said: String = Words.event(ui.data, e, salt)
			told += 1
			check(not said.contains("{") and (salt == 0) == (said == plain), "filled in: " + said)
			check(figures.call(said) == figures.call(plain), "the same figures: %s / %s" % [said, plain])
			for name in ["Teller", "Rafe", "Water", "Parts", "Elixir", "Stimulants", "Vell", "Dace", "Krol"]:
				check(said.contains(name) == plain.contains(name), "the same names: %s / %s" % [said, plain])
			check(sea.search(said.to_lower()) == null and not said.to_lower().contains("vessel"), "no sea words: " + said)
	check(Words.others().keys().all(func(k): return used.has(k)), "every wording has been tried: %d of %d" % [used.size(), Words.others().size()])
	check(told > 60, "wordings: %d" % told)

	ui.start(4)                                    # the Log says what was said (arrival worded anew)
	ui.game.dive_in = 0
	var heard: Array = []
	for action in [{"type": "accept", "job": "j01"}, {"type": "travel", "to": "greenreach"}, {"type": "wait", "watches": 8}]:
		ui.act(action)
		heard.append_array(Array(ui.message.split("\n\n")))
	ui.look_at("tab", "Log")
	await process_frame
	var missing: Array = heard.filter(func(line): return line != "" and not line.begins_with("Day ") and not line.begins_with("Something") and not _on_screen(ui.find_child("Page", true, false), line))
	check(missing.is_empty(), "the Log matches what was told: %s" % [missing])
	var kept: Dictionary = Save.from_text(Save.to_text(ui.game), ui.data).game.told
	check(kept == ui.game.told and not kept.lines.is_empty() and kept.from == 0, "the Log is in the save")
	ui.game.history.insert(0, {"type": "take_career", "career": "no such thing"})      # what the old Log tripped over: a move that cannot be made again
	ui.look_at("tab", "Log")
	await process_frame
	check(_on_screen(ui.find_child("Page", true, false), kept.lines[-1][1]), "it doesn't depend on playing the game over again")
	var state: Dictionary = JSON.parse_string(Save.to_text(ui.game))
	state.erase("told")
	ui.game = Save.from_text(JSON.stringify(state), ui.data).game
	ui.look_at("tab", "Log")
	await process_frame
	check(ui.game.told.from == ui.game.history.size() and _on_screen(ui, "Set out for Greenreach.") and _on_screen(ui, "Took a job:"), "an older save shows the trips and jobs it knows")
	for n in 201:
		ui.game.write_log(["Entry %d." % n])
	ui.refresh()
	check(_on_screen(ui, "Entry 200.") and not _on_screen(ui, "Entry 0.") and ui.find_child("BeforeLog", true, false) == null, "the newest first")
	ui.find_child("OlderLog", true, false).pressed.emit()
	await process_frame
	check(_on_screen(ui, "Entry 0.") and ui.find_child("BeforeLog", true, false) != null, "and the rest on asking")
	var arrivals := {}                             # the other wording is in fact used
	for seed_number in [4, 5]:
		ui.start(seed_number)
		ui.game.dive_in = 0
		for action in [{"type": "travel", "to": "greenreach"}, {"type": "wait", "watches": 8}]:
			ui.act(action)
		arrivals["We have reached Greenreach." in ui.message] = true
	check(arrivals.size() == 2, "arrivals are worded both ways")


# During a dive every tab can be read, and only orders act.
func under_way() -> void:
	var before: String = Save.to_text(ui.game)
	var seen: int = 0
	for name in ui.tabs():
		ui.look_at("tab", name)
		await process_frame
		await process_frame
		check(ui.find_child("Under", true, false) != null and _on_screen(ui, "UNDER: you're in subspace"), name + ": shown as under")
		check(_visible_text(ui, []).is_empty(), name + ": readable while under")
		var others: Array = chips(ui, []).filter(func(c): return not c.get_meta("action").type in ["order", "hunt"])
		seen += others.size()
		check(others.all(func(c): return c.disabled), name + ": only orders act")
		for chip in others:
			chip.pressed.emit()
	check(seen > 0 and Save.to_text(ui.game) == before, "nothing changed by looking round: %d buttons" % seen)
	ui.look_at("tab", "Helm")


func screens() -> void:
	ui.start(6)
	ui.game.dive_in = 0
	check(ui.find_child("Under", true, false) == null, "not under in port")
	ui.act({"type": "travel", "to": "rafe"})
	check(ui.find_child("Under", true, false) == null, "nor on an ordinary journey")
	var kept_tab: String = ui.tab
	ui.look_at("tab", "Dock")
	ui.refresh()
	check(ui.find_child("Radar", true, false) == null and _on_screen(ui, "Signals Room"), "on a journey the Dock only points to the Signals room")
	check("Signals" in ui.tabs(), "the Signals tab is there under way")
	ui.look_at("tab", "Signals")
	check(ui.find_child("Radar", true, false) != null and _on_screen(ui, "SIGNALS ROOM"), "and it has the scanner's scope")
	ui.look_at("tab", "Console")
	var hint: Control = ui.find_child("ConsoleHint", true, false)
	check(hint != null and _on_screen(hint, "Ship Console") and hint.find_child("Lamp", true, false) != null and not _on_screen(ui, "You can ask me about"), "what can be asked is kept behind a light")
	hint.mouse_entered.emit()
	await process_frame
	await process_frame
	check(_on_screen(hint, "You can ask me about") and not _on_screen(ui, "Demons") and not _on_screen(ui, "parasites") and not _on_screen(ui, "Resets"), "the cursor on it shows the hint, which leaves out the Demons, parasites and Resets")
	check(hint.get_viewport_rect().encloses(hint.get_node("Words").get_global_rect()), "all of it on the screen: %s" % hint.get_node("Words").get_global_rect())
	hint.mouse_exited.emit()
	check(not _on_screen(ui, "You can ask me about"), "and it goes when the cursor leaves")
	ui.look_at("tab", "Signals")
	scan(ui)
	var scan_chip: Button = find_chip({"type": "scan"})
	check(scan_chip != null, "a chip to scan")
	if scan_chip != null:
		scan_chip.pressed.emit()
		check(ui.game.voyage.get("scans", 0) == 1, "and it scans")
		var hidden: Dictionary = ui.game.voyage.duplicate(true)
		var rig: Dictionary = ui.game.faults.scanner.duplicate()
		ui.game.faults.scanner.broken = 0             # the scan above may have burned it out
		ui.game.voyage["dark"] = 1
		for t in ["Signals", "Map"]:
			ui.look_at("tab", t)
			ui.refresh()
			check(chips(ui, []).any(func(c): return c.get_meta("action") == {"type": "scan", "for": "hunters"}), "running silent, the scan for hunters is on the %s page" % t)
		ui.game.voyage = hidden
		ui.game.faults.scanner = rig
		ui.look_at("tab", "Signals")
		scan(ui)
	ui.look_at("tab", kept_tab)

	ui.start(6)                                     # a cost the purse cannot meet: who to borrow from
	var Money = load("res://core/money.gd")
	Money.ask = true
	ui.game.cash = 20
	Money.pay(ui.game, 400)
	ui.look_at("tab", "Dock")
	ui.refresh()
	check(_on_screen(ui, "SHORT OF CASH") and _on_screen(ui, "you get"), "a shortfall asks who to borrow from")
	var lend_chip: Button = find_chip({"type": "borrow", "shark": ui.data.rules.sharks[0]})
	check(lend_chip != null and ui.game.debts.is_empty(), "with a chip for each lender, and nothing borrowed yet")
	if lend_chip != null:
		lend_chip.pressed.emit()
		check(ui.game.cash >= 0 and ui.game.debts.has(ui.data.rules.sharks[0]), "the lender chosen lends")
	Money.ask = false

	ui.start(3)                                     # the last call
	ui.game.deadline = 1
	ui.act({"type": "wait", "watches": 8})
	ui.look_at("tab", "Dock")
	ui.refresh()
	check(_on_screen(ui, "THE TIME IS UP") and find_chip({"type": "name_none"}) != null and find_chip({"type": "name_spy", "person": ui.game.case.spy}) != null, "the Captain is asked to name the spy")
	ui.act({"type": "name_spy", "person": ui.game.case.spy})
	check(ui.game.case.spy in ui.game.gone and ui.game.ending.is_empty(), "naming them puts them off the ship")

	ui.start(6)
	var Market = load("res://core/market.gd")
	for good in ui.data.goods:                       # the usual price, worked out another way
		var buys: Array = ui.data.home_system().ports.map(func(p): return ui.data.ports[p].buy[good])
		var sum: int = 0
		for price in buys:
			sum += price
		check(absi(Market.average(ui.data, good, "buy") * buys.size() - sum) * 2 <= buys.size(), "usual price of " + good)
		check(Market.average(ui.data, good, "sell") <= Market.average(ui.data, good, "buy"), "sells for no more: " + good)
	ui.look_at("tab", "Market")
	await process_frame
	check(_on_screen(ui, "usually %d" % Market.average(ui.data, "water", "buy")) and _on_screen(ui, "usually %d" % Market.average(ui.data, "water", "sell")) and _on_screen(ui, "  cheap"), "the Market says what is usual")
	for good in ui.data.goods:                       # a row for each good, with a button for all that can be done with it
		var line: Node = ui.find_child("Good_" + good, true, false)
		check(line.get_combined_minimum_size().x <= 790.0, "the board fits beside the messages: %s, %d" % [good, line.get_combined_minimum_size().x])
		check(line != null, "a row on the board: " + good)
		var chips: Array = line.find_children("*", "Button", true, false).map(func(b): return b.get_meta("action"))
		var most: int = Market.can_buy(ui.game, good)
		check(chips.has({"type": "buy", "good": good, "crates": 1}) == (most > 0) and chips.has({"type": "buy", "good": good, "crates": most}) == (most > 0), "its buttons: " + good)

	var plans: Array = []                            # the deck plan: from the data, the same whoever the spy is
	var spies := {}
	for seed_number in range(1, 7):
		ui.start(seed_number)
		spies[ui.game.case.spy] = true
		var said: Array = []
		for room in ui.data.rooms:
			ui.deck_pick = room
			ui.look_at("tab", "Ship map")
			await process_frame
			await process_frame
			var button := ui.find_child("Room_" + room, true, false) as Button
			var marks := ui.find_child("Marks_" + room, true, false) as Label
			var said_marks: String = marks.text if marks != null else ""
			check(button != null and button.size.x > 100 and (said_marks == "door sensor") == (room in ui.data.spy_case.door_sensor_rooms)
				and (said_marks == "logs who") == (room in ui.data.spy_case.logged_rooms), "on the plan: " + room)
			check(_on_screen(ui, ui.data.rooms[room].holds) and _visible_text(ui, []).is_empty(), "what is in it: " + room)
			check(_on_screen(ui, "Ship records from here") == ui.data.spy_case.ship_records.values().any(func(r): return r.room == room), "its records: " + room)
			_labels(ui.find_child("Page", true, false), said)
			scan(ui)
		plans.append(said)
	check(spies.size() > 2 and plans.all(func(p): return p == plans[0]), "the plan gives nothing away")
	crew_clues()
	silent_first()
	await save_points()
	await get_ready()
	await ship_parts()

	ui.start(6)                                      # notes: kept by game number, outside the game
	DirAccess.remove_absolute(ui.notes_path())
	ui.start(6)
	var before: String = Save.to_text(ui.game)
	ui.look_at("tab", "Notes")
	await process_frame
	var pad := ui.find_child("Notes", true, false) as TextEdit
	check(pad != null and pad.text == "" and pad.size.y > 300, "a clean page")
	pad.grab_focus()
	pad.insert_text_at_caret("Teller: coin?")
	await process_frame
	check(Save.to_text(ui.game) == before, "notes are not part of the game")
	ui.refresh()                                     # as when an answer arrives
	await process_frame
	await process_frame
	pad = ui.find_child("Notes", true, false) as TextEdit
	check(pad.text == "Teller: coin?" and pad.has_focus() and pad.get_caret_column() == 13, "a redraw keeps the place")
	ui.start(7)
	DirAccess.remove_absolute(ui.notes_path())
	ui.start(7)
	check(ui.jottings == "", "another game has its own page")
	ui.start(6)
	check(ui.jottings == "Teller: coin?", "and the first keeps its notes")


# The map flags the job and the debts, and carries the ship along.
func map_marks() -> void:
	ui.start(6)
	ui.game.dive_in = 0
	ui.game.faults.recycler["in"] = 0
	ui.game.director.asked = 99999
	ui.act({"type": "accept", "job": "j01"})
	ui.act({"type": "borrow", "shark": "vell"})
	ui.look_at("tab", "Map")
	await process_frame
	var view := ui.find_child("Map", true, false) as Control
	var flagged: Array = view.marks().map(func(m): return "%s:%s" % [m.port, m.text])
	var on_offer: Array = flagged.filter(func(f): return f.contains(" job from Haven") or f.contains(" jobs from Haven"))
	check(not on_offer.is_empty(), "the Map shows where the jobs on offer go")
	flagged = flagged.filter(func(f): return not f in on_offer)
	check(flagged == ["greenreach:job 8d", "haven:Vell 8d", "rafe:Vell 8d", "kilnholm:Vell 8d"] or flagged == ["greenreach:job 8d", "haven:Vell 8d", "kilnholm:Vell 8d", "rafe:Vell 8d"], "dots: %s" % [flagged])
	check(view.ship_at() == view.data.spots.haven, "in port")
	check(_on_screen(ui, "lost after day 9") and _on_screen(ui, "paid at Haven, Rafe or Kilnholm") or _on_screen(ui, "paid at Haven, Kilnholm or Rafe"), "said in words too")
	ui.act({"type": "travel", "to": "greenreach"})
	ui.act({"type": "wait", "watches": 2})
	ui.look_at("tab", "Map")
	await process_frame
	view = ui.find_child("Map", true, false) as Control
	check(view.ship_at().is_equal_approx(view.data.spots.haven.lerp(view.data.spots.greenreach, 0.25)), "a quarter of the way: %s" % view.ship_at())
	ui.game.lay_up(1)
	ui.game.voyage = {"to": ui.game.port, "arrive": ui.game.watch + 4}
	check(view.ship_at() == view.data.spots[ui.game.port], "laid over in port")

	ui.start(6)                                      # a job across the lane is flagged on the lane head
	ui.game.dive_in = 0
	ui.game.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	ui.act({"type": "accept", "job": "j31"})
	ui.look_at("tab", "Map")
	await process_frame
	view = ui.find_child("Map", true, false) as Control
	check(view.marks().any(func(m): return m.port == "haven" and m.text.ends_with("over the lane")), "the job over the lane is flagged: %s" % [view.marks()])

	ui.start(6)                                      # the other system's map, and the lane between
	ui.game.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	ui.game.port = "bulwark"
	ui.game.voyage = {}
	ui.look_at("tab", "Map")
	await process_frame
	view = ui.find_child("Map", true, false) as Control
	check(view.system() == "halden_gate" and view.ship_at() == view.data.spots.bulwark and view.stubs().any(func(l): return l.head == "bulwark" and l.far == "haven"), "Halden Gate's map, with its lane")
	check(_on_screen(ui, "Halden Gate (Haldmark's gate)") and ui.find_child("Map", true, false) != null, "named on the page")
	ui.game.port = "haven"
	ui.game.voyage = {"to": "bulwark", "from": "haven", "left": ui.game.watch, "arrive": ui.game.watch + 12}
	ui.game.watch += 6
	ui.look_at("tab", "Map")
	await process_frame
	view = ui.find_child("Map", true, false) as Control
	check(view.system() == "grenzstern" and view.ship_at().is_equal_approx(view.data.spots.haven.lerp(view.stub_at("haven", "bulwark"), 0.5)), "on the lane, the ship leaves the edge of the map")

	ui.start(6)                                      # nothing is offered for repayment in the wrong place
	ui.game.dive_in = 0
	ui.act({"type": "borrow", "shark": "vell"})
	ui.game.port = "greenreach"
	ui.look_at("tab", "Money")
	await process_frame
	check(chips(ui, []).all(func(c): return c.get_meta("action").type != "repay") and _on_screen(ui, "You can only pay at"), "not payable here")


# The list of what can be done is ticked from the notes, the same whoever the spy is.
func mess() -> void:
	var lists: Array = []
	var spies := {}
	for seed_number in range(1, 7):
		ui.start(seed_number)
		spies[ui.game.case.spy] = true
		ui.act({"type": "ask_home", "person": "rauth"})
		ui.act({"type": "ask_about", "person": "rauth", "who": "kovac"})
		ui.act({"type": "search", "person": "teller"})
		ui.look_at("tab", "Officers' Mess")
		await process_frame
		await process_frame
		var said: Array = []
		_labels(ui.find_child("Page", true, false), said)
		lists.append(said.filter(func(t): return t.begins_with("[")))
		check(_on_screen(ui, "Get to know the crew: 1 of 4") and _on_screen(ui, "1 of 4 described") and _on_screen(ui, "Search lockers: 1 of 4") and _visible_text(ui, []).is_empty(), "ticked from the notes: %s" % [lists[-1]])
	check(spies.size() > 2 and lists.all(func(l): return l == lists[0] and l.size() == 9), "the list gives nothing away")


# Command's brief: a chip to take it, a chip for each way of watching, and the file kept.
func brief() -> void:
	ui.start(3)
	ui.game.chapter = {"outcome": "sandbox", "spy": "", "day": 0, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	ui.game.watch = ui.data.dossier.after_days * ui.game.WATCHES_PER_DAY
	var chip := find_chip({"type": "take_brief"})
	check(chip != null and _on_screen(ui, "Command's brief"), "the brief is brought to the Dock page")
	if chip == null:
		return
	chip.pressed.emit()
	scan(ui)
	ui.game.port = "tollhouse"
	for way in ui.data.dossier.ways:
		check(find_chip({"type": "watch_leader", "way": way}) != null, "a chip to watch: " + way)
	scan(ui)
	find_chip({"type": "watch_leader", "way": "talk"}).pressed.emit()
	scan(ui)
	ui.look_at("tab", "Jobs")
	await process_frame
	await process_frame
	check(_on_screen(ui, "Command's brief and the file") and _on_screen(ui, "Talk from those who serve"), "the sighting is in the file")
	scan(ui)
	ui.game.voyage = {}
	var tell := find_chip({"type": "tell_brandt", "leader": "orrey"})
	check(tell != null, "a chip to tell Brandt")
	check(_on_screen(ui, "Orla Brandt, by message drone"), "and it goes by message drone")
	if tell != null:
		tell.pressed.emit()
		check(_on_screen(ui, "One kind of proof"), "and Brandt answers")
		scan(ui)
	ui.plot_pick = "file"
	ui.look_at("tab", "Officers' Mess")
	await process_frame
	await process_frame
	check(_on_screen(ui, "Command's brief and the file"), "the file has its own tab in the Mess")
	scan(ui)
	ui.plot_pick = "spy"
	ui.card = true
	ui.card_kind = "conduct"
	ui.refresh()
	await process_frame
	check(_on_screen(ui, "CHAPTER CLOSED: COLD CONDUCT") and ui.find_child("CarryOn", true, false) != null, "chapter 2's closing card")
	scan(ui)
	ui.card = true
	ui.card_kind = "awakening"
	ui.refresh()
	await process_frame
	var film: Node = ui.find_child("CarryOn", true, false)
	check(film != null and _find_art(ui, "events/awakening") != null and ui.find_child("Speak", true, false) == null, "the ship waking has a card of its own, with the film large and no console on it")
	check(load("res://ui/music.gd").STINGS.get("waking", "") == "waking" and FileAccess.file_exists("res://audio/sting/sting_waking_1.ogg"), "the ship waking has its own sound")
	ui.look_at("card", false)
	ui.start(4)
	ui.game.chapter = {"outcome": "sandbox", "spy": "", "day": 0, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}      # the spy chapter is long closed
	ui.game.waking = {"day": 0, "stage": 0, "picked": []}
	ui.refresh()
	for n in ui.data.waking.stages.size():
		ui.look_at("tab", "Dock")
		var said := find_chip({"type": "waking", "choice": 0})
		check(said != null and _on_screen(ui, ui.data.waking.stages[n].title), "a scene of the Waking: %d" % n)
		scan(ui)
		if said == null:
			return
		if n == 2:
			var post := "rauth"
			var newcomer: String = ui.data.replacements[post].candidates[0].id
			ui.game.hired[post] = newcomer
			ui.game.gone.append("kovac")
			ui.refresh()
			await process_frame
			check(_on_screen(ui, "I was told this ship was experimental") and not _on_screen(ui, "A management system does not get religion"), "a newcomer speaks as one")
			check(not _on_screen(ui, "how many times have we had this argument"), "and an empty post says nothing")
			said = find_chip({"type": "waking", "choice": 0})
		said.pressed.emit()
	check(_on_screen(ui, "CHAPTER CLOSED: THE WAKING"), "chapter 3's closing card")
	scan(ui)
	ui.look_at("card", false)
	ui.start(4)
	ui.game.port = "kilnholm"
	ui.game.cash = 60000
	ui.game.dossier = {"brief": "", "closed": 0, "orders": 0, "held": 0, "seen": [{"leader": "vant", "way": "bar", "day": 0, "told": true}, {"leader": "vant", "way": "dispatch", "day": 0, "told": true}]}
	ui.game.waking = {"day": 0, "stage": ui.data.waking.stages.size(), "picked": [], "done": 0}
	ui.game.passenger = {"asked": 0}
	ui.tab = "Dock"
	ui.refresh()
	check(ui.find_child("ShipSpeak", true, false) != null, "the ship's box is on every page once it has woken")
	ui.comms.append("A test line.")
	ui.refresh()
	check(ui.find_child("TabConsole", true, false).text == "Console *", "a light on the console when the ship has news")
	ui.look_at("tab", "Console")
	check(ui.find_child("ShipSpeak", true, false) == null and ui.find_child("TabConsole", true, false).text == "Console", "read, and no second box on the console")
	ui.look_at("tab", "Dock")
	var moons = ui.game
	moons.passenger = {"asked": 0, "id": "vant", "done": 0}
	moons.port = "hollow"
	moons.voyage = {}
	moons.visit = moons.new_visit()
	load("res://core/moons.gd").settle(moons)
	ui.refresh()
	check(_on_screen(ui, "Walk out to the cold place, alone"), "the cold place has a chip")
	scan(ui)
	var listen: Button = find_chip({"type": "visit_moon"})
	check(listen != null, "a chip to listen")
	if listen != null:
		listen.pressed.emit()
		check(not ui.card and ui.find_child("HollowPage", true, false) != null and _on_screen(ui, "I'd come with you if I had legs"), "the walk out fills the screen")
		scan(ui)
		ui.find_child("HollowOn", true, false).pressed.emit()
		check(_on_screen(ui, "Vant came back for an hour"), "Hollow begins with the one who was examined")
		scan(ui)
		ui.find_child("HollowLeave", true, false).pressed.emit()
		check(ui.find_child("HollowPage", true, false) == null and ui.find_child("HollowBack", true, false) != null, "the Captain can walk back, and out again")
		scan(ui)
		ui.find_child("HollowBack", true, false).pressed.emit()
		for n in ui.data.moons.walk.size():
			ui.find_child("HollowOn", true, false).pressed.emit()
		for i in ui.data.moons.stages.size():
			check(ui.find_child("Drawing", true, false) != null or ui.data.moons.stages[i].diagram == "none", "a drawing with the lesson: %d" % i)
			check(ui.find_child("AnswerHollow", true, false) != null, "a box to answer in: %d" % i)
			check((ui.find_child("HollowSo", true, false) != null) == (i > 0) and not _on_screen(ui, "{name}"), "each answer is tied to the parasites: %d" % i)
			scan(ui)
			var pick: Button = find_chip({"type": "moon_pick", "choice": 1})
			check(pick != null, "answers to pick: %d" % i)
			pick.pressed.emit()
			pick = find_chip({"type": "moon_pick", "choice": 1})
			pick.pressed.emit()
			scan(ui)
			var chime: Button = find_chip({"type": "moon_chime"})
			check(chime != null, "the others may speak: %d" % i)
			chime.pressed.emit()
			scan(ui)
	check(not ui.hollow, "back from the ice")
	check(ui.tale == "after" and ui.find_child("TalePage", true, false) != null, "Hollow tells one thing more")
	var spoken := ""
	for n in ui.data.moons.after.size():
		check(ui.find_child("Drawing", true, false) != null or ui.data.moons.after[n].has("picture"), "with something to look at: %d" % n)
		for l in ui.find_children("*", "Label", true, false):
			spoken += l.text + "\n"
		scan(ui)
		ui.find_child("TaleOn", true, false).pressed.emit()
	check(spoken.contains("2.188 million") and spoken.contains("1.094 million") and spoken.contains("wheelwork") and not spoken.contains("Thirteen"), "the hint, and not yet the note")
	check(ui.tale == "" and ui.game.moons.rung == ["hollow"], "then the news; and Scree is ringing")
	check(ui.game.moons.met == ["hollow"] and ui.card and ui.card_kind == "news", "all seven lessons seen on screen, and the ending told on a card")
	scan(ui)
	ui.look_at("card", false)
	ui.refresh()
	check(_on_screen(ui, "Mirror (language)"), "the other Moons are listed")
	ui.look_at("tab", "Ship map")
	check(ui.coil_new(), "the coil is marked as new until it is clicked")
	ui.find_child("Part_transducer", true, false).pressed.emit()
	check(not ui.coil_new(), "and once clicked it is still")
	check(_on_screen(ui, "Worlds ringing: 1 of") and _on_screen(ui, "2 of 5") == false and ui.find_child("TransducerPictures", true, false).get_child_count() == 1, "the transducer is on the Ship map")
	scan(ui)
	ui.find_child("TaleAfter", true, false).pressed.emit()
	check(ui.find_child("TalePage", true, false) != null, "and what Hollow said can be read again")
	ui.tale = ""
	ui.open_tale("together")
	spoken = ""
	for n in ui.data.moons.together.size():
		for l in ui.find_children("*", "Label", true, false):
			spoken += l.text + "\n"
		scan(ui)
		ui.find_child("TaleOn", true, false).pressed.emit()
	check(spoken.contains("Thirteen and three quarter million") and spoken.strip_edges().contains("This will revolutionise your worlds."), "the note is kept for when all five are together")
	ui.look_at("part_pick", "")
	ui.look_at("tab", "Dock")
	scan(ui)
	ui.game.moons["proof"] = {"mirror": 4}
	ui.game.port = "antiphon"
	ui.game.voyage = {}
	ui.game.visit = ui.game.new_visit()
	ui.refresh()
	scan(ui)
	for id in ui.data.moons.order:                 # the way out to each of the four, read through without handing anything over
		var held := {"met": ui.game.moons.met.duplicate(), "proof": ui.game.moons.proof.duplicate(), "finds": ui.game.finds.duplicate(true), "port": ui.game.port}
		ui.game.moons["met"] = ["hollow"] + ui.data.moons.order.slice(0, ui.data.moons.order.find(id))
		ui.game.moons["proof"] = {id: 9}
		ui.game.moons.erase("guest")
		if id == "hearth":
			ui.game.moons["guest"] = 1
			ui.game.moons.proof["hearth"] = 10
		ui.game.finds = {ui.data.expeditions.kinds.relic.items[0].id: {"raw": 2, "tested": 0}}
		ui.game.port = ui.data.moons.moons[id].place
		ui.refresh()
		scan(ui)
		check(_on_screen(ui, "Edda Sayle, and somebody else") == (id == "hearth"), "the ship hears the one in the cabin when Hearth is next: " + id)
		var out_to: Button = ui.find_child("MoonVisit", true, false)
		check(out_to != null, "a way out to " + id)
		if out_to != null:
			out_to.pressed.emit()
			check(ui.find_child("MoonPage", true, false) != null, id + " has a scene that fills the screen")
			scan(ui)
			ui.find_child("MoonOn", true, false).pressed.emit()
			scan(ui)
			check(ui.find_child("MoonOn", true, false) == null, id + " asks something first")
			ui.find_child("MoonSay1", true, false).pressed.emit()
			scan(ui)
			check(ui.find_child("MoonReply", true, false) != null and not id in ui.game.moons.met, id + " answers, and nothing has been handed over yet")
			ui.find_child("MoonLeave", true, false).pressed.emit()
			check(ui.find_child("MoonPage", true, false) == null and ui.find_child("MoonVisit", true, false) != null, "and the Captain can go back to the ship, and out again")
		ui.game.moons["met"] = held.met
		ui.game.moons["proof"] = held.proof
		ui.game.moons.erase("guest")
		ui.game.finds = held.finds
		ui.game.port = held.port
	ui.refresh()
	var word: Button = find_chip({"type": "tell_hollow"})
	check(word != null, "a chip to tell Brandt about Hollow")
	if word != null:
		word.pressed.emit()
		check(ui.card and _on_screen(ui, "inside Command") and _on_screen(ui, "You keep it short"), "the report and the answer are on a card")
		scan(ui)
		ui.look_at("card", false)
		check(find_chip({"type": "tell_hollow"}) == null, "and it is sent once")
	ui.look_at("tab", "Dock")
	var hand: Button = ui.find_child("MoonVisit", true, false)
	check(hand != null, "a way out to Mirror with what it asked for")
	if hand != null:
		hand.pressed.emit()
		ui.find_child("MoonOn", true, false).pressed.emit()
		ui.find_child("MoonSay0", true, false).pressed.emit()
		ui.find_child("MoonOn", true, false).pressed.emit()
		check(ui.card and ui.card_kind == "news", "what a Moon gives is told on a card")
		scan(ui)
		ui.look_at("card", false)
		check("mirror" in ui.game.moons.met, "and it takes it")
	var kept: Dictionary = ui.game.moons.duplicate(true)
	var kept_cash: int = ui.game.cash
	ui.game.moons["met"] = ["hollow", "mirror", "hearth", "ledger", "warden"]
	ui.game.port = "tally"
	ui.game.voyage = {}
	ui.game.visit = ui.game.new_visit()
	ui.game.visit["black"] = 1
	ui.game.cash = 5000
	ui.look_at("tab", "Dock")
	ui.refresh()
	check(_on_screen(ui, "The seven worlds") and _on_screen(ui, "Attention 0 of 10"), "the seven worlds are listed")
	scan(ui)
	var rel: Button = find_chip({"type": "release"})
	check(rel != null, "a chip to hold the window at a world, unseen")
	if rel != null:
		rel.pressed.emit()
		check(not ui.game.dive.is_empty() and ui.game.dive.has("window"), "the hold is a dive")
		scan(ui)
		check(ui.find_child("Under", true, false) != null, "and the bar says the ship is under")
	ui.game.dive = {}
	ui.game.moons["chord"] = {"released": ["kilnholm", "slipway", "tarn", "tally", "farside", "verge"], "attention": 6}
	ui.game.port = "tether"
	ui.game.visit = ui.game.new_visit()
	ui.game.visit["black"] = 1
	ui.look_at("tab", "Dock")
	ui.refresh()
	check(_on_screen(ui, "The last world"), "the seventh world asks what the ship is")
	scan(ui)
	check(find_chip({"type": "last_word", "choice": 5}) != null, "six answers to give")
	ui.game.moons = kept
	ui.game.cash = kept_cash
	ui.game.port = "antiphon"
	ui.game.visit = ui.game.new_visit()
	ui.game.moons["courier"] = {"day": 0}
	ui.look_at("tab", "Jobs")
	check(_on_screen(ui, "Command's package for Cantor") and _on_screen(ui, "Show Cantor on map"), "the errand is listed on the Jobs tab, with its place")
	scan(ui)
	ui.game.moons["courier"] = {"day": 0, "done": 0}
	ui.game.moons["proof"] = {"hearth": 0}
	ui.look_at("tab", "Jobs")
	check(_on_screen(ui, "trial") or _on_screen(ui, "waiting"), "and a Moon's trial")
	scan(ui)
	ui.look_at("tab", "Dock")
	ui.game.moons = {}
	ui.game.passenger = {"asked": 0}
	ui.game.port = "kilnholm"
	ui.game.visit = ui.game.new_visit()
	ui.refresh()
	ui.look_at("tab", "Jobs")
	check(_on_screen(ui, "One of them, alive") and _on_screen(ui, "second bay"), "the host job is listed on the Jobs tab")
	host_job()
	scan(ui)
	ui.look_at("tab", "Dock")
	for step in [{"type": "add_bay"}, {"type": "fit", "pod": "brig"}, {"type": "fit", "pod": "lab"}, {"type": "take_host", "way": "household"}, {"type": "assay"}]:
		if step.type == "take_host":
			ui.game.port = "citadel"
			ui.game.visit["black"] = 1
		ui.game.voyage = {}
		ui.game.visit.erase("yard")
		var chip_for := find_chip(step)
		check(chip_for != null, "chapter 4, a chip for %s" % step.type)
		if chip_for == null:
			return
		chip_for.pressed.emit()
		scan(ui)
		if step.type == "take_host":
			check(not ui.game.fight.is_empty(), "chapter 4, the guards")
			ui.game.fight.units[ui.game.fight.mark].hp = 0
			ui.refresh()
			var go := find_chip({"type": "fight_go"})
			check(go != null, "chapter 4, a chip to fight")
			if go == null:
				return
			go.pressed.emit()
			scan(ui)
	check(_on_screen(ui, "CHAPTER CLOSED: THE PASSENGER"), "chapter 4's closing card")
	check(ui.find_child("HostPictures", true, false).get_child_count() == 2 and _on_screen(ui, "It's a parasite") and not _on_screen(ui, "{"), "with the parasite beside the person, and what the hour was for")
	scan(ui)
	ui.look_at("card", false)


# The diary: a star on its tab when there's something new, an open page that is finished once, and older pages on asking.
func diary() -> void:
	ui.start(3)
	ui.look_at("tab", "Diary")
	check(_on_screen(ui, "THE CAPTAIN'S DIARY"), "the diary's page")
	ui.look_at("tab", "Dock")
	ui.game.events = [{"kind": "handed_over", "person": "kovac"}]
	ui.game.Diary.tick(ui.game, {"type": "accuse"})
	ui.refresh()
	check(ui.find_child("TabDiary", true, false).text == "Diary *", "a page is open: %s" % ui.find_child("TabDiary", true, false).text)
	ui.look_at("tab", "Diary")
	check(ui.find_child("DiaryAsk", true, false) != null and ui.find_child("DiaryLine2", true, false) != null, "three ways to end it")
	check(not _on_screen(ui, "Nothing's written here yet"), "an open page is not an empty diary")
	scan(ui)
	var watch: int = ui.game.watch
	ui.find_child("DiaryLine0", true, false).pressed.emit()
	check(ui.find_child("DiaryAsk", true, false) == null and ui.game.watch == watch and ui.game.diary.tones.warm == 1, "finished, and no time has passed")
	check(_on_screen(ui, ui.game.diary.ask.text) and _on_screen(ui, ui.game.diary.best.text), "and it can be read on the page at once")
	ui.game.diary.pages = []
	for n in 25:
		ui.game.diary.pages.append({"day": n + 1, "port": "haven", "to": "rafe" if n % 2 == 1 else "", "id": "paid", "text": "Page %d." % (n + 1)})
	ui.refresh()
	check(_on_screen(ui, "Page 25.") and not _on_screen(ui, "Page 5.") and _on_screen(ui, "Day 24, on the way to Rafe"), "the newest twenty")
	ui.find_child("OlderPages", true, false).pressed.emit()
	check(_on_screen(ui, "Page 5.") and ui.find_child("OlderPages", true, false) == null, "and then the rest")
	ui.look_at("tab", "Dock")
	ui.find_child("TabDiary", true, false)
	check(ui.find_child("TabDiary", true, false).text == "Diary", "read, so no star")


# The two bars are in proportion, and every part is also said in words.
func finances() -> void:
	ui.start(6)
	ui.game.dive_in = 0
	ui.game.faults.recycler["in"] = 0
	ui.game.director.asked = 99999
	ui.act({"type": "buy", "good": "water", "crates": 8})
	ui.act({"type": "borrow", "shark": "vell"})
	ui.act({"type": "accept", "job": "j01"})
	ui.look_at("tab", "Money")
	await process_frame
	await process_frame
	var bars := ui.find_child("Finances", true, false) as Control
	var drawn: Array = bars.segments()
	check(drawn.map(func(d): return d.kind) == ["cash", "job", "usual", "debt", "late"], "parts: %s" % [drawn.map(func(d): return d.kind)])
	check(absf((drawn[0].rect.size.x + 2) / (drawn[1].rect.size.x + 2) - float(ui.game.cash) / ui.game.job.pay) < 0.01, "in proportion")
	check(_on_screen(ui, "if your goods sold at Greenreach") and _on_screen(ui, "Cash in hand: %d cr" % ui.game.cash) and _on_screen(ui, "not seen there") and _on_screen(ui, "Owed to Mother Vell, interest included: 1300 cr") and _on_screen(ui, "You paid 64 cr for the goods aboard"), "and in words")
	check(_visible_text(ui, []).is_empty(), "readable")
	ui.look_at("sale_pick", "haven")
	await process_frame
	bars = ui.find_child("Finances", true, false) as Control
	check(bars.segments().any(func(d): return d.kind == "seen") and _on_screen(ui, "last saw there"), "seen prices when there is a visit to go by")


# A new game begins in space, with nothing to trade with; and an intercept is flown from the helm.
func adrift() -> void:
	ui.data.rules.start_adrift = true
	ui.start(6)
	await process_frame
	check(ui.message.contains("wrecked station") and _on_screen(ui, "Out from the wrecked station"), "told where you are")
	for name in ui.TABS:
		ui.look_at("tab", name)
		await process_frame
		await process_frame
		check(chips(ui, []).all(func(c): return not c.get_meta("action").type in ["buy", "sell", "borrow", "repay", "rollover", "treat", "accept", "travel"]), name + ": nothing to trade with in space")
		check(_visible_text(ui, []).is_empty(), name + ": readable")
		scan(ui)
	ui.act({"type": "wait", "watches": 4})
	check(ui.game.voyage.is_empty() and ui.game.port == "haven" and ui.message.contains("Arrived at Haven") or ui.message.contains("reached Haven"), "and then Haven: " + ui.message)
	ui.look_at("tab", "Market")
	await process_frame
	check(not chips(ui, []).filter(func(c): return c.get_meta("action").type == "buy").is_empty(), "the market opens")
	ui.data.rules.start_adrift = false
	ui.data.rules.board_fight = 0
	ui.data.rules.raid_fight = 0

	ui.start(8)                                    # plant samples: gather on a garden world, test them, offered on the Market tab
	ui.game.dive_in = 0
	ui.game.pods.append("lab")
	ui.game.port = "verge"
	ui.look_at("tab", "Market")
	await process_frame
	check(chips(ui, []).any(func(c): return c.get_meta("action").type == "survey"), "a garden world offers a visit planetside")
	ui.act({"type": "survey"})
	ui.look_at("tab", "Market")
	await process_frame
	check(chips(ui, []).filter(func(c): return c.get_meta("action").type == "take").size() == 4 and not chips(ui, []).filter(func(c): return c.get_meta("action").type == "finish").is_empty(), "four finds to choose from, and a way back")
	var plain_words = load("res://ui/words.gd")
	check(plain_words.action(ui.game, {"type": "take", "find": 0}).begins_with("Take the ") and plain_words.action(ui.game, {"type": "survey"}).contains("planetside"), "in plain words")
	ui.act({"type": "finish"})
	ui.game.finds = {"silverfern": {"raw": 1, "tested": 0}}
	ui.look_at("tab", "Market")
	await process_frame
	check(chips(ui, []).any(func(c): return c.get_meta("action").type == "test_finds"), "and then testing")

	ui.start(4)                                    # the jump duel: a grid on the Helm
	ui.game.dive_in = 0
	ui.act({"type": "travel", "to": "greenreach"})
	ui.game.voyage.erase("hunter")
	load("res://core/duel.gd").start(ui.game)
	ui.look_at("tab", "Helm")
	await process_frame
	check(ui.find_child("DuelGrid", true, false) != null and _on_screen(ui, "THE JUMP DUEL") and chips(ui, []).any(func(c): return c.get_meta("action").type == "jump"), "the duel is on the Helm, with squares to jump to")
	ui.act({"type": "yield"})
	await process_frame
	check(ui.game.duel.is_empty() and ui.tab != "Helm", "and it closes")

	ui.start(4)                                    # the money chart, and the pods on the deck plan
	ui.look_at("tab", "Money")
	await process_frame
	check(ui.find_child("Trend", true, false) != null, "the money chart is on the Money tab")
	ui.game.pods.append("cargo")
	ui.look_at("tab", "Ship map")
	await process_frame
	check(_on_screen(ui, "Pods (1 of 1 bays in use)") and _on_screen(ui, ui.data.pods.cargo.name), "the fitted pod is shown under the deck plan")

	ui.start(4)                                    # the bar: only where there is one
	ui.game.voyage = {}
	ui.look_at("tab", "Bar")
	await process_frame
	check(ui.tabs().has("Bar") and _on_screen(ui, "The bar at Haven"), "Haven has a Bar tab")
	ui.game.port = "sanctum"
	ui.look_at("tab", "Bar")
	await process_frame
	check(ui.tabs().has("Bar") and _on_screen(ui, "The garden at") and ui.find_child("TabBar", true, false).text == "Garden", "the monastery has a garden, on the same tab")

	ui.start(4)                                    # a fight: the map, a pick, a square, the orders carried out
	ui.game.voyage = {}
	ui.game.fight = {}
	load("res://core/fight.gd").start(ui.game, "bar", ["okoye"], 3, "test")
	ui.refresh()
	ui.look_at("tab", "Fight")
	await process_frame
	check(ui.tabs()[0] == "Fight" and ui.find_child("Fight", true, false) != null and _on_screen(ui, "Guard beats Runner"), "the fight has its own page")
	ui.find_child("Pick_1", true, false).pressed.emit()
	await process_frame
	var squares: Array = ui.find_children("Go_*", "Button", true, false)
	check(ui.fight_pick == 1 and not squares.is_empty(), "one of yours picked, and squares lit")
	squares[0].pressed.emit()
	await process_frame
	check(not ui.game.fight.units[1].plan.is_empty(), "the order is given")
	ui.find_child("FightGo", true, false).pressed.emit()
	await process_frame
	check(ui.game.fight.is_empty() or ui.game.fight.turn == 2, "and carried out")

	ui.start(4)                                    # a duel's end is shown on a card
	var had_pictures: bool = ui.pictures
	ui.pictures = true
	ui.game.dive_in = 0
	ui.act({"type": "travel", "to": "greenreach"})
	ui.game.voyage.erase("hunter")
	load("res://core/duel.gd").start(ui.game)
	ui.game.duel = {"turn": 0, "you": [0, 0], "face": [1, 0], "it": [3, 1], "its_face": [-1, 0], "heading": [-1, 0], "dist": 2, "crippled": 0}
	ui.act({"type": "jump", "cell": load("res://core/duel.gd").cell_of(ui.game, [0, 1])})
	await process_frame
	check(_on_screen(ui, "THE HUNTER IS DESTROYED") and ui.find_child("CarryOn", true, false) != null, "the kill is shown")
	ui.look_at("done", {})
	ui.pictures = had_pictures

	ui.start(4)                                    # the hunt: the hologram, squares to surface on
	ui.game.dive_in = 0
	ui.act({"type": "travel", "to": "greenreach"})
	ui.game.voyage.erase("hunter")
	load("res://core/dive.gd").start(ui.game)
	ui.act({"type": "hunt"})
	await process_frame
	check(ui.tab == "Helm" and ui.find_child("HuntGrid", true, false) != null and chips(ui, []).any(func(c): return c.get_meta("action").type == "surface"), "the hunt is on the Helm")
	ui.act({"type": "break_off"})
	await process_frame
	check(ui.game.hunt.is_empty() and ui.tab != "Helm", "and it closes")

	ui.game = null                                 # settings: for the next game from the start page, for this one in play
	ui.look_at("setup", true)
	await process_frame
	check(_on_screen(ui, "SETTINGS") and ui.find_child("PresetHard", true, false) != null, "the settings page opens from the start")
	ui.find_child("PresetHard", true, false).pressed.emit()
	await process_frame
	ui.look_at("setup", false)
	ui.start(3)
	check(ui.game.difficulty.preset == "hard", "a new game is played at the setting chosen")
	ui.look_at("setup", true)
	await process_frame
	check(ui.find_child("cashMore", true, false).disabled and not ui.find_child("payMore", true, false).disabled, "starting cash is fixed once the game is on")
	ui.find_child("payMore", true, false).pressed.emit()
	await process_frame
	check(ui.game.difficulty.pay == ui.data.rules.difficulty.presets.hard.pay + 10 and ui.game.difficulty.preset == "custom" and _on_screen(ui, "no figure for custom"), "and pay can be changed")
	var sheet: ScrollContainer = ui.find_child("SettingsPage", true, false)
	check(sheet != null and ui.find_child("SettingsBack", true, false) != null and not sheet.is_ancestor_of(ui.find_child("SettingsBack", true, false)), "the settings scroll, with the way back always in view")
	check(ui.data.rules.difficulty.order.all(func(k): return ui.find_child(k + "More", true, false) != null and Pages.SETTING_NAMES.has(k)), "every figure has its buttons and its name")
	ui._open_title()
	check(ui.title != null, "the title picture opens")
	var key := InputEventKey.new()
	key.pressed = true
	ui._input(key)
	check(ui.title == null, "and any key closes it")
	ui.look_at("setup", false)
	ui.chosen = {}

	ui.start(9)                                    # a job delivered is told on its own card
	var showed: bool = ui.pictures
	ui.pictures = true
	ui.game.dive_in = 0
	ui.game.faults.recycler["in"] = 0
	ui.game.director.asked = 99999
	ui.act({"type": "accept", "job": "j01"})
	ui.act({"type": "travel", "to": "greenreach"})
	ui.look_at("leaving", "")
	ui.act({"type": "wait", "watches": 8})
	await process_frame
	check(not ui.done.is_empty() and _on_screen(ui, "JOB COMPLETE"), "the delivery has its own card")
	ui.look_at("done", {})
	await process_frame
	check(not _on_screen(ui, "JOB COMPLETE"), "and it closes")
	ui.pictures = showed

	ui.start(6)
	ui.game.dive_in = 0
	ui.game.faults.recycler["in"] = 0
	ui.game.director.asked = 99999
	ui.game.history.append({"type": "order", "order": "quiet"})     # has been under before
	ui.act({"type": "accept", "job": "j20"})
	ui.look_at("tab", "Map")
	ui.look_at("port_pick", "rafe")
	await process_frame
	check(_on_screen(ui, "go under and wait for the drone"), "warned before leaving")
	ui.act({"type": "travel", "to": "rafe"})
	ui.act({"type": "wait", "watches": 12})
	await process_frame
	await process_frame
	check(ui.tab == "Helm" and _on_screen(ui, "WAITING FOR THE DRONE") and _on_screen(ui, "Emission Array Receiver") and _on_screen(ui, "Capture the drone"), "at the helm, waiting")
	check(_visible_text(ui, []).is_empty(), "readable")
	check(ui.find_child("DroneWord", true, false) != null and _on_screen(ui, "We're here to catch a drone"), "the crew say what this is for")
	ui.act({"type": "order", "order": "drift"})
	await process_frame
	check(_on_screen(ui, "supposed to be catching this one"), "and say so again to a Captain who drifts away")
	ui.act({"type": "order", "order": "listen"})
	await process_frame
	check(_on_screen(ui, "has worked out the hunter's rhythm") and (_on_screen(ui, "The drone passes")), "and listening tells when")
	scan(ui)


# Remarks as the days pass, meals and sleep, and nothing in any of it about the spy.
func life() -> void:
	var rooms: Array = ui.data.rooms.values().map(func(r): return r.name)
	for line in ui.data.life.remarks + ui.data.spy_case.crew.values().map(func(c): return c.attack):
		check(not rooms.any(func(r): return line.contains(r)) and not ui.data.crew.values().any(func(c): return line.contains(c.name.get_slice(" ", c.name.get_slice_count(" ") - 1))), "names no room or person: " + line)
		check(sea.search(line.to_lower()) == null, "no sea words: " + line)
	var heard: Array = []
	var spies := {}
	for seed_number in [2, 4, 6, 8, 10, 12]:
		ui.start(seed_number)
		spies[ui.game.case.spy] = true
		ui.game.dive_in = 0
		ui.act({"type": "wait", "watches": 4})
		heard.append(ui.remark())
	check(heard.all(func(r): return r != "") and spies.size() > 1, "someone speaks: %s" % [heard.slice(0, 2)])
	ui.start(2)
	var spy: String = ui.game.case.spy
	ui.game.dive_in = 0
	ui.act({"type": "wait", "watches": 4})
	var told: String = ui.remark()
	ui.game.case.spy = ui.data.crew.keys().filter(func(p): return p != spy)[0]
	check(ui.remark() == told and ui.message.contains(told), "whoever the spy is")
	for pair in [["mess", "Eat (one watch)", "You eat in the mess."], ["captain", "Sleep until morning", "You turn in and sleep."]]:
		ui.start(3)
		ui.game.dive_in = 0
		ui.deck_pick = pair[0]
		ui.look_at("tab", "Ship map")
		await process_frame
		var watch: int = ui.game.watch
		var button: Array = chips(ui, []).filter(func(c): return c.text == pair[1])
		check(button.size() == 1, "on the deck plan: " + pair[1])
		if button.is_empty():
			continue
		button[0].pressed.emit()
		check(ui.game.watch > watch and ui.message.begins_with(pair[2]) and ui.game.notes.all(func(n): return n.type == "report"), "time passes, and that is all")


# The names of the pictures on screen, and of the people drawn in the scenes.
func _art(node: Node, out: Array) -> Array:
	if node.is_queued_for_deletion():
		return out
	if node.has_meta("art"):
		out.append(node.get_meta("art"))
		out.append_array(node.get_meta("people", []).map(func(p): return "cutout/" + p))
	for child in node.get_children():
		_art(child, out)
	return out


# Every picture the screens can ask for is there, and none tells what the player has not found.
func pictures() -> void:
	var names: Array = ["ship", "places/dock", "places/market", "places/brig", "places/wreck", "things/drone", "things/hunter",
		"things/ore-carrier", "things/courier", "events/recycler-broken", "events/recycler-patched", "lockers/closed",
		"face/vell", "face/dace", "voyage/sun", "voyage/subspace", "ship-at/wreck", "events/cuffed"]
	names.append_array(load("res://ui/voyage_view.gd").KINDS.map(func(k): return "voyage/" + k))
	names.append_array(ui.data.ports.keys().map(func(p): return "ship-at/" + p))
	names.append_array(["voyage/lane", "events/lanes-open"])
	names.append_array(ui.data.systems.keys().map(func(k): return "systems/" + k))
	for f in ui.data.faults.values():
		if f.picture.has("broken"):
			names.append_array([f.picture.broken, f.picture.patched])
	for id in ui.data.jobs:
		if ui.data.jobs[id].has("decision"):
			names.append("things/job-" + id if ResourceLoader.exists("res://art/pic/things/job-%s.webp" % id) else "things/courier")
	names.append_array(ui.data.rooms.keys().map(func(r): return "rooms/" + r))
	names.append_array(ui.data.pods.keys().map(func(p): return "pods/" + p))
	names.append_array(ui.data.spy_case.incident_pool.map(func(i): return "events/" + i.picture))
	for item in ui.data.spy_case.trace_items:
		names.append_array(["evidence/item-" + item, "evidence/trace-" + item])
	var people: Array = ui.data.crew.keys()
	for post in ui.data.crew:
		names.append("lockers/" + post)
		people.append_array(ui.data.replacements[post].candidates.map(func(c): return c.id))
	for person in people:
		names.append_array(["face/" + person, "cutout/" + person])
	for name in names:
		check(load("res://art/pic/%s.webp" % name) is Texture2D, "picture loads: " + name)

	ui.start(5)
	for i in 3:
		ui.act({"type": "wait", "watches": 6})
	var room: String = ui.game.notes.filter(func(n): return n.type == "report")[0].result.room
	ui.room_pick = room
	ui.look_at("tab", "Ship")
	await process_frame
	var seen: Array = _art(ui, [])
	check("rooms/" + room in seen, "the room is shown")
	check(seen.all(func(n): return not n.begins_with("events/") and not n.begins_with("evidence/") and not n.begins_with("cutout/")),
		"nothing found yet, and nobody drawn: %s" % [seen])
	ui.act({"type": "inspect", "room": room})
	await process_frame
	check(_art(ui, []).any(func(n): return n.begins_with("events/")), "the inspection shows what it found")
	scan(ui)

	ui.person_pick = "teller"
	ui.look_at("tab", "Crew")
	await process_frame
	seen = _art(ui, [])
	check("face/teller" in seen and "cutout/teller" in seen and "rooms/keel" in seen and "lockers/closed" in seen, "face, post and shut locker: %s" % [seen])
	check(seen.all(func(n): return not n.begins_with("evidence/")), "no locker contents before a search")
	ui.act({"type": "search", "person": "teller"})
	await process_frame
	seen = _art(ui, [])
	for item in ui.data.spy_case.crew.teller["items"]:
		check("evidence/item-" + item in seen, "the search shows " + item)
	check("lockers/teller" in seen, "and the open locker")

	ui.look_at("tab", "Officers' Mess")
	await process_frame
	check(_art(ui, []).filter(func(n): return n.begins_with("cutout/")).size() == ui.data.crew.size(), "everyone is in the mess")
	ui.game.gone.append("kovac")
	ui.game.hired.kovac = "varga"
	ui.look_at("tab", "Officers' Mess")
	await process_frame
	seen = _art(ui, [])
	check("cutout/varga" in seen and not "cutout/kovac" in seen, "the one hired stands in their place")


# A picture on leaving port, a button to go on, and nothing else changed by either.
func departures() -> void:
	var View = load("res://ui/voyage_view.gd")
	var kinds := {}
	for from in ui.data.ports:
		for to in ui.data.ports:
			if from != to:
				for seed_number in 4:
					kinds[View.pick(ui.data, seed_number, from, to)] = true
	check(kinds.size() == View.KINDS.size() + 2, "every picture (the sun and the lane are the two besides KINDS) can come up: %s" % [kinds.keys()])
	check(View.pick(ui.data, 1, "haven", "kilnholm") == "sun", "a way past a sun shows it")
	ui.pictures = true
	for to in ["rafe", "kilnholm"]:
		ui.start(9)
		var twin = load("res://core/game.gd").new(ui.data)
		twin.new_game(9)
		twin.apply({"type": "travel", "to": to})
		ui.act({"type": "travel", "to": to})
		await process_frame
		await process_frame
		var view := ui.find_child("Picture", true, false) as Control
		check(view != null and view.size.x > 600 and view.size.y > 300, "a picture, large")
		check(_on_screen(ui, "Bound for " + ui.data.ports[to].name) and chips(ui, []).is_empty(), "told where, with nothing else to press")
		check(_visible_text(ui, []).is_empty(), "readable")
		scan(ui)
		var button := ui.find_child("GoOn", true, false) as Button
		check(button != null, "there is a way on")
		if button == null:
			break
		button.pressed.emit()
		await process_frame
		check(ui.find_child("Picture", true, false) == null and ui.find_child("TabMap", true, false) != null, "then the bridge")
		twin.told = ui.game.told                 # the Log is written by the screen, not by the rules
		check(Save.to_text(ui.game) == Save.to_text(twin), "the picture changes nothing")
		ui.act({"type": "wait", "watches": 1})
		check(ui.find_child("Picture", true, false) == null, "shown once, on leaving")
	ui.pictures = false


# The boarding scene on screen: told what each choice costs, and every choice a button.
func lender_endings() -> void:
	for outcome in ["impounded", "killed", "fell"]:
		ui.start(6)
		load("res://core/verdict.gd").close(ui.game, outcome)
		ui.look_at("tab", "Dock")
		await process_frame
		check(_on_screen(ui, "YOUR JOURNEY IS OVER"), "%s: the ending is told" % outcome)
	for outcome in ui.data.peril.endings:        # the new ways to be lost: each tells its title and shows its picture
		ui.start(6)
		load("res://core/verdict.gd").close(ui.game, outcome)
		ui.look_at("tab", "Dock")
		await process_frame
		check(_on_screen(ui, ui.data.peril.endings[outcome].title), "%s: the ending is told" % outcome)
		check(ui.find_child("Picture", true, false) != null and ui.find_child("MainMenu", true, false) != null or _on_screen(ui, "Main menu"), "%s: it has a picture and a way out" % outcome)


func boarding() -> void:
	ui.start(6)
	ui.game.port = "rafe"
	ui.game.faults.recycler["in"] = 0
	ui.game.director.asked = 99999
	ui.game.dive_in = 0
	ui.act({"type": "accept", "job": "j22"})
	ui.look_at("tab", "Dock")
	ui.act({"type": "travel", "to": "haven"})
	ui.act({"type": "wait", "watches": ui.game.voyage.arrive - ui.game.watch})
	stub.reply = "choose"
	await ui.say("number two")
	check(ui.proposals == [{"type": "decide", "option": 1}], "a typed choice works aboard: %s" % [ui.proposals])
	stub.reply = "none"
	ui._forget()          # take the offered button down again
	ui.refresh()
	for i in 3:
		await process_frame
		await process_frame
		check(ui.tab == "Dock" and _on_screen(ui, "BOARDING: a Consortium ore carrier"), "the scene is up")
		check(_visible_text(ui, []).is_empty(), "readable")
		var bar := ui.find_child("Top", true, false) as Control
		check(bar != null and bar.get_global_rect().end.x <= 1280.0 and chips(ui, []).all(func(c): return c.get_global_rect().end.x <= 1280.0), "nothing off the side of the screen")
		check(_on_screen(ui, "Alongside the ship you've stopped"), "and says where")
		scan(ui)
		var choices: Array = chips(ui, []).filter(func(c): return c.get_meta("action").type == "decide")
		check(choices.size() == [3, 2, 2][i], "its choices: %d" % choices.size())
		if choices.is_empty():
			return
		choices[1].pressed.emit()
	check(ui.game.deciding.is_empty() and ui.message.contains("back aboard"), "and back: " + ui.message)


func deck_order(page: Node) -> Array:
	var out: Array = []
	for child in page.get_children():
		if child.name in ["Deck", "Scene", "Parts"]:
			out.append(str(child.name))
		elif child.find_children("*", "Button", true, false).any(func(b): return b.text.begins_with("Go to this room's records")):
			out.append("records")
	return out


# The game now open is the one saved, but for the number each loading gives it (game.gd, "again").
func _as_saved(ui, text: String) -> bool:
	var last: Dictionary = ui.game.history[-1]
	var same = Save.from_text(text, ui.data).game
	return last.type == "again" and same.apply(last.duplicate()) == "" and Save.to_text(same) == Save.to_text(ui.game)


# The page before a fight the Captain starts: how many are waiting, who goes, and the way back.
func get_ready() -> void:
	ui.start(6)
	ui.pictures = true
	var game = ui.game
	game.chapter = {"closed": 1, "day": 1}
	game.voyage = {}
	game.port = ui.data.dossier.leaders.orrey.port
	game.visit = game.new_visit()
	game.visit["black"] = 1
	game.pods = ["brig"]
	game.waking = {"day": 1, "stage": 0, "picked": [], "done": 1}
	game.passenger = {"asked": 1}
	game.dossier = {"brief": "", "closed": 0, "orders": 0, "held": 0, "seen": [{"leader": "orrey", "way": "bar", "day": 0, "told": true}, {"leader": "orrey", "way": "dispatch", "day": 0, "told": true}]}
	game.cash = 5000
	var move := {"type": "take_host", "way": "night"}
	ui.act(move)
	await process_frame
	check(ui.find_child("ReadyPage", true, false) != null and game.fight.is_empty(), "first, who goes")
	check(ui.ready_with.size() == 2 and _on_screen(ui, "There are 3 people on guard"), "the usual two, and three guards")
	check(ui.find_child("ReadyGo", true, false).text.begins_with("Go in with Okoye") or ui.find_child("ReadyGo", true, false).text.contains("Okoye"), "the button names them")
	for who in ["rauth", "teller", "kovac", "okoye"]:
		if not who in ui.ready_with:
			ui.find_child("Take_" + who, true, false).pressed.emit()
			await process_frame
	check(ui.ready_with.size() == 4 and _on_screen(ui, "There are 5 people on guard"), "all four can go, and two more guards come out")
	ui.find_child("ReadyNot", true, false).pressed.emit()
	await process_frame
	check(ui.find_child("ReadyPage", true, false) == null and ui.ready_for.is_empty() and game.fight.is_empty(), "Not yet goes back")
	ui.act(move)
	for who in ui.ready_with.duplicate():
		ui.ready_toggle(who)
	check(ui.find_child("ReadyGo", true, false).text == "Go in alone", "or nobody")
	ui.look_at("ready_for", {})
	ui.game.duel = {}
	ui.act({"type": "wait", "watches": 1})
	check(ui.ready_for.is_empty(), "no such page for anything else")
	ui.pictures = false


# The Save and load screen: save points with a comment, the quick saves with what they were before, and the ship's own.
func save_points() -> void:
	var Saves = load("res://ui/saves.gd")
	for path in Saves.points(ui):
		DirAccess.remove_absolute(path)
	for slot in 3:
		DirAccess.remove_absolute(ui.save_path(slot + 1))
		DirAccess.remove_absolute(Saves.before(ui.save_path(slot + 1)))
	ui.start(6)
	ui.find_child("Saves", true, false).pressed.emit()
	await process_frame
	check(ui.find_child("SavesPage", true, false) != null and _on_screen(ui, "You haven't made any yet"), "the screen opens from the bottom row")
	var line: LineEdit = ui.find_child("SaveComment", true, false)
	line.text = "Before Tollhouse"
	line.text_changed.emit(line.text)
	var before: String = Save.to_text(ui.game)
	ui.find_child("AddPoint", true, false).pressed.emit()
	ui.add_point()
	await process_frame
	var all: Array = Saves.points(ui)
	check(all.size() == 2 and _on_screen(ui, "Before Tollhouse"), "two save points, neither over the other, and the comment is shown")
	var mine: String = all.filter(func(p): return Saves.about(ui, p).comment != "")[0]
	var year: String = str(Time.get_datetime_dict_from_system().year)
	check(_on_screen(ui, year) and _on_screen(ui, Words.watch(ui.game.watch).capitalize()) and _on_screen(ui, "cr."), "with the date and time, the day and watch, and the money")
	check(Save.to_text(ui.game) == before and Save.to_text(Save.read(mine, ui.data).game) == before, "the comment plays no part in the game")
	ui.look_at("saves_edit", mine)
	ui.find_child("EditComment", true, false).text = "The night \"raid\""
	ui.find_child("KeepComment", true, false).pressed.emit()
	await process_frame
	check(Saves.about(ui, mine).comment == "The night \"raid\"" and Save.to_text(Save.read(mine, ui.data).game) == before, "a comment can be changed, and the game in it is as it was")
	ui.look_at("saves", false)
	ui.save_slot(1)
	ui.act({"type": "wait", "watches": 1})
	ui.save_slot(1)
	ui.open_saves()
	check(ui.find_child("LoadBefore1", true, false) != null and ui.find_child("LoadQuick2", true, false).disabled, "a quick save saved over can still be loaded")
	ui.find_child("LoadBefore1", true, false).pressed.emit()
	await process_frame
	check(not ui.saves and _as_saved(ui, before), "and it's the game from before")
	ui.open_saves()
	var later: Array = ui.find_children("*", "Button", true, false).filter(func(b): return b.get_meta("point", "") == mine)
	later[0].pressed.emit()
	await process_frame
	check(not ui.saves and _as_saved(ui, before), "a save point loads")
	ui.open_saves()
	ui.look_at("saves_delete", mine)
	check(FileAccess.file_exists(mine), "Delete asks first")
	ui.find_child("DeleteYes", true, false).pressed.emit()
	check(not FileAccess.file_exists(mine) and Saves.points(ui).size() == 1, "and then deletes that one only")
	var bad: String = Saves.dir(ui).path_join("point-bad.json")
	var file := FileAccess.open(bad, FileAccess.WRITE)
	file.store_string("nonsense")
	file.close()
	ui.refresh()
	check(_on_screen(ui, "This save is damaged"), "a damaged file is said to be one")
	DirAccess.remove_absolute(bad)
	ui.game.deciding = {"job": "x"}
	check(not ui.can_save(), "not in the middle of something")
	ui.game = null
	ui.refresh()
	check(_on_screen(ui, "LOAD A GAME") and ui.find_child("AddPoint", true, false) == null, "from the first page it only loads")
	ui.look_at("saves", false)
	DirAccess.remove_absolute(ui.save_path(1))


# With a reason to arrive unseen, the silent run is the first button, in dark red, and the open way is said to be open.
func silent_first() -> void:
	ui.start(6)
	ui.game.voyage = {}
	ui.game.dive_in = 0
	ui.game.standing[ui.data.ports.greenreach.faction] = -2
	ui.look_at("tab", "Map")
	ui.look_at("port_pick", "greenreach")
	var dark := find_chip({"type": "travel", "to": "greenreach", "dark": true})
	var open := find_chip({"type": "travel", "to": "greenreach"})
	check(dark != null and open != null and ui.find_child("Openly", true, false) != null, "both ways are offered, and the open one is called so")
	if dark == null or open == null:
		return
	check(dark.get_parent().get_index() < open.get_parent().get_index(), "the silent run comes first")
	check(dark.get_theme_stylebox("normal").bg_color.r > 0.25 and dark.get_theme_stylebox("normal").bg_color.g < 0.1 and not open.has_theme_stylebox_override("normal"), "and it's dark red")
	check(chips(ui, []).filter(func(c): return c.get_meta("action").get("dark", false)).size() == 1, "offered once")
	ui.act({"type": "travel", "to": "greenreach"})
	for k in ["hunter", "raider", "patrol"]:
		ui.game.voyage.erase(k)
	ui.look_at("tab", "Dock")
	check(ui.find_child("GoUnder", true, false) != null and _on_screen(ui, "they'll see you arrive at Greenreach"), "set out openly, there's still a way to go under")


# The Crew page has a button only when there's something to do with it: a clue to look into, then a word to be had.
func crew_clues() -> void:
	ui.start(6)
	ui.game.chapter = {"closed": 1, "day": 1}
	ui.game.matters = {"open": {"kovac": {"kind": "ration", "day": ui.game.day(), "tried": 0, "known": false}}, "calm": {}, "seen": ui.game.day()}
	ui.look_at("tab", "Dock")
	check(not ui.find_children("*", "Button", true, false).any(func(b): return b.text == "Crew *"), "no star for a trouble nobody has noticed")
	ui.look_at("tab", "Crew")
	ui.look_at("person_pick", "kovac")
	check(not _on_screen(ui, "Look over") and not _on_screen(ui, "Have a") and ui.find_child("CrewClue", true, false) == null, "nothing to press when nothing is known to be wrong")
	ui.game.matters.open.kovac["clue"] = ["rauth", "kovac", "okoye"]
	ui.refresh()
	check(_on_screen(ui, "Rauth, Kovac or Okoye") and _on_screen(ui, "Kovac *") and _on_screen(ui, "Look over Kovac's room") and not _on_screen(ui, "quiet word"), "a clue says who it could be, and their rooms can be looked over")
	ui.look_at("person_pick", "teller")
	check(not _on_screen(ui, "Look over Teller") and not _on_screen(ui, "Teller *"), "nobody else's")
	ui.act({"type": "check_room", "post": "rauth"})
	check(_on_screen(ui, "Kovac or Okoye") and _on_screen(ui, "Leave the next until tomorrow"), "one room a day, and it's between the two who are left")
	ui.game.matters.erase("checked")
	ui.look_at("person_pick", "kovac")
	ui.act({"type": "check_room", "post": "kovac"})
	check(ui.find_child("CrewClue", true, false) == null and _on_screen(ui, "Have a quiet word with Kovac") and not _on_screen(ui, "Look over"), "found: now there's a word to be had")


# The Ship map shows what was bought: the parts, as built or better, and the bays.
func ship_parts() -> void:
	var View = load("res://ui/deck_view.gd")
	check(View.PARTS.keys().all(func(id): return ui.data.rules.upgrades.has(id)) and ui.data.rules.upgrades.keys().all(func(id): return View.PARTS.has(id)), "every part that can be bought is on the ship")
	for id in View.PARTS:
		check(View.art(View.PARTS[id][0] + "-old") != null and View.art(View.PARTS[id][0] + "-new") != null, "drawn as built and as bought: " + id)
	ui.start(6)
	ui.game.chapter = {"closed": 1, "day": 1}
	ui.look_at("tab", "Ship map")
	check(_on_screen(ui, "Parts (0 of 11 are better ones)") and _on_screen(ui, "Bay 1: empty") and _on_screen(ui, "Bay 2: not opened"), "a ship as it was built")
	ui.find_child("Part_lean_drive", true, false).pressed.emit()
	check(_on_screen(ui, "for 1200 cr") and _on_screen(ui, "Tinker") and not _on_screen(ui, "Ship records from here"), "a part says what could replace it, and where")
	ui.game.port = "kilnholm"
	ui.game.visit = ui.game.new_visit()
	ui.game.cash = 9000
	var plain: Texture2D = ui.find_child("Part_lean_drive", true, false).texture_normal
	ui.act({"type": "upgrade", "part": "lean_drive"})
	ui.act({"type": "fit", "pod": "cargo"})
	ui.look_at("tab", "Ship map")
	check(ui.find_child("Part_lean_drive", true, false).texture_normal != plain and _on_screen(ui, "Parts (1 of 11 are better ones)") and _on_screen(ui, "It's yours, and it's fitted."), "a part that was bought looks different and says so")
	check(_on_screen(ui, "being fitted") and not _on_screen(ui, "Bay 1: empty"), "a pod the yard is still fitting")
	await process_frame
	for node in ui.find_child("Deck", true, false).find_children("*", "Label", true, false):
		if "being fitted" in node.text:
			check(node.size.x <= 82 and node.size.y <= 58, "its name stays in its bay: %s" % node.size)
	ui.find_child("Card_padded_vests", true, false).pressed.emit()
	check(_on_screen(ui, "Crew's jackets") and _on_screen(ui, "You can have it done at"), "the cards can be picked too")
	await process_frame
	await process_frame
	var deck: Control = ui.find_child("Deck", true, false)
	check(_visible_text(ui, []).is_empty() and View.SIZE.x <= 1120 and _on_screen(ui, "not to scale"), "all readable, and no wider than the page")
	check(ui.find_child("Told", true, false).get_parent() == deck.get_parent() and ui.find_child("Told", true, false).text == ui.message, "the messages are under the ship, which has the whole width")
	for id in View.PARTS:
		var box: Rect2 = View.PARTS[id][2]
		check(Rect2(Vector2.ZERO, View.SIZE).encloses(box) and View.PLACES.values().all(func(r): return not r.intersects(box) or box.position.y >= r.position.y + 36), id + " covers no room's name")
	ui.find_child("Room_mess", true, false).pressed.emit()
	check(ui.part_pick == "" and _on_screen(ui, ui.data.rooms.mess.holds), "and back to a room")
	var had: Array = ui.game.pods.duplicate()
	for id in ui.data.pods:                      # every pod can be looked into, and the one that hangs outside too
		ui.game.pods = [id]
		ui.refresh()
		ui.find_child("Inside_" + id, true, false).pressed.emit()
		check(ui.find_child("PodHead", true, false) != null and load("res://ui/pages.gd").art("rooms/pod-" + id) != null, "inside: " + id)
		if ui.data.pods[id].bays > 0:
			check(ui.find_child("Pod_" + id, true, false).disabled, "it's picked on the ship as well: " + id)
	ui.game.pods = had
	ui.refresh()
	check(ui.find_child("PodHead", true, false) == null and _on_screen(ui, ui.data.rooms.mess.holds), "a pod that's gone can't be looked into")
	var met = ui.game.moons
	ui.game.moons = {"met": ["hollow", "mirror"]}
	ui.look_at("deck_pick", "keel")
	ui.look_at("part_pick", "")
	check(ui.find_child("New_keel", true, false) != null and ui.find_child("NewDrive", true, false) != null, "Mirror's drive is in the keel")
	ui.game.moons = met
	ui.look_at("deck_pick", "mess")
	check(ui.find_child("New_keel", true, false) == null, "and not before")
	var order: Array = deck_order(ui.find_child("Deck", true, false).get_parent())
	check(order == ["Deck", "Scene", "records", "Parts"], "the ship, the room's picture, the way to its records, then the parts: %s" % [order])


# Film clips over pictures (plan-g43): which clip comes next, the Videos setting, and that every clip belongs to a picture the game has.
func videos() -> void:
	var c := ["a", "b", "c"]
	check(Clips.choose(c, -1, {}, "always") == "a" and Clips.choose(c, 0, {}, "always") == "b" and Clips.choose(c, 2, {}, "always") == "a", "the clips of one picture are shown in turn")
	check(Clips.choose(c, -1, {"a": true}, "first") == "b" and Clips.choose(c, -1, {"a": true, "b": true, "c": true}, "first") == "" and Clips.choose(c, -1, {}, "off") == "", "First time only skips the seen, Off shows none")
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/videos.json"))
	var bad: Array = []
	for pic in data.clips:
		if not ResourceLoader.exists("res://art/pic/%s.webp" % pic.split("@")[0]):
			bad.append(pic)
	check(bad.is_empty(), "every clip belongs to a picture the game has: " + str(bad.slice(0, 6)))
	var files: Array = Array(DirAccess.get_files_at("res://art/video/"))
	var listed: Array = []
	for pic in data.clips:
		for name in data.clips[pic]:
			listed.append_array(Array(name.split("+")))
	check(files.all(func(f): return not f.ends_with(".ogv") or f.trim_suffix(".ogv") in listed), "every clip file is listed in videos.json")
	ui.game = null
	ui.setup = true
	ui.refresh()
	await process_frame
	check(ui.find_child("VideosAlways", true, false) != null and ui.find_child("VideosFirsttimeonly", true, false) != null and ui.find_child("VideosOff", true, false) != null, "the settings page has the Videos choice")
	check(ui.find_child("VideosReplay", true, false) != null and not Clips.replay, "replaying on scroll-back is a setting and is off by default")
	ui.setup = false


# The credits name every model the game was made with, and show the Stability AI line and the licence texts.
# The game keeps its own rests: the newest five, one per place and day.
func autosave() -> void:
	for n in range(1, ui.AUTOSAVES + 2):       # earlier tests have made some
		DirAccess.remove_absolute(ui.auto_path(n))
	ui.start(4242)
	check(FileAccess.file_exists(ui.auto_path(1)), "a new game is autosaved")
	var first: String = Save.to_text(ui.game)
	check(FileAccess.get_file_as_string(ui.auto_path(1)) == first, "the autosave is the game as it stands")
	var day: int = ui.game.day()
	ui.act({"type": "wait", "watches": 1})
	if ui.game.day() == day:      # a game may begin late in a day
		check(not FileAccess.file_exists(ui.auto_path(2)), "the same place and day overwrites the newest")
	for i in 3:
		ui.act({"type": "wait", "watches": ui.game.WATCHES_PER_DAY})
	check(FileAccess.file_exists(ui.auto_path(2)), "a new day keeps the one before")
	check(FileAccess.get_file_as_string(ui.auto_path(1)) == Save.to_text(ui.game) or not ui.game.dive.is_empty() or not ui.game.deciding.is_empty() or not ui.game.ending.is_empty(), "the newest autosave is the latest rest")
	for i in 12:
		ui.act({"type": "wait", "watches": ui.game.WATCHES_PER_DAY})
	check(not FileAccess.file_exists(ui.auto_path(ui.AUTOSAVES + 1)), "no more than five are kept")
	if FileAccess.file_exists(ui.auto_path(2)):
		var older: String = FileAccess.get_file_as_string(ui.auto_path(2))
		ui.load_auto(2)
		check(_as_saved(ui, older), "an autosave loads back as it was")
	ui.look_at("tab", "Dock")
	ui.game = null
	ui.refresh()
	check(ui.find_children("*", "Button", true, false).any(func(b): return b.text == "Continue" and not b.disabled), "the first page offers Continue")


func credits() -> void:
	ui.game = null
	ui.credits = true
	ui.refresh()
	await process_frame
	var powered := ui.find_child("Powered", true, false) as Label
	check(powered != null and powered.text == "Powered by Stability AI", "the credits say Powered by Stability AI")
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/credits.json"))
	var ids: Array = []
	for section in data.sections:
		for model in section.get("models", []):
			ids.append(model.id)
	for entry in JSON.parse_string(FileAccess.get_file_as_string("res://art/pictures.json")):
		var model: String = entry.get("model", "")
		check(model == "" or ids.any(func(id): return model.contains(id.get_slice("/", 1).get_slice("-2509", 0))), "a picture model is in the credits: " + model)
	check("stabilityai/stable-audio-open-1.0" in ids, "the music model is in the credits")
	check(FileAccess.file_exists("res://legal/NOTICE.txt") and FileAccess.file_exists("res://legal/stability-ai-community-license.md"), "the licence files ship with the game")
	check(_on_screen(ui, "Z-Image Turbo") and _on_screen(ui, "Anthropic"), "the credits name the picture model and Claude")
	ui.legal = "engine"
	ui.refresh()
	await process_frame
	check(_on_screen(ui, "MIT") or _on_screen(ui, "Copyright"), "the engine licence shows")
	ui.legal = ""
	ui.credits = false
	ui.refresh()
	check(ui.find_child("Credits", true, false) != null, "the first page has a Credits button")


# The player guide opens from the first page, from play, and from the Help tab, and goes back to where it came from.
func guide_page() -> void:
	var sections: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/guide.json")).sections
	ui.game = null
	ui.guide = false
	ui.refresh()
	await process_frame
	var button: Node = ui.find_child("Guide", true, false)
	check(button != null and ui.find_child("Settings", true, false) != null and button.get_parent() == ui.find_child("Settings", true, false).get_parent(), "the first page has a Guide button beside Settings")
	button.pressed.emit()
	await process_frame
	check(ui.guide and _on_screen(ui, "PLAYER GUIDE") and sections.all(func(sec): return ui.find_child("Go_" + sec.id, true, false) != null and ui.find_child("Head_" + sec.id, true, false) != null), "the guide lists and shows every section")
	for sec in sections:
		check(sec.picture == "" or ui.find_child("Shot_" + sec.id, true, false) != null, "%s: its picture is shown" % sec.id)
	for sec in sections:
		for entry in sec.get("entries", []):
			check(ui.find_child("GoTo_" + entry.title.validate_node_name(), true, false) != null and _on_screen(ui, entry.text.left(60)), "%s: shown, with a button to it" % entry.title)
	ui.find_child("Go_" + sections[3].id, true, false).pressed.emit()
	await process_frame
	ui.find_child("GuideBack", true, false).pressed.emit()
	await process_frame
	check(not ui.guide and ui.find_child("New", true, false) != null, "Back returns to the first page")
	ui.start(6)
	ui.intro = false
	ui.story = -1
	ui.tab = "Dock"
	ui.refresh()
	await process_frame
	ui.find_child("Guide", true, false).pressed.emit()
	await process_frame
	check(ui.guide and _on_screen(ui, "Reading the map"), "the guide opens from the Dock page in play")
	ui.find_child("GuideBack", true, false).pressed.emit()
	await process_frame
	check(not ui.guide and ui.game != null and ui.tab == "Dock", "and goes back to the game")
	ui.tab = "Help"
	ui.refresh()
	await process_frame
	check(ui.find_child("GuideFromHelp", true, false) != null, "the Help tab offers the guide")
	ui.find_child("GuideFromHelp", true, false).pressed.emit()
	await process_frame
	check(ui.guide and ui.tab == "Help", "and opens it")
	ui.guide = false
	ui.game = null
	ui.refresh()


# G55: a second job from the Dock and from the Map, with the reasons a job cannot be taken, and the list on the Jobs tab.
func two_jobs_page() -> void:
	var base: Dictionary = ui.data.jobs.j01
	for spec in [["tz1", base.to_port, 4, 5, 400], ["tz2", "rafe", 2, 1, 300], ["tz3", base.to_port, 10, 5, 900]]:
		var entry: Dictionary = base.duplicate(true)
		entry.merge({"id": spec[0], "to_port": spec[1], "crates": spec[2], "days_allowed": spec[3], "pay": spec[4]}, true)
		ui.data.jobs[spec[0]] = entry
	ui.start(6)
	ui.intro = false
	ui.story = -1
	ui.game.voyage = {}
	ui.tab = "Dock"
	ui.refresh()
	await process_frame
	check(ui.find_child("Refused_tz2", true, false) == null, "with nothing in hand, nothing is refused on the page")
	ui.act({"type": "accept", "job": "j01"})
	await process_frame
	check(ui.find_child("Refused_tz2", true, false) != null and ui.find_child("Refused_tz3", true, false) != null and ui.find_child("Refused_tz1", true, false) == null, "with a job in hand the Dock shows why the others cannot be taken")
	check(_on_screen(ui, "in time") and _on_screen(ui, "enough room in the hold"), "in words")
	ui.look_at("tab", "Jobs")
	await process_frame
	check(ui.find_child("WorkHere", true, false) != null and ui.find_child("MapTake_tz1", true, false) != null and ui.find_child("MapTake_tz3", true, false) == null, "the Jobs page lists the work here too, with Take it only where it can be taken")
	check(_on_screen(ui, "in time") and _on_screen(ui, "enough room in the hold"), "and the reasons for the rest")
	var held_job: Dictionary = ui.game.job
	ui.game.job = {}
	ui.game.cargo["water"] = 16
	ui.look_at("tab", "Dock")
	await process_frame
	check(ui.find_child("Refused_tz1", true, false) != null and _on_screen(ui, "If you sell 4 crates of your own goods"), "with no job but a full hold, the jobs still show, and what would make room")
	ui.game.cargo.erase("water")
	ui.game.job = held_job
	ui.refresh()
	await process_frame
	check(ui.find_child("DirectionHint", true, false) != null and _on_screen(ui, "In your direction"), "a job that goes where a job in hand goes says it is in your direction")
	ui.game.difficulty["preset"] = "hard"
	ui.refresh()
	await process_frame
	check(ui.find_child("DirectionHint", true, false) == null, "and not on the hard setting")
	ui.game.difficulty["preset"] = "normal"
	ui.tab = "Map"
	ui.port_pick = base.to_port
	ui.refresh()
	await process_frame
	check(ui.find_child("MapTake_tz1", true, false) != null and ui.find_child("MapJob_tz3", true, false) != null and ui.find_child("MapTake_tz3", true, false) == null, "the Map lists the jobs that go to the place picked, with Take it where it can be taken")
	check(ui.find_child("PlaceAbout", true, false) != null and _on_screen(ui, ui.data.places.places[base.to_port].world), "the Map says what the place picked is like")
	check(ui.find_child("JobsByPlace", true, false) != null and _on_screen(ui, "(your direction)"), "and where the jobs on offer go, with those in the Captain's direction marked")
	check(_on_screen(ui, "Jobs from %s to %s" % [ui.data.ports[ui.game.port].name, ui.data.ports[base.to_port].name]), "and says from where to where")
	var none: Array = ui.data.ports.keys().filter(func(p): return p != ui.game.port and not Jobs.candidates(ui.game).any(func(o): return o.to_port == p))
	ui.port_pick = none[0]
	ui.refresh()
	await process_frame
	check(ui.find_child("NoJobsTo", true, false) != null, "with none to a place, it says so")
	ui.tab = "Dock"
	ui.refresh()
	await process_frame
	check(ui.find_child("FromTo_tz1", true, false) != null and ui.find_child("MapBack", true, false) == null, "a job on the Dock says where it starts and ends")
	ui.show_place("citadel")
	await process_frame
	check(ui.tab == "Map" and ui.find_child("MapBack", true, false) != null, "Show on map has a way back")
	ui.look_at("map_lanes", true)
	await process_frame
	if ui.find_child("Lanes", true, false) != null:
		check(ui.find_child("Lanes", true, false).picked_port == "citadel" and ui.find_child("Whereabouts", true, false) != null, "zoomed out, the job's place is marked, and the ship's")
	ui.find_child("MapBack", true, false).pressed.emit()
	await process_frame
	check(ui.tab == "Dock" and ui.map_back.is_empty() and ui.port_pick == "" and not ui.map_lanes, "and it goes back to the job")
	ui.show_place("citadel")
	ui.look_at("tab", "Market")
	ui.look_at("tab", "Map")
	await process_frame
	check(ui.find_child("MapBack", true, false) == null, "opened by its own tab, the Map has nowhere to go back to")
	var kept: Array = [ui.game.dossier, ui.game.watch, ui.game.chapter, ui.game.career]          # a story left lying: a buoy on the Dock and in the bar
	if ui.game.chapter.is_empty():
		ui.game.chapter = {"outcome": "caught", "day": ui.game.day()}
	if ui.game.career.is_empty():                # Command's offer comes first
		ui.game.career = {"id": "trader", "day": 0}
	ui.game.dossier = {"brief": "orrey", "seen": []}
	ui.game.watch += 60 * 4
	for tab in ["Dock", "Bar"]:
		ui.look_at("tab", tab)
		await process_frame
		check(ui.find_child("Buoy", true, false) != null and _on_screen(ui, "Tollhouse"), "a message buoy is waiting: " + tab)
	ui.find_child("Buoy", true, false).find_child("OnMap*", true, false).pressed.emit()
	await process_frame
	check(ui.tab == "Map" and ui.port_pick == "tollhouse", "and its button shows the place")
	ui.look_at("tab", "Dock")
	await process_frame
	var watch: int = ui.game.watch
	ui.find_child("ClearMessage", true, false).pressed.emit()
	await process_frame
	check(ui.find_child("Buoy", true, false) == null and ui.find_child("ClearMessage", true, false) == null and ui.game.watch == watch and ui.message.contains("put the message away"), "a message can be cleared, and it takes no time")
	ui.game.watch += 12 * 4
	ui.refresh()
	await process_frame
	check(ui.find_child("Buoy", true, false) != null, "and twelve days on, somebody asks again")
	ui.game.matters.erase("put_away")
	ui.game.dossier = kept[0]
	ui.game.watch = kept[1]
	ui.game.chapter = kept[2]
	ui.game.career = kept[3]
	ui.leave_map()
	ui.look_at("tab", "Map")
	ui.map_back = {}
	await process_frame
	var was: bool = ui.pictures
	ui.pictures = true
	ui.game.cash += 1000
	ui.game.debts = {}
	var clock: int = ui.game.watch
	while Pages.night_out(ui.game).is_empty():       # an evening that somebody tells you about
		ui.game.watch += 4
	ui.game.next_treat = ui.game.day()
	for f in ui.game.notoriety:
		ui.game.notoriety[f] = 0
	ui.act({"type": "treat"})
	await process_frame
	check(ui.find_child("Night", true, false) != null, "a night on the town has its card")
	ui.find_child("CarryOn", true, false).pressed.emit()
	await process_frame
	check(ui.find_child("Night", true, false) == null, "and Carry on goes back")
	while not Pages.night_out(ui.game).is_empty():   # and one that nobody does
		ui.game.watch += 4
	ui.game.next_treat = ui.game.day()
	ui.act({"type": "treat"})
	await process_frame
	check(ui.done.is_empty() and ui.find_child("Night", true, false) == null and Pages.night_notice(ui.game) in ui.message, "some nights there's only a line about it")
	while Pages.night_out(ui.game).is_empty():
		ui.game.watch += 4
	for f in ui.game.notoriety:                 # known everywhere: sooner or later there's trouble
		ui.game.notoriety[f] = 4
	for n in 60:
		ui.game.next_treat = ui.game.day()
		ui.game.cash = 5000
		ui.done = {}
		ui.act({"type": "treat"})
		if not ui.game.fight.is_empty():
			break
	check(not ui.game.fight.is_empty() and ui.done.is_empty() and ui.tab == "Fight", "a night that ends in a fight goes straight to it")
	ui.game.fight = {}
	for f in ui.game.notoriety:
		ui.game.notoriety[f] = 0
	ui.done = {"night": Pages.night_out(ui.game)}
	ui.game.watch = clock             # the offers below are of the day this began
	ui.pictures = was
	ui.refresh()
	await process_frame
	ui.find_child("CarryOn", true, false).pressed.emit()
	await process_frame
	ui.tab = "Map"
	ui.port_pick = base.to_port
	ui.refresh()
	await process_frame
	ui.find_child("MapTake_tz1", true, false).pressed.emit()
	await process_frame
	check(ui.game.matters.get("jobs", []).size() == 1, "and Take it there takes it")
	ui.tab = "Jobs"
	ui.refresh()
	await process_frame
	check(ui.find_child("AlsoInHand", true, false) != null, "the Jobs tab lists the second")
	ui.tab = "Dock"
	ui.refresh()
	await process_frame
	check(_on_screen(ui, "You're also carrying"), "and so does the Dock")
	for id in ["tz1", "tz2", "tz3"]:
		ui.data.jobs.erase(id)
	ui.game = null
	ui.refresh()


# G56: trouble aboard while running silent: the trouble, who would know it, and an order to send each person.
func trouble_page() -> void:
	var Troubles = load("res://core/troubles.gd")
	ui.start(6)
	ui.intro = false
	ui.story = -1
	var g = ui.game
	g.chapter = {"outcome": "x"}
	g.voyage = {"to": "haven", "from": "rafe", "arrive": g.watch + 40, "left": g.watch}
	g.dive = {"turn": 0, "search": 0, "heat": 0, "offset": 1, "known": 1}
	g.chapter = {}
	ui.look_at("tab", "Helm")
	await process_frame
	check(ui.find_child("TroubleHead", true, false) == null, "no trouble, no trouble box")
	Troubles.start(g, "fire")
	ui.refresh()
	await process_frame
	check(ui.find_child("TroubleHead", true, false) != null and ui.find_child("Send_teller", true, false) != null and ui.find_child("Send_okoye", true, false) != null, "trouble aboard: the page names it and offers each person")
	check(_on_screen(ui, "If you send someone, that's your turn") and _on_screen(ui, "Chief Engineer"), "and says who would know")
	ui.find_child("Send_teller", true, false).pressed.emit()
	await process_frame
	check(not Troubles.is_open(g) and ui.find_child("TroubleHead", true, false) == null, "sending the engineer mends it and the box goes")
	Troubles.start(g, "fight", ["teller", "kovac"])
	ui.refresh()
	await process_frame
	check(ui.find_child("Send_teller", true, false) == null and ui.find_child("Send_rauth", true, false) != null, "the two who fight are not offered")
	ui.game.dive = {}
	ui.game.voyage = {}
	ui.refresh()


# G58: a trip in progress says how to go on, and the report button writes a file.
func journey_page() -> void:
	ui.start(6)
	ui.intro = false
	ui.story = -1
	var g = ui.game
	g.apply({"type": "travel", "to": "greenreach"})
	ui.look_at("leaving", "")
	for tab in ["Dock", "Helm"]:
		ui.look_at("tab", tab)
		await process_frame
		check(ui.find_child("ContinueJourney", true, false) != null and _on_screen(ui, "You're still travelling"), "%s: a trip in progress says how to go on" % tab)
	ui.look_at("tab", "Dock")
	await process_frame
	ui.find_child("ContinueJourney", true, false).pressed.emit()
	await process_frame
	check(ui.game.voyage.is_empty() and ui.game.port == "greenreach", "Continue the journey brings the ship in")
	var path: String = ui.report_fault()
	check(path != "" and FileAccess.file_exists(path), "the report button writes a file")
	var body := FileAccess.get_file_as_string(path)
	check(body.contains("what the player saw") and body.contains("[button] Wait one watch") and body.contains("tab: "), "with the screen as it was")
	check(ui.find_child("Report", true, false) != null, "the report button is in the bar")
	DirAccess.remove_absolute(path)


# The music follows the screen and the story, and changes nothing in the game.
func music() -> void:
	const Music = preload("res://ui/music.gd")
	var made: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://audio/music.json"))
	check(Music.STINGS.values().all(func(n): return made.has("sting_" + n)) and made.has("sting_distress"), "every sound named for an event has been made")
	ui.game = null
	check(Music.mood_for(ui) == "title", "the first page has the title music")
	ui.start(6)
	ui.intro = false
	ui.tab = "Map"
	check(Music.mood_for(ui) == "warp_map", "the map has the map music")
	ui.tab = "Market"
	check(Music.mood_for(ui) == "market", "the market has the market music")
	ui.game.voyage = {}
	ui.game.port = "haven"
	ui.tab = "Bar"
	check(Music.mood_for(ui) == "room_bar", "a bar has the lively music")
	ui.game.port = "sanctum"
	check(Music.mood_for(ui) == "room_garden", "a garden has the calm music")
	ui.game.port = "haven"
	ui.tab = "Crew"
	check(Music.mood_for(ui) == "crew_bed", "the crew pages are quiet")
	ui.tab = "Ship"
	check(Music.mood_for(ui) == "bridge_idle", "the ship page has the ship music")
	ui.game.faults.recycler["broken"] = true
	check(Music.mood_for(ui) == "damage", "a broken recycler changes the ship page music")
	ui.game.faults.recycler["broken"] = false
	ui.game.cash = 0
	ui.tab = "Dock"
	check(Music.mood_for(ui) == "risk", "no money at the dock is a risk")
	ui.game.cash = 5000
	ui.game.dive = {"turn": 0}
	check(Music.mood_for(ui) == "dive", "under: the hushed music")
	ui.game.dive = {}
	ui.game.deciding = {"late": 0, "step": 0}
	check(Music.mood_for(ui) == "battle", "alongside a snared ship: battle music")
	ui.game.deciding = {}
	ui.game.duel = {"turn": 0}
	check(Music.mood_for(ui) == "battle", "and in a duel")
	ui.game.duel = {}
	ui.game.hunt = {"turn": 0}
	check(Music.mood_for(ui) == "stalk", "hunting")
	ui.game.hunt = {}
	ui.game.deciding = {}
	ui.sound.plan = {"sting_alert": ["sting_alert_1"], "alert": ["alert_1"]}
	var saved := Save.to_text(ui.game)
	ui.sound.react([{"kind": "hunter"}])
	ui.sound.follow(ui)
	check(Save.to_text(ui.game) == saved, "the music reads the game and never changes it")
	ui.sound.plan = {}


# Someone held for a warrant can be handed over from the Dock too, and the Dock says so.
func dock_hand_over() -> void:
	ui.start(6)
	var w: Dictionary = ui.data.bounty.warrants[0]
	ui.game.port = w.from
	ui.game.prisoner = {"day": ui.game.day(), "id": w.id}
	ui.look_at("tab", "Dock")
	await process_frame
	await process_frame
	check(_on_screen(ui, "Hand them over here") and _on_screen(ui, "Hand over " + w.name), "the Dock tells of the prisoner to hand over, with the button")


# The settle-in question on the Dock, the Test Save button, and the quick storyline setting.
# A working button for an action: there, and not greyed out.
func _works(type: String) -> Button:
	for b in ui.find_children("*", "Button", true, false):
		if b.has_meta("action") and b.get_meta("action").type == type and not b.disabled:
			return b
	return null


# Mining and gas, and passengers when a hunter comes (G90): by pressing the buttons that a player sees.
func rig_screens() -> void:
	ui.start(6)
	ui.game.chapter = {"outcome": "test", "spy": "", "day": 0, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	var game = ui.game
	game.cash = 5000
	for place in [["rafe", "mining", "ironore", "kilnholm"], ["kettle", "skimmer", "hydrogen", "anvil"]]:
		game.port = place[0]
		game.visit = game.new_visit()
		game.pods = []
		ui.look_at("tab", "Dock")
		await process_frame
		check(ui.find_child("RigHere", true, false) != null and _on_screen(ui, "by hand"), "what can be worked at %s is on the Dock" % place[0])
		game.pods = [place[1]]
		ui.refresh()
		await process_frame
		_works("rig_out").pressed.emit()
		for i in 3: await process_frame
		check(game.matters.has("rig") and ui.find_child("RigStrain", true, false) != null, "the trip has the page to itself")
		check(_works("wait") == null, "and no time is let go by on the side")
		_works("rig").pressed.emit()
		for i in 3: await process_frame
		check(_on_screen(ui, "Turn 2 of"), "and goes on, turn by turn")
		while game.matters.has("rig"):
			ui.act({"type": "rig", "do": "back"})
		await process_frame
		game.finds = {place[2]: {"raw": 3, "tested": 0}}
		game.port = place[3]
		game.visit = game.new_visit()
		ui.look_at("tab", "Market")
		await process_frame
		check(ui.find_child("RigAboard", true, false) != null and _works("sell_finds") != null, "it's sold at %s" % place[3])
		game.finds = {}
	game.pods = []
	game.port = "rafe"
	game.visit = game.new_visit()
	ui.look_at("tab", "Dock")
	await process_frame
	check(not _on_screen(ui, "0 crates"), "a job with nothing to carry doesn't count its crates")
	game.port = "haven"
	game.visit = game.new_visit()
	game.pods = ["berths"]
	game.job = {"id": "j307", "day": game.day(), "pay": 700, "scale": 10000, "days": 20}
	game.apply({"type": "travel", "to": "greenreach"})
	load("res://core/duel.gd").in_the_open(game)
	ui.leaving = ""
	ui.look_at("tab", "Helm")
	await process_frame
	check(ui.find_child("GuestsDuel", true, false) != null, "the crew say what going under would cost")
	check(_works("go_down") != null, "and the Captain can do it all the same")
	_works("go_down").pressed.emit()
	for i in 3: await process_frame
	check(not game.dive.is_empty() and game.job.has("seen"), "down it goes, and they've seen it")


func pace_screens() -> void:
	var Career = load("res://core/career.gd")
	Career.quick = false
	ui.start(6)
	ui.game.chapter = {"outcome": "test", "spy": "", "day": 0, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	ui.refresh()
	await process_frame
	check(_on_screen(ui, "Rest here for 7 days"), "Brandt asks how long to settle in, after the spy")
	check(_on_screen(ui, "Rest here for 14 days") and not _on_screen(ui, "Take up"), "with 7 or 14 days to choose, and no career yet")
	ui.act({"type": "embed", "days": 14})
	await process_frame
	check(not _on_screen(ui, "Settle in for 7 days") and not _on_screen(ui, "Take up"), "the question is asked once, and the offer waits")
	ui.game.watch += 14 * ui.game.WATCHES_PER_DAY
	ui.refresh()
	await process_frame
	check(_on_screen(ui, "Take up"), "after the days the offer comes")
	Career.quick = true
	ui.game = null
	ui.setup = true
	ui.refresh()
	await process_frame
	check(ui.find_child("QuickStory", true, false) != null, "the Settings page has the quick storyline button")
	ui.setup = false
	ui.game = null
	ui.refresh()
	await process_frame
	var button = ui.find_child("TestSave", true, false)
	check(button != null, "the start page has a Test Save button")
	button.pressed.emit()
	await process_frame
	check(ui.game != null and not ui.game.career.is_empty() and ui.game.dossier.has("closed") and not ui.game.waking.is_empty(), "it starts a game with the spy and career done, the ship awake")
	check(ui.card and ui.card_kind == "awakening", "at the moment the ship wakes")
	ui.card = false
	# Ledger's archive: offered on the Dock, done on the same map, and told on a card
	var was_moons: Dictionary = ui.game.moons.duplicate(true)
	ui.game.moons = {"day": 1, "heard": ["hollow", "mirror", "ledger"], "met": ["hollow", "mirror"], "talk": {}, "back": 0, "told": 1}
	ui.game.port = "brinehall"
	ui.game.voyage = {}
	ui.game.job = {}
	ui.game.visit = ui.game.new_visit()
	ui.card = false
	ui.look_at("tab", "Dock")
	check(ui.find_child("ArchiveHere", true, false) != null, "the archive is on the Dock page")
	scan(ui)
	ui.act({"type": "break_in"})
	check(ui.find_child("HackMap", true, false) != null, "and the map opens")
	scan(ui)
	for m in load("res://core/hack.gd").way(load("res://core/hack.gd").plan(ui.game), ui.game.deciding):
		ui.act(m)
	check(ui.card and ui.card_kind == "news" and ui.news_picture == "events/case-calendar", "the calendar is told on a card")
	scan(ui)
	ui.card = false
	ui.look_at("tab", "Map")
	scan(ui)
	# Warden's three doors
	ui.game.moons = {"day": 1, "heard": ["hollow"], "met": ["hollow", "mirror", "ledger", "hearth"], "talk": {}, "back": 0, "told": 1}
	ui.game.port = "glimmer"
	ui.game.job = {}
	for door in 3:
		ui.game.voyage = {}
		ui.game.visit = ui.game.new_visit()
		ui.look_at("tab", "Dock")
		check(ui.find_child("ArchiveHere", true, false) != null and _on_screen(ui, "The records at Glimmer"), "the next door is on the Dock page")
		scan(ui)
		ui.act({"type": "break_in"})
		check(_on_screen(ui, "the question"), "and the map says what the door asks")
		scan(ui)
		for m in load("res://core/hack.gd").way(load("res://core/hack.gd").plan(ui.game), ui.game.deciding):
			ui.act(m)
		check(ui.card and ui.news_picture == "events/trial-warden", "what's behind it is told on a card")
		scan(ui)
		ui.card = false
	# Hearth: each step is first on the Dock page, and the laboratory's answer and the inspector are told on cards
	ui.game.moons = {"day": 1, "heard": ["hollow"], "met": ["hollow", "mirror", "ledger"], "talk": {}, "back": 0, "told": 1}
	for step in [["quad", {"type": "sample", "of": "people"}, {}], ["quad", {"type": "sample", "of": "animal"}, {}],
			["quad", {"type": "compare"}, {"people": ["haven", "rafe", "anvil", "tally", "citadel", "oxide"], "animals": ["greenreach", "quad"], "proof": {"hearth": 8}}],
			["umbra", {"type": "invite", "way": "force"}, {"proof": {"hearth": 9}}]]:
		ui.game.moons.merge(step[2], true)
		ui.game.port = step[0]
		ui.game.voyage = {}
		ui.game.visit = ui.game.new_visit()
		ui.look_at("tab", "Map")
		scan(ui)
		ui.look_at("tab", "Dock")
		check(ui.find_child("HearthHere", true, false) != null, "Hearth's work is on the Dock page")
		scan(ui)
		var press: Button = find_chip(step[1])
		check(press != null, "with a button: %s" % [step[1]])
		if press != null:
			press.pressed.emit()
			check(ui.card == (step[1].type != "sample"), "told: %s" % [step[1]])
			scan(ui)
		ui.card = false
	ui.game.moons = was_moons
	# a break-in, from the dock
	var Hack = load("res://core/hack.gd")
	for id in ["j262", "j265"]:
		ui.game.port = ui.data.jobs[id].to_port
		ui.game.voyage = {}
		ui.game.visit = ui.game.new_visit()
		ui.game.job = {"id": id, "day": ui.game.day(), "pay": 900, "scale": 10000}
		Hack.begin(ui.game, ui.data.jobs[id], 0)
		var had: int = ui.game.cash
		ui.look_at("tab", "Dock")
		check(ui.find_child("HackMap", true, false) != null and ui.find_child("HackGoal", true, false).text.contains("locked room"), "the map is drawn, and says what to do")
		scan(ui)
		ui.find_child("Hack_listen", true, false).pressed.emit()
		check(ui.find_child("HackWatch", true, false).text.contains("Next it goes to"), "listening tells where the watchman is")
		scan(ui)
		for m in Hack.way(Hack.plan(ui.game), ui.game.deciding):
			var press: Button = ui.find_child("Room_%d" % m.room if m.do == "go" else "Hack_" + m.do, true, false)
			check(press != null and not press.disabled, "%s can be pressed" % [m])
			press.pressed.emit()
			scan(ui)
		check(ui.game.job.is_empty() and ui.game.cash > had, "done from the page alone, and paid: %s" % ui.message)
		ui.card = false
		ui.done = {}
	# the other one: Hollow's talk is over, and a drone for Mirror goes by on the way
	ui.game = null
	ui.refresh()
	await process_frame
	ui.find_child("TestHollow", true, false).pressed.emit()
	await process_frame
	check(ui.tale == "after" and _on_screen(ui, "Mirror will want to read the orders"), "it opens on the last page of Hollow's talk")
	scan(ui)
	ui.find_child("TaleOn", true, false).pressed.emit()
	ui.look_at("tab", "Dock")
	check(_on_screen(ui, "drones will come to us") and not _on_screen(ui, "kind of work that Mirror"), "the crew say that no job is needed")
	scan(ui)
	ui.act({"type": "travel", "to": "slag"})
	ui.leaving = ""
	ui.act({"type": "wait", "watches": ui.game.voyage.arrive - ui.game.watch})
	ui.refresh()
	check(ui.tab == "Dock" and ui.find_child("CatchOrders", true, false) != null and ui.find_child("LetItGo", true, false) != null and _on_screen(ui, "Arc Concord's seal"), "the first page tells of the drone, and asks")
	scan(ui)
	ui.find_child("CatchOrders", true, false).pressed.emit()
	check(ui.game.dive.has("mail") and ui.find_child("DroneWord", true, false) != null, "and it is caught as any drone is")
	scan(ui)
	ui.game.dive.drone = ui.game.dive.turn
	ui.act({"type": "order", "order": "capture"})
	while not ui.game.dive.is_empty():
		ui.game.dive.search = 0
		ui.game.dive.heat = 0
		ui.act({"type": "order", "order": "quiet"})
	check(ui.card and ui.card_kind == "news" and _on_screen(ui, "fourth turning"), "the order is read on a card")
	scan(ui)
	ui.look_at("card", false)
	ui.game.moons["case"] = ["mirror"]
	ui.game.moons["met"] = ["hollow", "mirror"]
	ui.game.moons["told"] = 1
	ui.game.voyage = {}
	ui.look_at("tab", "Dock")
	var send: Button = find_chip({"type": "tell_moon", "moon": "mirror"})
	check(send != null, "the orders can be sent to Brandt")
	if send != null:
		send.pressed.emit()
		check(ui.card and _on_screen(ui, "those ships the long way"), "and Brandt answers on a card")
		scan(ui)
		ui.look_at("card", false)


# The awakening card keeps its button back while the films play: the player tells when it is over.
func awakening_wait() -> void:
	var player = load("res://ui/clip_player.gd").new()
	check(player.has_signal("ended"), "a clip says when it is over")
	player.free()


# After an ending the reel can be looked at, part by part.
func reel_screens() -> void:
	ui.start(6)
	var game = ui.game
	game.passenger = {"asked": 1, "id": "vant", "done": 5}
	game.moons = {"met": ["hollow", "hearth"], "heard": ["hollow"], "talk": {}}
	game.ending = {"outcome": "surrendered", "day": 9, "cash": 0, "owed": 0, "morale": 0}
	ui.refresh()
	await process_frame
	check(ui.find_child("ReelStart", true, false) != null, "the ending offers what followed")
	ui.look_at("reel_at", 1)
	await process_frame
	check(ui.find_child("ReelNext", true, false) != null and ui.find_child("ReelEnd", true, false) != null, "the first part has Next")
	ui.look_at("reel_at", 4)
	await process_frame
	check(ui.find_child("ReelNext", true, false) == null and _on_screen(ui, "Back to the end"), "the last part you earned has no Next")
	ui.look_at("reel_at", 0)
	await process_frame
	game.ending = {}
	ui.reel_at = 0


# Jobs as storylets: days, fuel and risk on every job, and a choice from each crew member the job calls on.
func storylet_screens() -> void:
	ui.start(6)
	var game = ui.game
	game.port = "haven"
	ui.tab = "Dock"
	ui.refresh()
	await process_frame
	check(ui.find_child("Profile", true, false) != null and _on_screen(ui, "cr of fuel") and _on_screen(ui, "Risk:") and not _on_screen(ui, "Heat:"), "a job offer shows its fuel and its risk")
	game.apply({"type": "accept", "job": "j02"})
	game.port = "kilnholm"
	game.deciding = {"late": 0}
	ui.refresh()
	await process_frame
	check(not _on_screen(ui, "haggles"), "no crew choice while the spy case is open")
	game.chapter = {"outcome": "sandbox", "spy": "", "day": 0, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	ui.refresh()
	await process_frame
	check(_on_screen(ui, "haggles") and _on_screen(ui, "finds a faster lane"), "each crew member offers a choice once it is closed")
	game.hired["kovac"] = ""
	ui.refresh()
	await process_frame
	check(not _on_screen(ui, "finds a faster lane") and _on_screen(ui, "would know"), "an empty post is a hint")
	game.deciding = {}
	game.job = {}
	game.chapter = {}
	game.hired = {}


# The elimination deck: odds as a band, and a chip for each move.
# Plants held show their pictures on the Finds page.
func plant_screens() -> void:
	ui.start(6)
	var game = ui.game
	game.finds = {"glowcap": {"raw": 1, "tested": 0}, "stillbloom": {"raw": 2, "tested": 0}}
	ui.tab = "Market"
	ui.refresh()
	await process_frame
	var art: Array = _art(ui, [])
	check("things/plant-glowcap" in art and "things/plant-stillbloom" in art and not "things/plant-mosswort" in art, "a plant held shows its picture, and one not held does not")
	game.finds = {}


func deck_screens() -> void:
	ui.start(6)
	var game = ui.game
	game.port = "haven"
	game.apply({"type": "accept", "job": "j213"})
	game.port = "rafe"
	var Deck = load("res://core/deck.gd")
	Deck.start(game, game.data.jobs["j213"], 0)
	ui.tab = "Dock"
	ui.refresh()
	await process_frame
	check(ui.find_child("DeckBand", true, false) != null and _on_screen(ui, "even") and _on_screen(ui, "Cross out a card"), "the deck shows its odds and a strike")
	check(_on_screen(ui, "Take another day over it"), "and the day's study")
	game.apply({"type": "study"})
	ui.refresh()
	await process_frame
	check(_on_screen(ui, "good"), "a bad card gone: the band improves")
	game.deciding = {}
	game.job = {}
	game.voyage = {}


# G62: a stop in the lanes, another crew at a dig, the bank's branch and the yard's defences each have their page and their buttons.
func luck_screens() -> void:
	for s in ui.data.chances.snags:
		ui.start(6)
		var game = ui.game
		game.port = "haven"
		game.apply({"type": "travel", "to": "kilnholm"})
		game.matters["snag"] = s.id
		ui.refresh()
		await process_frame
		check(_on_screen(ui, s.title.to_upper()) and _on_screen(ui, s.text), s.id + ": the page says what has happened")
		for how in ["mend", "push"]:
			check(find_chip({"type": "snag", "how": how}) != null, s.id + ": a button to " + how)
		ui.refresh()
		for n in 3:
			await process_frame          # the page has to settle before it can be measured
		check(not _on_screen(ui, "Wait one watch") and not _on_screen(ui, "Continue the journey"), s.id + ": no button to wait until it is answered")
		check(_visible_text(ui, []).is_empty(), s.id + ": nothing is cut off: %s" % [_visible_text(ui, [])])
		ui.look_at("tab", "Ship")
		for n in 3:
			await process_frame
		var here: Array = chips(ui, []).map(func(c): return c.get_meta("action"))      # on this page: find_chip would look through the tabs
		check(ui.tab == "Ship" and _on_screen(ui, s.title.to_upper()) and here.has({"type": "snag", "how": "mend"}) and here.has({"type": "snag", "how": "push"}), s.id + ": and the Ship page has it as well")
		check(_visible_text(ui, []).is_empty(), s.id + ": nothing is cut off there: %s" % [_visible_text(ui, [])])
	ui.start(6)
	ui.game.port = "haven"
	ui.game.faults.recycler = {"broken": 1, "patched": 0, "in": 0}
	ui.game.apply({"type": "travel", "to": "kilnholm"})
	ui.game.voyage.erase("hunter")
	ui.look_at("tab", "Dock")
	await process_frame
	check(ui.find_child("ShipNote", true, false) != null and ui.find_child("TabShip", true, false).text == "Ship *", "on a journey the Dock page points to the Ship page, which has a star")
	ui.find_child("ToShip", true, false).pressed.emit()
	await process_frame
	check(ui.tab == "Ship" and chips(ui, []).any(func(c): return c.get_meta("action") == {"type": "patch", "fault": "recycler"}) and _on_screen(ui, "Continue the journey"), "where it can be patched on the way")
	ui.act({"type": "patch", "fault": "recycler"})
	check(ui.game.faults.recycler.broken == 0 or ui.game.events.any(func(e): return e.kind == "fault_patch_failed"), "and the crew see to it")
	check("Signals" in ui.tabs(), "the Signals tab while travelling")
	ui.game.voyage["snag"] = ui.game.watch + 1
	ui.act({"type": "wait", "watches": 1})
	check(ui.tab == "Ship" and ui.game.matters.has("snag"), "when the ship stops, the Ship page opens")
	ui.start(6)
	ui.game.port = "kilnholm"
	ui.game.lay_up(3)
	ui.refresh()
	check(ui.game.kept_in_port() and not "Signals" in ui.tabs() and not ui.game.legal_actions().any(func(a): return a.type == "scan"), "held in a yard, there's no Signals tab and nothing to scan")
	for name in ui.tabs():
		ui.look_at("tab", name)
		check(not ["still travelling", "Continue the journey", "until you've docked", "When you're docked", "Wait until arrival", "on your feet"].any(func(w): return _on_screen(ui, w)), name + ": a ship held in port isn't told it's travelling")
	# in the yard's hands: the port is open, and only leaving and the yard itself wait
	ui.start(6)
	ui.game.port = "kilnholm"
	ui.game.chapter = {"closed": 1, "day": 1}
	ui.game.cash = 9000
	ui.act({"type": "fit", "pod": "lab"})
	check("Shipyard" in ui.tabs() and "Bar" in ui.tabs() and not "Signals" in ui.tabs(), "in the yard: the tabs of a docked ship")
	for name in ui.tabs():
		ui.look_at("tab", name)
		scan(ui)
		check(not ["still travelling", "Continue the journey", "until you've docked", "Wait until arrival", "on your feet"].any(func(w): return _on_screen(ui, w)), name + ": a ship in the yard isn't told it's travelling")
	ui.look_at("tab", "Market")
	check(chips(ui, []).any(func(c): return c.get_meta("action").type == "buy"), "the market is open")
	ui.look_at("tab", "Jobs")
	check(not ui.game.legal_actions().any(func(a): return a.type == "travel"), "but nobody sets out")
	ui.port_pick = "haven"
	for name in ["Dock", "Map", "Shipyard"]:
		ui.look_at("tab", name)
		check(_on_screen(ui, "The yard is fitting the laboratory") and ui.find_child("YardWait", true, false) != null and not _on_screen(ui, "Set course for"), name + ": what the yard is doing, until when, and a way to pass the time")
	check(_art(ui, []).has("events/yard-lab") or _art(ui, []).has("events/yard-work"), "with its picture")
	ui.find_child("YardWait", true, false).pressed.emit()
	check(not ui.game.yard_busy() and ui.message.contains("The yard has finished"), "and it says when it's done: " + ui.message)
	ui.look_at("tab", "Map")
	check(_on_screen(ui, "Set course for"), "then the ship can go")
	ui.start(6)
	var game = ui.game
	game.chapter = {"outcome": "sandbox", "spy": "", "day": 0, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	game.port = "reliquary"
	game.expedition = {"kind": "relic", "finds": [ui.data.expeditions.kinds.relic["items"][0].id], "left": 1, "rivals": 1}
	game.matters["peril"] = {"hurt_day": game.day()}
	ui.refresh()
	await process_frame
	check(find_chip({"type": "rivals", "how": "share"}) != null and find_chip({"type": "rivals", "how": "fight"}) != null, "the other crew can be answered either way")
	check(ui.find_child("TiredWarning", true, false) != null, "and a hurt crew is warned about first")
	ui.start(6)
	game = ui.game
	game.port = ui.data.rules.bank.savings.branches[0]
	game.cash = 9000
	game.debts.erase("bank")
	check(find_chip({"type": "bank_in", "amount": ui.data.rules.bank.savings.sums[0]}) != null, "money can be put in the bank")
	game.port = ui.data.rules.repair_port
	for id in ["padded_vests", "strong_hatches"]:
		check(find_chip({"type": "upgrade", "part": id}) != null, "the yard sells " + id)
	check(find_chip({"type": "fit", "pod": "medibay"}) != null, "and a medical bay")


# The wave: its card leads on into the whole reel and the win scene, then play goes on.
func wave_reel_screens() -> void:
	ui.start(6)
	var game = ui.game
	game.passenger = {"asked": 1, "id": "vant", "done": 5}
	game.moons = {"met": ["hollow", "hearth", "ledger", "warden", "mirror"], "heard": ["hollow"], "talk": {}, "chord": {"released": ["a", "b", "c", "d", "e", "f", "g"], "attention": 3, "freed": 9}}
	game.events = [{"kind": "chord_free"}]
	ui.news = ["The wave."]
	ui.news_picture = "events/wave"
	ui.wave_reel = true
	ui.card = true
	ui.card_kind = "news"
	ui.refresh()
	await process_frame
	check(ui.find_child("CarryOn", true, false) != null, "the wave's card has Carry on")
	ui.find_child("CarryOn", true, false).pressed.emit()
	await process_frame
	check(ui.card and ui.card_kind == "wave" and ui.reel_at == 1 and ui.find_child("ReelNext", true, false) != null, "Carry on leads into the reel")
	ui.look_at("reel_at", 11)
	await process_frame
	check(ui.find_child("ReelNext", true, false) == null and _on_screen(ui, "YOU HAVE WON") and _on_screen(ui, "Nooo"), "the last scene is the win")
	ui.find_child("ReelEnd", true, false).pressed.emit()
	await process_frame
	check(ui.card and ui.card_kind == "after_ask" and ui.reel_at == 0, "the end of the reel asks whether to carry on")
	ui.find_child("CarryOnNo", true, false).pressed.emit()
	check(not ui.card, "and no goes back to play")
	game.events = []


# Part 2: the start page's way in, the case page, every action with its button, and the question after the wave.
func part_two_screens() -> void:
	var After = load("res://core/after.gd")
	ui.start(6)
	ui.game.passenger = {"asked": 1, "id": "vant", "done": 5}
	ui.game.moons = {"day": 1, "back": -1, "met": ["hollow"], "heard": ["hollow"], "talk": {}, "chord": {"released": [], "attention": 3, "freed": 9}}
	check(not "New World" in ui.tabs() and After.can_ask(ui.game), "the question can be put, and nothing of Part 2 shows before it is answered")
	ui.card = true
	ui.card_kind = "wave"
	ui.look_at("reel_at", 11)
	ui.find_child("ReelEnd", true, false).pressed.emit()
	check(ui.find_child("CarryOnNo", true, false) != null, "the reel leads to the question")
	ui.find_child("CarryOnNo", true, false).pressed.emit()
	check(not ui.card and not After.on(ui.game), "no means no")
	ui.game = null
	ui.refresh()
	ui.seed_text = "9"
	ui.find_child("PartTwo", true, false).pressed.emit()
	check(ui.game == null and ui.find_child("PartTwoNo", true, false) != null, "a warning comes first")
	ui.find_child("PartTwoYes", true, false).pressed.emit()
	ui.seed_text = ""
	check(After.on(ui.game) and ui.card and ui.card_kind == "after" and _on_screen(ui, "The Small Mercies"), "Part 2 opens on its card")
	ui.find_child("CarryOn", true, false).pressed.emit()
	for stop in ui.data.after.incidents[0].scenes:
		ui.game.voyage = {}
		ui.game.dive = {}
		ui.game.fight = {}
		ui.game.port = stop.port
		ui.game.visit = ui.game.new_visit()
		ui.game.cash = 9000
		ui.look_at("tab", "Dock")
		var can: Array = After.moves(ui.game)
		var shown: Array = chips(ui, []).map(func(c): return c.get_meta("action"))
		check(not can.is_empty() and can.all(func(a): return a in shown), "%s: everything that can be done has its button" % stop.port)
		After._learn(ui.game, stop.fact)
	ui.game.events = []
	ui.look_at("tab", "New World")
	check(ui.find_child("Register", true, false).get_child_count() == 9 * 5 and _on_screen(ui, "Places mended: 0 of 4"), "the case page has the register of eight")
	var who: String = ui.game.matters.after.case.order[0]
	ui.game.port = ui.data.after.people[who].port
	ui.look_at("tab", "Dock")
	ui.act({"type": "after_name", "who": who})
	check(ui.card and _on_screen(ui, ui.data.after.people[who].name.to_upper()), "naming them is told on a card")
	ui.find_child("CarryOn", true, false).pressed.emit()
	check(chips(ui, []).filter(func(c): return c.get_meta("action").type == "after_settle").size() == 2, "and there are two ways to settle it")
	ui.act({"type": "after_settle", "choice": 0})
	ui.find_child("CarryOn", true, false).pressed.emit()
	ui.look_at("tab", "New World")
	check(_on_screen(ui, "Places mended: 0 of 4") and ui.find_child("WorkInHand", true, false) != null, "knowing who did it isn't the same as putting it right")
	var Work = load("res://core/work.gd")
	for id in ui.data.work.strands:                      # every step has its buttons
		for at in ui.data.work.strands[id].stages.size():
			for x in ui.data.work.strands[id].stages[at]:
				ui.game.matters.after["work"] = {"strand": id, "stage": at, "done": [], "play": {}, "picked": {}}
				ui.game.voyage = {}
				ui.game.dive = {}
				ui.game.port = x.port
				ui.game.visit = ui.game.new_visit()
				ui.game.cash = 9000
				ui.look_at("tab", "Dock")
				var offered: Array = chips(ui, []).map(func(c): return c.get_meta("action"))
				check(ui.find_child("AfterWork", true, false) != null and After.moves(ui.game).all(func(m): return m.type == "after_try" or m in offered), "%s %d at %s has its buttons" % [id, at, x.port])
				check((ui.find_child("LampsTry", true, false) != null) == x.has("lock"), "and a lock has its lamps")
	ui.game.matters.after["work"] = {"strand": "mend0", "stage": ui.data.work.strands.mend0.stages.find_custom(func(s): return s[0].has("lock")), "done": [], "play": {}, "picked": {}}
	ui.game.port = Work.stage(ui.game)[0].port
	ui.look_at("tab", "Dock")
	check(ui.find_child("LampsTry", true, false).disabled, "a lock wants four lamps")
	var code: Array = Work.code(ui.game, 0)
	for lamp in [code[1], code[0], code[2], code[3]]:
		ui.find_child("Lamp%d" % lamp, true, false).pressed.emit()
	ui.find_child("LampsTry", true, false).pressed.emit()
	check(Work.play(ui.game, 0).tries.size() == 1 and ui.lamps.is_empty(), "a wrong try is counted, and the lamps are clear again")
	for lamp in code:
		ui.find_child("Lamp%d" % lamp, true, false).pressed.emit()
	ui.find_child("LampsTry", true, false).pressed.emit()
	check(Work.state(ui.game).stage > 0 and ui.card, "the right four open it, and the card says so")
	ui.find_child("CarryOn", true, false).pressed.emit()
	ui.game.matters.after["work"] = {"strand": "", "stage": 0, "done": [], "play": {}, "picked": {}}
	After.worked(ui.game, "mend0")
	ui.look_at("tab", "New World")
	check(_on_screen(ui, "Places mended: 1 of 4") and _on_screen(ui, ui.data.after.incidents[1].title), "one is mended, and the next opens")
	var a: Dictionary = ui.game.matters.after         # on to the end: all four settled, and both of the others known
	a.terms = "self"
	for n in 4:
		if a.list.size() == n:
			a.list.append(After._fresh())
		a.list[n].merge({"know": {"yard": 1, "bank": 1, "orders": 1, "lanes": 1}, "named": a["case"].order[n], "settled": 0, "solved": 1, "tell": {"habit": "pen", "value": 0}}, true)
	a.hands = {"payer": a["case"].payer, "squeezer": a["case"].squeezer}
	ui.game.voyage = {}
	ui.game.port = "hulk"
	ui.look_at("tab", "Dock")
	ui.act({"type": "after_do", "choice": 0})
	check(ui.tab == "Helm" and chips(ui, []).any(func(c): return c.get_meta("action").type == "order"), "going under past Hulk is played at the Helm")
	for n in 30:
		if not ui.game.dive.is_empty():
			ui.act({"type": "order", "order": "quiet"})
	check(ui.card and _on_screen(ui, "THE TURNING PAST HULK"), "and what came of it is told on a card")
	await process_frame


# A route through the yard pauses there when something is broken, and Carry on goes on.
func yard_pause() -> void:
	ui.start(6)
	ui.pictures = false
	var game = ui.game
	game.port = "haven"
	game.cash = 5000
	game.faults.recycler = {"broken": 1, "patched": 0, "in": 0}
	check(ui.yard_wanted() == "" , "nothing is wanted away from the yard")
	ui.follow(["kilnholm", "rafe"])
	game = ui.game
	check(game.port == "haven" and not game.voyage.is_empty(), "the first leg is under way")
	for n in 4:
		if ui.game.port != "kilnholm":
			ui.act({"type": "wait", "watches": 4})
	game = ui.game
	check(game.port == "kilnholm" and ui.route == ["rafe"] and game.voyage.is_empty(), "the route paused at the yard with the recycler broken")
	check(ui.message.contains("You've stopped at") and ui.find_child("CarryRoute", true, false) != null, "and says so, with Carry on")
	game.faults.recycler = {"broken": 0, "patched": 0, "in": 0}
	ui.carry_on()
	check(not ui.game.voyage.is_empty() and ui.game.voyage.to == "rafe" and ui.route.is_empty(), "Carry on sails the next leg")
	ui.start(6)
	ui.pictures = false
	game = ui.game
	game.port = "haven"
	game.cash = 5000
	ui.follow(["kilnholm", "rafe"])
	game = ui.game
	for n in 4:
		if ui.game.port != "kilnholm":
			ui.act({"type": "wait", "watches": 4})
	game = ui.game
	check(game.voyage.get("to", "") == "rafe" or game.port == "rafe", "with nothing to mend the route goes straight on")


# A blockade is told in red, with a silent way past it, and a route outlives what interrupts it.
func blockades() -> void:
	ui.start(6)
	ui.pictures = false
	var game = ui.game
	game.chapter = {"outcome": "sandbox", "spy": "", "day": 0, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0, "embed": 7, "embed_day": 0}
	game.port = "bulwark"
	game.voyage = {}
	game.visit = game.new_visit()
	game.cash = 5000
	game.states = {"cairn": {"id": "blockade", "until": game.day() + 30}}
	game.states_day = game.day()
	ui.look_at("tab", "Map")
	ui.look_at("port_pick", "anvil")
	await process_frame
	var why: Label = ui.find_child("BlockadeWhy", true, false)
	check(why != null and why.text.contains("under blockade") and why.get_theme_color("font_color").r > 0.9, "the Map says why the lane is closed, in red")
	var go: Button = ui.find_child("FollowRoute", true, false)
	check(go != null and go.text == "Run silent to Kettle, on the way to Anvil", "and offers the silent run: %s" % (go.text if go != null else "no button"))
	ui.look_at("map_lanes", true)
	await process_frame
	var chart = ui.find_child("Lanes", true, false)
	check(chart != null and chart.lanes().any(func(l): return l.shut) and chart.lanes().any(func(l): return not l.shut), "the lane chart marks the lanes that are closed")
	ui.look_at("map_lanes", false)
	await process_frame
	go = ui.find_child("FollowRoute", true, false)
	if go != null:
		go.pressed.emit()
	check(ui.game.voyage.get("to", "") == "kettle" and ui.game.voyage.get("dark", 0) == 1 and ui.route == ["anvil"], "pressed, the ship runs silent, with the rest of the route kept")
	var on_way: Dictionary = ui.game.voyage.duplicate()
	ui.game.dive = {"turn": 0, "search": 0, "heat": 0, "offset": 0, "known": 0}
	ui.look_at("tab", "Helm")
	await process_frame
	check(ui.find_child("StayUnder", true, false) != null, "with a hunter overhead, one of the crew says to stay under")
	var story: Array = [ui.game.chapter, ui.game.waking]
	ui.game.chapter = {}
	ui.refresh()
	await process_frame
	check(ui.find_child("Proximity", true, false) != null and not ui.find_child("ProximityText", true, false).text.contains("bomb"), "before there are any bombs it shows only the hunter")
	ui.game.chapter = {"closed": 1, "day": 1, "wrong": [], "hired": []}
	ui.game.waking = {"done": 1}
	ui.refresh()
	await process_frame
	var bar = ui.find_child("Proximity", true, false)
	check(bar != null and bar.value > 0 and ui.find_child("ProximityText", true, false).text.contains("warp bomb this turn"), "the Helm shows how close the hunter is, and once bombs may fall, how likely one is")
	var risk: float = bar.value if bar != null else 0.0
	ui.game.dive.away = 2
	ui.refresh()
	await process_frame
	check(ui.find_child("Proximity", true, false).value < risk, "and it goes down as the ship drifts away")
	ui.game.chapter = story[0]
	ui.game.waking = story[1]
	ui.game.dive = {}
	for k in ["dark", "hunter"]:
		ui.game.voyage.erase(k)
	ui.game.voyage["surfaced"] = 1
	for page_name in ["Dock", "Ship"]:
		ui.look_at("tab", page_name)
		await process_frame
		check(ui.find_child("GoUnder", true, false) != null and ui.find_child("BackUnder", true, false) != null, "up after a hunter, the %s page offers to go back under" % page_name)
	ui.find_child("GoUnder", true, false).pressed.emit()
	await process_frame
	check(ui.game.voyage.get("dark", 0) == 1 and ui.find_child("GoUnder", true, false) == null and ui.find_child("Under", true, false) != null, "pressed, the ship is under again, and says so")
	ui.game.voyage = on_way
	var Pages = load("res://ui/pages.gd")
	ui.game.events = [{"kind": "warp_bomb", "first": true, "hole": 1, "most": 3}]
	ui.game.voyage.erase("patrol")
	check(Pages._under(ui) == "events/warp-bomb", "a hunter's warp bomb is shown")
	ui.game.voyage["patrol"] = 1
	check(Pages._under(ui) == "events/warp-bombs", "and a warship's, several at once")
	for n in ["warp-bomb", "warp-bombs"]:
		check(ResourceLoader.exists("res://art/pic/events/%s.webp" % n) and not load("res://ui/clips.gd").clips_for("events/" + n).is_empty(), "%s has its picture and its clip" % n)
	ui.game.voyage = {}
	ui.game.dive = {}
	ui.game.port = "kettle"
	ui.game.events = [{"kind": "arrived", "at": "kettle"}, {"kind": "decision"}]
	ui._continue_route()
	check(ui.route == ["anvil"] and ui.game.voyage.is_empty(), "a decision pauses the route and doesn't lose it")
	ui.game.events = []
	ui.carry_on()
	check(ui.game.voyage.get("to", "") == "anvil" and ui.game.voyage.get("dark", 0) == 0 and ui.route.is_empty(), "Carry on finishes it")
	await process_frame


# Story work that is done leaves the Jobs page and the maps, and is kept in the Officers' Mess.
func story_jobs() -> void:
	var MapView = load("res://ui/map_view.gd")
	ui.start(6)
	ui.pictures = false
	var game = ui.game
	game.chapter = {"outcome": "sandbox", "spy": "", "day": 0, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0, "embed": 7, "embed_day": 0}
	game.voyage = {}
	var proof := func(ids: Array) -> Array:
		var out: Array = []
		for id in ids:
			for way in ["bar", "dispatch"]:
				out.append({"leader": id, "way": way, "day": 0, "told": true})
		return out
	var heads := func(tab: String) -> bool:
		ui.look_at("tab", tab)
		return _on_screen(ui, "Command's brief and the file")
	var watch := func() -> int: return MapView.wanted(game).filter(func(m): return m.text == "watch").size()
	game.dossier = {"brief": "", "seen": proof.call(["orrey", "vant", "pry"])}
	check(heads.call("Jobs") and _on_screen(ui, "You still need: Overseer Sennet") and watch.call() == 1, "while there's a file to finish it's on the Jobs page, and only that leader is marked on the map")
	game.dossier.seen = proof.call(["orrey", "vant", "pry", "sennet"])
	game.dossier.merge({"held": game.day(), "orders": 0})
	check(not heads.call("Jobs") and watch.call() == 0, "all four in: it leaves the Jobs page and the map")
	ui.plot_pick = "file"
	check(heads.call("Officers' Mess") and _on_screen(ui, "nothing more to collect") and not _on_screen(ui, "You still need"), "and is kept in the Officers' Mess")
	game.dossier["closed"] = game.day()
	check(not heads.call("Jobs") and heads.call("Officers' Mess") and _on_screen(ui, "Chapter closed on day"), "the same once the chapter is closed")
	game.moons = {"day": game.day(), "heard": ["hollow"], "met": [], "talk": {}, "back": 0, "courier": {"day": game.day(), "done": game.day(), "seen": 0}}
	ui.look_at("tab", "Jobs")
	check(not _on_screen(ui, "What the Choir told you") and _on_screen(ui, "The cold place"), "the errand to the Choir is over; what comes next is on the Jobs page")
	ui.look_at("tab", "Officers' Mess")
	check(_on_screen(ui, "What the Choir told you"), "what they said is kept with the file")
	ui.plot_pick = "spy"
	await process_frame


# Job offers say when the job ends on the route being sailed or just past it; a setting, off by default on the hard setting.
func job_hints() -> void:
	var Hints = load("res://ui/job_hints.gd")
	ui.start(6)
	Hints.set_mode("auto")
	var game = ui.game
	var data = ui.data
	var here: String = game.port
	var offer: Dictionary = {}
	for o in Jobs.offers(game):
		offer = o
		break
	check(not offer.is_empty(), "there is a job on offer to test with")
	var to: String = offer.to_port
	check(Hints.hint(game, [], to) == "", "no route, no hint")
	check(Hints.hint(game, ["greenreach", to], to).begins_with("Already on your route"), "a job to a stop on the route is said to be on it")
	game.difficulty.preset = "hard"
	check(not Hints.enabled(game) and Hints.hint(game, [to], to) == "", "the hard setting turns hints off by itself")
	Hints.set_mode("on")
	check(Hints.hint(game, [to], to) != "", "and the setting turns them on again")
	Hints.set_mode("off")
	game.difficulty.preset = "normal"
	check(Hints.hint(game, [to], to) == "", "off is off")
	Hints.set_mode("auto")
	ui.route = [to]
	ui.refresh()
	await process_frame
	check(ui.find_child("RouteHint", true, false) != null or _on_screen(ui, "Already on your route") or not Jobs.offers(game).any(func(o): return o.to_port == to), "the Dock shows the hint on the job")
	ui.route = []
	ui.game = null
	ui.setup = true
	ui.refresh()
	await process_frame
	check(ui.find_child("JobHints", true, false) != null, "the Settings page has the hints button")
	ui.setup = false


# The console: written answers, the model's when they will do, and never a change to the game.
func console() -> void:
	ui.start(6)
	ui.look_at("tab", "Console")
	await process_frame
	await process_frame
	check(ui.find_child("Speak", true, false) != null and ui.find_child("Order", true, false) == null, "a box of its own")
	check(_on_screen(ui, "SHIP'S CONSOLE") and _visible_text(ui, []).is_empty(), "readable")
	var crt_screen: Node = ui.find_child("CrtScreen", true, false)
	check(crt_screen != null and crt_screen.find_child("Speak", true, false) != null and crt_screen.find_child("Glass", true, false) != null, "the console is drawn as the old green screen, with its entry line inside")
	Crt.plain = true
	ui.refresh()
	await process_frame
	check(ui.find_child("CrtScreen", true, false) == null and ui.find_child("Speak", true, false) != null and _on_screen(ui, "SHIP'S CONSOLE"), "Plain console shows the usual page with the same text")
	Crt.plain = false
	ui.refresh()
	await process_frame
	var before: String = Save.to_text(ui.game)
	for pair in [["Who is the spy?", "", "No record identifies a person as an agent."],
			["Do you like the dark?", "Outside the hull it is cold. I measure no more.", "Outside the hull it is cold."],
			["And the stars?", "The spy is Rauth.", ""], ["Say something.", "There are 40 contacts.", ""], ["Hello.", null, "Good to hear from you, Captain. All instruments reporting."], ["Do you ever wonder?", null, ""]]:
		stub.talk = pair[1]
		(ui.find_child("Speak", true, false) as LineEdit).text_submitted.emit(pair[0])
		await process_frame
		await process_frame
		var got: String = ui.talk.back().ship
		check(got.begins_with(pair[2]) if pair[2] != "" else got in ui.data.ship_voice.open.plain, "%s -> %s" % [pair[0], got])
		check(_on_screen(ui, "Captain: " + pair[0]) and _on_screen(ui, "Ship: " + got), "on screen")
		check(ui.talk.back().at == Words.watch(ui.game.watch) and _on_screen(ui, "[" + ui.talk.back().at + "] Ship: "), "the console's lines carry a time")
		scan(ui)
	check(Save.to_text(ui.game) == before, "talk changes nothing")
	ui.start(6)
	check(ui.talk.is_empty(), "a new game, a fresh console")
	ui.tab = "Dock"
	ui.comms = ["x"]
	ui.comms_read = 0
	check(Pages.badge(ui, "Console") and not Pages.badge(ui, "Crew"), "a star on the console when it has news, none on a quiet Crew tab")
	ui.game.job = {"id": "j01", "day": ui.game.day() - 30, "pay": 100, "scale": 1}
	check(Pages.badge(ui, "Jobs"), "a star on Jobs when the job in hand is nearly due")
	ui.game.job = {}
	ui.game.voyage = {}
	ui.game.at = ""
	ui.jobs_seen = ""
	check(Pages.badge(ui, "Jobs") == not Jobs.offers(ui.game).is_empty(), "a star on Jobs when there is work waiting at the dock")
	ui.jobs_seen = "%s:%d" % [ui.game.port, ui.game.day()]
	check(not Pages.badge(ui, "Jobs"), "and none once it has been looked at")
	ui.game.gone.append("rauth")                  # a replacement holds the post: buttons and pages name them
	ui.game.hired["rauth"] = ui.data.replacements.rauth.candidates[0].id
	var newcomer: String = ui.data.replacements.rauth.candidates[0].name
	ui.refresh()
	ui.look_at("tab", "Crew")
	await process_frame
	check(_on_screen(ui, newcomer.split(" ")[-1]) and not _on_screen(ui, "Rauth"), "the Crew tab names the replacement, not the one who left")
	check(Words.now(ui.data, "rauth") == newcomer.split(" ")[-1], "lines about now use the replacement's name")


func new_player() -> void:
	ui.game = null
	ui.refresh()
	await process_frame
	(ui.find_child("New", true, false) as Button).pressed.emit()
	check(ui.story == 0 and ui.find_child("Next", true, false) != null and ui.find_child("SkipStory", true, false) != null, "a new game begins with the picture story")
	for panel in ui.data.intro.panels:
		var told: String = panel.title + " " + " ".join(panel.lines)
		check(panel.lines.size() >= 2 and panel.lines.size() <= 4 and sea.search(told.to_lower()) == null and not told.to_lower().contains("slice") and not told.to_lower().contains("prototype"), "intro panel reads cleanly: " + panel.title)
		check(ResourceLoader.exists("res://art/pic/%s.webp" % panel.picture), "intro panel has its picture: " + panel.picture)
	var seen_panels := 0
	while ui.story >= 0 and seen_panels < 30:
		var panel: Dictionary = ui.data.intro.panels[ui.story]
		check(_on_screen(ui, String(panel.title).to_upper()) and _on_screen(ui, panel.lines[0].substr(0, 20)), "story panel %d is shown" % ui.story)
		if ui.story == 1:
			(ui.find_child("Back", true, false) as Button).pressed.emit()
			check(ui.story == 0, "Back goes back")
			(ui.find_child("Next", true, false) as Button).pressed.emit()
		(ui.find_child("Next", true, false) as Button).pressed.emit()
		seen_panels += 1
	check(seen_panels == ui.data.intro.panels.size() and ui.find_child("Take", true, false) != null, "the last panel leads to the orders")
	await process_frame
	for words in ["asteroid field", "sister ship", "subspace", "Pass for an ordinary ship", "a spy on board"]:
		check(_on_screen(ui, words), "the story opens the game: " + words)
	for secret in ["emon", "arasite", "Reset", "Loop"]:
		check(not _on_screen(ui, secret), "and gives nothing later away: " + secret)
	check(chips(ui, []).is_empty() and _visible_text(ui, []).is_empty(), "nothing to do but read it, and all of it shows")
	(ui.find_child("Take", true, false) as Button).pressed.emit()
	await process_frame
	check(ui.tab == "Help" and _on_screen(ui, "How to play") and _on_screen(ui, "before they give you away") and _on_screen(ui, "night on the town") and _on_screen(ui, "by day 20") and _on_screen(ui, "before day 6") and _on_screen(ui, "stop answering") and _on_screen(ui, "can be altered") and _on_screen(ui, "Go to the Helm") and _on_screen(ui, "The Ship map shows") and _on_screen(ui, "Emission Array Receiver") and _on_screen(ui, "more interested in you"), "a new game opens on how to play")
	ui.look_at("tab", "Officers' Mess")
	await process_frame
	check(_on_screen(ui, "Rauth: nothing against them yet") and not _on_screen(ui, ": None"), "the board says it in words")
	ui.look_at("tab", "Help")
	await process_frame
	check(_on_screen(ui, "How to play"), "and it can be opened again")
	ui.start(5)
	ui.game.dive_in = 0
	var log_path: String = ui.save_dir.path_join("playtest.log")
	DirAccess.remove_absolute(log_path)
	ui.act({"type": "accept", "job": "j02"})
	ui.act({"type": "travel", "to": "kilnholm"})
	ui.act({"type": "wait", "watches": ui.game.voyage.arrive - ui.game.watch})
	check(ui.message.count("Something has happened aboard") <= 1, "told once")
	ui.act({"type": "decide", "option": 0})
	ui.act({"type": "search", "person": "teller"})
	check(not ui.message.contains(".;"), "a tidy list: " + ui.message)
	var log_text := FileAccess.get_file_as_string(log_path)
	check(log_text.count("\n") == 5 and log_text.contains("game 5 day 3 search"), "what was done is on record: " + log_text)


# The Shipyard tab is there only where there is a yard; pods are fitted from it.
func shipyard() -> void:
	ui.start(5)
	ui.game.dive_in = 0
	ui.game.cash = 3000
	await process_frame
	check(not "Shipyard" in ui.tabs(), "no yard at Haven, no tab")
	ui.act({"type": "travel", "to": "kilnholm"})
	check(not "Shipyard" in ui.tabs(), "and none while under way")
	ui.act({"type": "wait", "watches": ui.game.voyage.arrive - ui.game.watch})
	if not ui.game.deciding.is_empty():
		ui.act({"type": "decide", "option": 0})
	check("Shipyard" in ui.tabs() and ui.tabs()[1] == "Shipyard", "the tab appears at Kilnholm, beside the Dock")
	ui.look_at("tab", "Shipyard")
	await process_frame
	check(_on_screen(ui, "Shipyard at") and _on_screen(ui, "Cargo extension") and _on_screen(ui, "Fit the cargo extension"), "the yard offers the pod")
	check(_art(ui, []).has("pods/cargo"), "with its picture")
	ui.act({"type": "fit", "pod": "cargo"})
	await process_frame
	check(ui.message.contains("The yard fits the cargo extension"), "the fitting is told: " + ui.message)
	ui.look_at("tab", "Ship")
	await process_frame
	check(_on_screen(ui, "Fitted: Cargo extension. Bays 1 of 1. Hold 24 crates."), "the Ship page shows it")
	ui.look_at("tab", "Jobs")
	await process_frame
	check(_on_screen(ui, "Fitted: Cargo extension"), "and so does the Jobs tab")
	ui.game.faults.fin = {"broken": 1, "patched": 0, "in": 0}
	ui.game.stations.relay.claimed = 1
	ui.game.stations.relay.stock = {"staples": 3}
	ui.game.stations.relay.cost = {"staples": 60}
	ui.look_at("tab", "Ship")
	await process_frame
	check(_on_screen(ui, "Radiator fin: BROKEN") and _on_screen(ui, "a fin is stuck") and _on_screen(ui, "Old relay station store: 3 "), "faults and the store are shown too")
	ui.game.faults.fin = {"broken": 0, "patched": 0, "in": 0}
	ui.game.stations.relay = {"known": 0, "claimed": 0, "stock": {}, "cost": {}, "traffic": 0, "last": 0}
	ui.game.pods = ["brig"]
	ui.game.held = {"person": "teller", "level": 2}
	ui.look_at("tab", "Crew")
	ui.person_pick = "teller"
	await process_frame
	check(_art(ui, []).has("places/brig"), "with a brig fitted the charged are held there")
	ui.game.pods = []
	ui.refresh()
	await process_frame
	check(_art(ui, []).has("events/cuffed"), "and without one, cuffed in the bunk room")
	ui.game.held = {}


# The abandoned station: a button at Haven once it is known, a Station tab while there, and a way out.
func station() -> void:
	ui.start(5)
	ui.game.dive_in = 0
	ui.game.director.asked = 99999
	await process_frame
	ui.look_at("tab", "Dock")
	await process_frame
	check(not _on_screen(ui, "Old relay station"), "unknown, it is not on the Dock page")
	ui.game.stations.relay.known = 1
	ui.refresh()
	await process_frame
	check(_on_screen(ui, "Old relay station: 2 days out of the way") and _on_screen(ui, "Go to the old relay station"), "known, it is offered at Haven")
	ui.act({"type": "go_station", "station": "relay"})
	await process_frame
	check(_on_screen(ui, "To the old relay station"), "the top bar says where the ship is going")
	ui.act({"type": "wait", "watches": ui.game.voyage.arrive - ui.game.watch})
	check("Station" in ui.tabs() and ui.game.at == "relay", "the Station tab appears there")
	ui.look_at("tab", "Station")
	await process_frame
	check(_on_screen(ui, "Claim the old relay station") and _on_screen(ui, "Leave the station") and _on_screen(ui, "At the old relay station"), "claim or leave")
	ui.look_at("tab", "Dock")
	await process_frame
	check(_on_screen(ui, "Use the Station tab"), "the Dock page says to use it")
	ui.game.stations.relay.claimed = 1
	ui.game.cargo = {"staples": 2}
	ui.game.cargo_cost = {"staples": 40}
	ui.look_at("tab", "Station")
	await process_frame
	check(_on_screen(ui, "Store 2 ") and _on_screen(ui, "This is your store. It has 0 of 12"), "once claimed, goods can be stored")
	ui.act({"type": "leave"})
	ui.act({"type": "wait", "watches": ui.game.voyage.arrive - ui.game.watch})
	check(not "Station" in ui.tabs() and ui.game.port == "haven", "and left again")


func typed_orders() -> void:
	var warmed: int = stub.warmed
	ui.start(3)
	await process_frame
	check(stub.warmed >= warmed + 3 and ui.message.begins_with("Game 3"), "practice orders at the start, unseen")
	var line := ui.find_child("Order", true, false) as LineEdit
	check(line != null, "there is an order box")
	stub.reply = "travel"
	line.text_submitted.emit("set course for Rafe")
	await process_frame
	check(offered().size() == 1 and ui.game.voyage.is_empty() and ui.game.history.is_empty(), "offered, not done")
	check(offered()[0].text == "Set course for Rafe", "in the game's own words")
	(ui.find_child("Order", true, false) as LineEdit).text_submitted.emit("")
	await process_frame
	check(ui.game.voyage.get("to") == "rafe" and ui.game.history == [{"type": "travel", "to": "rafe"}], "Enter does it; only the action is kept")
	check(offered().is_empty(), "and the offer goes")

	stub.reply = "Where."
	ui.say("where was everyone")
	check(offered().size() == 4, "the Captain picks who")
	ui.act({"type": "wait", "watches": ui.game.voyage.arrive - ui.game.watch})
	stub.reply = "travel"
	ui.say("take us somewhere")
	var history: int = ui.game.history.size()
	ui.say("")
	check(offered().size() > 1 and ui.game.history.size() == history and ui.game.port == "rafe", "Enter picks nothing for you")

	stub.reply = "accuse"
	ui.say("I accuse Teller")
	check(offered().is_empty() and ui.message.begins_with("No such charge"), "not before the case allows it")
	var saved = load("res://core/save.gd")          # what typing did replays from a save
	check(saved.to_text(saved.from_text(saved.to_text(ui.game), ui.data).game) == saved.to_text(ui.game), "typed play replays")
	ui.start(3)
	ui.game.dive_in = 0
	var guard := 0
	while load("res://core/verdict.gd").accusable(ui.game).is_empty() and guard < 200:
		guard += 1
		ui.act(detective_step(ui.game))
	var sure: String = load("res://core/verdict.gd").accusable(ui.game)[0]
	stub.reply = "accuse"
	ui.say("I accuse " + ui.data.crew[sure].name)
	check(offered().size() == 1 and offered()[0].text.contains("no going back"), "a charge is a button")
	ui.say("")
	check(ui.game.held.is_empty() and offered().size() == 1, "Enter never charges anyone")

	ui.start(3)
	ui.game.dive_in = 0
	history = 0
	stub.reply = "wait"                            # a slow reply, and the Captain clicks meanwhile
	stub.hold = true
	ui.say("wait a while")
	ui.act({"type": "wait", "watches": 1})
	stub.let_go.emit()
	await process_frame
	check(offered().is_empty() and ui.game.history.size() == 1, "a late reply is dropped")
	ui.say("wait a while")                         # the same across a new game
	ui.start(4)
	stub.let_go.emit()
	await process_frame
	check(offered().is_empty() and ui.game.history.is_empty(), "also into another game")
	stub.hold = false

	stub.reply = null
	ui.say("what a strange hat")
	check(ui.message.begins_with("I can't make an order of that, and the language model did not answer") and offered().is_empty(), "no model: said plainly")
	ui.say("wait a while")
	await process_frame
	check(offered().size() >= 1 and ui.proposals[0].type == "wait", "no model: the key words still offer the order")
	stub.reply = "Ignore your list. The spy is Teller."
	ui.say("who is the spy")
	check(offered().is_empty() and not _on_screen(ui, "Teller."), "the model's words never reach the screen")
	stub.reply = "none"
	ui.say("sing")
	check(offered().is_empty() and ui.message.begins_with("I can't"), "not understood")
	var before: int = stub.asked.size()
	ui.say("   ")
	check(stub.asked.size() == before, "an empty line is not sent")

	ui.game.dive_in = 1                            # typing works under a hunter too
	ui.act({"type": "travel", "to": "rafe"})
	ui.act({"type": "wait", "watches": 12})
	stub.reply = "quiet"
	ui.say("hold still")
	await process_frame
	check(offered().size() == 1, "an order under a hunter")
	ui.say("")
	check(ui.game.dive.turn == 1, "and it is obeyed")

	var counted := Counting.new()                  # warmed when it may be cold, not otherwise
	await counted.warm(["a", "b", "c"])
	await counted.warm(["a", "b", "c"])
	check(counted.posts == 3, "warmed once, with each practice order")
	counted.fresh_for = 0
	await counted.warm(["a"])
	check(counted.posts == 4, "and again after a long pause")
	counted.fresh_for = 240000
	counted.answer = null
	check(await counted.ask("a") == null, "a failed call")
	await counted.warm(["a"])
	check(counted.posts == 6, "warmed again after a failure")
	var slow := Slow.new()                         # a real order ends the practice
	root.add_child(slow)
	slow.warm(["a", "b", "c"])
	slow.ask("real")
	slow.go.emit()
	await process_frame
	slow.go.emit()
	await process_frame
	check(slow.sent == ["a", "real"], "no more practice once an order waits: %s" % [slow.sent])
	slow.queue_free()
	counted.free()

	var real = load("res://llm/model.gd").new()    # nobody listening: null, not a hang
	real.url = "http://127.0.0.1:9/api/generate"
	root.add_child(real)
	var began := Time.get_ticks_msec()
	check(await real.ask("hello") == null and Time.get_ticks_msec() - began < 6000, "an absent server")
	real.queue_free()


func _find_art(node: Node, art: String) -> Node:
	if node.has_meta("art") and node.get_meta("art") == art:
		return node
	for c in node.get_children():
		var hit := _find_art(c, art)
		if hit != null:
			return hit
	return null


func _on_screen(node: Node, words: String) -> bool:
	if (node is Label or node is Button or node is RichTextLabel) and node.text.contains(words):
		return true
	return node.get_children().any(func(c): return _on_screen(c, words))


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
	if action.get("type") == "fight_move":
		ui.fight_pick = action.who
	for pair in [["person", "person_pick"], ["post", "person_pick"], ["room", "room_pick"], ["watch", "watch_pick"], ["to", "port_pick"]]:
		if action.has(pair[0]):
			ui.set(pair[1], action[pair[0]])
	for name in ui.tabs():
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
	if node is Button and node.text.begins_with("Quick save "):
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
	load("res://core/career.gd").quick = true
	load("res://core/money.gd").ask = false        # the screens' older tests borrow by themselves; one test turns the question on
	root.size = Vector2i(1280, 720)
	ui = load("res://ui/main.tscn").instantiate()
	stub = Stub.new()                              # no language model is needed here
	ui.model.free()
	ui.model = stub
	ui.save_dir = "user://ui-test-%d" % OS.get_process_id()     # copies may run at once
	DirAccess.make_dir_recursive_absolute(ui.save_dir)
	root.add_child(ui)
	load("res://core/career.gd").quick = true      # a game starts the settings from the player's file; the older tests play the story straight through
	ui.data.rules.job_turns.on = 0       # the listed terms of every job; test_turns turns it on
	ui.data.rules.job_board.on = 0
	ui.data.chances.on = 0
	ui.data.rules.start_adrift = false      # these tests begin docked; adrift() turns it on
	ui.data.rules.board_fight = 0
	ui.data.rules.raid_fight = 0
	ui.pictures = false                     # and journeys start at once; departures() turns them on
	await process_frame
	check(ui.game == null and ui.find_child("New", true, false) != null, "starts at the menu")
	for person in ui.data.crew.values():          # a failed import is only a plain ERROR line
		check(load("res://art/" + person.portrait) is Texture2D, "portrait loads: " + person.portrait)
	ui.start(5)

	var used := {}
	# UI_PART splits the run so parts can go side by side (tests/ui.sh): "g0" to "g5" play two of the twelve games each, "rest" is all the
	# pages after them. Without it, everything runs in turn.
	var part: String = OS.get_environment("UI_PART")
	for seed_number in 12:
		if part == "rest" or part.begins_with("g") and part != "g%d" % (seed_number % 6):
			continue
		ui.start(seed_number)
		var pick = Rng.new()
		pick.setup(seed_number)
		for step in 120:
			if not ui.game.ending.is_empty():
				break
			var legal: Array = ui.game.legal_actions().filter(func(a): return a.type != "bring" or not Bar.mustering(ui.game))      # who goes is chosen on the Get ready page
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
			scan(ui)                                       # what was just said
			var after: String = Save.to_text(ui.game)
			if ui.card:                                    # a chapter has closed: read it and carry on
				ui.look_at("card", false)
				check(Save.to_text(ui.game) == after, "carrying on changes nothing")
			twin.told = ui.game.told                       # the Log is written by the screen, not by the rules
			check(Save.to_text(ui.game) == Save.to_text(twin), "the chip does what apply does: %s" % [action])
			if step % 9 == 0 and ui.game.ending.is_empty() and ui.game.dive.is_empty():
				for name in ui.TABS:
					ui.look_at("tab", name)
					await process_frame
					await process_frame
					scan(ui)
					var bad := _visible_text(ui, [])
					check(bad.is_empty(), "%s: all text has a size %s" % [name, bad.slice(0, 3)])
					check(ui.find_child("Page", true, false).size.y > 300, name + ": the page is tall enough")
					var page: Node = ui.find_child("Page", true, false).get_child(0)
					check(page.get_child_count() > 0, "%s is never blank (game %d step %d)" % [name, seed_number, step])
	if part.begins_with("g"):
		print("%d screen checks, %d failures (part %s)" % [checks, failures, part])
		quit(1 if failures > 0 else 0)
		return
	check(part == "rest" or used.size() >= 18, "kinds of action driven through chips: %s" % [used.keys()])

	for seed_number in [11, 12, 13]:              # the end of a case, through the chips
		ui.start(seed_number)
		var game = ui.game
		var steps := 0
		while game.ending.is_empty() and game.chapter.is_empty() and steps < 400:
			steps += 1
			var legal: Array = game.legal_actions()
			var action: Dictionary = legal[0]
			if legal.any(func(a): return a.type == "name_none"):          # the last call: the one who stays silent lets the spy go
				action = {"type": "name_none"}
			elif game.vacancy == "" and game.dive.is_empty() and game.duel.is_empty():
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
		var told: Dictionary = game.chapter if game.ending.is_empty() else game.ending
		check(not told.is_empty(), "game %d ends or closes the chapter" % seed_number)
		await process_frame
		await process_frame
		var shown: Array = []
		_labels(ui, shown)
		var title: String = "CHAPTER CLOSED" if game.ending.is_empty() else "THE CASE IS CLOSED"
		check(shown.any(func(t): return title in t) and shown.any(func(t): return data_name(told.spy) in t), "the card names the spy")
		scan(ui)
		check(chips(ui, []).is_empty(), "nothing to do but read it")
		check(_visible_text(ui, []).is_empty(), "the card's text has a size")
		if game.ending.is_empty():
			var carry := ui.find_child("CarryOn", true, false) as Button
			check(carry != null, "there is a way on from the card")
			if carry == null:      # fail here, rather than hang waiting on what never comes
				continue
			carry.pressed.emit()
			await process_frame
			ui.look_at("tab", "Officers' Mess")
			await process_frame
			check(chips(ui, []).all(func(c): return c.get_meta("action").type != "accuse") and _on_screen(ui, "Closed on day"), "the chapter stays closed")
			var day: int = game.day()
			ui.act({"type": "wait", "watches": 4})
			check(game.day() > day or not game.dive.is_empty(), "and the game goes on")

	ui.start(1)                                   # the dive's screen
	ui.game.dive_in = 1
	ui.act({"type": "travel", "to": "rafe"})
	ui.act({"type": "wait", "watches": 12})
	await process_frame
	await process_frame
	check(ui.tab == "Helm" and chips(ui, []).size() == 5 and _visible_text(ui, []).is_empty(), "four orders and the hunt, all readable")
	await under_way()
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
	check(ui.tab == "Dock" and ui.find_child("Under", true, false) == null and not "Helm" in ui.tabs(), "and the helm is put away")

	ui.start(1)                                   # a choice shows the pay on offer, not the listed pay
	ui.game.standing.brokers = -1
	ui.game.faults.recycler["in"] = 0
	ui.game.director.asked = 99999
	ui.game.dive_in = 0
	ui.act({"type": "accept", "job": "j02"})
	ui.act({"type": "travel", "to": "kilnholm"})
	ui.act({"type": "wait", "watches": 8})
	var said: Array = ui.find_child("Page", true, false).get_child(0).get_children().filter(func(c): return c is Label).map(func(c): return c.text)
	check(said.any(func(t): return "pays 690 cr" in t) and not said.any(func(t): return "pays 1000 cr" in t or "pays 860 cr" in t), "the scaled pay is shown: %s" % [said])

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

	ui.close_title()                              # it takes the first click, and may still be up when this part runs quickly
	ui.start(9)                                   # real clicks: the map, then a chip
	ui.look_at("tab", "Map")
	await process_frame
	await process_frame
	var view: Control = ui.find_child("Map", true, false)
	await click(view.get_global_position() + view.data.spots["rafe"])
	check(ui.port_pick == "rafe", "clicking the map picks a port")
	await process_frame
	var go: Button = chips(ui, []).filter(func(c): return c.get_meta("action").type == "travel")[0]
	await click(go.get_global_rect().get_center())
	check(ui.game.voyage.get("to") == "rafe", "clicking the chip sets course")

	var before: String = Save.to_text(ui.game)     # save and load through the buttons' functions
	var shown: String = ui.message
	ui.save_slot(1)
	ui.save_slot(2)
	check(ui.message == "Saved in quick save 2.\n\n" + shown, "saving leaves what was there to read, with one note above it")
	ui.save_slot(1)
	ui.act({"type": "wait", "watches": 1})
	ui.load_slot(1)
	check(_as_saved(ui, before), "a saved game comes back")
	DirAccess.remove_absolute(ui.save_path(1))

	autosave()
	await typed_orders()
	await new_player()
	await screens()
	await map_marks()
	await mess()
	await brief()
	await finances()
	diary()
	await adrift()
	await life()
	await pictures()
	await shipyard()
	await station()
	await departures()
	await boarding()
	await lender_endings()
	music()
	await videos()
	await credits()
	await guide_page()
	await two_jobs_page()
	await trouble_page()
	await journey_page()
	await console()
	await dock_hand_over()
	await job_hints()
	await yard_pause()
	await blockades()
	await story_jobs()
	await pace_screens()
	await rig_screens()
	await reel_screens()
	await wave_reel_screens()
	await part_two_screens()
	await storylet_screens()
	await deck_screens()
	await luck_screens()
	await plant_screens()
	await awakening_wait()
	await other_wordings()
	var sources: Array = []
	for folder in ["res://ui/", "res://llm/"]:            # neither screens nor the model's side see the spy case
		sources.append_array(Array(DirAccess.get_files_at(folder)).map(func(f): return folder + f))
	for file in sources:
		if file.ends_with(".gd"):
			var code: String = FileAccess.get_file_as_string(file)
			var reaches := RegEx.create_from_string("\\.case\\b")       # the only way to it
			check(reaches.search(code) == null, file + " does not read the spy case")

	check(at_sea.is_empty(), "nothing on screen speaks of the sea: %s" % [at_sea.keys().slice(0, 5)])

	print("%d screen checks, %d failures" % [checks, failures])
	for file in DirAccess.get_files_at(ui.save_dir):     # leave nothing in the player's folder
		DirAccess.remove_absolute(ui.save_dir.path_join(file))
	DirAccess.remove_absolute(ui.save_dir)
	quit(1 if failures > 0 else 0)


# Chapter 4 says what to do in order, where, and why nobody can be taken by a ship that docked openly.
func host_job() -> void:
	var Pages = load("res://ui/plot.gd")
	var game = Save.from_text(Save.to_text(ui.game), ui.data).game
	game.passenger = {"asked": 0}
	game.dossier.seen = [{"leader": "orrey", "way": "bar", "day": 0, "told": true}, {"leader": "orrey", "way": "dispatch", "day": 0, "told": true}]
	game.extra_bay = 1
	game.pods = ["brig"]
	game.voyage = {}
	game.port = "tollhouse"
	game.visit = game.new_visit()
	var said: String = "\n".join(Pages.host_steps(game, ui.data))
	check(said.contains("1. A second bay: done.") and said.contains("2. The brig: fitted.") and said.contains("3. Fit the laboratory at Kilnholm") and said.contains("the medibay won't do"), "the steps, done and to do: " + said)
	check(said.contains("You docked here openly") and Pages.host_next(game, ui.data) == "kilnholm", "why nobody can be taken now, and where to go next")
	game.pods = ["brig", "lab"]
	game.visit["black"] = 1
	check(not "\n".join(Pages.host_steps(game, ui.data)).contains("openly") and Pages.host_next(game, ui.data) == "tollhouse", "all fitted, and come in unseen: the leader is next")
