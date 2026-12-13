# The frame. It draws the game and passes clicks to it: nothing here changes the game except through apply().
# The only state kept is what is being looked at. The page is rebuilt after every click.
extends Control

const GameData = preload("res://core/game_data.gd")
const Game = preload("res://core/game.gd")
const Save = preload("res://core/save.gd")
const Words = preload("words.gd")
const Pages = preload("pages.gd")

const TABS := ["Port", "Map", "Market", "Money", "Ship", "Crew", "Board", "Log"]
const SLOTS := 3

var data = GameData.new()
var game = null
var save_dir := "user://"
var tab := "Port"
var message := "Choose a new game or load a saved one."
var port_pick := ""
var room_pick := "control"
var person_pick := "rauth"
var watch_pick := -1          # -1: the latest
var board_pick := ""          # "", "reports" or a crew id
var seed_text := ""
var _shown := ""              # the tab last drawn, to keep its scroll place


# Buttons that stand out from the dark backdrop.
static func _look() -> Theme:
	var look := Theme.new()
	var colours := {"normal": Color(0.2, 0.27, 0.38), "hover": Color(0.27, 0.36, 0.5), "pressed": Color(0.35, 0.45, 0.6), "disabled": Color(0.12, 0.14, 0.18)}
	for type in ["Button", "OptionButton"]:
		for state in colours:
			var box := StyleBoxFlat.new()
			box.bg_color = colours[state]
			box.set_corner_radius_all(4)
			box.set_content_margin_all(5)
			look.set_stylebox(state, type, box)
	return look


func _ready() -> void:
	theme = _look()
	if not data.load_from("res://data"):
		message = "The game data is damaged:\n" + "\n".join(data.errors)
	refresh()


func start(seed_number: int) -> void:
	game = Game.new(data)
	game.new_game(seed_number)
	tab = "Port"
	message = "Game %d. You are the Captain of the Siebenschlaefer. Someone aboard is not who they claim." % game.game_seed
	refresh()


# Every chip that does something in the game comes here.
func act(action: Dictionary) -> void:
	var notes: int = game.notes.size()
	var why: String = game.apply(action)
	if why != "":
		message = "Not possible: %s." % why
	else:
		var lines: Array = game.events.map(func(e): return Words.event(data, e))
		for note in game.notes.slice(notes):
			lines.append(Words.note(data, note))
		message = "\n\n".join(lines) if not lines.is_empty() else "Done."
		if game.events.any(func(e): return e.kind == "decision") or game.vacancy != "":
			tab = "Port"
		if action.type == "travel":
			port_pick = ""
	refresh()


func save_path(slot: int) -> String:
	return save_dir.path_join("save-%d.json" % slot)


func save_slot(slot: int) -> void:
	var why: String = Save.write(game, save_path(slot))
	message = "Saved in slot %d." % slot if why == "" else why
	refresh()


func load_slot(slot: int) -> void:
	var loaded: Dictionary = Save.read(save_path(slot), data)
	if loaded.game == null:
		message = loaded.error
	else:
		game = loaded.game
		tab = "Port"
		watch_pick = -1
		message = "Slot %d loaded." % slot
	refresh()


func look_at(what: String, value: Variant) -> void:
	set(what, value)
	refresh()


func refresh() -> void:
	var page_was := find_child("Page", true, false) as ScrollContainer
	var place: int = page_was.scroll_vertical if page_was != null and _shown == tab else 0
	_shown = tab
	for child in get_children():
		remove_child(child)
		child.queue_free()
	var back := ColorRect.new()
	back.color = Color(0.07, 0.09, 0.13)
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 10)
	add_child(margin)
	var rows := VBoxContainer.new()
	margin.add_child(rows)
	if game == null:
		Pages.start(self, rows)
		return
	if not game.ending.is_empty():
		Pages.ending(self, rows)
		return
	if not game.dive.is_empty():
		Pages.dive(self, rows)
		return
	Pages.top_bar(self, rows)
	var middle := HBoxContainer.new()
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rows.add_child(middle)
	var tabs := VBoxContainer.new()
	tabs.custom_minimum_size.x = 100
	middle.add_child(tabs)
	for name in TABS:
		var button := Button.new()
		button.text = name
		button.name = "Tab" + name
		button.disabled = name == tab
		button.pressed.connect(look_at.bind("tab", name))
		tabs.add_child(button)
	var scroll := ScrollContainer.new()
	scroll.name = "Page"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	middle.add_child(scroll)
	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(page)
	Pages.build(self, page)
	var told := RichTextLabel.new()
	told.name = "Told"
	told.text = message
	told.custom_minimum_size.x = 330
	middle.add_child(told)
	Pages.bottom_bar(self, rows)
	if place > 0:
		get_tree().process_frame.connect(func():      # once the new page has its height
			if is_instance_valid(scroll):
				scroll.scroll_vertical = place, CONNECT_ONE_SHOT)
