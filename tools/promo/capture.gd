# Drives the real game screens for promo footage. Run through tools/promo/capture.sh (an invisible display and a throwaway save folder).
#   godot --path game --script ../tools/promo/capture.gd -- shot=jobs [still=out.png]
# Each shot sets up a fixed game (a fixed seed, so repeatable), then lets the screen run for a few seconds.
extends SceneTree

var ui


class Stub extends Node:
	func ask(_p: String) -> Variant:
		return "none"

	func chat(_p: String) -> Variant:
		return null

	func warm(_p: Array) -> void:
		pass


var shot := ""
var still := ""


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("shot="):
			shot = a.substr(5)
		if a.begins_with("still="):
			still = a.substr(6)
	_run.call_deferred()


func hold(seconds: float) -> void:
	for i in int(seconds * 30):
		await process_frame


func chip(type: String) -> Button:
	for c in ui.find_children("*", "Button", true, false):
		if c.has_meta("action") and c.get_meta("action").type == type and not c.disabled:
			return c
	return null


func _run() -> void:
	load("res://core/career.gd").quick = true
	load("res://core/money.gd").ask = false
	root.size = Vector2i(1280, 720)
	ui = load("res://ui/main.tscn").instantiate()
	ui.model.free()
	ui.model = Stub.new()
	ui.save_dir = "user://capture"
	DirAccess.make_dir_recursive_absolute(ui.save_dir)
	root.add_child(ui)
	await hold(0.5)
	await call("shot_" + shot)
	if still != "":
		root.get_viewport().get_texture().get_image().save_png(still)
	quit()


func shot_title() -> void:
	for b in ui.find_children("*", "Button", true, false):
		if b.text == "Test Save":
			b.hide()
	await hold(8)


func _start(n: int) -> void:
	ui.pictures = false
	ui.start(n)
	ui.game.dive_in = 0
	ui.game.voyage = {}
	ui.game.faults.recycler["in"] = 0
	ui.game.director.asked = 99999
	ui.refresh()


func shot_ship() -> void:
	_start(6)
	ui.look_at("tab", "Ship")
	await hold(3)
	ui.look_at("tab", "Crew")
	await hold(4)


func shot_map() -> void:
	_start(6)
	ui.look_at("tab", "Map")
	await hold(2)
	ui.map_lanes = true
	ui.refresh()
	await hold(5)


func shot_jobs() -> void:
	_start(6)
	ui.look_at("tab", "Jobs")
	await hold(3)
	ui.act({"type": "accept", "job": "j01"})
	await hold(4)


func shot_market() -> void:
	_start(6)
	ui.look_at("tab", "Market")
	await hold(3)
	ui.act({"type": "buy", "good": "water", "crates": 8})
	await hold(4)


func shot_bar() -> void:
	_start(6)
	ui.look_at("tab", "Bar") if ui.tabs().has("Bar") else ui.look_at("tab", "Dock")
	await hold(3)
	var c := chip("bar_round")
	if c != null:
		c.pressed.emit()
	await hold(5)


func shot_scanner() -> void:
	_start(6)
	ui.act({"type": "travel", "to": "rafe"})
	ui.game.voyage.erase("hunter")
	ui.look_at("tab", "Signals")
	await hold(3)
	ui.game.voyage["contact_kind"] = "freighter"
	ui.game.voyage["contact_until"] = ui.game.watch + 40
	ui.game.voyage["contact_bearing"] = 3
	ui.refresh()
	await hold(4)
	var c := chip("stalk")
	if c != null:
		c.pressed.emit()
	ui.look_at("tab", "Helm")
	await hold(5)


func shot_silent() -> void:
	_start(4)
	ui.act({"type": "travel", "to": "greenreach"})
	ui.game.voyage.erase("hunter")
	load("res://core/dive.gd").start(ui.game)
	ui.refresh()
	ui.look_at("tab", "Helm")
	await hold(3)
	var c := chip("order")
	for i in 3:
		c = chip("order")
		if c != null:
			c.pressed.emit()
		await hold(2)


func shot_duel() -> void:
	_start(4)
	ui.act({"type": "travel", "to": "greenreach"})
	ui.game.voyage.erase("hunter")
	load("res://core/duel.gd").start(ui.game)
	ui.game.duel = {"turn": 0, "you": [0, 0], "face": [1, 0], "it": [3, 1], "its_face": [-1, 0], "heading": [-1, 0], "dist": 2, "crippled": 0}
	ui.refresh()
	ui.look_at("tab", "Helm")
	await hold(4)
	ui.act({"type": "jump", "cell": load("res://core/duel.gd").cell_of(ui.game, [0, 1])})
	await hold(4)


func shot_fight() -> void:
	_start(4)
	load("res://core/fight.gd").start(ui.game, "bar", ["okoye"], 3, "test")
	ui.refresh()
	ui.look_at("tab", "Fight")
	await hold(3)
	ui.find_child("Pick_1", true, false).pressed.emit()
	await hold(2)
	var squares: Array = ui.find_children("Go_*", "Button", true, false)
	if not squares.is_empty():
		squares[0].pressed.emit()
	await hold(2)
	ui.find_child("FightGo", true, false).pressed.emit()
	await hold(3)


func shot_boarding() -> void:
	_start(4)
	load("res://core/fight.gd").start(ui.game, "hold", ["okoye", "kovac"], 3, "prize")
	ui.refresh()
	ui.look_at("tab", "Fight")
	await hold(3)
	for round in 2:
		ui.find_child("Pick_1", true, false).pressed.emit()
		await hold(1.5)
		var squares: Array = ui.find_children("Go_*", "Button", true, false)
		if not squares.is_empty():
			squares[0].pressed.emit()
		await hold(1.5)
		ui.find_child("FightGo", true, false).pressed.emit()
		await hold(2.5)


func shot_dock() -> void:
	_start(6)
	ui.look_at("tab", "Dock")
	await hold(5)
