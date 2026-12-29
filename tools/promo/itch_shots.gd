# Takes the itch.io screenshots from the real screens at 1920x1080. Run through tools/promo/itch_shots.sh (an invisible display and a throwaway save folder).
#   godot --path game --rendering-driver opengl3 --script ../tools/promo/itch_shots.gd -- out=DIR
# A fixed seed for each, so the same game is drawn each time. Nothing of the story after its first chapter is shown.
extends SceneTree

var ui
var out := ""


class Stub extends Node:
	func ask(_p: String) -> Variant:
		return null

	func chat(_p: String) -> Variant:
		return null

	func warm(_p: Array) -> void:
		pass


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	_run.call_deferred()


func hold(frames := 15) -> void:
	for i in frames:
		await process_frame


func snap(name: String, scroll := 0, wait := 45) -> void:
	await hold()
	var page := ui.find_child("Page", true, false) as ScrollContainer
	if page != null:
		page.scroll_vertical = scroll
	await hold(wait)
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, name])


func press(name: String) -> void:
	var b: Node = ui.find_child(name, true, false)
	if b != null:
		b.pressed.emit()
	else:
		print("MISSING ", name)


func chip(type: String) -> Button:
	for c in ui.find_children("*", "Button", true, false):
		if c.has_meta("action") and c.get_meta("action").type == type and not c.disabled:
			return c
	return null


func fresh(n: int) -> void:
	ui.pictures = true
	ui.start(n)
	ui.intro = false
	ui.story = -1
	calm()


func calm() -> void:
	ui.game.dive_in = 0
	ui.game.voyage = {}
	ui.game.faults.recycler["in"] = 0
	ui.game.director.asked = 99999
	ui.refresh()


# A game in which the spy has gone, so the lanes are open and days are ordinary ones. It names nobody.
func later() -> void:
	ui.game.chapter = {"outcome": "sandbox", "spy": "", "day": 0, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0, "embed": 7, "embed_day": 0}
	ui.refresh()


func under_way(n: int, to: String) -> void:
	fresh(n)
	ui.act({"type": "travel", "to": to})
	ui.look_at("leaving", "")
	ui.game.voyage.erase("hunter")


# Passes a trip or a wait a watch at a time, closing any card, so that the diary has days to write about.
func days(n: int) -> void:
	for i in n * 4:
		ui.act({"type": "wait", "watches": 1})
		ui.done = {}
		ui.leaving = ""
		if not ui.game.dive.is_empty() or not ui.game.deciding.is_empty() or not ui.game.duel.is_empty():
			break
		ui.game.dive_in = 0
		if ui.game.voyage.has("hunter"):
			ui.game.voyage.erase("hunter")


func _run() -> void:
	load("res://core/career.gd").quick = true
	load("res://core/money.gd").ask = false
	root.size = Vector2i(1920, 1080)
	load("res://ui/main.gd").show_title = false
	ui = load("res://ui/main.tscn").instantiate()
	ui.model.free()
	ui.model = Stub.new()
	ui.save_dir = "user://itch"
	DirAccess.make_dir_recursive_absolute(ui.save_dir)
	root.add_child(ui)
	await hold(20)
	for b in ui.find_children("*", "Button", true, false):
		if b.text == "Test Save":
			b.hide()
	await snap("title", 0, 120)
	fresh(6)
	ui.look_at("tab", "Dock")
	await snap("dock")
	ui.look_at("tab", "Bar")
	await snap("bar")
	ui.look_at("tab", "Crew")
	await snap("crew")
	ui.look_at("tab", "Ship map")
	await snap("shipmap")
	ui.look_at("tab", "Officers' Mess")
	await snap("case", 0, 300)       # the lights in the picture come on first
	ui.look_at("tab", "Map")
	ui.look_at("port_pick", "greenreach")
	await snap("map")
	await snap("mapjobs", 430)
	later()
	ui.look_at("map_lanes", true)
	await snap("lanes")
	# evenings: any of them can come up in a game; three are drawn to choose from
	for pair in [["okoye", "drink", "teller", "coffee"], ["kovac", "view", "rauth", "vr"], ["teller", "match", "kovac", "noodles"]]:
		fresh(6)
		later()
		ui.look_at("tab", "Bar")
		ui.game.next_treat = ui.game.day()
		for f in ui.game.notoriety:
			ui.game.notoriety[f] = 0
		ui.act({"type": "treat"})
		var all: Array = ui.data.night.outings
		ui.done = {"night": [all.filter(func(o): return o.who == pair[0] and o.what == pair[1])[0], all.filter(func(o): return o.who == pair[2] and o.what == pair[3])[0]]}
		ui.refresh()
		await snap("night-" + pair[0], 0, 60)
	for n in [6, 11, 23]:             # a trading week: the diary has something to say, and the market board knows other prices
		fresh(n)
		later()
		ui.game.cash = 2400
		ui.act({"type": "buy", "good": "parts", "crates": 6})
		ui.act({"type": "travel", "to": "greenreach"})
		days(3)
		ui.act({"type": "sell", "good": "parts", "crates": 3})
		ui.act({"type": "buy", "good": "staples", "crates": 8})
		ui.done = {}
		ui.look_at("tab", "Market")
		await snap("market-%d" % n, 215)
		ui.act({"type": "travel", "to": "kilnholm"})
		days(3)
		ui.act({"type": "treat"})
		ui.act({"type": "travel", "to": "haven"})
		days(4)
		ui.act({"type": "sell", "good": "staples", "crates": 8})
		ui.done = {}
		ui.look_at("tab", "Diary")
		await snap("diary-%d" % n)
	under_way(6, "rafe")
	ui.look_at("tab", "Signals")
	ui.game.voyage["contact_kind"] = "freighter"
	ui.game.voyage["contact_until"] = ui.game.watch + 40
	ui.game.voyage["contact_bearing"] = 3
	ui.refresh()
	await snap("scanner", 330)
	var stalk := chip("stalk")
	if stalk != null:
		stalk.pressed.emit()
		ui.look_at("tab", "Helm")
		await snap("hunt")
	under_way(4, "greenreach")
	load("res://core/dive.gd").start(ui.game)
	ui.refresh()
	ui.look_at("tab", "Helm")
	await hold(20)
	for i in 2:
		var order := chip("order")
		if order != null:
			order.pressed.emit()
		await hold(10)
	await snap("silent")
	under_way(4, "greenreach")
	load("res://core/duel.gd").start(ui.game)
	ui.game.duel = {"turn": 0, "you": [0, 0], "face": [1, 0], "it": [3, 1], "its_face": [-1, 0], "heading": [-1, 0], "dist": 2, "crippled": 0}
	ui.refresh()
	ui.look_at("tab", "Helm")
	await snap("duel")
	for room in [["fight", "bar", ["okoye"], "test"], ["boarding", "hold", ["okoye", "kovac"], "prize"]]:
		fresh(4)
		load("res://core/fight.gd").start(ui.game, room[1], room[2], 3, room[3])
		ui.refresh()
		ui.look_at("tab", "Fight")
		await hold(20)
		press("Pick_1")
		await snap(room[0])
	quit()
