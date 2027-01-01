# Takes the pictures for the player guide from the real screens (docs/plan-g54-player-guide.md). Run through tools/guide/shots.sh.
#   godot --path game --rendering-driver opengl3 --script ../tools/guide/shots.gd -- out=DIR
# A fixed seed for each, so the same game is drawn each time. Early game only: nothing past the first chapter is shown.
extends SceneTree

var ui
var out := ""
var only := ""             # only=hacking: just that one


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
		if a.begins_with("only="):
			only = a.substr(5)
	_run.call_deferred()


func hold(frames := 12) -> void:
	for i in frames:
		await process_frame


func scroll_to(pixels: int) -> void:
	await hold()
	var page := ui.find_child("Page", true, false) as ScrollContainer
	if page != null:
		page.scroll_vertical = pixels


func snap(name: String) -> void:
	await hold()
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, name])


func chip(type: String) -> Button:
	for c in ui.find_children("*", "Button", true, false):
		if c.has_meta("action") and c.get_meta("action").type == type and not c.disabled:
			return c
	return null


func _fresh(n: int) -> void:
	ui.pictures = true
	ui.start(n)
	ui.intro = false
	ui.story = -1
	ui.game.dive_in = 0
	ui.game.voyage = {}
	ui.game.faults.recycler["in"] = 0
	ui.game.director.asked = 99999
	ui.refresh()


# Somebody else's computer, with the watchman heard.
func _hacking() -> void:
	_fresh(6)
	var job: Dictionary = ui.data.jobs["j262"]
	ui.game.port = job.to_port
	ui.game.visit = ui.game.new_visit()
	ui.game.job = {"id": job.id, "day": ui.game.day(), "pay": job.pay, "scale": 10000}
	load("res://core/hack.gd").begin(ui.game, job, 0)
	ui.look_at("tab", "Dock")
	ui.act({"type": "hack", "do": "listen"})
	await snap("hacking")


func _run() -> void:
	load("res://core/career.gd").quick = true
	load("res://core/money.gd").ask = false
	root.size = Vector2i(1280, 720)
	load("res://ui/main.gd").show_title = false
	ui = load("res://ui/main.tscn").instantiate()
	ui.model.free()
	ui.model = Stub.new()
	ui.save_dir = "user://guide"
	DirAccess.make_dir_recursive_absolute(ui.save_dir)
	root.add_child(ui)
	await hold(20)
	for b in ui.find_children("*", "Button", true, false):
		if b.text == "Test Save":
			b.hide()
	if only == "hacking":
		await _hacking()
		quit()
		return
	await snap("menu")
	await _hacking()
	_fresh(6)
	ui.look_at("tab", "Dock")
	await snap("screen")
	ui.look_at("tab", "Map")
	ui.look_at("port_pick", "greenreach")
	await scroll_to(420)
	await snap("map")
	ui.look_at("tab", "Dock")
	ui.act({"type": "accept", "job": "j01"})
	await hold()
	var page := ui.find_child("Page", true, false) as ScrollContainer
	if page != null:
		page.scroll_vertical = 150
	await snap("jobs")
	ui.look_at("tab", "Market")
	await snap("market")
	ui.look_at("tab", "Money")
	await scroll_to(620)
	await snap("money")
	ui.game.matters = {"open": {"kovac": {"kind": "ration", "day": ui.game.day(), "tried": 0, "known": false, "clue": ["rauth", "kovac", "okoye"]}}, "calm": {}, "seen": ui.game.day()}
	ui.look_at("tab", "Crew")
	await snap("crew")
	ui.look_at("tab", "Officers' Mess")
	await snap("case")
	ui.look_at("tab", "Console")
	ui.speak("how do I make money?")
	ui.speak("where was Teller on watch 1?")
	await snap("console")
	_fresh(6)
	ui.look_at("tab", "Bar")
	await snap("careers")
	_fresh(6)
	ui.act({"type": "travel", "to": "rafe"})
	ui.look_at("leaving", "")
	ui.game.voyage.erase("hunter")
	ui.look_at("tab", "Signals")
	ui.game.voyage["contact_kind"] = "freighter"
	ui.game.voyage["contact_until"] = ui.game.watch + 40
	ui.game.voyage["contact_bearing"] = 3
	ui.refresh()
	await scroll_to(330)
	await snap("scanner")
	_fresh(4)
	ui.act({"type": "travel", "to": "greenreach"})
	ui.look_at("leaving", "")
	ui.game.voyage.erase("hunter")
	load("res://core/dive.gd").start(ui.game)
	ui.refresh()
	ui.look_at("tab", "Helm")
	await hold(10)
	var order := chip("order")
	if order != null:
		order.pressed.emit()
	await scroll_to(260)
	await snap("silent")
	_fresh(4)
	ui.act({"type": "travel", "to": "greenreach"})
	ui.look_at("leaving", "")
	ui.game.voyage.erase("hunter")
	load("res://core/duel.gd").start(ui.game)
	ui.game.duel = {"turn": 0, "you": [0, 0], "face": [1, 0], "it": [3, 1], "its_face": [-1, 0], "heading": [-1, 0], "dist": 2, "crippled": 0}
	ui.refresh()
	ui.look_at("tab", "Helm")
	await snap("duel")
	ui.game.duel.crippled = 1
	ui.refresh()
	await snap("boarding")
	_fresh(4)
	load("res://core/fight.gd").start(ui.game, "bar", ["okoye"], 3, "test")
	ui.refresh()
	ui.look_at("tab", "Fight")
	await hold(10)
	var pick: Node = ui.find_child("Pick_1", true, false)
	if pick != null:
		pick.pressed.emit()
	await snap("fight")
	quit()
