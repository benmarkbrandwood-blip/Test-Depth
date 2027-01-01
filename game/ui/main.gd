# The frame. It draws the game and passes clicks to it: nothing here changes the game except through apply().
# The only state kept is what is being looked at. The page is rebuilt after every click.
extends Control

const Yards = preload("res://core/yards.gd")
const Rng = preload("res://core/rng.gd")
const GameData = preload("res://core/game_data.gd")
const Game = preload("res://core/game.gd")
const Pace = preload("res://ui/pace.gd")
const Save = preload("res://core/save.gd")
const Losses = preload("res://core/losses.gd")
const Report = preload("res://core/report.gd")
const Words = preload("words.gd")
const Comms = preload("res://core/comms.gd")
const Moons = preload("res://core/moons.gd")
const Jobs = preload("res://core/jobs.gd")
const World = preload("res://core/world.gd")
const Routes = preload("res://core/routes.gd")
const MoonVoice = preload("res://llm/moon_voice.gd")
const Pages = preload("pages.gd")
const AfterPages = preload("res://ui/after_pages.gd")
const Verdict = preload("res://core/verdict.gd")
const ShipVoice = preload("res://llm/ship_voice.gd")
const Reader = preload("res://llm/reader.gd")
const Model = preload("res://llm/model.gd")
const Music = preload("music.gd")

const Bar = preload("res://core/bar.gd")
const Saves = preload("res://ui/saves.gd")
const Ready = preload("res://core/ready.gd")
const ReadyPage = preload("res://ui/ready_page.gd")
const HollowPage = preload("res://ui/hollow_page.gd")
const TABS := ["Dock", "Jobs", "Map", "Market", "Money", "Ship", "Ship map", "Console", "Crew", "Officers' Mess", "Log", "Diary", "Notes", "Help"]
const NEWS := ["courier_done", "relics_seized", "blockade_started", "blockade_lifted", "blockade_returned", "moon_stage", "moon_hand", "orders_caught", "archive_read", "archive_lost", "records_read", "hack_end", "compared", "guest_aboard", "moon_told", "command_named", "command_cleared", "hollow_told", "moons_gathered", "chord_consent", "blockade_run", "chord_released", "chord_failed", "chord_free", "war_over", "area_watch", "recalled", "moon_met", "host_missed", "delivered_up", "fee_paid", "trace_paid", "trace_told", "forfeited", "escaped", "luck"]
const SLOTS := 3
const AUTOSAVES := 5          # the newest five rests; autosave-1 is the latest

var data = GameData.new()
var game = null
var save_dir := "user://"
var tab := "Dock"
var fight_pick := -1              # the fighter being given orders
var fight_hits: Array = []        # the blows of the orders last carried out, and when, for the fight map
var fight_hit_at := 0
var message := "Choose a new game or load a saved one."
var port_pick := ""
var route_system := ""         # the far system whose places are shown on the course page
var map_system := ""       # a system being looked at on the Map page; "" for the ship's own
var map_back := {}         # the page that "Show on map" was pressed on, and how far down it: {tab, place}
var map_lanes := false     # the Map page shows the chart of the lanes
var route_quiet := false          # the last leg of the route is to be run silent
var route: Array = []          # the stops still to sail, after the leg in hand (not saved: a lost route is only replanned)
var _routing := false
var room_pick := "control"
var deck_pick := "control"    # the room shown on the deck plan
var part_pick := ""            # and the part
var jottings := ""            # the player's own notes: kept by game number, never part of the game
var person_pick := "rauth"
var watch_pick := -1          # -1: the latest
var board_pick := ""          # "", "reports" or a crew id
var plot_pick := "spy"
var host_picks: Array = []      # the names ticked among Brandt's six
var sale_pick := ""           # where the finances page sells the goods; "": work it out
var seed_text := ""
var part_two := false            # the start page shows the warning before Part 2
var after_card: Dictionary = {}   # Part 2: what has just happened, as a card
var lamps: Array = []             # Part 2: the lamps picked for a lock, before the ship tries them, and after which try
var lamps_for := -1
var wave_reel := false             # the wave has gone out: its card leads on into the whole reel
var reel_at := 0                   # the reel after an ending: 0 is the ending page, 1 and on are its parts
var _auto_key := ""           # where and when the newest autosave was made
var _shown := ""              # the tab last drawn, to keep its scroll place
var sound = Music.new()       # the background music: reads the screen, never changes the game
var model = Model.new()       # anything with ask(prompt) and warm(); tests put a stand-in here
var proposals: Array = []     # what the last typed order could mean
var typing := false           # keep the cursor in the order box
var dive_last := ""          # the last order given while under (not saved): the page shows the ship venting after Vent heat
var story := -1               # the picture story before the orders: the panel shown, or -1
var intro := false            # the opening story is up
var credits := false          # the credits are up
var setup := false            # the settings page is up
var ready_for: Dictionary = {}     # the move that starts a fight, while the Captain gets ready for it (ready_page.gd)
var ready_with: Array = []         # who is going
var saves := false            # the Save and load screen is up (saves.gd)
var saves_said := ""          # its last note
var saves_draft := ""         # half-typed comment for a new save point
var saves_edit := ""          # the save point whose comment is being changed
var saves_delete := ""        # the one about to be deleted, once more is pressed
var guide := false            # the player guide is up
var chosen: Dictionary = {}   # difficulty for the next new game (empty: Normal)
var legal := ""               # which licence text the credits are showing
var card := false             # the chapter's closing card is up
var news_picture := ""         # the picture for the news card, when the day's news has one
var news: Array = []           # what the day brought that must not be missed, told on a card of its own
var card_kind := "spy"        # which chapter's
var done: Dictionary = {}     # the job just delivered: its card is up
var pictures := true          # the tests of other things turn them off
var leaving := ""             # where the ship has just left from: its picture is up
var _asked := 0               # a reply is stale once this moves on
var talk: Array = []          # what has passed on the ship's console: not saved, not part of the game
var order_draft := ""         # half-typed order: kept while other buttons are pressed, until it is sent
var console_typed := ""        # the last ship reply typed out on the console screen
var draft := ""               # half-typed to the ship: kept across a redraw
var hollow := false              # out at the relay with Hollow: its scene fills the screen
var hollow_step := 0             # how far along the walk there; past the end, its questions
var moon_walk := ""              # out to another of the Moons with what it asked for: its scene fills the screen (moons.json "walk")
var moon_step := 0
var moon_said := -1              # what the Captain answered there
var hollow_said: Array = []      # what was just said there, above the next question
var tale := ""                   # "after" or "together": what Hollow tells at the end of its talk, or when all five are linked
var tale_at := 0
var moon_line: Dictionary = {}     # Hollow's lines reworded by the model, by stage
var comms: Array = []             # what the ship has had to say this session
var comms_read := 0
var diary_seen := -1             # how many pages of the diary have been read this sitting; -1: count from now
var log_lines := 200               # how much of the Log is shown: "Older entries" adds more
var saved_note := ""               # the note of the last save, at the top of the message panel
var diary_pages := 20            # how many are shown: "Older pages" adds more
var jobs_seen := ""               # "port:day" when the Jobs tab was last looked at: the star on it means new work
var speaking := false         # keep the cursor in the console box


# Buttons that stand out from the dark backdrop.
static func _look() -> Theme:
	var look := Theme.new()
	# Dusk colours: deep blue-green panels, warm amber when something is under the hand.
	var colours := {"normal": Color(0.12, 0.23, 0.27), "hover": Color(0.17, 0.36, 0.40), "pressed": Color(0.62, 0.42, 0.13), "disabled": Color(0.09, 0.12, 0.15)}
	for type in ["Button", "OptionButton"]:
		for state in colours:
			var box := StyleBoxFlat.new()
			box.bg_color = colours[state]
			box.set_corner_radius_all(8)
			box.set_content_margin_all(6)
			box.border_color = Color(0.85, 0.62, 0.22, 0.55) if state == "hover" else Color(0.3, 0.62, 0.62, 0.35)
			box.set_border_width_all(1)
			look.set_stylebox(state, type, box)
		look.set_color("font_color", type, Color(0.93, 0.9, 0.82))
		look.set_color("font_hover_color", type, Color(1.0, 0.86, 0.5))
		look.set_color("font_disabled_color", type, Color(0.58, 0.62, 0.62))
	return look


func _ready() -> void:
	theme = _look()
	add_child(model)
	add_child(sound)
	Pace.load_settings()
	if not data.load_from("res://data"):
		message = "The game data is damaged:\n" + "\n".join(data.errors)
	refresh()
	if show_title and data.errors.is_empty():
		_open_title()


# The title picture over everything for a moment, until a key, a click or the time is up.
static var show_title := true
const TITLE_SECONDS := 3.0
var title: CanvasLayer = null

func _open_title() -> void:
	title = CanvasLayer.new()
	title.name = "Title"
	title.layer = 10
	var back := ColorRect.new()
	back.color = Color.BLACK
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	title.add_child(back)
	var view := TextureRect.new()
	view.texture = Pages.art("title")
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	title.add_child(view)
	add_child(title)
	get_tree().create_timer(TITLE_SECONDS).timeout.connect(close_title)


func close_title() -> void:
	if title != null:
		title.queue_free()
		title = null


func _input(event: InputEvent) -> void:
	if title != null and event.is_pressed() and not event.is_echo():
		get_viewport().set_input_as_handled()
		close_title()


# A game with the spy and the career finished, at the moment the ship becomes aware: for testing the later story.
func start_test_save() -> void:
	start(int(seed_text) if seed_text.is_valid_int() else randi())
	game = load("res://core/test_game.gd").build(data, game.game_seed)
	route = []
	_note_play("test save")
	tab = "Dock"
	message = "A game with the spy and the career settled. The ship has just woken."
	if game.events.any(func(e): return e.kind == "waking"):
		card = true
		card_kind = "awakening"
	refresh()


# The same, at the end of Hollow's talk: the last page of it is open, and the Moons' own work begins.
func start_test_hollow() -> void:
	start(int(seed_text) if seed_text.is_valid_int() else randi())
	game = load("res://core/test_game.gd").after_hollow(data, game.game_seed)
	route = []
	_note_play("test save")
	tab = "Dock"
	message = "A game with the first four chapters settled. You've just been out to Hollow."
	open_tale("after", false)
	tale_at = data.moons.after.size() - 1
	refresh()


# Part 2 for a player who starts there: a captain who has come all that way (core/part_two.gd).
func start_part_two() -> void:
	part_two = false
	_forget()
	intro = false
	done = {}
	leaving = ""
	reel_at = 0
	wave_reel = false
	_hush()
	game = load("res://core/part_two.gd").build(data, int(seed_text) if seed_text.is_valid_int() else randi(), chosen)
	route = []
	model.warm(Reader.practice(game))
	_note_play("part two")
	_read_notes()
	message = "Game %d. The war is over." % game.game_seed
	_after_news()
	_auto_key = ""
	_autosave()
	refresh()


# Part 2's own cards: whatever has just been said or learned.
func _after_news() -> void:
	var c: Dictionary = AfterPages.card_of(game)
	if c.is_empty():
		return
	after_card = c
	if game.events.any(func(e): return e.kind == "after_over"):
		after_card["end"] = 1
	card = true
	card_kind = "after"
	tab = "Dock"


func start(seed_number: int) -> void:
	_forget()
	intro = false
	card = false
	reel_at = 0
	wave_reel = false
	done = {}
	leaving = ""
	_hush()
	game = Game.new(data)
	route = []
	game.new_game(seed_number, chosen)
	model.warm(Reader.practice(game))
	_read_notes()
	_note_play("new game")
	tab = "Dock"
	message = "Game %d. You're the Captain of the Siebenschlaefer. Someone aboard isn't who they say they are." % game.game_seed
	if game.voyage.get("from", "") == "wreck":
		message += "\n\nThe wrecked station is behind you, and %s is a day away. You've got time to get to know your crew." % data.ports[game.port].name
	_auto_key = ""
	_autosave()
	refresh()


# Every chip that does something in the game comes here.
# Sail a planned route: the first leg now, the rest as each stop is reached (act continues it).
func follow(path: Array, quiet_last := false) -> void:
	if path.is_empty():
		return
	route = path.slice(1)
	route_quiet = quiet_last
	_routing = true
	act({"type": "travel", "to": path[0], "dark": _dark_leg(path[0], route.is_empty())})
	_routing = false


# A leg is run silent where the blockade is crossed, or on the last leg if the Captain asked for it and there is a reason.
func _dark_leg(to: String, last: bool) -> bool:
	if World.picketed(game, game.port, to):
		return true
	return last and route_quiet and Jobs.can_run_dark(game, to) and Jobs.dark_reason(game, to) != ""


# Reached a stop on the route with nothing in the way: set off on the next leg. Anything that needs the Captain ends the route.
func _continue_route() -> void:
	if route.is_empty() or game == null or not game.voyage.is_empty() or not game.events.any(func(e): return e.kind == "arrived"):
		return
	if not game.ending.is_empty():
		route = []
		return
	if not game.deciding.is_empty() or game.vacancy != "" or game.at != "" \
			or game.events.any(func(e): return e.kind in ["decision", "snared", "hunter", "deep", "chapter"]):
		message += "\n\nThe route is paused: this needs the Captain. Afterwards, press Carry on, on the Dock page, to finish it."
		return
	var next: String = route[0]
	if not game.can_sail(game.port, next, true):
		route = []
		return
	var worn := yard_wanted()
	if worn != "":      # the yard is here and something is broken: wait for the Captain; the route is kept (Carry on)
		message += "\n\nYou've stopped at %s, because it has a shipyard, and %s. Mend what you like on the Shipyard tab, then press Carry on." % [data.ports[game.port].name, worn]
		return
	carry_on()


# The names of what needs mending, if this stop is the yard and anything does; "" otherwise.
func yard_wanted() -> String:
	if game == null or not Yards.mends(data, game.port):
		return ""
	var names: Array = data.faults.keys().filter(func(id): return game.faults[id].broken or game.faults[id].patched).map(func(id): return data.faults[id].name.to_lower())
	return "" if names.is_empty() else ("the %s needs mending" % names[0] if names.size() == 1 else "%s need mending" % " and ".join(names))


# Sail the next leg of the route in hand (after a pause, or straight on from a stop).
func carry_on() -> void:
	if route.is_empty() or game == null or not game.voyage.is_empty():
		return
	if not game.can_sail(game.port, route[0], true):      # the ship has been taken somewhere else since: find the way again
		route = Routes.plan(game, route[-1])
	if route.is_empty():
		message = "The way on is closed."
		refresh()
		return
	var next: String = route[0]
	var fare: int = Pages._fare(game, next)
	if game.cash < fare:
		route = []
		message += "\n\nYou've had to stop at %s. The next stretch costs %d cr, and you have %d." % [data.ports[game.port].name, fare, game.cash]
		return
	var rest: Array = route.duplicate()
	route.pop_front()
	var before: String = message
	_routing = true
	act({"type": "travel", "to": next, "dark": _dark_leg(next, route.is_empty())})
	_routing = false
	message = before + "\n\n" + message
	if game.voyage.is_empty():      # refused: the route is still to be sailed
		route = rest
		refresh()


# What has just happened goes in the Log, each thing once.
func _write_log(notes: int) -> void:
	var said: Array = []
	for i in game.events.size():
		said.append(Words.event(data, game.events[i], game.game_seed + game.history.size() + i))
	for note in game.notes.slice(notes):
		said.append(Words.note(data, note))
	var once: Array = []
	for line in said:
		if line != "" and not line in once:
			once.append(line)
	game.write_log(once)


func act(action: Dictionary) -> void:
	if pictures and not action.has("with") and not Ready.facing(game, action).is_empty():      # a fight: first, who goes
		ready_for = action
		ready_with = Ready.usual(game)
		refresh()
		return
	if action.type == "travel" and not _routing:
		route = []
	_forget()
	var notes: int = game.notes.size()
	var day: int = game.day()
	var from: String = game.port
	var had: String = game.job.get("id", "")
	done = {}
	var sound_before: Array = data.faults.keys().filter(func(id): return game.faults[id].broken)
	var why: String = game.apply(action)
	if action.get("type") == "order" and why == "":
		dive_last = String(action.get("order", ""))
	if game.dive.is_empty():
		dive_last = ""
	if why != "":
		message = "Not possible: %s." % why
	else:
		var lines: Array = []
		if action.type == "fight_go":
			fight_hits = game.events.filter(func(e): return e.kind == "fight_hit")
			fight_hit_at = Time.get_ticks_msec()
		elif game.events.any(func(e): return e.kind == "fight_start"):
			fight_hits = []
		Words.hired_now = game.hired
		sound.react(game.events)
		for line in Comms.from_events(data, game.events):
			comms.append(Words.watch(game.watch) + ": " + line)
		for i in game.events.size():
			if not game.events[i].kind in AfterPages.CARDS:       # those are told on a card of their own
				lines.append(Words.event(data, game.events[i], game.game_seed + game.history.size() + i))
		_write_log(notes)
		for note in game.notes.slice(notes):
			lines.append(Words.note(data, note))
		for i in range(lines.size() - 1, 0, -1):       # two things on one morning are told once
			if lines[i] in lines.slice(0, i):
				lines.remove_at(i)
		if data.faults.keys().any(func(id): return game.faults[id].broken and not id in sound_before):
			lines.append(Words.repair_advice(game))
		if action.type == "wait" and game.day() > day and game.dive.is_empty() and remark() != "":
			lines.append(remark())
		var how: String = "" if game.ending.is_empty() else ": " + game.ending.outcome
		if game.events.any(func(e): return e.kind == "chapter"):
			card = true
			card_kind = "spy"
			how = ": chapter closed, " + game.chapter.outcome
		if game.events.any(func(e): return e.kind == "conduct_closed"):
			card = true
			card_kind = "conduct"
		if game.events.any(func(e): return e.kind == "waking_closed"):
			card = true
			card_kind = "waking"
		if game.events.any(func(e): return e.kind == "passenger_closed"):
			card = true
			card_kind = "passenger"
		if not card and game.events.any(func(e): return e.kind == "waking"):      # the ship wakes: its film fills the tab
			card = true
			card_kind = "awakening"
		if game.events.any(func(e): return e.kind in AfterPages.CARDS):
			_after_news()
		if not card:
			news = []
			for e in game.events:
				if e.kind in NEWS or e.kind == "moon_proof" and e.done == 1:
					news.append(Words.event(data, e, game.game_seed + game.history.size()))
			if not news.is_empty():
				for e in game.events:
					if e.kind == "story_paid":
						news.append(Words.event(data, e, 0))
				card = true
				card_kind = "news"
				news_picture = ""
				for e in game.events:
					if e.kind == "chord_free":
						news_picture = "events/wave"
						wave_reel = true
					elif e.kind == "chord_released" and ResourceLoader.exists("res://art/pic/events/release-%s.webp" % e.world):
						news_picture = "events/release-" + String(e.world)
					elif e.kind == "area_watch" and e.level == 2:
						news_picture = "things/warship"
					elif e.kind == "luck":
						news_picture = data.chances.luck.filter(func(x): return x.id == e.luck)[0].picture
					elif e.kind == "moon_met":
						news_picture = "mood/moon-hollow"
					elif e.kind == "orders_caught":
						news_picture = "events/case-orders" if e.n == 2 else "things/drone"
					elif e.kind == "records_read":
						news_picture = "events/trial-warden"
					elif e.kind in ["hack_end", "archive_lost"]:
						news_picture = "events/hack-out" if e.get("won", false) else "events/hack-caught"
					elif e.kind == "compared":
						news_picture = "events/case-laboratory"
					elif e.kind == "guest_aboard":
						news_picture = "events/trial-hearth"
					elif e.kind == "archive_read":
						news_picture = "events/case-calendar"
					elif e.kind in ["hollow_told", "moon_told", "command_named", "command_cleared"]:
						news_picture = "face/brandt-cover"
					elif e.kind in ["moon_hand", "moon_stage"] and news_picture == "":
						news_picture = ("mood/moon-" if e.kind == "moon_hand" else "events/trial-") + String(e.moon)
		if game.events.any(func(e): return e.kind == "waking"):
			tab = "Dock"
		if action.type == "visit_moon":
			hollow = true
			hollow_step = 0
		elif not Moons.talking(game):
			hollow = false
		moon_walk = ""
		hollow_said = game.events.filter(func(e): return e.kind in ["moon_said", "moon_chimed"]).map(func(e): return Words.event(data, e, 0))
		if game.events.any(func(e): return e.kind == "moon_met"):
			open_tale("after", false)
			_mark_coil(false)
		elif game.events.any(func(e): return e.kind == "moons_gathered"):
			open_tale("together", false)
		if pictures and had != "":
			for e in game.events:
				if e.kind == "paid":
					done = {"job": had, "amount": e.amount, "late": e.late}
		if pictures and game.events.any(func(e): return e.kind in ["duel_destroyed", "duel_lost"]):
			done = {"duel": "destroyed" if game.events.any(func(e): return e.kind == "duel_destroyed") else "lost"}
		if pictures and action.type == "treat" and game.fight.is_empty():
			var out: Array = Pages.night_out(game)
			if not out.is_empty():
				done = {"night": out}
			else:
				lines.append(Pages.night_notice(game))
		if game.events.any(func(e): return e.kind == "arrived") and not Comms.buoy(game).is_empty():
			lines.append("There's a message buoy waiting for you here. You can read it on the Dock page or in the bar.")
		_note_play(action.type + how)
		message = "\n\n".join(lines) if not lines.is_empty() else "Done."
		if game.thought != "":
			message += "\n\nYOUR DIARY\n" + game.thought
		if game.events.any(func(e): return e.kind == "snag"):      # the ship has stopped on its way: the page that says why
			tab = "Ship"
		if game.events.any(func(e): return e.kind in ["decision", "snared", "orders_near", "archive_open"]) or game.vacancy != "":
			tab = "Dock"
		if game.events.any(func(e): return e.kind in ["hunter", "patrol", "raider", "hired_hunter", "deep", "duel", "hunt", "shadowing", "after_under", "after_work_under", "after_work_shadow"]):
			tab = "Helm"
		elif not game.fight.is_empty():
			tab = "Fight"
		elif tab == "Helm" and game.dive.is_empty() and game.duel.is_empty() and game.hunt.is_empty():
			tab = "Dock"
		if action.type == "travel":
			port_pick = ""
			map_back = {}
			sale_pick = ""
			leaving = from if pictures else ""
		if action.type == "accept" and game.lanes_open() and not game.job.is_empty() and not game.can_sail(game.port, data.jobs[game.job.id].to_port):
			port_pick = data.jobs[game.job.id].to_port     # the job is over a lane: show the way on the Map
			route_system = data.system_of(port_pick)
			message += "\n\nThere's a blockade on the way. The Map will show you how to get past it." if World.picketed(game, game.port, port_pick) else "\n\nThe job's too far for a single trip. The Map will plan the route."
			tab = "Map"
		if action.type == "wait":
			_continue_route()
		_autosave()
	refresh()
	reword_moon()


func _orders_only(node: Node) -> void:
	if node is Button and node.has_meta("action") and not node.get_meta("action").type in ["order", "hunt", "sweep", "listen", "creep", "surface", "break_off", "jump", "hold", "yield", "go_down", "board_hunter", "leave_hunter"]:
		node.disabled = true
	for child in node.get_children():
		_orders_only(child)


# Eating or sleeping: a wait, told as such.
func live(said: String, action: Dictionary) -> void:
	act(action)
	message = said + "\n\n" + message.trim_prefix("Done.")
	refresh()


# Now and then, as the days go by, someone says something about where they are. It is chosen from the
# game's number and the day alone: no dice, and nothing to do with the case.
func remark() -> String:
	var day: int = game.day()
	if (day + game.game_seed) % 2 != 0:
		return ""
	var aboard: Array = data.crew.keys().filter(func(p): return Losses.holder(game, p) != "")
	var post: String = aboard[(day * 3 + game.game_seed % aboard.size()) % aboard.size()]
	var who: String = Words.candidate(data, post, game.hired[post]).name if game.hired.has(post) else Words.crew(data, post)
	var lines: Array = data.life.remarks
	var pick: int = Rng._fnv1a("%d:remark:%d" % [game.game_seed, day]) % lines.size()
	var before: int = Rng._fnv1a("%d:remark:%d" % [game.game_seed, day - 2]) % lines.size()
	if pick == before:
		pick = (pick + 1) % lines.size()
	return "%s: \"%s\"" % [who, lines[pick]]


func save_path(slot: int) -> String:
	return save_dir.path_join("save-%d.json" % slot)


func save_slot(slot: int) -> void:
	Saves.keep_last(save_path(slot))
	var why: String = Save.write(game, save_path(slot))
	var said := "Saved in quick save %d." % slot if why == "" else why
	message = said + "\n\n" + message.trim_prefix(saved_note)      # what was there to read stays, with one note of the save above it
	saved_note = said + "\n\n"
	refresh()


# Not under a hunter, and not in the middle of a scene.
func can_save() -> bool:
	return game != null and game.ending.is_empty() and game.dive.is_empty() and game.duel.is_empty() and game.hunt.is_empty() and game.deciding.is_empty()


func add_point() -> void:
	if not can_save():
		return
	var why: String = Saves.add(self, saves_draft)
	saves_said = "Saved." if why == "" else why
	if why == "":
		saves_draft = ""
	refresh()


func ready_toggle(who: String) -> void:
	if who in ready_with:
		ready_with.erase(who)
	else:
		ready_with.append(who)
	refresh()


func go_ready() -> void:
	var action: Dictionary = ready_for.duplicate()
	action["with"] = ready_with.duplicate()
	act(action)


func open_saves() -> void:
	saves_said = ""
	saves_edit = ""
	saves_delete = ""
	look_at("saves", true)


func load_path(path: String, label: String) -> void:
	_load_file(path, label)
	if saves and message == label + " loaded.":
		saves = false
		refresh()
	elif saves:
		saves_said = message
		refresh()


func auto_path(n: int) -> String:
	return save_dir.path_join("autosave-%d.json" % n)


# At rest (not under a hunter, not in a scene, game not over), keep the game on disk. One file per
# place and day; another click in the same place and day overwrites the newest, so five files reach back five days.
func _autosave() -> void:
	if game == null or not game.ending.is_empty() or not game.dive.is_empty() or not game.duel.is_empty() or not game.hunt.is_empty() or not game.deciding.is_empty():
		return
	var key := _rest_key()
	if key != _auto_key:
		DirAccess.remove_absolute(auto_path(AUTOSAVES))
		for n in range(AUTOSAVES, 1, -1):
			if FileAccess.file_exists(auto_path(n - 1)):
				DirAccess.rename_absolute(auto_path(n - 1), auto_path(n))
	if Save.write(game, auto_path(1)) == "":
		_auto_key = key


func _rest_key() -> String:
	return "%d:%s:%d:%s" % [game.game_seed, game.port, game.day(), game.voyage.get("to", "")]


func load_auto(n: int) -> void:
	_load_file(auto_path(n), "Autosave %d" % n)


func load_slot(slot: int) -> void:
	_load_file(save_path(slot), "Quick save %d" % slot)


func _load_file(path: String, label: String) -> void:
	var loaded: Dictionary = Save.read(path, data)
	if loaded.game == null:
		message = loaded.error
	else:
		_forget()
		game = loaded.game
		game.apply({"type": "again", "n": randi_range(1, 999999)})      # so that going back to a save is a new try
		route = []
		intro = false
		card = false
		reel_at = 0
		wave_reel = false
		done = {}
		leaving = ""
		_hush()
		model.warm(Reader.practice(game))
		_read_notes()
		_note_play("loaded " + label)
		_auto_key = _rest_key()      # what was just read is already on disk
		tab = "Fight" if not game.fight.is_empty() else "Dock" if game.duel.is_empty() and game.dive.is_empty() else "Helm"
		watch_pick = -1
		message = "%s loaded." % label
	refresh()


func _forget() -> void:
	ready_for = {}
	_asked += 1
	proposals = []


# A typed order. Nothing is done here: it only puts up the button, or buttons, it could mean.
func say(line: String) -> void:
	if game == null or not game.ending.is_empty():
		return
	if line.strip_edges() == "":
		if proposals.size() == 1 and proposals[0].type != "accuse":   # a charge must be clicked
			act(proposals[0])
		return
	_forget()
	order_draft = ""
	var mine := _asked
	message = "..."
	refresh()
	var reply: Variant = await model.ask(Reader.prompt(game, line))
	if mine != _asked:
		return
	var word := "none"
	if reply == null:
		model.warm(Reader.practice(game))       # so the next try finds it loaded
		word = Reader.guess(game, line)         # and meanwhile the order is read by its key words
		message = "I can't make an order of that, and the language model did not answer. Try other words, or use the buttons." if word == "none" else ""
	if reply != null or word != "none":
		var seen := {"tab": tab, "person": person_pick, "room": room_pick, "watch": watch_pick}
		word = Reader.verb(game, str(reply)) if reply != null else word
		proposals = Reader.actions(game, word, line, seen)
		if proposals.is_empty() and word == "accuse":
			message = "No such charge can be brought yet: see the Officers' Mess."
		elif proposals.is_empty() and word != "none":
			message = "There's nothing like that to do at the moment."
		elif proposals.is_empty():
			message = "I can't make an order of that. Try other words, or use the buttons."
		elif proposals.size() == 1:
			message = "Press the button below to do it, or Enter." if proposals[0].type != "accuse" else "Press the button below to do it."
		else:
			message = "Which do you mean?"
	refresh()


func _hush() -> void:
	map_back = {}
	talk = []
	comms = []
	diary_seen = -1
	diary_pages = 20
	log_lines = 200
	comms_read = 0
	moon_line = {}
	hollow = false
	moon_walk = ""
	tale = ""
	draft = ""
	order_draft = ""
	speaking = false


# Something said to the ship. It never acts on the game: it only answers.
# Hollow's teaching, in the model's words if it will give acceptable ones. The authored lines stand without it.
func reword_moon() -> void:
	if game == null or not Moons.talking(game):
		return
	var now: Dictionary = Moons.stage(game)
	if moon_line.has(now.id):
		return
	moon_line[now.id] = ""
	var mine = game
	var reply: Variant = await model.chat(MoonVoice.prompt(now))
	if game != mine or game == null:
		return
	var fit: String = MoonVoice.checked(now, str(reply)) if reply != null else ""
	if fit != "":
		moon_line[now.id] = fit
		refresh()


func open_tale(which: String, draw := true) -> void:
	tale = which
	tale_at = 0
	if draw:
		refresh()


func tale_on() -> void:
	tale_at += 1
	if tale_at >= data.moons[tale].size():
		tale = ""
	refresh()


func hollow_on() -> void:
	hollow_step += 1
	refresh()


# Out to a Moon with what it asked for. Nothing is handed over until the last page.
func walk_out(id: String) -> void:
	moon_walk = id
	moon_step = 0
	moon_said = -1
	refresh()


func walk_say(choice: int) -> void:
	moon_said = choice
	refresh()


func walk_on() -> void:
	moon_step += 1
	moon_said = -1
	if moon_step >= data.moons.trials[moon_walk].walk.size():
		act({"type": "moon_hand", "moon": moon_walk})
	else:
		refresh()


# Back to the relay: the walk again if nothing has been answered yet, else straight to the question.
func open_hollow() -> void:
	hollow = true
	hollow_step = 0 if game.moons.talk.stage == 0 and game.moons.talk.misses == 0 else data.moons.walk.size()
	hollow_said = []
	refresh()


func moon_type(text: String) -> void:
	if game != null and Moons.talking(game):
		act({"type": "moon_pick", "choice": Moons.match_text(game, text)})


func speak(line: String) -> void:
	if game == null or line.strip_edges() == "":
		return
	draft = ""
	var said: String = line.strip_edges().left(200)
	var entry := {"you": said, "ship": ShipVoice.written(game, said), "at": Words.watch(game.watch) if game.watch >= 0 else ""}
	talk.append(entry)
	if entry.ship != "" or not game.dive.is_empty():     # under, the model is not asked
		if entry.ship == "":
			entry.ship = ShipVoice.fallback(game, said)
		refresh()
		return
	entry.ship = "..."
	refresh()
	var mine = game
	var reply: Variant = await model.chat(ShipVoice.prompt(game, said))
	if game != mine or game == null:
		return
	var fit: String = ShipVoice.checked(game, str(reply)) if reply != null else ""
	entry.ship = fit if fit != "" else ShipVoice.fallback(game, said)
	refresh()


func game_first_charge() -> int:
	return Verdict.first_day(game)


# The tabs on offer: the helm only while under.
func tabs() -> Array:
	var out: Array = TABS.duplicate()
	if game != null and game.voyage.is_empty() and data.has_yard(game.port):
		out.insert(1, "Shipyard")        # only where there is a yard
	if game != null and game.matters.has("after"):
		out.insert(out.find("Jobs") + 1, "New World")
	if game != null and Bar.here(game):
		out.insert(out.find("Jobs"), "Bar")
	if game != null and game.at != "" and game.voyage.is_empty():
		out.insert(1, "Station")
	if game != null and Pages.signals_on(game):
		out.insert(1, "Signals")
	if game != null and not game.fight.is_empty():
		out.insert(0, "Fight")
	return (["Helm"] if game != null and not (game.dive.is_empty() and game.duel.is_empty() and game.hunt.is_empty()) else []) + out


func notes_path() -> String:
	return save_dir.path_join("notes-%d.txt" % game.game_seed)


func _read_notes() -> void:
	jottings = FileAccess.get_file_as_string(notes_path()) if FileAccess.file_exists(notes_path()) else ""


func jot(text: String) -> void:
	jottings = text
	var file := FileAccess.open(notes_path(), FileAccess.WRITE)
	if file != null:
		file.store_string(text)


# A playtest record beside the saves: when each thing was done. Never part of a save.
func _note_play(what: String) -> void:
	var path := save_dir.path_join("playtest.log")
	var file := FileAccess.open(path, FileAccess.READ_WRITE) if FileAccess.file_exists(path) else FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.seek_end()
		file.store_line("%s game %d day %d %s" % [Time.get_datetime_string_from_system(false, true), game.game_seed, game.day(), what])


# The screen as the player sees it, in words: the tab, each visible line of text, and each visible button (greyed ones marked).
func screen_text() -> String:
	var lines: Array = ["tab: %s   card: %s %s   leaving: '%s'   route: %s" % [tab, card, card_kind, leaving, str(route)]]
	for node in find_children("*", "", true, false):
		if not (node is Control) or not node.is_visible_in_tree():
			continue
		if node is Button:
			if node.text != "":
				lines.append("[button%s] %s" % [" GREYED" if node.disabled else "", node.text])
		elif node is RichTextLabel or node is Label:
			var said: String = node.get_parsed_text() if node is RichTextLabel else node.text
			if said.strip_edges() != "":
				lines.append(said)
	return "\n".join(lines)


# Writes the report a tester can send; returns the path (or "" if it could not be written).
func report_fault() -> String:
	var tail: Array = []
	var log_path := save_dir.path_join("playtest.log")
	if FileAccess.file_exists(log_path):
		var rows: PackedStringArray = FileAccess.get_file_as_string(log_path).split("\n")
		tail = Array(rows.slice(maxi(0, rows.size() - 201)))
	var dir := save_dir.path_join("reports")
	DirAccess.make_dir_recursive_absolute(dir)
	var path := dir.path_join("report-%s.txt" % Time.get_datetime_string_from_system(false, true).replace(":", "").replace("-", "").replace(" ", "-"))
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		message = "The report could not be written."
		return ""
	file.store_string(Report.text(game, screen_text(), tail))
	file.close()
	message = "The report is saved. Please send us this file: %s" % ProjectSettings.globalize_path(path)
	refresh()
	return path


# Open the map on the place's system, with the place picked.
func show_place(port: String) -> void:
	if tab != "Map":
		var page := find_child("Page", true, false) as ScrollContainer
		map_back = {"tab": tab, "place": page.scroll_vertical if page != null else 0}
	port_pick = port
	map_system = data.system_of(port)
	map_lanes = false
	tab = "Map"
	refresh()


# Back to where "Show on map" was pressed.
func leave_map() -> void:
	var to: Dictionary = map_back
	map_back = {}
	port_pick = ""
	map_system = ""
	map_lanes = false
	tab = to.get("tab", "Dock")
	refresh()
	var page := find_child("Page", true, false) as ScrollContainer
	if page != null:
		_scroll_to(page, to.get("place", 0))


# What the Captain puts on the open page. It takes no time, so nothing else is told again.
func write_diary(n: int) -> void:
	if game.apply({"type": "diary", "choice": n}) == "":
		_autosave()
	refresh()


func show_system(id: String) -> void:
	map_system = id
	route_system = "" if game != null and id == data.system_of(game.port) else id
	map_lanes = false
	refresh()


# The transducer is new, and pulses with the Ship map's tab, until it is clicked once. Kept with the settings, by the game's number,
# and not in the save: a save has to come out the same when its orders are played again.
func coil_new() -> bool:
	if game == null or not Moons.has_transducer(game):
		return false
	var cfg := ConfigFile.new()
	cfg.load("user://settings.cfg")
	return not cfg.get_value("seen", "coil", []).has(str(game.game_seed))


func _mark_coil(clicked: bool) -> void:
	var cfg := ConfigFile.new()
	cfg.load("user://settings.cfg")
	var games: Array = cfg.get_value("seen", "coil", []).filter(func(id): return id != str(game.game_seed))
	if clicked:
		games.append(str(game.game_seed))
	cfg.set_value("seen", "coil", games)
	cfg.save("user://settings.cfg")


func look_at(what: String, value: Variant) -> void:
	if what == "part_pick" and value is String and value == "transducer" and coil_new():
		_mark_coil(true)
	if what == "tab":
		map_system = ""
		map_lanes = false
		map_back = {}
	set(what, value)
	refresh()


func refresh() -> void:
	if game != null:
		Words.hired_now = game.hired
	if game != null and not tab in tabs():
		tab = "Dock"
	var page_was := find_child("Page", true, false) as ScrollContainer
	var place: int = page_was.scroll_vertical if page_was != null and _shown == tab else 0
	_shown = tab
	sound.follow(self)
	var set_was := find_child("SettingsPage", true, false) as ScrollContainer
	var set_place: int = set_was.scroll_vertical if set_was != null else 0
	var saves_was := find_child("SavesPage", true, false) as ScrollContainer
	var saves_place: int = saves_was.scroll_vertical if saves_was != null else 0
	var pad := find_child("Notes", true, false) as TextEdit     # an answer may redraw mid-sentence
	var caret := Vector2i(-1, -1)
	if pad != null and pad.has_focus():
		caret = Vector2i(pad.get_caret_column(), pad.get_caret_line())
	for child in get_children():
		if child == model or child == sound or child == title:
			continue
		remove_child(child)
		child.queue_free()
	var back := ColorRect.new()
	back.color = Color(0.11, 0.05, 0.17) if game != null and not game.dive.is_empty() else Color(0.02, 0.03, 0.05) if hollow or moon_walk != "" or tale != "" else Color(0.05, 0.08, 0.11)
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
	if credits:
		Pages.credits(self, rows)
		return
	if saves:
		Saves.page(self, rows)
		_scroll_to(find_child("SavesPage", true, false), saves_place)
		return
	if setup:
		Pages.settings(self, rows)
		_scroll_to(find_child("SettingsPage", true, false), set_place)
		return
	if guide:
		Pages.guide(self, rows)
		return
	if game == null:
		Pages.start(self, rows)
		return
	if intro and story >= 0:
		Pages.story(self, rows)
		return
	if intro:
		Pages.opening(self, rows)
		return
	if not game.ending.is_empty():
		Pages.ending(self, rows)
		return
	if tale == "after":           # before the news of the day; the other tale comes after its card
		HollowPage.tale(self, rows)
		return
	if card:
		Pages.closed(self, rows)
		return
	if tale != "":
		HollowPage.tale(self, rows)
		return
	if not done.is_empty():
		Pages.job_done(self, rows)
		return
	if leaving != "":
		Pages.departing(self, rows)
		return
	if not ready_for.is_empty():
		ReadyPage.page(self, rows)
		return
	if hollow and Moons.talking(game) and Moons.docked_at(game):
		HollowPage.page(self, rows)
		return
	if moon_walk != "" and Moons.ready_here(game) == moon_walk:
		HollowPage.visit(self, rows)
		return
	Pages.top_bar(self, rows)
	var middle := HBoxContainer.new()
	middle.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rows.add_child(middle)
	var tabs := VBoxContainer.new()
	tabs.custom_minimum_size.x = 100
	tabs.add_theme_constant_override("separation", 1 if tabs().size() > 14 else 4)      # a long column still leaves room for the row below
	middle.add_child(tabs)
	for name in tabs():
		var button := Button.new()
		button.text = (Bar.venue_info(game).label if name == "Bar" else name) + (" *" if Pages.badge(self, name) else "")
		button.name = "Tab" + name
		button.disabled = name == tab
		button.pressed.connect(look_at.bind("tab", name))
		if tabs().size() > 14:
			button.add_theme_font_size_override("font_size", 14)
		tabs.add_child(button)
		if name == "Ship map" and name != tab and coil_new():
			Pages._flash(button)
	var scroll := ScrollContainer.new()
	scroll.name = "Page"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	middle.add_child(scroll)
	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(page)
	var told := RichTextLabel.new()      # made before the page: the Ship map puts it under the ship, to have the whole width
	told.name = "Told"
	told.text = message
	Pages.build(self, page)
	if tab == "Ship map":
		told.fit_content = true
		var under: Node = page.find_child("UnderShip", true, false)
		page.add_child(told)
		page.move_child(told, under.get_index() + 1 if under != null else -1)
	if tab == "Jobs" and game != null:
		jobs_seen = "%s:%d" % [game.port, game.day()]
	if tab == "Console":
		comms_read = comms.size()
	if tab == "Diary" or diary_seen < 0:
		diary_seen = game.diary.pages.size()
	if tab != "Ship map":
		told.custom_minimum_size.x = 330
		middle.add_child(told)
	Pages.bottom_bar(self, rows)
	if not (game.dive.is_empty() and game.duel.is_empty() and game.hunt.is_empty()):      # everything can be read; only orders act
		_orders_only(self)
	if caret.x >= 0:
		var again := find_child("Notes", true, false) as TextEdit
		if again != null:
			again.set_caret_line(caret.y)
			again.set_caret_column(caret.x)
			again.grab_focus.call_deferred()
	_scroll_to(scroll, place)


# Back to where the page was before it was drawn again, once the new one has its height.
func _scroll_to(scroll: ScrollContainer, place: int) -> void:
	if place > 0:
		get_tree().process_frame.connect(func():
			if is_instance_valid(scroll):
				scroll.scroll_vertical = place, CONNECT_ONE_SHOT)
