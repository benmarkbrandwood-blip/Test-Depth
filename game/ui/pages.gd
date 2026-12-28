# The contents of each tab. Every button that changes the game carries its action.
extends RefCounted

const Losses = preload("res://core/losses.gd")
const Words = preload("words.gd")
const Clips = preload("clips.gd")
const Crt = preload("crt_console.gd")
const JobHints = preload("job_hints.gd")
const Pace = preload("pace.gd")
const Reel = preload("res://core/reel.gd")
const Fuel = preload("res://core/fuel.gd")
const Dive = preload("res://core/dive.gd")
const Troubles = preload("res://core/troubles.gd")
const Reader = preload("res://llm/reader.gd")
const Strength = preload("res://core/strength.gd")
const Verdict = preload("res://core/verdict.gd")
const Jobs = preload("res://core/jobs.gd")
const Storylets = preload("res://core/storylets.gd")
const Deck = preload("res://core/deck.gd")
const Market = preload("res://core/market.gd")
const Money = preload("res://core/money.gd")
const Duel = preload("res://core/duel.gd")
const HeatView = preload("res://ui/heat_view.gd")
const DuelScope = preload("res://ui/duel_scope.gd")
const TrendView = preload("res://ui/trend_view.gd")
const Hunt = preload("res://core/hunt.gd")
const Moons = preload("res://core/moons.gd")
const Gifts = preload("res://core/gifts.gd")
const Chord = preload("res://core/chord.gd")
const Scanner = preload("res://core/scanner.gd")
const Matters = preload("res://core/matters.gd")
const RadarView = preload("res://ui/radar_view.gd")
const World = preload("res://core/world.gd")
const Choir = preload("res://core/choir.gd")
const PhysicsView = preload("res://ui/physics_view.gd")
const Comms = preload("res://core/comms.gd")
const Pods = preload("res://core/pods.gd")
const Upgrades = preload("res://core/upgrades.gd")
const Expedition = preload("res://core/expedition.gd")
const Bar = preload("res://core/bar.gd")
const Bounty = preload("res://core/bounty.gd")
const LaneView = preload("res://ui/lane_view.gd")
const Notices = preload("res://core/notices.gd")
const Passenger = preload("res://core/passenger.gd")
const Waking = preload("res://core/waking.gd")
const Dossier = preload("res://core/dossier.gd")
const Career = preload("res://core/career.gd")
const Tracking = preload("res://core/tracking.gd")
const Fight = preload("res://core/fight.gd")
const FightView = preload("res://ui/fight_view.gd")
const Routes = preload("res://core/routes.gd")
const Faults = preload("res://core/faults.gd")
const Rng = preload("res://core/rng.gd")
const Shifts = preload("res://core/shifts.gd")
const Stations = preload("res://core/stations.gd")
const Investigate = preload("res://core/investigate.gd")
const MapView = preload("map_view.gd")
const VoyageView = preload("voyage_view.gd")
const ShipVoice = preload("res://llm/ship_voice.gd")
const DeckView = preload("deck_view.gd")
const FinanceView = preload("finance_view.gd")
const SceneView = preload("scene_view.gd")


static func _text(box: Node, words: String, heading := false) -> Label:
	var label := Label.new()
	label.text = words
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if heading:
		label.add_theme_color_override("font_color", Color(0.95, 0.8, 0.4))
	box.add_child(label)
	return label


static func _row(box: Node) -> HFlowContainer:
	var row := HFlowContainer.new()
	box.add_child(row)
	return row


# The music switch: on the first page and in the top bar.
static func _music(ui, box: Node) -> void:
	_button(box, "Music: on" if ui.sound.on else "Music: off", func():
		ui.sound.set_on(not ui.sound.on)
		ui.sound.follow(ui)
		ui.refresh()).name = "MusicSwitch"


static func _button(box: Node, words: String, pressed: Callable, off := false) -> Button:
	var button := Button.new()
	button.text = words
	button.disabled = off
	button.pressed.connect(pressed)
	box.add_child(button)
	return button


# A button that does something in the game.
static func _chip(ui, box: Node, words: String, action: Dictionary) -> Button:
	var button := _button(box, words, ui.act.bind(action))
	button.set_meta("action", action)
	if action.get("type", "") in RISKY:
		_tint(button, Color(0.40, 0.15, 0.12), Color(0.55, 0.2, 0.15))
	elif action.get("type", "") in GAIN:
		_tint(button, Color(0.13, 0.32, 0.20), Color(0.18, 0.45, 0.28))
	return button


# Chips that cannot be taken back or put the ship at risk are red; chips that bring money in are green.
const RISKY := ["accuse", "name_spy", "fight_go", "confront", "seize", "borrow", "rollover", "break_off", "board_hunter"]
const GAIN := ["accept", "sell", "deliver", "claim", "sell_finds", "repay"]


static func _tint(button: Button, normal: Color, hover: Color) -> void:
	for pair in [["normal", normal], ["hover", hover], ["pressed", hover.lightened(0.15)]]:
		var box := StyleBoxFlat.new()
		box.bg_color = pair[1]
		box.set_corner_radius_all(8)
		box.set_content_margin_all(6)
		box.border_color = Color(0.85, 0.62, 0.22, 0.55)
		box.set_border_width_all(1)
		button.add_theme_stylebox_override(pair[0], box)


# A button that only changes what is being looked at.
static func _pick(ui, box: Node, words: String, what: String, value: Variant) -> Button:
	return _button(box, words, ui.look_at.bind(what, value), ui.get(what) == value)


# The pictures are made by tools/pictures/to_game.py from images/.
# A place with no picture of its own yet shows the Free Ports dock (pictures per system are stage E10).
static func art(name: String) -> Texture2D:
	if name.begins_with("ship-at/") and not ResourceLoader.exists("res://art/pic/%s.webp" % name):
		name = "ship-at/haven"
	return load("res://art/pic/%s.webp" % name)


static func _picture(box: Node, name: String, height := 260, width := 0) -> TextureRect:
	var view := TextureRect.new()
	view.texture = art(name)
	view.set_meta("art", name)
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	view.custom_minimum_size = Vector2(width, height)
	if width == 0:
		view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(view)
	Clips.attach(view, name)
	return view


# A room with the crew in it: who is shown is for the caller to know from the game's state.
static func _scene(box: Node, room: String, people: Array, height := 260) -> void:
	var view := SceneView.new()
	view.name = "Scene"
	view.back = art("rooms/" + room)
	view.set_meta("art", "rooms/" + room)
	view.set_meta("people", people)
	view.people = people.map(func(p): return art("cutout/" + p))
	view.custom_minimum_size.y = height
	view.clip_contents = true
	box.add_child(view)
	Clips.attach(view, "rooms/" + room)


# Who holds a post now: the one hired, the one who started, or nobody.
static func _holder(game, post: String) -> String:
	if game.hired.has(post):
		return game.hired[post]
	return "" if post in game.gone else post


static func start(ui, box: Node) -> void:
	_text(box, "TEST DEPTH", true)
	_picture(box, "ship", 300)
	_text(box, ui.message)
	var row := _row(box)
	var seed_box := LineEdit.new()
	seed_box.placeholder_text = "game number (blank: any)"
	seed_box.custom_minimum_size.x = 240
	seed_box.text = ui.seed_text
	seed_box.text_changed.connect(func(t): ui.seed_text = t)
	row.add_child(seed_box)
	_button(row, "New game", func():
		ui.start(int(ui.seed_text) if ui.seed_text.is_valid_int() else randi())
		ui.tab = "Help"
		ui.story = 0
		ui.look_at("intro", true)).name = "New"
	for slot in range(1, ui.SLOTS + 1):
		_button(row, "Load %d" % slot, ui.load_slot.bind(slot), not FileAccess.file_exists(ui.save_path(slot)))
	_music(ui, row)
	_button(row, "Credits", ui.look_at.bind("credits", true)).name = "Credits"
	_button(row, "Settings", ui.look_at.bind("setup", true)).name = "Settings"
	_button(row, "Guide", ui.look_at.bind("guide", true)).name = "Guide"
	var auto := _row(box)         # the last five rests, kept by the game itself
	for n in range(1, ui.AUTOSAVES + 1):
		_button(auto, "Continue" if n == 1 else "Auto %d" % n, ui.load_auto.bind(n), not FileAccess.file_exists(ui.auto_path(n)))
	_button(auto, "Test Save", ui.start_test_save).name = "TestSave"


const SETTING_NAMES := {"pay": "Job pay", "costs": "Running costs (wages, reactant, docking)", "faults": "How often things break",
	"cash": "Starting cash (new game only)", "deadline": "Days to name the spy (new game only)", "loan": "Loan interest"}


# Difficulty: a preset or each figure by itself. On the start page it sets the next new game; in play, this one.
static func settings(ui, box: Node) -> void:
	var rules: Dictionary = ui.data.rules.difficulty
	var playing: bool = ui.game != null
	var now: Dictionary = ui.game.difficulty if playing else ui.chosen
	var put := func(values: Dictionary):
		if playing:
			ui.game.set_difficulty(values)
		else:
			ui.chosen = values
		ui.refresh()
	_button(_row(box), "Back", ui.look_at.bind("setup", false)).name = "SettingsBack"
	_text(box, "SETTINGS", true)
	_text(box, "These change this game from now on; the change is noted in the save." if playing else "These are used by the next new game.")
	var presets := _row(box)
	for name in rules.presets:
		var button := _button(presets, name.capitalize(), func(): put.call(rules.presets[name].duplicate()))
		button.name = "Preset" + name.capitalize()
	var matched := ""
	for name in rules.presets:
		if rules.order.all(func(k): return now.get(k, rules.presets.normal[k]) == rules.presets[name][k]):
			matched = name
	for key in rules.order:
		var value: int = now.get(key, rules.presets.normal[key])
		var row := _row(box)
		var fixed: bool = playing and key in ["cash", "deadline"]
		for step in [-rules.step, rules.step]:
			var values: Dictionary = {}
			for k in rules.order:
				values[k] = now.get(k, rules.presets.normal[k])
			values[key] = clampi(value + step, rules.min, rules.max)
			_button(row, "-" if step < 0 else "+", func(): put.call(values), fixed).name = "%s%s" % [key, "Less" if step < 0 else "More"]
		_text(row, "%s: %d%%" % [SETTING_NAMES[key], value])
	_text(box, _survival(matched))
	_text(box, "VIDEOS", true)
	Clips.load_all()
	var modes := _row(box)
	for pair in [["always", "Always"], ["first", "First time only"], ["off", "Off"]]:
		_button(modes, pair[1] + (" (on)" if Clips.mode == pair[0] else ""), func(): Clips.set_mode(pair[0]); ui.refresh()).name = "Videos" + pair[1].replace(" ", "")
	_text(box, "JOB HINTS", true)
	_button(box, "Say when a job is on the route, just past it, or in your direction: " + JobHints.label(), func(): JobHints.set_mode(JobHints.next_mode()); ui.refresh()).name = "JobHints"
	_text(box, "STORY PACE", true)
	_button(box, "Quick storyline: " + ("on (no days to settle in; Command's brief comes sooner)" if Career.quick else "off"), func(): Pace.set_quick(not Career.quick); ui.refresh()).name = "QuickStory"
	_text(box, "CONSOLE SCREEN", true)
	Crt.load_settings()
	_button(box, "Console screen: " + ("plain text" if Crt.plain else "old green screen"), func(): Crt.set_plain(not Crt.plain); ui.refresh()).name = "ConsolePlain"
	_button(box, "Play again when you scroll back to a picture: " + ("On" if Clips.replay else "Off"), func(): Clips.set_replay(not Clips.replay); ui.refresh()).name = "VideosReplay"


# What the player bot managed at these settings (data/difficulty_table.json, made with tests/bot.gd).
static func _survival(preset: String) -> String:
	var table: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/difficulty_table.json"))
	if preset == "":
		return "No figure for custom settings. The figures are for Easy, Normal and Hard."
	return "A guide, not a promise: of %d games played by the ship's test player (jobs only, the spy chapter set aside, hunters hardly ever met, %d days, %s), %d%% were still afloat at %s." % [int(table.games), int(table.days), table.date, int(table.presets[preset]), preset.capitalize()]


# The jump duel on the Helm: the scope (duel_scope.gd) with a button on every square the ship can jump to.
static func duel(ui, page: Node) -> void:
	var game = ui.game
	var state: Dictionary = game.duel
	_text(page, "THE JUMP DUEL", true)
	var split := HBoxContainer.new()
	page.add_child(split)
	var scope := DuelScope.new()
	scope.name = "DuelGrid"
	scope.setup(game, art("cutout/ship-top"))
	split.add_child(scope)
	var beside := VBoxContainer.new()
	beside.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(beside)
	if not state.crippled:
		_text(beside, "Turn %d of %d. It will jump %s, %s." % [state.turn + 1, ui.data.rules.duel.turns, _way(state.heading), "%d squares" % state.dist if state.dist > 0 else "one square or two"])
		_text(beside, "Come out right in FRONT of it and space collapses on it. Come out right BEHIND it and its drive fails.")
		_text(beside, "Green: destroys it. Blue: knocks out its drive. Red: it catches us. A number: only if it jumps that far. Point at a square for details.")
	else:
		_text(beside, "The hunter's drive is out. It drifts.")
		_picture(beside, "events/duel-disabled", 220)
	_party_chips(ui, beside)
	if not state.crippled and game.legal_actions().all(func(a): return a.type != "jump" or Duel.outlook(game, a.cell).values().all(func(k): return not k in ["destroy", "disable"])):
		_text(beside, "No square can win this turn: jump clear, or hold still and read it.")
	var row := VBoxContainer.new()
	beside.add_child(row)
	for a in game.legal_actions():
		if a.type == "bring":
			continue
		if a.type != "jump":
			_chip(ui, row, Words.action(game, a), a)
			continue
		var looks: Dictionary = Duel.outlook(game, a.cell)
		var words := PackedStringArray()
		var told := PackedStringArray()
		for n in looks:
			if looks[n] != "":
				var sure: bool = looks.values().all(func(k): return k == looks[n])
				words.append({"destroy": "KILL", "disable": "DRIVE", "exposed": "RISK"}[looks[n]] + ("" if sure else " %d" % n))
				var far: String = "" if looks.size() == 1 else " if it jumps %d" % n
				told.append({"destroy": "destroys it", "disable": "knocks out its drive", "exposed": "leaves us exposed to it"}[looks[n]] + far)
		var button := _chip(ui, scope, "\n".join(words), a)
		button.flat = true
		button.add_theme_font_size_override("font_size", 12)
		button.position = DuelScope.square(a.cell, Duel.width(ui.data))
		button.size = Vector2.ONE * DuelScope.CELL
		var face: Array = Duel.facing(state.you, Duel.pos_of(game, a.cell))
		button.tooltip_text = "Jump here. We come out facing %s%s." % [_way(face), ". This " + ", and ".join(told) if not told.is_empty() else ""]


# The hunt on the Helm: the same scope as a hologram, showing only what the array has told; a button on each square to surface on.
static func hunt(ui, page: Node) -> void:
	var game = ui.game
	var state: Dictionary = game.hunt
	_text(page, "LISTENING IN SUBSPACE" if Hunt.quiet(game) else "THE HUNT IN SUBSPACE", true)
	_picture(page, "voyage/subspace", 160)
	var split := HBoxContainer.new()
	page.add_child(split)
	var scope := DuelScope.new()
	scope.name = "HuntGrid"
	scope.setup(game, art("cutout/ship-top"))
	split.add_child(scope)
	var beside := VBoxContainer.new()
	beside.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(beside)
	var age: int = state.turn - state.seen_turn
	_text(beside, "Turn %d of %d. Last fix %s, heading %s. It has felt %d of %d sweeps." % [state.turn + 1, ui.data.rules.hunt.turns, "just now" if age == 0 else "%d turn%s old" % [age, "" if age == 1 else "s"], _way(state.way), state.alert, ui.data.rules.hunt.alert_max])
	if Hunt.quiet(game):
		_text(beside, "Stay within %d squares of it to take down what it sends: %d of %d so far. Listen or creep quietly; too many sweeps and it sees you." % [ui.data.tracking.reach, state.got, ui.data.tracking.need])
	else:
		_text(beside, "Click a square to surface there. Green should destroy it, blue should knock out its drive, IF it is where the hologram guesses. A miss means a duel.")
	var compass := GridContainer.new()
	compass.name = "Compass"
	compass.columns = 3
	beside.add_child(compass)
	var places: Array = [null, {"type": "creep", "way": 3}, null, {"type": "creep", "way": 2}, {"type": "surface", "cell": Hunt.here(game)}, {"type": "creep", "way": 0}, null, {"type": "creep", "way": 1}, null]
	if Hunt.quiet(game):
		places[4] = null
	for a in places:
		if a == null:
			compass.add_child(Control.new())
		elif a.type == "creep":
			_chip(ui, compass, ["E  >", "S  v", "<  W", "N  ^"][a.way], a).tooltip_text = Words.action(game, a)
		else:
			var expect: String = {"destroy": " (should destroy it)", "disable": " (should knock out its drive)", "": ""}[Hunt.outlook(game, a.cell)]
			_chip(ui, compass, "SURFACE" + expect, a).tooltip_text = "Come out of subspace where the ship now lies. If we are not right in front of it or behind it, it is a duel."
	var row := _row(beside)
	for a in game.legal_actions():
		if a.type == "creep" or a.type == "surface" and a.cell == Hunt.here(game):
			continue
		if a.type != "surface":
			_chip(ui, row, Words.action(game, a), a)
			continue
		var kind: String = Hunt.outlook(game, a.cell)
		var button := _chip(ui, scope, {"destroy": "KILL", "disable": "DRIVE", "": ""}[kind], a)
		button.flat = true
		button.add_theme_font_size_override("font_size", 12)
		button.position = DuelScope.square(a.cell, Duel.width(ui.data))
		button.size = Vector2.ONE * DuelScope.CELL
		button.tooltip_text = "Surface here." + ("" if kind == "" else " If the guess is right, this %s." % ("destroys it" if kind == "destroy" else "knocks out its drive"))
	_heat(ui, page, state)


static func _way(dir: Array) -> String:
	return {"1,0": "east", "-1,0": "west", "0,1": "south", "0,-1": "north"}["%d,%d" % [dir[0], dir[1]]]


# The credits: everything in game/data/credits.json, the Stability AI line first, and the licence texts on request.
static func credits(ui, box: Node) -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/credits.json"))
	var top := _row(box)
	_button(top, "Back", func():
		ui.legal = ""
		ui.look_at("credits", false)).name = "CreditsBack"
	var scroll := ScrollContainer.new()
	scroll.name = "Page"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(page)
	_text(page, data.title, true)
	_text(page, data.by)
	for section in data.sections:
		_text(page, "\n" + section.heading, true)
		if section.has("powered"):
			var powered := _text(page, section.powered)
			powered.name = "Powered"
			powered.add_theme_font_size_override("font_size", 22)
		for line in section.lines:
			_text(page, line)
		for model in section.get("models", []):
			_text(page, "%s: %s, %s. %s (%s)" % [model.name, model.by, model.licence, model.id, "huggingface.co/" + model.id if not model.id.begins_with("ollama") else "ollama.com"])
	_text(page, "\nLicence texts", true)
	_text(page, data.notice)
	var row := _row(page)
	_button(row, "Stability AI licence", func(): ui.look_at("legal", "res://legal/stability-ai-community-license.md")).name = "LegalStability"
	_button(row, "Engine licence", func(): ui.look_at("legal", "engine")).name = "LegalEngine"
	if ui.legal != "":
		var words: String = ""
		if ui.legal == "engine":
			words = Engine.get_license_text() + "\n\n" + JSON.stringify(Engine.get_copyright_info(), "  ")
		elif FileAccess.file_exists(ui.legal):
			words = FileAccess.get_file_as_string(ui.legal)
		_text(page, words)


# A guide picture: imported if it has been (always, in a built game), else read from the file (a run from the source folder).
static func _guide_picture(name: String) -> Texture2D:
	var path := "res://art/guide/%s.webp" % name
	if name == "":
		return null
	if ResourceLoader.exists(path):
		return load(path)
	if FileAccess.file_exists(path):
		var image := Image.load_from_file(path)
		return ImageTexture.create_from_image(image) if image != null else null
	return null


# The player guide: data/guide.json, a contents row, and a picture from art/guide/ where a section has one.
static func guide(ui, box: Node) -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/guide.json"))
	_button(_row(box), "Back", ui.look_at.bind("guide", false)).name = "GuideBack"
	var scroll := ScrollContainer.new()
	scroll.name = "Page"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(page)
	_text(page, data.title.to_upper(), true)
	var contents := _row(page)
	var heads := {}
	for section in data.sections:
		var button := _button(contents, section.title, func(): scroll.ensure_control_visible(heads[section.id]))
		button.name = "Go_" + section.id
	for section in data.sections:
		heads[section.id] = _text(page, "\n" + section.title, true)
		heads[section.id].name = "Head_" + section.id
		var shot: Texture2D = _guide_picture(section.picture)
		if shot != null:
			var view := TextureRect.new()
			view.texture = shot
			view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			view.custom_minimum_size = Vector2(0, 360)
			view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			view.name = "Shot_" + section.id
			page.add_child(view)
			if section.caption != "":
				_text(page, section.caption).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		for line in section.paragraphs:
			_text(page, line)


# What the Captain is told at the outset, and no more: Command keeps the rest to itself.
const STORY := [
	"Haldmark is losing a long war. One after another, the other space nations have fallen under leaders who do not behave like people: calm, cruel, without feeling.",
	"Haldmark's answer was built in secret, at a station deep in an asteroid field where experimental ships were made. A ship of this design can vanish into subspace while part of it stays in real space. It cannot shed its heat there, so sooner or later it must surface.",
	"The station was attacked. It was destroyed, and every sister ship with it. Yours, the Siebenschlaefer, got away.",
	"Your orders come from Command. Blend in with ordinary spacefarers: take work, trade, give nobody a reason to look twice. Find out about the enemy that controls the other nations, and how it can be fought.",
	"One thing more, Captain. Command informs you that a spy may be on board.",
	"The tabs along the top are your tools. The Officers' Mess lists what can be done about the spy and what you have done so far, and later keeps Command's file. The Jobs tab tracks the job in hand. The ship's console will tell you what the ship knows about itself.",
]


# The war told in pictures, one panel at a time, before the Captain's orders. A panel with no picture yet shows the wreck.
static func story(ui, box: Node) -> void:
	var panels: Array = ui.data.intro.panels
	var at: int = clampi(ui.story, 0, panels.size() - 1)
	var panel: Dictionary = panels[at]
	_text(box, panel.title.to_upper(), true)
	_picture(box, panel.picture if ResourceLoader.exists("res://art/pic/%s.webp" % panel.picture) else "places/wreck", 320)
	for line in panel.lines:
		_text(box, line)
	var row := _row(box)
	_button(row, "Back", func(): ui.look_at("story", at - 1), at == 0).name = "Back"
	_button(row, "Next" if at < panels.size() - 1 else "Read your orders", func(): ui.look_at("story", at + 1 if at < panels.size() - 1 else -1)).name = "Next"
	_button(row, "Skip the story", func(): ui.look_at("story", -1)).name = "SkipStory"
	_text(box, "%d of %d" % [at + 1, panels.size()])


static func opening(ui, box: Node) -> void:
	_text(box, "TEST DEPTH", true)
	_picture(box, "places/wreck", 260)
	for part in STORY:
		_text(box, part)
	_button(_row(box), "Take command", func(): ui.look_at("intro", false)).name = "Take"


# The first stretch of a new game, between the wreck and the first dock.
static func adrift(game) -> bool:
	return game.voyage.get("from", "") == "wreck"


static func top_bar(ui, box: Node) -> void:
	var game = ui.game
	var where: String = Words.port(ui.data, game.port)
	if adrift(game):
		where = "Out from the wrecked station, reaching %s %s" % [where, Words.watch(game.voyage.arrive)]
	elif game.at != "" and game.voyage.is_empty():
		where = "At the %s" % ui.data.stations[game.at].name.to_lower()
	elif game.voyage.has("station"):
		where = "To the %s, arriving %s" % [ui.data.stations[game.voyage.station].name.to_lower(), Words.watch(game.voyage.arrive)]
	elif not game.voyage.is_empty() and game.voyage.has("back"):
		where = "Back to %s, arriving %s" % [where, Words.watch(game.voyage.arrive)]
	elif not game.voyage.is_empty():
		where = ("Held at %s until %s" % [where, Words.watch(game.voyage.arrive)]) if game.voyage.to == game.port \
			else "To %s, arriving %s" % [Words.port(ui.data, game.voyage.to), Words.watch(game.voyage.arrive)]
	var owed: int = 0
	for debt in game.debts.values():
		owed += debt.owed
	var line := "%s   |   %s   |   %d cr   |   morale %d of 5   |   hold %d of %d   |   owed %d   |   questions left %d" % [
		Words.watch(game.watch).capitalize(), where, game.cash, game.morale,
		Market.used(game), Market.hold(game), owed, Investigate.left_today(game)]
	if not Investigate.open(game):
		line = line.replace("   |   questions left %d" % Investigate.left_today(game), "")
	if game.verdict == "" and Investigate.open(game):
		line += "   |   name the spy by day %d" % game.deadline
	if not game.held.is_empty():
		line += "   |   %s is %s" % [Words.crew(ui.data, game.held.person), "in the brig" if game.pods.has("brig") else "cuffed in the bunk room"]
	if game.pursuit > 0:
		line += "   |   pursuit %d of %d" % [game.pursuit, ui.data.rules.pursuit_limit]
	_text(box, line, true).name = "Top"
	_music(ui, _row(box))
	if not game.dive.is_empty():     # shown on every tab while under
		var rules: Dictionary = ui.data.rules.dive
		var under := _text(box, "UNDER: the ship is in subspace.   %s, turn %d of %d.   Search %d of %d.   Heat %d of %d." % [
			"Waiting for the drone" if game.dive.has("drone") else "Silent running", game.dive.turn + 1, game.dive.get("turns", rules.turns), game.dive.search, rules.search_max, game.dive.heat, rules.heat_max])
		under.add_theme_color_override("font_color", Color(1.0, 0.25, 0.25))
		under.name = "Under"
		_flash(under)
	elif not game.voyage.is_empty() and game.voyage.get("dark", 0) == 1 and game.voyage.to != game.port and game.at == "":
		var quiet := _text(box, "SILENT RUNNING: the ship is hidden in subspace until it arrives. Choose \"Wait until arrival\" below; the other pages open once it has docked.")
		quiet.add_theme_color_override("font_color", Color(1.0, 0.25, 0.25))
		quiet.name = "Under"
		_flash(quiet)


# A slow pulse, small but plain to see.
static func _flash(node: Control) -> void:
	var start := func():
		var tween := node.create_tween().set_loops()
		tween.tween_property(node, "modulate:a", 0.35, 0.7)
		tween.tween_property(node, "modulate:a", 1.0, 0.7)
	if node.is_inside_tree():
		start.call()
	else:
		node.tree_entered.connect(start, CONNECT_ONE_SHOT)


# The order box, and under it whatever the last order could mean.
static func orders(ui, box: Node) -> void:
	if not ui.proposals.is_empty():
		var offered := HFlowContainer.new()
		offered.name = "Offered"
		box.add_child(offered)
		for action in ui.proposals:
			_chip(ui, offered, Words.action(ui.game, action), action)
	var line := LineEdit.new()
	line.name = "Order"
	line.placeholder_text = "Type an order, e.g. ask Teller where they were"
	line.max_length = 200
	line.text = ui.order_draft
	line.caret_column = ui.order_draft.length()
	line.text_changed.connect(func(t: String): ui.order_draft = t)
	line.text_submitted.connect(func(t):
		ui.typing = true
		ui.say(t))
	line.focus_entered.connect(func(): ui.model.warm(Reader.practice(ui.game)))
	box.add_child(line)
	if ui.typing and ui.tab != "Notes":
		line.grab_focus.call_deferred()


static func ship_line(ui, box: Node) -> void:
	var game = ui.game
	var said: String = Comms.say(game, 1) if Comms.overdue(game) or Comms.speaker(game) == 1 else ""
	if said == "" and not ui.talk.is_empty():
		said = "Ship: " + ui.talk[-1].ship
	elif said != "":
		said = "Ship: " + said
	var row := _row(box)
	if said != "":
		_text(row, said)
	var line := LineEdit.new()
	line.name = "ShipSpeak"
	line.placeholder_text = "Speak to the ship"
	line.max_length = 200
	line.custom_minimum_size.x = 260
	line.text_submitted.connect(func(t: String): ui.speak(t))
	row.add_child(line)


static func bottom_bar(ui, box: Node) -> void:
	var game = ui.game
	if ui.tab != "Console":      # the console has a box of its own
		orders(ui, box)
		if game.waking.has("done"):      # once the ship has woken it is with the Captain on every page
			ship_line(ui, box)
	var row := _row(box)
	var under: bool = not (game.dive.is_empty() and game.duel.is_empty() and game.hunt.is_empty())
	if not under and game.deciding.is_empty() and game.vacancy == "" and not Verdict.asking(game):
		_chip(ui, row, "Wait one watch", {"type": "wait", "watches": 1})
		var rest: int = game.WATCHES_PER_DAY - game.watch_of_day()
		if not game.voyage.is_empty():
			rest = mini(rest, game.voyage.arrive - game.watch)
			_chip(ui, row, "Wait until arrival", {"type": "wait", "watches": game.voyage.arrive - game.watch})
		var cost: String = " (%d cr wages)" % Money.wage(game) if game.voyage.is_empty() else ""
		_chip(ui, row, "Wait until morning" + cost, {"type": "wait", "watches": rest})
	for slot in range(1, ui.SLOTS + 1):
		_button(row, "Save %d" % slot, ui.save_slot.bind(slot), under or not game.deciding.is_empty())     # not mid-scene
		_button(row, "Load %d" % slot, ui.load_slot.bind(slot), not FileAccess.file_exists(ui.save_path(slot)))
	_button(row, "Credits", ui.look_at.bind("credits", true)).name = "Credits"
	_button(row, "Settings", ui.look_at.bind("setup", true)).name = "Settings"
	_button(row, "Guide", ui.look_at.bind("guide", true)).name = "Guide"
	_button(row, "Report a fault", ui.report_fault).name = "Report"
	_button(row, "Main menu", func():
		ui.game = null
		ui.message = "Choose a new game or load a saved one."
		ui.refresh())


static func build(ui, page: Node) -> void:
	match ui.tab:
		"Helm":
			if not ui.game.hunt.is_empty():
				hunt(ui, page)
			elif ui.game.duel.is_empty():
				_helm(ui, page)
			else:
				duel(ui, page)
		"Notes": _notes(ui, page)
		"Ship map": _deck(ui, page)
		"Console": _console(ui, page)
		"Dock": _port(ui, page)
		"Signals": _signals(ui, page)
		"Bar": _bar(ui, page)
		"Fight": _fight(ui, page)
		"Shipyard": _shipyard(ui, page)
		"Station": _station(ui, page)
		"Jobs": _jobs(ui, page)
		"Map": _map(ui, page)
		"Market": _market(ui, page)
		"Money": _money(ui, page)
		"Ship": _ship(ui, page)
		"Crew": _crew(ui, page)
		"Officers' Mess": _mess(ui, page)
		"Log": _log(ui, page)
		"Help": _help(ui, page)


# Says why nothing can be done here now, if so.
# On a journey: the scanner and its scope. Returns true when a leg is under way and nothing else belongs here.
static func signals_on(game) -> bool:
	return not (game.voyage.is_empty() or game.at != "" or not game.deciding.is_empty() or game.voyage.has("station") or not game.dive.is_empty())


# On the Dock page, a pointer only: the scanner itself is in the Signals room.
static func _sensors(ui, page: Node) -> bool:
	if signals_on(ui.game):
		_text(page, "The long-range scanner is in the Signals room (the Signals tab).")
	return false


static func _signals(ui, page: Node) -> void:
	var game = ui.game
	if not signals_on(game):
		_text(page, "The signals room has nothing to listen to until the ship is under way.")
		return
	_text(page, "SIGNALS ROOM: the long-range scanner", true)
	_picture(page, "events/scanner-room", 220)
	var c: Dictionary = Scanner.contact(game)
	if not c.is_empty() and ResourceLoader.exists("res://art/pic/things/prey-%s.webp" % c.kind):
		_picture(page, "things/prey-" + c.kind, 200)
	var view := RadarView.new()
	view.bearing = int(c.get("bearing", -1)) if not c.is_empty() else -1
	view.picket = game.voyage.get("picket", 0) == 1
	page.add_child(view)
	if not c.is_empty():
		_text(page, ("A call is on the open band." if c.kind == "distress" else "A wake is on the scope.") + " It will fade in %d watches." % maxi(1, c.until - game.watch + 1))
	elif view.picket:
		_text(page, "Pickets of Haldmark are ahead, in real space.")
	_text(page, "Scans this leg: %d of %d. A scan takes %d watches and %d cr of power and rations, wears the rig, and mostly finds nothing. Waiting out the leg costs none of that." % [game.voyage.get("scans", 0), game.data.scanner.max_scans, game.data.scanner.cost, game.data.scanner.cost_cr])
	if Faults.has_effect(game, "scanner_out"):
		_text(page, "The scanner is burned out. A yard, or a good mechanic in a bar, can mend it.")
	var row := _row(page)
	if Scanner.can_scan(game):
		_chip(ui, row, Words.action(game, {"type": "scan"}), {"type": "scan"})
	if Scanner.can_stalk(game):
		_chip(ui, row, Words.action(game, {"type": "stalk"}), {"type": "stalk"})


# A trip in progress with nothing else to do: say so, and offer the way on (the same as Wait until arrival).
static func _journey(ui, page: Node) -> void:
	var game = ui.game
	if game.voyage.is_empty() or not (game.dive.is_empty() and game.duel.is_empty() and game.hunt.is_empty() and game.deciding.is_empty()) or game.vacancy != "" or Verdict.asking(game) or game.at != "":
		return
	var left: int = game.voyage.arrive - game.watch
	if left <= 0:
		return
	_text(page, "The journey goes on: %d watch%s to %s." % [left, "" if left == 1 else "es", Words.port(ui.data, game.voyage.to)]).name = "JourneyLine"
	_chip(ui, _row(page), "Continue the journey", {"type": "wait", "watches": left}).name = "ContinueJourney"


static func _busy(ui, page: Node) -> bool:
	if ui.game.at != "":
		_text(page, "The ship is at the %s. Use the Station tab, or leave." % ui.data.stations[ui.game.at].name.to_lower())
	elif not ui.game.deciding.is_empty():
		_text(page, "Settle the choice on the Dock page first.")
	elif not ui.game.voyage.is_empty() and ui.game.voyage.get("dark", 0) == 1:
		_text(page, "The ship is running silent in subspace, hidden until it arrives. Choose \"Continue the journey\" or \"Wait until arrival\"; the pages open once it has docked.")
	elif not ui.game.voyage.is_empty():
		_text(page, "Not possible until the ship has docked and you are on your feet.")
	else:
		return false
	_journey(ui, page)
	return true


static func _mind(changes: Dictionary) -> String:
	var out: Array = []
	for faction in changes:
		out.append("%s %s" % [Words.faction(faction), "will be pleased" if changes[faction] > 0 else "will mind"])
	return ", ".join(out)


# A job from a Haldmark place is Command's own.
static func commands(data, offer: Dictionary) -> bool:
	return data.ports[offer.from_port].faction == "haldmark"


# Out from the first chapter the liaison finds the Captain now and then, and wherever Command has a job.
static func brandt_calls(game, offers: Array) -> bool:
	if game.chapter.is_empty() or game.ending.size() > 0:
		return false
	var turn: int = game.day() / game.data.liaison.every + game.data.ports.keys().find(game.port)
	return offers.any(func(o): return commands(game.data, o)) or turn % 4 == 0


# Which reminder: chosen from the seed and the turn, never the same one twice running.
static func liaison_line(game, count: int) -> int:
	var turn: int = game.day() / game.data.liaison.every
	var pick: int = Rng._fnv1a("%d:liaison:%d" % [game.game_seed, turn]) % count
	var before: int = Rng._fnv1a("%d:liaison:%d" % [game.game_seed, turn - 1]) % count
	return (pick + 1) % count if pick == before else pick


static func _liaison(ui, page: Node, face: String, lines: Array) -> void:
	var across := HBoxContainer.new()
	page.add_child(across)
	_picture(across, face, 190, 127).name = "Brandt"
	var said := VBoxContainer.new()
	said.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	across.add_child(said)
	_text(said, "%s. %s" % [ui.data.liaison.name, ui.data.liaison.post], true)
	for line in lines:
		_text(said, line)


# Once the case against someone is strong, a reminder of where to name them.
static func _case_pointer(ui, page: Node) -> void:
	if case_ready(ui.game):
		_text(page, "You could name the spy in the Officers' Mess.", true)


# A strong enough case against someone, with no verdict yet.
static func case_ready(game) -> bool:
	if game.verdict != "" or not Investigate.open(game):
		return false
	for person in Verdict.accusable(game):
		if Strength.support(game.notes, person).size() >= 3:
			return true
	return false


# A star on a tab when something there is waiting for the Captain.
static func badge(ui, name: String) -> bool:
	var game = ui.game
	if game == null or name == ui.tab:
		return false
	match name:
		"Console":
			return ui.comms.size() > ui.comms_read
		"Crew":
			return not Matters.open_of(game).is_empty()
		"Officers' Mess":
			return case_ready(game)
		"Jobs":
			if game.job.is_empty():      # jobs waiting at this dock, until the Jobs tab has been looked at today
				return game.voyage.is_empty() and game.at == "" and ui.jobs_seen != "%s:%d" % [game.port, game.day()] and not Jobs.offers(game).is_empty()
			return Jobs.last_day(game) - game.day() <= 1
		"Signals":
			return signals_on(game) and not Scanner.contact(game).is_empty()
	return false


# Command's one suggestion of a line of work, until it is taken.
static func _embed(ui, page: Node) -> void:
	var game = ui.game
	if not Career.embed_pending(game):
		return
	_text(page, "Word from Haldmark Command", true)
	_liaison(ui, page, "face/brandt", ui.data.liaison.embed)
	var row := _row(page)
	for days in ui.data.rules.pace.embed_days:
		_chip(ui, row, Words.action(game, {"type": "embed", "days": days}), {"type": "embed", "days": days})


static func _career(ui, page: Node) -> void:
	var game = ui.game
	if not Career.offered(game):
		return
	_text(page, "Word from Haldmark Command", true)
	_liaison(ui, page, "face/brandt", ui.data.liaison.offer)
	var given := Career.grant(game, "trade") > 0
	_text(page, "Any one of these, with its backing. It stops you doing none of the others.")
	var groups := [["Trade and independence", ["trade", "freelance"]], ["Work that needs a fitted pod", ["bounty", "kidnap", "tracking"]],
		["Work in the field", ["botany", "relics"]], ["Sworn and dark work", ["marque", "assassin"]]]
	for group in groups:
		_text(page, group[0], true)
		for kind in group[1]:
			var terms := PackedStringArray()
			if Career.grant(game, kind) > 0:
				terms.append("%d cr toward it" % Career.grant(game, kind))
			if Career.advance(game, kind) > 0:
				terms.append("%d cr advanced" % Career.advance(game, kind))
			if Career.POD.has(kind):
				terms.append("needs %s, %s" % ["a brig" if Career.POD[kind] == "brig" else "a listening rig", "fitted at their cost" if given else "fitted on the same terms"])
			if kind == "assassin":
				terms.append("needs a mercenary aboard")
			if kind == "marque":
				terms.append("Haldmark's letter makes ships of the Arc Concord and the Meridian Reaches lawful prizes: boarding one pays a third more, destroying one earns %d cr, and no lane takes it amiss. Everyone else's ships are not covered" % ui.data.scanner.marque_bounty)
			if kind == "freelance":
				_text(page, "Freelance: no money from Command and no loan to repay. Buy a pod when you can, and any of the lines of work is still open to you.")
			elif not terms.is_empty():
				_text(page, "%s: %s." % [Career.name_of(ui.data, kind).capitalize(), ", ".join(terms)])
	if Career.advance(game, "bounty") > 0:
		_text(page, "An advance has no interest and no date. It comes back out of %d%% of all you earn." % ui.data.rules.career.share)
	var row := _row(page)
	for group in groups:
		for kind in group[1]:
			if Career.can_take(game, kind):
				_chip(ui, row, Words.action(game, {"type": "take_career", "career": kind}), {"type": "take_career", "career": kind})


static func _port(ui, page: Node) -> void:
	var game = ui.game
	var data = ui.data
	if game.deciding.has("step"):
		_text(page, "Alongside the ship you stopped, on the way to %s" % Words.port(data, game.voyage.to), true)
	elif adrift(game):
		_text(page, "In open space, out from the wrecked station", true)
	else:
		_text(page, "%s, %s" % [Words.port(data, game.port), data.ports[game.port].kind], true)
	if not game.voyage.is_empty() and game.voyage.get("from", "") != "wreck" and game.voyage.to != game.port and game.voyage.has("from") and Fuel.stop_days(game, game.voyage.from, game.voyage.to) > 0:
		_text(page, "At a depot on the way, taking on reactant." if Fuel.at_depot(game) else "A long lane: one of the days is spent at a depot on the way, taking on reactant.")
	if not ui.route.is_empty() and game.voyage.is_empty() and game.deciding.is_empty():
		var stops: Array = ui.route.map(func(p): return data.ports[p].name)
		_text(page, "The route in hand goes on: %s." % ", ".join(stops))
		_button(_row(page), "Carry on to %s" % data.ports[ui.route[0]].name, ui.carry_on).name = "CarryRoute"
		if game.deciding.is_empty() and game.vacancy == "":
			_cry(ui, page, "guides")
	if not game.job.is_empty():
		var entry: Dictionary = data.jobs[game.job.id]
		_text(page, "In hand: %s, %d crates. %s" % [Words.job_name(game, game.job.id), entry.crates, due_text(game)])
		for job in game.matters.get("jobs", []):
			_text(page, "Also in hand: %s, %d crates. %s" % [Words.job_name(game, job.id), data.jobs[job.id].crates, due_text(game, job)])
	_dock_picture(ui, page)
	if game.deciding.is_empty() and Bounty.can_deliver(game):       # a second matter that waits here: told on the Dock as well as in the Bar
		var held := Bounty.entry(game, game.prisoner.id)
		_text(page, ("%s is dead, and the fee for it is owed here: %d cr." if Bounty.kind(held) == "mark" else "%s is aboard under guard and is to be handed over here: %d cr. It is also done in the Bar.") % [held.name, Bounty.pay_for(game)], true)
		_chip(ui, _row(page), Words.action(game, {"type": "deliver"}), {"type": "deliver"})
	if not game.deciding.is_empty():
		_choice(ui, page)
		return
	if game.vacancy != "":
		_vacancy(ui, page)
		return
	if Money.short(game) and game.deciding.is_empty():
		_short(ui, page)
		return
	if Verdict.asking(game):
		_last_call(ui, page)
		return
	if game.kept_in_port():
		_text(page, "The ship is held at %s until %s. Trade, jobs and the yard wait; your own crew can still patch things." % [Words.port(data, game.port), Words.watch(game.voyage.arrive)], true)
		_chip(ui, _row(page), "Wait it out", {"type": "wait", "watches": game.voyage.arrive - game.watch})
		_faults(ui, page)
		return
	if _sensors(ui, page):
		return
	if _busy(ui, page):
		return
	_waking(ui, page)
	_passenger(ui, page)
	_courier(ui, page)
	_moons(ui, page)
	_embed(ui, page)
	_career(ui, page)
	_case_pointer(ui, page)
	_brief(ui, page)
	var offers: Array = Jobs.offers(game)
	var targets: Array = direction_targets(game, data)
	var refused := {}                # with a job in hand, the others are still shown, with the reason each cannot be taken
	if not game.job.is_empty():
		for offer in Jobs.candidates(game):
			if Jobs.refusal(game, offer) != "":
				refused[offer.id] = Jobs.refusal(game, offer)
		offers = Jobs.candidates(game)
	if Comms.speaker(game) == 0 and Comms.overdue(game) and not Career.offered(game) and Comms.say(game, 0) != "":
		_liaison(ui, page, "face/brandt-cover", [Comms.say(game, 0)])      # the liaison finds an overdue ship
	elif not Career.offered(game) and not Career.embed_pending(game) and not Dossier.offered(game) and Dossier.here(game) == "" and brandt_calls(game, offers):
		var lines: Array = ui.data.liaison.reminders
		_liaison(ui, page, "face/brandt-cover", [lines[liaison_line(game, lines.size())]])
	if Expedition.kind_of(game) != "" or not game.expedition.is_empty():
		_samples(ui, page)        # planetside from the dock too; the market has it as well
	_text(page, "Jobs on offer", true)
	offers.sort_custom(func(a, b):      # Command's first, then by kind of work
		if commands(data, a) != commands(data, b):
			return commands(data, a)
		return a.type < b.type if a.type != b.type else a.id < b.id)
	if offers.is_empty():
		_text(page, "Nothing for you here." if game.job.is_empty() else "Finish the job in hand first.")
	elif not game.job.is_empty():
		_text(page, "You already have a job. You can take another if it fits in the hold and you can still deliver everything on time.")
	var known: String = Words.reputation(game, game.port)
	if known != "" and not offers.is_empty():
		_text(page, known).name = "Reputation"
	for offer in offers:
		if commands(data, offer):
			_text(page, "Command's job", true)
		_text(page, Words.job_name(game, offer.id), true)
		_text(page, Words.brief(game, offer.id))
		_text(page, "%s %d days allowed.%s Pays %s." % [Words.profile(game, offer.id), offer.days_allowed,
			" %d crates." % offer.crates if offer.crates > 1 else (" 1 crate." if offer.crates == 1 else ""), _job_pay(offer, offer.pay)]).name = "Profile"
		var risk: String = Words.risk(game, offer.id)
		if risk != "":
			_text(page, risk).name = "Risk"
		var along: String = JobHints.hint(game, ui.route, offer.to_port)
		if along != "":
			_text(page, along, true).name = "RouteHint"
		var toward: String = JobHints.direction(game, offer.to_port, targets)
		if toward != "":
			_text(page, toward, true).name = "DirectionHint"
		if offer.get("hunt", "") != "":
			_text(page, "Look for a raider with the long-range scanner, or wait for one to find you, then board it. There's a bounty on top of the pay.%s" % (" Your scanner is burned out, so mend it first, or you'll have to wait for them to come to you." if Faults.has_effect(game, "scanner_out") else ""))
		if offer.has("boarding"):
			_text(page, "Halfway there, your Navigator will jump across the path of %s and stop its drive. There's no shooting: your crew go aboard, and you decide what happens next." % offer.boarding.target)
		if offer.get("intercept", false):
			_text(page, "Halfway there, you'll go into silent running and wait for the drone, which carries mail faster than light. Listen for the moment it drops out of its lane, then capture its report.")
		if offer.get("faction_job", false):
			var owner: String = Words.faction(data.ports[offer.from_port].faction)
			_text(page, "This job is for %s directly. If you let them down, they'll close their doors to you." % owner)
		if offer.has("lends"):
			_text(page, "This is more than your hold can take, so Command will fit a %s for free. It's yours to keep afterwards." % data.pods[offer.lends].name.to_lower())
		var choices := _row(page)
		if refused.has(offer.id):
			_text(page, "Not now: %s." % refused[offer.id]).name = "Refused_" + offer.id
		else:
			_chip(ui, choices, "Take it", {"type": "accept", "job": offer.id})
		_on_map(ui, choices, offer.to_port)
	_faults(ui, page)
	if data.has_yard(game.port):
		_text(page, "There is a shipyard here: see the Shipyard tab.")
	for id in data.stations:
		if game.stations[id].known == 1 and game.port == data.stations[id].from and game.voyage.is_empty():
			_text(page, "%s: %d days out of the way. %s" % [data.stations[id].name, data.stations[id].days, "Yours as a store." if game.stations[id].claimed == 1 else "Not yet claimed."], true)
			_chip(ui, _row(page), Words.action(game, {"type": "go_station", "station": id}), {"type": "go_station", "station": id})


# What is broken aboard, and the crew's own patch for it.
static func _faults(ui, page: Node) -> void:
	var game = ui.game
	var data = ui.data
	if not Faults.active_ids(game).is_empty():
		_text(page, Words.repair_advice(game))
	for id in data.faults:
		var state: Dictionary = game.faults[id]
		if not (state.broken or state.patched):
			continue
		var record: Dictionary = data.faults[id]
		if record.picture.has("broken"):
			_picture(page, record.picture.broken if state.broken else record.picture.patched, 200)
		_text(page, "%s: %s" % [record.name, "BROKEN" if state.broken else "patched, and will fail again"], true)
		if state.broken:
			_text(page, record.text.sign)
			_chip(ui, _row(page), Words.action(game, {"type": "patch", "fault": id}), {"type": "patch", "fault": id})

# At an abandoned station: claim it, then use it as a store. It is not a port: no market and no jobs.
static func _station(ui, page: Node) -> void:
	var game = ui.game
	var data = ui.data
	var id: String = game.at
	var station: Dictionary = data.stations[id]
	var state: Dictionary = game.stations[id]
	_text(page, station.name, true)
	_picture(page, "places/" + id if ResourceLoader.exists("res://art/pic/places/%s.webp" % id) else "places/wreck", 220)
	if state.claimed == 0:
		_text(page, "Dark and cold, its docking ring still sound. Nobody has claimed it. Claiming it is a die roll (a %d or better; a miserable crew rolls worse). Failing costs a day and is seen." % station.claim_roll)
		_chip(ui, _row(page), Words.action(game, {"type": "claim"}), {"type": "claim"})
	else:
		_text(page, "Yours as a store: %d of %d crates in it. Nothing is stolen here. The more often you come, the more ships learn of it." % [Stations.stored(game, id), station.capacity])
		for good in game.cargo:
			_chip(ui, _row(page), Words.action(game, {"type": "stash", "good": good, "crates": game.cargo[good]}), {"type": "stash", "good": good, "crates": game.cargo[good]})
		for good in state.stock:
			_chip(ui, _row(page), Words.action(game, {"type": "fetch", "good": good, "crates": state.stock[good]}), {"type": "fetch", "good": good, "crates": state.stock[good]})
		for pod in game.pods:
			if Pods.can_unfit(game, pod) == "" and pod in game.loaned:
				_chip(ui, _row(page), Words.action(game, {"type": "unfit", "pod": pod}), {"type": "unfit", "pod": pod})
	_text(page, "Seen here lately: %d (more than %d gets you hunted)." % [state.traffic, station.traffic_free])
	_chip(ui, _row(page), "Leave the station", {"type": "leave"})


# Where a yard works on the ship: the recycler is repaired properly, and pods are fitted and taken off.
static func _shipyard(ui, page: Node) -> void:
	var game = ui.game
	var data = ui.data
	_text(page, "Shipyard at %s" % Words.port(data, game.port), true)
	if _busy(ui, page):
		return
	if game.port == data.rules.repair_port:
		_text(page, "Repairs", true)
		var any := false
		for id in data.faults:
			var state: Dictionary = game.faults[id]
			if state.broken or state.patched:
				any = true
				if data.faults[id].picture.has("broken"):
					_picture(page, data.faults[id].picture.broken if state.broken else data.faults[id].picture.patched, 160)
				_text(page, "%s: %s" % [data.faults[id].name, "BROKEN" if state.broken else "patched, and will fail again"])
				_chip(ui, _row(page), Words.action(game, {"type": "repair", "fault": id}), {"type": "repair", "fault": id})
		if not any:
			_text(page, "Nothing aboard needs the yard's tools.")
	if game.port == data.rules.repair_port:
		_text(page, "Better parts", true)
		for id in data.rules.upgrades:
			var part: Dictionary = data.rules.upgrades[id]
			if Upgrades.has(game, id):
				_text(page, "%s: fitted." % part.name)
				continue
			_text(page, "%s: %s" % [part.name, part.text])
			if {"type": "upgrade", "part": id} in game.legal_actions():
				_chip(ui, _row(page), Words.action(game, {"type": "upgrade", "part": id}), {"type": "upgrade", "part": id})
			else:
				_text(page, "It costs %d cr." % part.cost)
	var here: Array = data.pods.keys().filter(func(id): return data.pods[id].offered and game.port in data.pods[id].yards or Pods.is_return_place(game, id))
	if game.port in data.rules.command_return_at:
		_text(page, "Command's yard. Pods Command has lent can be handed back here.")
	if here.is_empty():
		return
	_text(page, "Pods", true)
	_text(page, "Bays: %d of %d in use. A pod uses a bay. Hold now %d crates." % [Pods.bays_used(game), Pods.bays(game), Market.hold(game)])
	if Passenger.can_add_bay(game):
		_chip(ui, _row(page), Words.action(game, {"type": "add_bay"}), {"type": "add_bay"})
	for id in here:
		var pod: Dictionary = data.pods[id]
		_picture(page, "pods/" + id, 150)
		_text(page, "%s: %s" % [pod.name, pod.text])
		var why: String = Pods.can_unfit(game, id) if id in game.pods else Pods.can_fit(game, id)
		if why != "":
			_text(page, ("It cannot come off now: %s." if id in game.pods else "Cannot fit it now: %s.") % why)
		else:
			var kind: String = "unfit" if id in game.pods else "fit"
			_chip(ui, _row(page), Words.action(game, {"type": kind, "pod": id}), {"type": kind, "pod": id})


# What the ship carries and what ails it: pods, faults, any sign of one coming, and the goods in a store.
static func _ship_state(ui, page: Node) -> void:
	var game = ui.game
	var data = ui.data
	var lines: Array = []
	if not game.pods.is_empty():
		lines.append("Fitted: %s. Bays %d of %d. Hold %d crates." % [", ".join(game.pods.map(func(id): return data.pods[id].name + (" (Command's)" if id in game.loaned else ""))), Pods.bays_used(game), Pods.bays(game), Market.hold(game)])
	for id in Faults.active_ids(game):
		lines.append("%s: %s" % [data.faults[id].name, data.faults[id].text.sign if game.faults[id].broken else "patched, and will fail again."])
	if game.director.omen != "":
		lines.append("Engineer's note: %s" % data.faults[game.director.omen].text.omen)
	for id in data.stations:
		var state: Dictionary = game.stations[id]
		if state.claimed == 1:
			var goods: Array = state.stock.keys().map(func(g): return "%d %s" % [state.stock[g], Words.good(data, g)])
			lines.append("%s store: %s (%d of %d crates)." % [data.stations[id].name, ", ".join(goods) if not goods.is_empty() else "empty", Stations.stored(game, id), data.stations[id].capacity])
		elif state.known == 1:
			lines.append("%s: known, not yet claimed." % data.stations[id].name)
	if lines.is_empty():
		return
	_text(page, "Ship", true)
	for line in lines:
		_text(page, line)


# A job's pay in words: a choice on arrival changes it, and a deck pays only if it goes well.
static func _job_pay(entry: Dictionary, pay: int) -> String:
	if entry.has("deck"):
		return "%d cr if it goes well" % pay
	return "about %d cr, depending on what you choose when you arrive" % pay if entry.has("decision") else "%d cr" % pay


# The job in hand: where it stands, what comes next, and what is and is not yet earned.
static func _jobs(ui, page: Node) -> void:
	var game = ui.game
	var data = ui.data
	_file(ui, page)
	_plot(ui, page)
	_bar_work(ui, page)
	_text(page, "Delivery job in hand", true)
	if game.job.is_empty():
		_text(page, "None. Delivery jobs are on offer on the Dock page when the ship is docked.")
		_ship_state(ui, page)
		return
	var entry: Dictionary = data.jobs[game.job.id]
	_text(page, "%s%s." % [Words.job_name(game, game.job.id), ", %d crates" % entry.crates if entry.crates > 0 else ""])
	_text(page, Words.brief(game, game.job.id))
	_text(page, Words.profile(game, game.job.id))
	var risk: String = Words.risk(game, game.job.id)
	if risk != "":
		_text(page, risk)
	_text(page, "Taken on day %d. %s" % [game.job.day, due_text(game)])
	_text(page, "Pays %s, once the job is done. If you're late, you'll be paid less." % _job_pay(entry, game.job.pay))
	_on_map(ui, _row(page), entry.to_port)
	for job in game.matters.get("jobs", []):
		var more: Dictionary = data.jobs[job.id]
		_text(page, "Also in hand", true)
		_text(page, "%s, %d crates." % [Words.job_name(game, job.id), more.crates]).name = "AlsoInHand"
		_text(page, Words.brief(game, job.id))
		_text(page, "Taken on day %d. %s" % [job.day, due_text(game, job)])
		_text(page, "Pays %d cr on delivery. If you're late, you'll be paid less." % job.pay)
		_on_map(ui, _row(page), more.to_port)
	_text(page, "Where things stand", true)
	var lines: Array = []
	var under: bool = not game.dive.is_empty()
	if not game.deciding.is_empty():
		lines.append("A choice is waiting. Settle it on the Dock page.")
	elif not game.voyage.is_empty() and game.voyage.to != game.port:
		lines.append("On the way from %s to %s, due in on day %d watch %d." % [Words.port(data, game.voyage.from), Words.port(data, game.voyage.to), 1 + game.voyage.arrive / 4, game.voyage.arrive % 4 + 1])
	else:
		lines.append("Docked at %s." % Words.port(data, game.port))
	if entry.to_port != game.port or not game.voyage.is_empty():
		lines.append("The job ends at %s." % Words.port(data, entry.to_port))
	if entry.has("boarding"):
		if game.job.has("got"):
			lines.append("The ship has been boarded. Nothing more to do but deliver.")
		elif game.deciding.has("step"):
			lines.append("You are alongside the ship you stopped.")
		else:
			lines.append("Halfway there the Navigator jumps across the bow of %s. You choose what is done." % entry.boarding.target)
	elif entry.get("hunt", "") != "":
		lines.append("A raider has been boarded. Deliver the proof." if game.job.has("got") else "No raider boarded yet. Find one on the scanner, or let it find you.")
		if not game.job.has("got") and Faults.has_effect(game, "scanner_out"):
			lines.append("The scanner is burned out, so the hunt is harder: the raiders will have to find you. A yard, or a good mechanic in a bar, can mend it.")
	elif entry.get("intercept", false):
		lines.append("Halfway there the ship goes under to wait for the messenger drone. Miss it and the job is lost." if not game.job.has("got") else "The drone's report is in hand.")
	elif entry.has("deck"):
		lines.append("On arrival: %s" % entry.deck.situation)
	elif entry.has("decision"):
		lines.append("On arrival: %s" % entry.decision.situation)
	else:
		lines.append("Deliver it and you are paid on arrival.")
	lines.append("The ship is %s." % ("under (Silent Running): the Helm tab is the way out" if under else "on the surface, not hiding"))
	for line in lines:
		_text(page, line)
	_ship_state(ui, page)


# Where the ship is, as seen from outside.
static func _dock_picture(ui, page: Node) -> void:
	var game = ui.game
	if game.deciding.has("step"):
		var own := "things/job-" + String(game.job.id)
		if ResourceLoader.exists("res://art/pic/%s.webp" % own):
			_picture(page, own)
		else:
			_picture(page, "things/ore-carrier" if game.job.id == "j22" else ("things/relief-ship" if game.data.jobs[game.job.id].type in ["relief", "medical"] else "things/courier"))
	elif adrift(game):
		_picture(page, "ship-at/wreck")
	elif not game.dive.is_empty():
		_picture(page, "voyage/fold-in" if game.dive.get("turn", 0) == 0 else ("voyage/vent" if ui.dive_last == "vent" else "voyage/subspace"))
	elif Fuel.at_depot(game):
		var depot := HBoxContainer.new()
		page.add_child(depot)
		_picture(depot, "voyage/depot", 220)
		_picture(depot, "voyage/depot-docked", 220)
	elif not game.voyage.is_empty() and game.voyage.get("dark", 0) == 1 and game.voyage.to != game.port:
		_picture(page, "voyage/fold-out")
	elif not game.voyage.is_empty() and game.voyage.to != game.port:
		_picture(page, "voyage/" + VoyageView.pick(ui.data, game.game_seed, game.voyage.get("from", game.port), game.voyage.to))
	else:
		var row := HBoxContainer.new()
		page.add_child(row)
		_picture(row, "ship-at/" + game.port, 220)
		_picture(row, _place_picture(ui.data, "dock", game.port, game), 220)


# When the job in hand falls due, and when it is lost.
static func due_text(game, job := {}) -> String:
	var of: Dictionary = job if not job.is_empty() else game.job
	var due: int = of.day + game.data.jobs[of.id].days_allowed
	var left: int = Jobs.last_day(game, of) - game.day()
	var lost: String = "lost after today" if left == 0 else "lost after day %d (%s left)" % [Jobs.last_day(game, of), Words.days(left)]
	return "Due by day %d, then paid less for each day late; %s." % [due, lost]


# A cost the purse cannot meet: who to borrow from, or what to sell.
static func _short(ui, page: Node) -> void:
	var game = ui.game
	var rules: Dictionary = ui.data.rules
	_text(page, "SHORT OF CASH", true)
	_text(page, "A cost fell due and the purse is %d cr short. Choose how to cover it. Nothing else can be done until it is covered." % -game.cash)
	var row := _row(page)
	for a in Money.options(game):
		if a.type == "borrow":
			var bank: bool = a.shark == "bank"
			var got: int = rules.bank.loan if bank else rules.loan_amount
			var owe: int = Money.bank_repayment(game) if bank else Money.repayment(game)
			var days: int = rules.bank.days if bank else rules.loan_days
			_text(page, "%s: you get %d cr and owe %d cr within %d days.%s" % [Words.shark(a.shark), got, owe, days, "" if bank or not game.debts.has(a.shark) else " You already owe them: this is added to it."])
			_chip(ui, row, Words.action(game, a), a)
	if not game.debts.has("bank"):
		var why: String = Money.bank_refuses(game)
		if why != "":
			_text(page, "The bank will not lend: %s." % why)
	var sells: Array = Money.options(game).filter(func(a): return a.type != "borrow")
	if not sells.is_empty():
		_text(page, "Or sell something:", true)
		var srow := _row(page)
		for a in sells:
			_chip(ui, srow, Words.action(game, a), a)


static func _last_call(ui, page: Node) -> void:
	_text(page, "THE TIME IS UP", true)
	_text(page, ui.data.rules.last_call_text)
	_text(page, "What you have on each of them is on the Board tab. You may name anyone, whatever the notes say; a wrong name costs what a wrong charge costs, and the spy still goes.")
	for person in Verdict.nameable(ui.game):
		var support: Array = Strength.support(ui.game.notes, person)
		_text(page, "%s: %s" % [Words.crew(ui.data, person), "nothing against them" if support.is_empty() else Strength.LEVELS[mini(support.size(), 3)] + " (" + "; ".join(support.map(func(k): return Strength.WORDS[k])) + ")"])
		_chip(ui, _row(page), Words.action(ui.game, {"type": "name_spy", "person": person}), {"type": "name_spy", "person": person})
	_chip(ui, _row(page), Words.action(ui.game, {"type": "name_none"}), {"type": "name_none"})


static func _vacancy(ui, page: Node) -> void:
	var post: String = ui.game.vacancy
	_text(page, "The %s's post is empty. Choose who fills it." % ui.data.crew[post].role, true)
	for c in ui.data.replacements[post].candidates:
		var line := HBoxContainer.new()
		page.add_child(line)
		_picture(line, "face/" + c.id, 150, 100)
		_text(line, "%s. %s" % [c.name, c.about])
		_chip(ui, _row(page), "Take on %s" % c.name, {"type": "hire", "candidate": c.id})


# The orders for silent running. The figures are in the bar above, on every tab.
static func _helm(ui, page: Node) -> void:
	var game = ui.game
	var rules: Dictionary = ui.data.rules.dive
	if game.dive.is_empty():          # not under: nothing to order here
		_text(page, "No hunter is overhead. Nothing to do at the helm.")
		_journey(ui, page)
		return
	_text(page, "WAITING FOR THE DRONE" if game.dive.has("drone") else "SILENT RUNNING", true)
	_picture(page, "voyage/fold-in" if game.dive.get("turn", 0) == 0 else ("voyage/vent" if ui.dive_last == "vent" else "voyage/subspace"), 220)      # the ship going under, or venting heat while under
	var post: String = Dive.on_array(game)
	var who: String = Words.holder(game, post)
	var row := HBoxContainer.new()
	page.add_child(row)
	_picture(row, "things/drone" if game.dive.has("drone") else (("things/warship" if game.voyage.get("area", 0) == 1 else "things/prey-patrol") if game.voyage.has("patrol") else ("things/prey-raider" if game.voyage.has("raider") else "things/hunter")), 200)
	_scene(row, "signals", [_holder(game, post)], 200)
	row.get_child(-1).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text(page, "On the EAR (Emission Array Receiver, the ship's only sense while under): %s. The crew take turns." % who)
	if game.dive.has("sun"):
		_text(page, "A sun is close and drowns the array: listening learns nothing. An active search will, and is heard.")
	if game.dive.known:
		_text(page, "%s has the hunter's rhythm: %s" % [who, "a sweep passes this turn." if Dive.sweeping(game) else "quiet this turn."])
		if game.dive.has("drone") and not game.dive.got:
			var turns: int = game.dive.drone - game.dive.turn
			_text(page, "The drone passes " + ("this turn: capture it now." if turns == 0 else ("in %d turn%s." % [turns, "" if turns == 1 else "s"] if turns > 0 else "no more: it has gone by.")))
	else:
		_text(page, "A sweep passes every %d turns. %s to learn which." % [rules.cycle, "Search" if game.dive.has("sun") else "Listen"])
	if game.dive.has("drone") and game.dive.got:
		_text(page, "The report is caught. Stay unfound until the end.")
	_text(page, "If found, or too hot, you are forced up. Running quiet throughout is safe, but not free.")
	_heat(ui, page, game.dive)
	for name in Dive.orders_now(game):
		var order: Dictionary = rules.orders[name]
		var span: Vector2i = Dive.range_of(game, name)
		var noise: String = "%+d" % span.x if span.x == span.y else "%+d to %+d" % [span.x, span.y]
		_chip(ui, _row(page), "%s: %s (search %s, heat %+d)" % [order.name, Dive.band(game, name), noise, Dive.heat_of(game, name, "", Dive.sweeping(game))],
			{"type": "order", "order": name})
	_trouble(ui, page)
	if Hunt.offered(game):
		_chip(ui, _row(page), "Turn and hunt it: find it, then surface in front of it or behind", {"type": "hunt"})


# Something wrong aboard while under: what it is, who would know, and the orders that send someone (each takes the turn).
static func _trouble(ui, page: Node) -> void:
	var game = ui.game
	if not Troubles.is_open(game):
		return
	var kind: Dictionary = Troubles.kind(game)
	var open: Dictionary = Troubles.open(game)
	var text: String = kind.text
	if not open.get("pair", []).is_empty():
		text += " %s and %s." % [Words.holder(game, open.pair[0]), Words.holder(game, open.pair[1])]
	_text(page, "TROUBLE ABOARD: %s %s" % [kind.name, kind.where], true).name = "TroubleHead"
	_text(page, text + (" It is getting worse." if open.age >= game.data.peril.troubles.worse_at else "")).name = "TroubleText"
	_text(page, kind.hint + " Sending someone takes the turn.")
	for act in Dive.sends(game):
		var span: Vector2i = Dive.range_of(game, "send", act.post)
		var noise: String = "%+d" % span.x if span.x == span.y else "%+d to %+d" % [span.x, span.y]
		var order: Dictionary = ui.data.rules.dive.orders.send
		_chip(ui, _row(page), "Send %s (%s): %s (search %s, heat %+d)" % [Words.holder(game, act.post), ui.data.crew[act.post].role, Dive.band(game, "send", act.post), noise, Dive.heat_of(game, "send", act.post, Dive.sweeping(game))], act).name = "Send_" + act.post


static func _heat(ui, page: Node, under: Dictionary) -> void:
	var view := HeatView.new()
	view.name = "Heat"
	view.setup(Dive.trail(under), ui.data.rules.dive.heat_max)
	page.add_child(view)


# The Captain's own day: eating and sleeping pass the time, and are nothing more.
static func _routine(ui, page: Node, room: String) -> void:
	var game = ui.game
	var watches := 1
	if room == "captain":
		watches = game.WATCHES_PER_DAY - game.watch_of_day()
	if not game.voyage.is_empty():
		watches = mini(watches, game.voyage.arrive - game.watch)
	var said: String = "You eat in the mess." if room == "mess" else "You turn in and sleep."
	var action := {"type": "wait", "watches": watches}
	var button := _button(_row(page), "Eat (one watch)" if room == "mess" else "Sleep until morning", ui.live.bind(said, action))
	button.set_meta("action", action)


# The ship's own panel: what its instruments say, and a place to speak to it.
static func _console(ui, page: Node) -> void:
	var game = ui.game
	Crt.load_settings()
	var crt := not Crt.plain
	var box: Node = Crt.screen(page) if crt else page
	_console_line(box, crt, "SHIP'S CONSOLE: Siebenschlaefer, VB-7", true)
	if crt:
		_console_line(box, crt, "> EAR: idle. Day %d. Ready." % game.day(), false, true)
	_console_line(box, crt, "  ".join(ShipVoice.status(game)))
	for line in ShipVoice.indications(game):
		_console_line(box, crt, line)
	if game.waking.has("done") and Comms.say(game, 1) != "" and (Comms.overdue(game) or Comms.speaker(game) == 1):
		_console_line(box, crt, "The ship says: " + Comms.say(game, 1), true)
	for line in ui.comms.slice(-6):
		_console_line(box, crt, "Logged: " + line)
	_console_line(box, crt, "You may ask me about the powers, places and people we have met, and what we have found: " + ", ".join(ShipVoice.lore_subjects(game)) + ", and more.")
	var line := LineEdit.new()
	line.name = "Speak"
	line.placeholder_text = "Speak to the ship"
	line.max_length = 200
	line.text = ui.draft
	line.caret_column = ui.draft.length()
	line.focus_entered.connect(func(): ui.speaking = true)
	line.text_changed.connect(func(t: String): ui.draft = t)
	line.text_submitted.connect(func(t: String):
		ui.speaking = true
		ui.speak(t))
	if crt:
		Crt.style(line, true)
	box.add_child(line)
	if ui.speaking:
		line.grab_focus.call_deferred()
	var recent: Array = ui.talk.slice(-8)
	recent.reverse()                  # the newest stays in view, under the box
	for i in recent.size():
		var entry: Dictionary = recent[i]
		var stamp: String = ("[%s] " % entry.at) if entry.get("at", "") != "" else ""
		_console_line(box, crt, "%sCaptain: %s" % [stamp, entry.you], false, true)
		var reply := _console_line(box, crt, "%sShip: %s" % [stamp, entry.ship], true)
		if crt and i == 0 and DisplayServer.get_name() != "headless" and ui.console_typed != entry.ship:
			ui.console_typed = entry.ship
			Crt.type_out(reply)


# One line of the console: plain page text, or green on the old screen.
static func _console_line(box: Node, crt: bool, words: String, heading := false, bright := false) -> Label:
	var label := _text(box, words, heading and not crt)
	if crt:
		Crt.style(label, heading or bright)
	return label


static func _notes(ui, page: Node) -> void:
	_text(page, "Your own notes on this game. They are kept as you type.", true)
	var pad := TextEdit.new()
	pad.name = "Notes"
	pad.text = ui.jottings
	pad.custom_minimum_size.y = 380
	pad.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	pad.text_changed.connect(func(): ui.jot(pad.text))
	pad.focus_entered.connect(func(): ui.typing = false)
	page.add_child(pad)


static func _deck(ui, page: Node) -> void:
	var data = ui.data
	_text(page, "Deck plan of the Siebenschlaefer. Bow to the left. Choose a room.", true)
	var deck := DeckView.new()
	deck.name = "Deck"
	deck.build(ui)
	page.add_child(deck)
	var room: String = ui.deck_pick
	_text(page, Words.room(data, room), true)
	_text(page, data.rooms[room].holds)
	_text(page, "Door sensor: the ship logs each time the door opens, not who went through." if room in data.spy_case.door_sensor_rooms
		else "No door sensor: nothing records who comes or goes.")
	if room == "mess":
		_text(page, "The ration dispenser records who draws a ration.")
	if room == "bunks":
		_text(page, "The bunk monitor records who is in a bunk.")
	var records: Array = data.spy_case.ship_records.values().filter(func(r): return r.room == room).map(func(r): return r.name)
	if not records.is_empty():
		_text(page, "Ship records from here: %s." % ", ".join(records))
	if room in ["mess", "captain"] and ui.game.dive.is_empty() and ui.game.deciding.is_empty() and ui.game.vacancy == "":
		_routine(ui, page, room)
	_button(_row(page), "Go to this room's records (Ship)", func():
		ui.room_pick = room
		ui.look_at("tab", "Ship"))
	_scene(page, room, [], 220)     # last: what the room records matters more than its look
	_pods(ui, page)


# The bays, and what is fitted in them.
static func _pods(ui, page: Node) -> void:
	var game = ui.game
	var bays: int = Pods.bays(ui.game)
	_text(page, "Pods (%d of %d bays in use)" % [Pods.bays_used(game), bays], true)
	for id in game.pods:
		var row := _row(page)
		if ResourceLoader.exists("res://art/pic/pods/%s.webp" % id):
			_picture(row, "pods/" + id, 110, 200)
		_text(row, "%s%s. %s" % [ui.data.pods[id].name, " (lent by Command)" if id in game.loaned else "", ui.data.pods[id].text])
	if game.pods.is_empty():
		_text(page, "No pod is fitted. A shipyard can fit one.")


static func _reel(ui, box: Node) -> void:
	var game = ui.game
	var part: int = ui.reel_at
	var parts: int = Reel.parts(game)
	var last: int = Reel.scenes(game)
	if part > parts:        # the win
		_text(box, ui.data.reel.win.title, true)
		_picture(box, "events/reel-win", 420)
		_text(box, "\"%s\"" % ui.data.reel.win.line, true)
		_text(box, ui.data.reel.win.text)
	else:
		_picture(box, Reel.picture(part), 420)
		var said: String = Reel.line(game, part)
		if said != "":
			_text(box, "\"%s\"" % said, true)
	var row := _row(box)
	if part < last:
		_button(row, "Next", ui.look_at.bind("reel_at", part + 1)).name = "ReelNext"
	if ui.card_kind == "wave" and ui.card:        # shown as play goes on: the end is Carry on
		_button(row, "Carry on" if part >= last else "Skip", func():
			ui.reel_at = 0
			ui.look_at("card", false)).name = "ReelEnd"
		return
	_button(row, "Back to the end" if part >= last else "Skip", ui.look_at.bind("reel_at", 0)).name = "ReelEnd"


static func _reel_button(ui, row: Node) -> void:
	if Reel.scenes(ui.game) > 0:
		_button(row, "What followed", ui.look_at.bind("reel_at", 1)).name = "ReelStart"


static func ending(ui, box: Node) -> void:
	if ui.reel_at > 0:
		_reel(ui, box)
		return
	_case_told(ui, box, ui.game.ending, "THE CASE IS CLOSED")
	if ui.game.ending.outcome in ui.data.chord.endings:
		_picture(box, "voyage/fold-in" if ui.game.ending.outcome == "stayed_under" else "events/ending-" + ui.game.ending.outcome, 260)
		var out := _row(box)
		_reel_button(ui, out)
		_button(out, "Main menu", func():
			ui.game = null
			ui.message = "Choose a new game or load a saved one."
			ui.refresh())
		return
	if ui.data.peril.endings.has(ui.game.ending.outcome):
		_picture(box, ui.data.peril.endings[ui.game.ending.outcome].picture, 260)
		var gone := _row(box)
		_reel_button(ui, gone)
		_button(gone, "Main menu", func():
			ui.game = null
			ui.message = "Choose a new game or load a saved one."
			ui.refresh())
		return
	if ui.game.pods.has("brig"):
		_picture(box, "places/brig", 220)
		_text(box, "Here it ends, in the brig.", true)
	else:
		_picture(box, "events/cuffed", 220)
		_text(box, "Here it ends, in the bunk room, in cuffs.", true)
	var row := _row(box)
	_reel_button(ui, row)
	_button(row, "Main menu", func():
		ui.game = null
		ui.message = "Choose a new game or load a saved one."
		ui.refresh())


# The spy is off the ship. The chapter closes; the game does not.
static func closed(ui, box: Node) -> void:
	if ui.card_kind == "awakening":
		var view := _picture(box, "events/awakening", 560)        # large enough to read the screen
		var go := _button(_row(box), "Carry on", func(): ui.look_at("card", false))
		go.name = "CarryOn"
		var film: Node = null
		for child in view.get_children():
			if child.has_signal("ended"):
				film = child
		if film != null:        # the button waits until the films are over (a click skips them); a timer is the way out if they never start
			go.visible = false
			film.ended.connect(func(): go.visible = true)
			var wait := Timer.new()
			wait.wait_time = 60.0
			wait.one_shot = true
			wait.autostart = true
			wait.timeout.connect(func(): go.visible = true)
			go.add_child(wait)
		return
	if ui.card_kind == "news":
		_text(box, "ON THE DOCK", true)
		if ui.news_picture != "":
			_picture(box, ui.news_picture, 220)
		for line in ui.news:
			_text(box, line)
		_button(_row(box), "Carry on", func():
			if ui.wave_reel:        # the wave: the reel follows, all of it, and then play goes on
				ui.wave_reel = false
				ui.card_kind = "wave"
				ui.look_at("reel_at", 1)
			else:
				ui.look_at("card", false)).name = "CarryOn"
		return
	if ui.card_kind == "wave":
		_reel(ui, box)
		return
	if ui.card_kind == "passenger":
		_text(box, ui.data.passenger.close.title, true)
		_picture(box, "events/parasite-freed", 220)
		for line in ui.data.passenger.close.lines:
			_text(box, line)
		_button(_row(box), "Carry on", func(): ui.look_at("card", false)).name = "CarryOn"
		return
	if ui.card_kind == "waking":
		_text(box, ui.data.waking.close.title, true)
		_picture(box, "events/waking", 220)
		for line in ui.data.waking.close.lines:
			_text(box, line)
		_button(_row(box), "Carry on", func(): ui.look_at("card", false)).name = "CarryOn"
		return
	if ui.card_kind == "conduct":
		_text(box, ui.data.dossier.close.title, true)
		_picture(box, "face/brandt-cover", 220)
		for line in ui.data.dossier.close.lines:
			_text(box, line)
		_button(_row(box), "Carry on", func(): ui.look_at("card", false)).name = "CarryOn"
		return
	_case_told(ui, box, ui.game.chapter, "CHAPTER CLOSED: THE SPY")
	_picture(box, "events/brandt-table", 220)
	_text(box, "Command: \"Good. The agent is off your ship. There is more you will need to know, and more for you to do. Stand by.\"", true)
	_picture(box, "events/lanes-open", 220)
	_text(box, "THE LANES ARE OPEN", true)
	_text(box, "With the spy off the ship, Command has cleared the ship's papers. The lanes out of Grenzstern now show on the Map, and eleven more systems lie beyond them, each with its own places, prices and work. A lane takes days; the ship pays wages, reactant and a docking fee for every leg, as it does between any two places (the tanks are filled with reactant at each departure, at the price of the place it leaves). Pick a place in another system on the Map and the ship plans the route and follows it leg by leg, stopping whenever something needs the Captain. Trade and jobs go on, and Command will be in touch.")
	_text(box, "From here you are to manage the ship and its crew yourself, paying them, feeding them and keeping them in good heart, while you look into the enemy on Haldmark Command's behalf. Command will tell you what it needs; the rest is your own affair.")
	_button(_row(box), "Carry on", func(): ui.look_at("card", false)).name = "CarryOn"


# A job delivered: said on its own card, so it is not lost among the day's news.
static func job_done(ui, box: Node) -> void:
	if ui.done.has("duel"):
		var won: bool = ui.done.duel == "destroyed"
		_picture(box, "events/duel-" + ui.done.duel, 320)
		_text(box, "THE HUNTER IS DESTROYED" if won else "WE ARE HIT", true)
		_text(box, "Space closed on it, and nothing came out." if won else "The collapse caught the ship and threw it clear. There will be repairs to pay for.")
		_button(_row(box), "Carry on", func(): ui.look_at("done", {})).name = "CarryOn"
		return
	var entry: Dictionary = ui.data.jobs[ui.done.job]
	var own := "things/job-" + String(ui.done.job)
	_picture(box, own if ResourceLoader.exists("res://art/pic/%s.webp" % own) else "things/courier", 260)
	_text(box, "JOB COMPLETE", true)
	_text(box, "%s from %s to %s: delivered." % [String(entry.type).capitalize(), Words.port(ui.data, entry.from_port), Words.port(ui.data, entry.to_port)])
	_text(box, "Paid %d cr%s." % [ui.done.amount, ", after %d days late" % ui.done.late if ui.done.late > 0 else ""])
	_button(_row(box), "Carry on", func(): ui.look_at("done", {})).name = "CarryOn"


static func departing(ui, box: Node) -> void:
	var game = ui.game
	var to: String = game.voyage.to
	_text(box, "Bound for %s. Arriving %s." % [Words.port(ui.data, to), Words.watch(game.voyage.arrive)], true)
	var view := VoyageView.new()
	view.name = "Picture"
	view.kind = VoyageView.pick(ui.data, game.game_seed, ui.leaving, to)
	view.clip_contents = true
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(view)
	if view.kind == "sun":
		_text(box, "This way passes close to a sun.")
	_text(box, ui.message)
	_button(_row(box), "Go on", func(): ui.look_at("leaving", "")).name = "GoOn"


static func _case_told(ui, box: Node, end: Dictionary, title: String) -> void:
	var data = ui.data
	if data.chord.endings.has(end.outcome):
		_text(box, data.chord.endings[end.outcome].title, true)
		_text(box, data.chord.endings[end.outcome].text)
		_text(box, "Day %d. %d cr in hand, %d cr owed." % [end.day, end.cash, end.owed])
		return
	if data.peril.endings.has(end.outcome):
		_text(box, data.peril.endings[end.outcome].title, true)
		_text(box, data.peril.endings[end.outcome].text)
		_text(box, "Day %d. %d cr in hand, %d cr owed." % [end.day, end.cash, end.owed])
		return
	var who: String = data.crew[end.spy].name
	if end.outcome in ["impounded", "killed", "fell"]:
		_text(box, "YOUR JOURNEY IS OVER", true)
		_text(box, {"impounded": "Quillon Bank was not paid. They've taken the ship, and the crew have been put off it with nothing but the clothes they're wearing.",
			"fell": "You went down in a fight you couldn't win, and you didn't get up. The ship is still at its dock, without a Captain.",
			"killed": "You owed money to the wrong people for too long, and they found you. The ship is still at its dock, without a Captain."}[end.outcome])
		_text(box, "Day %d. %d cr in hand, %d cr owed." % [end.day, end.cash, end.owed])
		return
	_text(box, title, true)
	_text(box, {"exposed": "You set it out from three directions. %s does not deny it, and is put off the ship." % who,
		"removed": "%s denies it to the last. You put them off the ship all the same, and you were right." % who,
		"arrested": "%s slipped off the ship before you could name them, and reported it. It is taken, and you and your crew are arrested." % who}[end.outcome])
	_text(box, end.reason)
	if not end.wrong.is_empty():
		_text(box, "Wrongly accused on the way: %s." % ", ".join(end.wrong.map(func(p): return data.crew[p].name)))
	for post in end.hired.keys().filter(func(k): return end.hired[k] != ""):
		_text(box, "New %s: %s." % [data.crew[post].role, Words.candidate(data, post, end.hired[post]).name])
	_text(box, "Day %d. %d cr in hand, %d cr owed, morale %d of 5." % [end.day, end.cash, end.owed, end.morale])


# The plots, one tab each. A plot's tab appears when its thread of jobs begins: only the spy so far.
static func _mess(ui, page: Node) -> void:
	var plots := _row(page)
	_pick(ui, plots, "The spy", "plot_pick", "spy")
	if not ui.game.dossier.is_empty():
		_pick(ui, plots, "Command's file", "plot_pick", "file")
		if ui.plot_pick == "file":
			_file(ui, page)
			return
	var confined: String = "" if ui.game.held.is_empty() else ui.game.held.person
	var aboard: Array = ui.data.crew.keys().filter(func(post): return post != confined).map(func(post): return _holder(ui.game, post))
	_scene(page, "mess", aboard.filter(func(p): return p != ""))
	if not ui.game.chapter.is_empty():
		_text(page, "Closed on day %d." % ui.game.chapter.day, true)
	else:
		_checklist(ui, page)
	_board(ui, page)


# What can be done about the spy, ticked from the player's own notes and nothing else.
static func _checklist(ui, page: Node) -> void:
	var game = ui.game
	var crew: int = ui.data.crew.size()
	var seen := {}
	var asked := {}
	for note in game.notes:
		var key: String = note.type
		var whom: Variant = note.get("who", note.get("person", note.get("room", note.get("record", note.get("watch", 0)))))
		seen.get_or_add(key, {})[whom] = true
	for note in game.notes.filter(func(n): return n.type == "report"):
		asked[note.result.room] = true
	var count := func(type: String) -> int: return seen.get(type, {}).size()
	var looked: int = asked.keys().filter(func(r): return seen.get("inspect", {}).has(r)).size()
	var items: Array = [
		["Get to know the crew: %d of %d" % [count.call("ask_home"), crew], count.call("ask_home") >= crew, "Crew"],
		["Ask what gives each of them away: %d of %d described" % [count.call("ask_about"), crew], count.call("ask_about") >= crew, "Crew"],
		["Inspect where things happened: %d of %d rooms" % [looked, asked.size()], not asked.is_empty() and looked == asked.size(), "Ship"],
		["Read door logs and records", count.call("read_door") > 0 and count.call("read_record") > 0, "Ship"],
		["Check the records for tampering", count.call("read_integrity") > 0, "Ship"],
		["Ask where they were", count.call("ask_where") > 0, "Crew"],
		["Ask who they saw, and who passed", count.call("ask_saw") > 0, "Crew"],
		["Search lockers: %d of %d" % [count.call("search"), crew], count.call("search") >= crew, "Crew"],
		["Put what you have found to someone", count.call("confront") > 0, "Crew"],
	]
	_text(page, "What you can do", true)
	for item in items:
		var row := HBoxContainer.new()
		page.add_child(row)
		_button(row, "Go", ui.look_at.bind("tab", item[2]))
		var label := Label.new()
		label.text = ("[done]  " if item[1] else "[    ]  ") + item[0]
		row.add_child(label)


# Who goes across with the Captain, should it come to blades.
static func _party_chips(ui, page: Node) -> void:
	var game = ui.game
	if not Bar.mustering(game):
		return
	_text(page, "Who goes across with you? Their crew may make a stand.%s" % ("" if Bar.limit(game) >= 4 else " It is a small ship: the lock takes only %d with you." % Bar.limit(game)))
	var mates := _row(page)
	for who in Bar.companions(game):
		var style: Dictionary = ui.data.fight.styles[(ui.data.fight.crew[who] if ui.data.fight.crew.has(who) else Losses.merc(ui.data, who)).style]
		_chip(ui, mates, "%s (%s %s)%s" % [Words.holder(game, who), ui.data.fight.skill.names[Fight.rank_of(game, who)], style.name, ": coming" if who in Bar.party(game) else ""], {"type": "bring", "who": who})


# Aboard a Snared ship. Each choice says what it costs before it is made.
static func _boarding(ui, page: Node) -> void:
	var scene: Dictionary = Jobs.scene(ui.game)
	_text(page, "BOARDING: %s." % ui.data.jobs[ui.game.job.id].boarding.target, true)
	_text(page, scene.situation)
	_party_chips(ui, page)
	for i in scene.options.size():
		var option: Dictionary = scene.options[i]
		var facts: Array = []
		if option.has("roll_needed"):
			facts.append("needs %d or better on a die%s; if not, it takes a day" % [option.roll_needed, " (yours: -1)" if ui.game.morale <= 2 else ""])
		if option.has("watches"):
			facts.append("takes a day, and the hunters notice")
		if option.get("abort", false):
			facts.append("the job is lost")
		if option.get("loot", false):
			facts.append("room in the hold for %d" % maxi(0, Market.space(ui.game)))
		if option.get("victim", false):
			facts.append("they will remember it")
		if option.get("morale", 0) < 0:
			facts.append("the crew will not like it")
		if option.get("morale", 0) > 0:
			facts.append("the crew will approve")
		if option.get("pursuit", false):
			facts.append("the hunters notice sooner")
		_chip(ui, _row(page), option.text, {"type": "decide", "option": i})
		if not facts.is_empty():      # on its own line, which can wrap: a long button widens the whole screen
			_text(page, "      " + "; ".join(facts) + ".")


# The elimination deck (core/deck.gd): odds as a band, and the moves that change them.
static func _cards(ui, page: Node) -> void:
	var game = ui.game
	var d: Dictionary = Deck.state(game)
	var kind: Dictionary = ui.data.storylets.decks.kinds[ui.data.jobs[game.job.id].type]
	if game.deciding.late > 0:
		_text(page, "You are %d days late: any pay is cut by %d%%." % [game.deciding.late, mini(100, game.deciding.late * ui.data.rules.late_percent_per_day)])
	_text(page, "%s. %d cards lie face down; the chance of a good outcome is %s." % [kind.title, d.good + d.bad, Deck.band(game)], true).name = "DeckBand"
	_text(page, "Cards are struck until only good ones or only bad ones are left. Pay if it goes well: %d cr; if it goes badly you pay %d cr and are not paid." % [Jobs.scaled(ui.data.jobs[game.job.id].pay, game.job.scale), ui.data.jobs[game.job.id].deck.fail_cost])
	for move in Deck.moves(game):
		_chip(ui, _row(page), Words.action(game, move), move)


static func _choice(ui, page: Node) -> void:
	var game = ui.game
	if game.deciding.has("step"):
		_boarding(ui, page)
		return
	var decision: Dictionary = Jobs.scene(game)
	_text(page, decision.situation, true)
	if game.deciding.has("deck"):
		_cards(ui, page)
		return
	if game.deciding.late > 0:
		_text(page, "You are %d days late: any pay is cut by %d%%." % [game.deciding.late, mini(100, game.deciding.late * ui.data.rules.late_percent_per_day)])
	for i in decision.options.size():
		var option: Dictionary = decision.options[i]
		if Storylets.missed(game, option):        # the post stands empty: a hint, not a choice
			_text(page, "(%s would know.)" % ui.data.crew[option.crew].name.get_slice(" ", 1))
			continue
		if not Storylets.usable(game, option):
			continue
		var keep: int = maxi(0, 100 - game.deciding.late * ui.data.rules.late_percent_per_day)
		var pay: int = Jobs.scaled(option.pay, game.job.scale) * keep / 100
		var facts: Array = ["pays %d cr" % pay if pay > 0 else "no pay"]
		if option.up_front_cost > 0:
			facts.append("costs %d cr now" % option.up_front_cost)
		if option.extra_days > 0:
			facts.append("%d more days" % option.extra_days)
		if option.morale < 0:
			facts.append("the crew will not like it")
		if option.roll_needed > 0:
			var bonus: int = ui.data.rules.risk_bonus if game.day() <= game.nerve_until else 0
			var low: int = 1 if game.morale <= 2 else 0
			facts.append("needs %d or better on a die (yours: %+d)" % [option.roll_needed, bonus - low])
			var fail: Array = []
			if option.fail_cost > 0:
				fail.append("fined %d cr" % option.fail_cost)
			fail.append("still paid" if option.paid_on_fail else "not paid")
			if not option.standing_fail.is_empty():
				fail.append(_mind(option.standing_fail))
			facts.append("on a fail: " + ", ".join(fail))
		if not option.standing_pass.is_empty():
			facts.append(_mind(option.standing_pass))
		_text(page, "%s\n%s." % [Words.option_text(game, option), "; ".join(facts)])
		_chip(ui, _row(page), "Choose this", {"type": "decide", "option": i})


static func _map(ui, page: Node) -> void:
	var game = ui.game
	if ui.map_lanes and game.lanes_open():
		var chart := LaneView.new()
		chart.name = "Lanes"
		chart.data = ui.data
		chart.game = game
		chart.picked.connect(ui.show_system)
		_text(page, "The lanes. Click a system to see its map.", true)
		page.add_child(chart)
		_button(_row(page), "Back to the system map", ui.look_at.bind("map_lanes", false)).name = "SystemMap"
	else:
		var view := MapView.new()
		view.name = "Map"
		view.data = ui.data
		view.game = game
		view.shown = ui.map_system
		view.at = "" if adrift(game) else game.port
		view.chosen = ui.port_pick
		view.picked.connect(func(p): ui.look_at("port_pick", p))
		var system: Dictionary = ui.data.systems[view.system()]
		_text(page, "%s (%s), held by %s" % [system.name, system.meaning, system.sovereign], true)
		page.add_child(view)
		var turn := _row(page)
		if game.lanes_open():
			_button(turn, "Zoom out: all lanes", ui.look_at.bind("map_lanes", true)).name = "ZoomOut"
		if view.system() != view.own_system():
			_button(turn, "Where the ship is", ui.show_system.bind(view.own_system())).name = "Home"
	_course(ui, page)
	_text(page, "White: your ship. Orange: where the job in hand goes. Green: bar work. Red: where a debt can be paid. A yellow sun marks a way that passes close to one.")
	if not game.job.is_empty():
		_text(page, "%s. %s" % [Words.job_name(game, game.job.id), due_text(game)])
	for who in game.debts:
		var where: String = "anywhere" if who == "bank" else "at " + Words.places(ui.data, ui.data.rules.repay_at[who])
		_text(page, "%s: %d cr by day %d, paid %s." % [Words.shark(who), game.debts[who].owed, game.debts[who].due, where])


static func _course(ui, page: Node) -> void:
	_selected(ui, page)
	if ui.port_pick != "" and ui.port_pick != ui.game.port and ui.game.deciding.is_empty():
		_jobs_to(ui, page, ui.port_pick)        # below the orders to set out, so the buttons keep their place
	_destinations(ui, page)


static func _destinations(ui, page: Node) -> void:
	var game = ui.game
	var row := _row(page)
	for place in ui.data.ports:
		if game.can_sail(game.port, place):
			_pick(ui, row, Words.port(ui.data, place), "port_pick", place)
	if game.lanes_open():
		for id in game.states:
			if game.states[id].id != "":
				_text(page, "News: " + ui.data.states[game.states[id].id].headline % ui.data.systems[id].name)
		_text(page, "Farther away, over the lanes:")
		var systems := _row(page)
		for id in ui.data.systems:
			if id != ui.data.system_of(game.port):
				_pick(ui, systems, ui.data.systems[id].name, "route_system", id)
		if ui.route_system != "" and ui.data.systems.has(ui.route_system):
			_picture(page, "systems/" + ui.route_system, 180)
			_text(page, "%s: %s." % [ui.data.systems[ui.route_system].name, ui.data.systems[ui.route_system].sovereign])
			var places := _row(page)
			for place in ui.data.systems[ui.route_system].ports:
				_pick(ui, places, Words.port(ui.data, place), "port_pick", place)


# The places that work already in hand goes to: the jobs held, the story's tasks, and Command's brief on a leader.
static func direction_targets(game, data) -> Array:
	var out: Array = []
	for job in Jobs.held(game):
		out.append({"port": data.jobs[job.id].to_port, "label": "a job in hand"})
	for item in plot_items(game, data):
		if item.port != "":
			out.append({"port": item.port, "label": "a task in hand (%s)" % item.title})
	var leader: Dictionary = Dossier.leader(game)
	if not leader.is_empty():
		out.append({"port": leader.port, "label": "Command's brief"})
	return out


# The jobs on offer here that go to the place picked, to take from the Map; with a job in hand, the reason one cannot be.
static func _jobs_to(ui, page: Node, to: String) -> void:
	var game = ui.game
	if game.at != "" or not game.voyage.is_empty():
		return
	var here: Array = Jobs.candidates(game).filter(func(o): return o.to_port == to)
	if here.is_empty():
		return
	_text(page, "Jobs on offer here that go to %s" % Words.port(ui.data, to), true)
	for offer in here:
		var why: String = Jobs.refusal(game, offer)
		_text(page, "%s: %d days allowed, %d cr." % [Words.job_name(game, offer.id), offer.days_allowed, offer.pay]).name = "MapJob_" + offer.id
		var toward: String = JobHints.direction(game, offer.to_port, direction_targets(game, ui.data))
		if toward != "":
			_text(page, toward, true)
		if why == "":
			_chip(ui, _row(page), "Take it", {"type": "accept", "job": offer.id}).name = "MapTake_" + offer.id
		else:
			_text(page, "Not now: %s." % why)


# What it takes to reach the place picked, and the orders to set out.
static func _selected(ui, page: Node) -> void:
	var game = ui.game
	if _busy(ui, page):
		return
	var to: String = ui.port_pick
	if to == "" or to == game.port:
		_text(page, "Pick a destination.")
		return
	_text(page, "Reactant costs %d cr a day here; the tanks are topped up when the ship sets out." % Money.fuel(game, game.port))
	if not game.can_sail(game.port, to):
		var path: Array = Routes.plan(game, to)
		if path.is_empty():
			_text(page, "There is no way to %s from here." % Words.port(ui.data, to))
			return
		var sum: Dictionary = Routes.summary(game, path)
		_text(page, "Route to %s: %s. %d days, about %d cr in wages, reactant and docking." % [Words.port(ui.data, to), " then ".join(path.map(func(p): return Words.port(ui.data, p))), sum.days, sum.cost])
		var yards: Array = path.slice(0, path.size() - 1).filter(func(p): return ui.data.rules.repair_port == p)
		if not yards.is_empty():
			_text(page, "The way passes %s, which has the shipyard. If anything is broken the route will wait there for you." % Words.port(ui.data, yards[0]))
		_button(_row(page), "Follow the route to %s" % Words.port(ui.data, to), ui.follow.bind(path)).name = "FollowRoute"
		if path.any(func(p): return World.cordon(game, game.port, p)):
			_text(page, "Haldmark's warships hold the lanes in. The leg that crosses them is run silent on its own.")
		if Jobs.dark_reason(game, to) in ["taking", "choir", "smuggling", "contraband", "closed", "window"]:
			_text(page, "There is a reason to come in unseen at the end.")
			_button(_row(page), "Follow the route, and run silent on the last leg", ui.follow.bind(path, true)).name = "FollowRouteDark"
		return
	var days: int = Fuel.days(game, game.port, to)
	_text(page, "%s: %d days, %d cr (wages, reactant and docking)." % [Words.port(ui.data, to), days, _fare(game, to)])
	if Fuel.stop_days(game, game.port, to) > 0:
		_text(page, "The lane is longer than the tanks reach: it includes a day at a depot for reactant. An extended fuel tank, fitted at a yard, would take it straight through.")
	if Dive.near_sun(ui.data, game.port, to):
		_text(page, "This way passes close to a sun: under there, listening learns nothing.")
	if Jobs.intercepting(game, to):
		_text(page, "Halfway there the ship goes under to wait for the drone.")
	_chip(ui, _row(page), "Set course for %s" % Words.port(ui.data, to), {"type": "travel", "to": to})
	if Jobs.can_run_dark(game, to):
		var reason: String = Jobs.dark_reason(game, to)
		var told := {"closed": "%s's market is closed to you. A ship that runs silent can reach its black market.", "smuggling": "This job is not one to be seen arriving with. A ship that runs silent to %s is not inspected.",
			"contraband": "There are goods aboard that an inspector would seize. A ship that runs silent to %s is not inspected.",
			"taking": "Someone worth taking is kept at %s, behind guards. Nobody can be taken from a ship that docks in the light; run silent and come in unseen.",
			"window": "%s is one of the seven worlds. The hold can only be made by a ship that arrives unseen: run silent in.",
			"blockade": "Haldmark's warships hold the way to %s. Only a ship that runs silent gets through.",
			"choir": "The Choir takes relics at the lock of any place in Choir's Vigil. A ship that runs silent to %s keeps what it carries.",
			"": "There is nothing to hide at %s. Running silent there would upset the crew and draw hunters."}
		_text(page, (told[reason] % Words.port(ui.data, to)) + " The approach is a dive; being found on the way loses the chance.")
		_chip(ui, _row(page), Words.action(game, {"type": "travel", "to": to, "dark": true}), {"type": "travel", "to": to, "dark": true})


static func _fare(game, to: String) -> int:
	return Fuel.days(game, game.port, to) * Jobs._day_cost(game, game.port) + Money.mooring(game, to)


# The dock or market picture of the faction that holds the port; the plain one where there is none.
static func _place_picture(data, kind: String, port: String, game = null) -> String:
	if game != null and is_night(game) and ResourceLoader.exists("res://art/pic/places/%s-night.webp" % kind):
		return "places/%s-night" % kind
	if kind == "market" and Rng._fnv1a("palengke:" + port) % 3 == 0:      # a few markets are pop-up stalls on the dock
		return "places/market-palengke-%d" % (1 + Rng._fnv1a("pal:" + port) % 2)
	var own: String = "places/%s-%s" % [kind, data.ports.get(port, {}).get("faction", "")]
	return own if ResourceLoader.exists("res://art/pic/%s.webp" % own) else "places/" + kind


# The last watch of the day: low red light on the docks.
static func is_night(game) -> bool:
	return game.watch % 4 == 3


# A trader or traveller at the stalls who tells the Captain where the money is, from today's prices.
static func _traveller(ui, page: Node) -> void:
	var game = ui.game
	if not Bar.traveller(game):
		return
	var data = ui.data
	var loop: Dictionary = Bar.round_trip(game)
	if not loop.is_empty() and loop.legs.size() >= 3:
		var steps: Array = loop.legs.map(func(l): return "%s from %s to %s" % [Words.good(data, l.good).to_lower(), Words.port(data, l.from), Words.port(data, l.to)])
		_text(page, "A trader at the stalls leans over: \"There is a round here that pays. Take %s. About %d cr a crate over the whole round, in %d days, if prices hold.\"" % [", then ".join(steps), loop.per_crate, loop.days])
		return
	var tip: Dictionary = Bar.tip(game)
	if not tip.is_empty():
		_text(page, "A traveller at the stalls says: \"%s fetches more at %s than it costs here: %d against %d a crate, if prices hold.\"" % [Words.good(data, tip.good), Words.port(data, tip.to), tip.sell, tip.buy])
	elif not loop.is_empty():
		var leg: Dictionary = loop.legs[0]
		_text(page, "A trader at the stalls says there is a little to be made carrying %s to %s and back." % [Words.good(data, leg.good).to_lower(), Words.port(data, leg.to)])


# A line of local colour, one for the place and the day: vendors on the market page, guides on the dock.
static func _cry(ui, page: Node, key: String) -> void:
	var lines: Array = ui.data.flavour.get(key, [])
	if not lines.is_empty():
		_text(page, lines[Rng._fnv1a("%s:%s:%d" % [ui.game.port, key, ui.game.day()]) % lines.size()])


static func _market(ui, page: Node) -> void:
	var game = ui.game
	if _busy(ui, page):
		return
	_picture(page, _place_picture(ui.data, "market", game.port, game), 220)
	if not Market.is_open(game):
		_text(page, "No one here will trade with you.")
		return
	_cry(ui, page, "vendors")
	_traveller(ui, page)
	_text(page, "Free hold: %d crates." % Market.space(game), true)
	for good in ui.data.goods:
		var held: int = game.cargo.get(good, 0)
		var legal: String = "" if ui.data.goods[good].legal == "legal" else " (%s)" % ui.data.goods[good].legal
		var paid: String = ", paid %d" % (game.cargo_cost[good] / held) if held > 0 else ""
		var buying: int = Market.price(game, good, "buy")
		var selling: int = Market.price(game, good, "sell")
		var usual_buy: int = Market.average(ui.data, good, "buy", ui.data.system_of(ui.game.port))
		var usual_sell: int = Market.average(ui.data, good, "sell", ui.data.system_of(ui.game.port))
		var mark: String = "  —  cheap here" if buying * 100 <= usual_buy * 95 else ("  —  sells well here" if selling * 100 >= usual_sell * 105 else "")
		var best: Dictionary = Market.best_seen(game, good)
		var was: String = "" if best.is_empty() else "  —  was %d at %s" % [best.price, Words.port(ui.data, best.at)]
		_text(page, "%s%s: buy %d, sell %d (usual: %d and %d), aboard %d%s%s%s" % [Words.good(ui.data, good), legal,
			buying, selling, usual_buy, usual_sell, held, paid, mark, was])
		var row := _row(page)
		var buy: int = Market.can_buy(game, good)
		var sell: int = Market.can_sell(game, good)
		if buy > 0:
			_chip(ui, row, "Buy 1", {"type": "buy", "good": good, "crates": 1})
		if buy > 1:
			_chip(ui, row, "Buy %d" % buy, {"type": "buy", "good": good, "crates": buy})
		if sell > 0:
			_chip(ui, row, "Sell 1", {"type": "sell", "good": good, "crates": 1})
		if sell > 1:
			_chip(ui, row, "Sell %d" % sell, {"type": "sell", "good": good, "crates": sell})
	_samples(ui, page)


# The bar: a round at a time, and the jobs heard of here.
static func _bar(ui, page: Node) -> void:
	var game = ui.game
	var venue: Dictionary = Bar.venue_info(game)
	_text(page, venue.title % Words.port(ui.data, game.port), true)
	var look: String = ui.data.bar.styles.get(ui.data.ports[game.port].kind, "") if Bar.venue(game) == "bar" else Bar.venue(game)
	if look != "" and is_night(game) and Bar.venue(game) == "bar" and ResourceLoader.exists("res://art/pic/places/bar-night.webp"):
		look = "night"
	if look != "" and ResourceLoader.exists("res://art/pic/places/bar-%s.webp" % look):
		_picture(page, "places/bar-" + look, 220)
	_text(page, venue.intro)
	if Bar.can_drink(game):
		_text(page, venue.who % ui.data.bar.round_each)
		var mates := _row(page)
		for who in Bar.companions(game):
			var style: Dictionary = ui.data.fight.styles[(ui.data.fight.crew[who] if ui.data.fight.crew.has(who) else Losses.merc(ui.data, who)).style]
			_chip(ui, mates, "%s (%s %s)%s" % [Words.holder(game, who), ui.data.fight.skill.names[Fight.rank_of(game, who)], style.name, ": coming" if who in Bar.party(game) else ""], {"type": "bring", "who": who})
	if game.legal_actions().has({"type": "bar_round"}):
		_chip(ui, _row(page), Words.action(game, {"type": "bar_round"}), {"type": "bar_round"})
	else:
		_text(page, "Nobody has more to say this visit." if game.visit.get("rounds", 0) >= ui.data.bar.rounds_per_visit else "Not enough cash for a round.")
	for post in Losses.empty_posts(game):
		_text(page, "The post of %s is empty. Looking for a berth:" % ui.data.crew[post].role)
		var hands := _row(page)
		for c in Losses.looking(game, post):
			_chip(ui, hands, Words.action(game, {"type": "sign_on", "post": post, "candidate": c.id}), {"type": "sign_on", "post": post, "candidate": c.id}).tooltip_text = c.about
	var sell := Losses.for_hire(game)
	if sell != "":
		var offer: Dictionary = Losses.merc(ui.data, sell)
		_text(page, "A mercenary is looking for work: %s. %s Not the equal of your crew." % [offer.name, offer.about])
		if game.cash >= ui.data.bar.merc_fee:
			_chip(ui, _row(page), Words.action(game, {"type": "hire_merc", "who": sell}), {"type": "hire_merc", "who": sell})
	if game.legal_actions().has({"type": "treat"}):
		_text(page, "The crew would take well to a night out, on you.")
		_chip(ui, _row(page), "Shout the crew a night out (%d cr): lifts spirits and mends trust" % ui.data.rules.treat_cost, {"type": "treat"})
	for id in Bar.mendable(game):
		_text(page, "%s: %s. Someone here would mend it, for a price." % [ui.data.faults[id].name, "BROKEN" if game.faults[id].broken else "patched, and will fail again"])
		_chip(ui, _row(page), Words.action(game, {"type": "repair", "fault": id}), {"type": "repair", "fault": id})
	_warrants(ui, page)
	_traces(ui, page)
	var sites: Array = game.heard.filter(func(id): return id.begins_with("relic:")).map(func(id): return Words.port(ui.data, id.trim_prefix("relic:")))
	if not sites.is_empty():
		if game.career.get("id", "") == "relics" or game.known.keys().any(func(id): return Expedition.kind_of_item(ui.data, id) == "relic"):
			_text(page, "Relics are talked of at: %s." % ", ".join(sites))
		else:      # not this Captain's trade: one old story at a time
			_text(page, "Heard of: relics at %s." % sites[game.day() / Notices.TURN_DAYS % sites.size()])
	for id in game.heard:
		if not id.begins_with("relic:") and ui.data.jobs[id].from_port == game.port:
			_text(page, "Heard here: a job to %s, listed under Jobs." % Words.port(ui.data, ui.data.jobs[id].to_port))


# A ship to follow: the work on offer here, and the one in hand.
static func _traces(ui, page: Node) -> void:
	var game = ui.game
	var offer := Tracking.offered(game)
	if not offer.is_empty():
		_text(page, "Work: follow the %s, because %s. %d cr on telling your client here, within %d days." % [offer.ship, offer.why, Tracking.worth(game, offer.pay), ui.data.tracking.days], true)
		_chip(ui, _row(page), Words.action(game, {"type": "take_trace", "trace": offer.id}), {"type": "take_trace", "trace": offer.id})
	if game.trace.is_empty():
		return
	_trace_in_hand(ui, page)
	var row := _row(page)
	for a in game.legal_actions():
		if a.type in ["ask_ship", "shadow", "report_trace", "send_command"]:
			_chip(ui, row, Words.action(game, a), a)


# Warrants: the one on offer here, the one in hand, and whoever is waiting to be handed over.
static func _warrants(ui, page: Node) -> void:
	var game = ui.game
	for which in Bounty.KINDS:
		_offer(ui, page, Bounty.offered(game, which))
	if not game.warrant.is_empty():
		_warrant_in_hand(ui, page)
		if Bounty.can_ask(game):
			_chip(ui, _row(page), Words.action(game, {"type": "ask_around"}), {"type": "ask_around"})
		if Bounty.can_confront(game):
			_text(page, "Choose who goes with you above. They will have friends, and will make for a door if it goes badly.")
			_chip(ui, _row(page), Words.action(game, {"type": "seize"}), {"type": "seize"})
	if not game.prisoner.is_empty():
		_prisoner_in_hand(ui, page)
		if Bounty.can_deliver(game):
			_chip(ui, _row(page), Words.action(game, {"type": "deliver"}), {"type": "deliver"})


static func _offer(ui, page: Node, offer: Dictionary) -> void:
	var game = ui.game
	if offer.is_empty():
		return
	var pay: int = Bounty.offer_pay(game, offer)
	var days: int = offer.get("days", ui.data.bounty.days)
	var which: String = Bounty.kind(offer)
	if which == "snatch":
		_text(page, "Unlawful work: %s, who %s. %d cr to bring them here unharmed, within %d days. It will be seen." % [offer.name, offer.crime, pay, days], true)
	elif which == "mark":
		_text(page, "Unlawful work: a death. %s, who %s. %d cr when it is done and claimed here, within %d days." % [offer.name, offer.crime, pay, days], true)
	else:
		_text(page, "A warrant: %s, who %s. %d cr on delivery here, alive, within %d days." % [offer.name, offer.crime, pay, days], true)
	var choices := _row(page)
	if not Bounty.can_hold(game, offer):
		_text(page, "Only with a mercenary aboard." if which == "mark" else "Nobody will give you this one without a brig. A yard can fit one.")
	else:
		if which == "" and not Pods.has(game, "brig"):
			_text(page, "With no brig they would ride in the bunk room, and might slip away.")
		_chip(ui, choices, Words.action(game, {"type": "take_warrant", "warrant": offer.id}), {"type": "take_warrant", "warrant": offer.id})
	if offer.get("command", false):
		_text(page, "Command sent you out here. Serving this would be remembered; so would telling them.")
		_chip(ui, choices, Words.action(game, {"type": "report_warrant"}), {"type": "report_warrant"})


static func _warrant_in_hand(ui, page: Node) -> void:
	var game = ui.game
	var w := Bounty.entry(game, game.warrant.id)
	var seen: String = Words.port(ui.data, w.hides[game.warrant.seen_a])
	if game.warrant.seen_b != game.warrant.seen_a:
		seen += " or " + Words.port(ui.data, w.hides[game.warrant.seen_b])
	_text(page, "%s: %s. Last talked of at %s. They move on every %d days. Deliver to %s by day %d." % [{"": "Wanted", "snatch": "To be taken", "mark": "The mark"}[Bounty.kind(w)], w.name, seen, ui.data.bounty.move_days, Words.port(ui.data, w.from), game.warrant.day + w.get("days", ui.data.bounty.days)], true)


static func _prisoner_in_hand(ui, page: Node) -> void:
	var game = ui.game
	var w := Bounty.entry(game, game.prisoner.id)
	if Bounty.kind(w) != "mark":
		_picture(page, "events/kidnap-taking" if Bounty.kind(w) == "snatch" else "events/handover", 200)
	if Bounty.kind(w) == "mark":
		_text(page, "%s is dead. Claim %d cr at %s." % [w.name, Bounty.pay_for(game), Words.port(ui.data, w.from)], true)
	else:
		_text(page, "Aboard under guard: %s, to be handed over at %s for %d cr." % [w.name, Words.port(ui.data, w.from), Bounty.pay_for(game)], true)


static func _trace_in_hand(ui, page: Node) -> void:
	var game = ui.game
	var t := Tracking.entry(game, game.trace.id)
	if game.trace.heard == 0 and Tracking.rigged(game):
		_text(page, "Following the %s. The rig puts it at %s today; your client waits until day %d." % [t.ship, Words.port(ui.data, Tracking.place(game)), game.trace.day + ui.data.tracking.days], true)
	elif game.trace.heard == 0:
		var places := PackedStringArray()
		for p in (t.stops if game.trace.seen < 0 else [t.stops[game.trace.seen]]):
			places.append(Words.port(ui.data, p))
		_text(page, "Following the %s. Talked of at %s. It moves every %d days; your client waits until day %d." % [t.ship, " or ".join(places), ui.data.tracking.move_days, game.trace.day + ui.data.tracking.days], true)
	else:
		_text(page, "You have what the %s said. Your client at %s pays %d cr; Command would pay %d cr, from anywhere, and its owners would feel it." % [t.ship, Words.port(ui.data, t.from), Tracking.worth(game, t.pay), Tracking.worth(game, t.command)], true)


static func _on_map(ui, row: Node, port: String, words := "Show on map") -> void:
	var button := _button(row, words, ui.show_place.bind(port))
	button.name = "OnMap" + port


# Chapter 3's scenes, one at a time, with the answers to choose from.
static func _waking(ui, page: Node) -> void:
	var game = ui.game
	var now: Dictionary = Waking.stage(game)
	if now.is_empty():
		return
	_text(page, now.title, true)
	if now.id == "command":
		_liaison(ui, page, "face/brandt-cover", now.lines)
	else:
		for line in now.lines:
			_text(page, line)
	for id in now.get("voices", {}):
		var holder: String = _holder(game, id)
		if holder == id:
			_text(page, now.voices[id] % Words.holder(game, id))
		elif holder != "":       # a newcomer does not speak of what only the first crew saw
			_text(page, now.newcomers[id] % Words.candidate(ui.data, id, holder).name)
	var row := _row(page)
	for a in game.legal_actions():
		if a.type == "waking":
			_chip(ui, row, Words.action(game, a), a)


# Command's errand to the Choir: the offer, and a line while it is carried.
static func _courier(ui, page: Node) -> void:
	var game = ui.game
	if Choir.can_ask(game):
		_text(page, "A package for the Choir", true)
		_liaison(ui, page, "face/brandt-cover", ui.data.choir.ask)
		_chip(ui, _row(page), "Take Command's package to Cantor", {"type": "take_courier"})
	elif Choir.talking(game):
		var now: Dictionary = Choir.stage(game)
		_text(page, now.title, true)
		for line in now.lines:
			_text(page, line)
		var row := _row(page)
		for a in game.legal_actions():
			if a.type == "choir_say":
				_chip(ui, row, now.choices[a.choice], a)
	elif not Choir.courier(game).is_empty() and not Choir.courier(game).has("done"):
		_text(page, "Command's package is in the hold, for Cantor in Choir's Vigil. The Choir takes relics at the lock unless the ship comes in unseen.")


# Chapter 5: the cold place, and Hollow's lessons one at a time, each with its drawing and the answers to choose from or write.
static func _moons(ui, page: Node) -> void:
	var game = ui.game
	if Moons.can_visit(game):
		_text(page, "The cold place", true)
		_text(page, "Scree is a dead relay and a hull on the ice. Nothing answers a call. Something is listening.")
		_chip(ui, _row(page), "Listen at the cold place", {"type": "visit_moon"})
		return
	if Moons.met(game, "hollow"):
		_text(page, "The Moons", true)
		for id in game.data.moons.order:
			var state := "listening"
			if not id in game.moons.met:
				state = "waiting its turn" if id != Moons.active(game) else "%s, %d of %d" % [Moons.current(game, id).what, Moons.progress(game, id), Moons.current(game, id).need] if not Moons.complete(game, id) else "ready: take what it asked for to %s" % Words.port(game.data, game.data.moons.moons[id].place)
			_text(page, "%s (%s): %s" % [game.data.moons.moons[id].name, game.data.moons.moons[id].domain.to_lower(), state])
		var on: String = Moons.active(game)
		if on != "" and not Moons.complete(game, on):
			_picture(page, "events/trial-" + on, 200)
			_text(page, Moons.current(game, on).ask)
		var ready: String = Moons.ready_here(game)
		if ready != "":
			_picture(page, "mood/moon-" + ready, 220)
			_chip(ui, _row(page), Words.action(game, {"type": "moon_hand", "moon": ready}), {"type": "moon_hand", "moon": ready})
		for id in game.moons.met:
			if game.data.chord.gifts.has(id):
				var gift: String = game.data.chord.gifts[id]
				var args := {"ledger": [Gifts.recalls(game), game.data.chord.recall_days], "hearth": [game.data.chord.heat_more], "warden": [game.data.chord.search_more], "hollow": [game.data.chord.skill_less]}
				_text(page, gift % args[id] if args.has(id) else gift)
		if Gifts.can_recall(game):
			_chip(ui, _row(page), Words.action(game, {"type": "recall"}), {"type": "recall"})
	if Chord.begun(game):
		_text(page, "The seven worlds" if not Chord.freed(game) else "The seven worlds: the wave has gone", true)
		if not Chord.freed(game):
			_text(page, "Attention %d of %d. Released %d of 7. A release is a silent hold under a hunter: come in unseen, then hold still." % [Chord.attention(game), game.data.chord.limit, Chord.released(game).size()])
		else:
			_text(page, "Nothing is watching the ship now: Attention is spent. %s" % ("The war is over." if game.moons.has("peace") else "The war is running down."))
		for p in game.data.chord.order:
			_text(page, "%s, %s: %s %s" % [Words.port(game.data, p), game.data.systems[game.data.system_of(p)].name, "released." if p in Chord.released(game) else "to do.", game.data.chord.worlds[p]])
		if Chord.here(game) != "":
			if ResourceLoader.exists("res://art/pic/events/release-%s.webp" % Chord.here(game)):
				_picture(page, "events/release-" + Chord.here(game), 220)
			if Chord.can_choose(game):
				_text(page, game.data.chord.last.title, true)
				for line in game.data.chord.last.lines:
					_text(page, line)
				for i in game.data.chord.last.choices.size():
					_chip(ui, _row(page), game.data.chord.last.choices[i].label, {"type": "last_word", "choice": i})
			elif game.visit.get("black", 0) == 1:
				_text(page, game.data.chord.cost_text % game.data.chord.cost)
				if Chord.can_release(game):
					_chip(ui, _row(page), Words.action(game, {"type": "release"}), {"type": "release"})
			else:
				_text(page, "The ship came in plainly. A hold can only be made by a ship that arrived unseen: leave, and come back running silent.")
	if not (Moons.talking(game) and Moons.docked_at(game)):
		return
	var now: Dictionary = Moons.stage(game)
	_text(page, "Hollow: %s" % now.title, true)
	_picture(page, "mood/moon-hollow", 200)
	if now.diagram != "none":
		var view := PhysicsView.new()
		view.name = "Drawing"
		view.mode = now.diagram
		page.add_child(view)
	var lines: Array = now.lines.duplicate()
	if ui.moon_line.get(now.id, "") != "":
		lines[0] = ui.moon_line[now.id]
	for line in lines:
		_text(page, line)
	if game.moons.talk.misses > 0:
		_text(page, now.back)
	_text(page, now.ask, true)
	var row := _row(page)
	for a in game.legal_actions():
		if a.type == "moon_pick":
			_chip(ui, row, now.choices[a.choice], a)
	var line := LineEdit.new()
	line.name = "AnswerHollow"
	line.placeholder_text = "Or answer in your own words"
	line.max_length = 200
	line.custom_minimum_size.x = 420
	line.text_submitted.connect(func(t: String): ui.moon_type(t))
	page.add_child(line)
	if Moons.can_chime(game):
		_text(page, "Hollow waits. Others are listening, and one of them may speak.")
		_chip(ui, _row(page), "Let the others speak", {"type": "moon_chime"})


# Chapter 4: what Brandt has asked, what is still wanting, and the things that can be done about it now.
static func _passenger(ui, page: Node) -> void:
	var game = ui.game
	if game.passenger.is_empty() or Passenger.done(game):
		return
	_text(page, "One of them, alive", true)
	if not game.passenger.has("id"):
		_liaison(ui, page, "face/brandt-cover", ui.data.passenger.brief.lines)
		_picture(page, "events/parasite-corridor", 200)
		var wants := PackedStringArray()
		if game.extra_bay == 0:
			wants.append("a second bay (Kilnholm yard, %d cr)" % ui.data.passenger.bay.cost)
		for pod in ["brig", "lab"]:
			if not pod in game.pods:
				wants.append("the %s" % ui.data.pods[pod].name.to_lower())
		if not wants.is_empty():
			_text(page, "Still wanted: %s." % ", ".join(wants))
		var held: PackedStringArray = []
		for id in ui.data.dossier.leaders:
			if Dossier.holds(game, id):
				held.append("%s at %s" % [ui.data.dossier.leaders[id].name, Words.port(ui.data, ui.data.dossier.leaders[id].port)])
		_text(page, "Files that hold: %s." % ", ".join(held))
		if not game.prisoner.is_empty():
			_text(page, "The person already aboard must be handed in first.")
	elif not game.passenger.has("assayed"):
		_picture(page, "events/parasite-dish", 200)
		_text(page, "%s is in the brig. The surgeon needs the laboratory, and a day docked anywhere." % ui.data.dossier.leaders[game.passenger.id].name)
	else:
		_text(page, "The hour is running. Decide what becomes of %s." % ui.data.dossier.leaders[game.passenger.id].name)
	var row := _row(page)
	for a in game.legal_actions():
		if a.type in ["take_host", "assay", "host_fate"]:
			_chip(ui, row, Words.action(game, a), a)


# The liaison's brief: to be taken where it is brought, and followed where its leader is.
static func _brief(ui, page: Node) -> void:
	var game = ui.game
	var id: String = Dossier.here(game)
	if not Dossier.offered(game) and id == "":
		_report(ui, page)
		return
	_text(page, "Command's brief" if Dossier.offered(game) else "Watching %s" % ui.data.dossier.leaders[id].name, true)
	if Dossier.offered(game):
		_liaison(ui, page, "face/brandt-cover", ui.data.dossier.brief.lines)
	var row := _row(page)
	for a in game.legal_actions():
		if a.type in ["take_brief", "watch_leader"]:
			_chip(ui, row, Words.action(game, a), a)
	_report(ui, page)


# Brandt can be sent for wherever the ship is docked, once there is something to tell.
static func _report(ui, page: Node) -> void:
	var game = ui.game
	if Dossier.untold(game).is_empty():
		return
	_text(page, "Word for Brandt", true)
	_liaison(ui, page, "face/brandt-cover", ["\"What have you brought me?\""])
	var row := _row(page)
	for a in game.legal_actions():
		if a.type == "tell_brandt":
			_chip(ui, row, Words.action(game, a), a)


# What has been asked for and seen, leader by leader, so that it can be read again.
static func _file(ui, page: Node) -> void:
	var game = ui.game
	if game.dossier.is_empty():
		return
	_text(page, "Command's brief and the file", true)
	_picture(page, "events/file-wall", 200)
	if Dossier.closed(game):
		_text(page, "Chapter closed on day %d: Cold Conduct." % game.dossier.closed)
	var who: Dictionary = Dossier.leader(game)
	if not who.is_empty():
		_text(page, "Watch %s at %s. Brandt wants one thing you can swear to." % [who.name, Words.port(ui.data, who.port)])
		_on_map(ui, _row(page), who.port, "Show on map")
	else:
		if not Dossier.closed(game):
			_text(page, "The chapter closes when the file holds on all four leaders. Still to hold: %s." % ", ".join(Dossier.remaining(game).map(func(id): return ui.data.dossier.leaders[id].name)))
			_text(page, "Brandt wants two kinds of proof on a leader. Talk in bars, messages you take down, people who take your cargo, prisoners, relics, collecting and whoever you follow may all add to it. Tell Brandt from the Dock page.")
	for id in ui.data.dossier.leaders:
		var leader: Dictionary = ui.data.dossier.leaders[id]
		var seen: Array = game.dossier.seen.filter(func(f): return f.leader == id)
		var open: bool = who.is_empty() and Dossier.open(game, id)
		if seen.is_empty() and not open:
			continue
		_text(page, "%s, %s%s" % [leader.name, Words.port(ui.data, leader.port), ": the file holds" if Dossier.holds(game, id) else ""], true)
		for f in seen:
			_text(page, "Day %d. %s: %s" % [f.day, ui.data.dossier.ways.get(f.way, ui.data.dossier.passive.get(f.way, {})).source, ui.data.dossier.facts[id][f.way]])
		if open:
			_text(page, "Not yet watched in person.")
			_on_map(ui, _row(page), leader.port, "Show on map")


# Command's and the Moons' work once taken on, with where it is to be done, so that it is not forgotten.
# The work of the story in hand, each with the place it is to be done (or "").
static func plot_items(game, data) -> Array:
	var items: Array = []
	if not Choir.courier(game).is_empty() and not Choir.courier(game).has("done"):
		items.append({"title": "Command's package for Cantor", "text": "Carry it to Cantor, in Choir's Vigil. Relics are taken at the lock unless the ship runs silent in. Plainly, you meet the Choir; unseen, the package is delivered quietly. Pay %d cr and a name Command wants." % data.choir.pay, "port": data.choir.place})
	if game.passenger.has("asked") and not Passenger.done(game):
		if game.passenger.has("id"):
			items.append({"title": "A host aboard", "text": "%s is in the brig. Have them assayed at a dock (a day), then decide what becomes of them." % data.dossier.leaders[game.passenger.id].name, "port": ""})
		else:
			var wants := PackedStringArray()
			if game.extra_bay == 0:
				wants.append("a second bay (Kilnholm yard, %d cr)" % data.passenger.bay.cost)
			for pod in ["brig", "lab"]:
				if not pod in game.pods:
					wants.append("the %s fitted at a yard" % data.pods[pod].name.to_lower())
			var held: Array = data.dossier.leaders.keys().filter(func(id): return Dossier.holds(game, id))
			var text := "Brandt wants one leader alive, whose file holds. "
			if not wants.is_empty():
				text += "Still wanted: " + ", ".join(wants) + ". "
			if held.is_empty():
				text += "No file holds yet."
			else:
				text += "Run silent into %s and fight through the guard." % Words.port(data, data.dossier.leaders[held[0]].port)
			items.append({"title": "One of them, alive", "text": text, "port": data.dossier.leaders[held[0]].port if not held.is_empty() else ""})
	if Choir.courier(game).has("done"):
		items.append({"title": "What the Choir told you", "text": "%s They sing it every night: \"%s\" The one at Scree has waited longer than they have sung." % [data.choir.told[0], data.choir.phrase], "port": ""})
	if Moons.begun(game) and not Moons.met(game, "hollow"):
		items.append({"title": "The cold place", "text": "Hollow, at Scree in Ashfall, will talk to a ship that listens. Go there and listen.", "port": data.moons.moons.hollow.place})
	var on: String = Moons.active(game)
	if on != "":
		var m: Dictionary = data.moons.moons[on]
		if Moons.complete(game, on):
			items.append({"title": "%s is waiting" % m.name, "text": "You have what it asked for. Take it to %s." % Words.port(data, m.place), "port": m.place})
		else:
			var now: Dictionary = Moons.current(game, on)
			items.append({"title": "%s's trial" % m.name, "text": "%s: %d of %d %s. %s" % [m.name, Moons.progress(game, on), now.need, now.what, now.ask], "port": ""})
	return items


static func _plot(ui, page: Node) -> void:
	var data = ui.data
	var items: Array = plot_items(ui.game, data)
	if items.is_empty():
		return
	_text(page, "Command's and the Moons' work in hand", true)
	for item in items:
		_text(page, item.title, true)
		_text(page, item.text)
		if item.port != "":
			_on_map(ui, _row(page), item.port, "Show %s on map" % Words.port(data, item.port))


# Work taken on in a bar, so it is not lost from sight. It is followed up in the bars.
static func _bar_work(ui, page: Node) -> void:
	var game = ui.game
	if game.warrant.is_empty() and game.prisoner.is_empty() and game.trace.is_empty():
		return
	_text(page, "Work from the bars", true)
	if not game.warrant.is_empty():
		_warrant_in_hand(ui, page)
	if not game.prisoner.is_empty():
		_prisoner_in_hand(ui, page)
	if not game.trace.is_empty():
		_trace_in_hand(ui, page)
	var places := _row(page)
	for m in MapView.wanted(game).filter(func(m): return m.colour == MapView.WORK):
		_on_map(ui, places, m.port, "Show %s on map" % Words.port(ui.data, m.port))


# The blade fight: the map, what each of yours can do, and the rule of who beats whom.
static func _fight(ui, page: Node) -> void:
	var game = ui.game
	if game.fight.is_empty():
		return
	var units: Array = game.fight.units
	if ui.fight_pick < 0 or ui.fight_pick >= units.size() or units[ui.fight_pick].side != "us" or not Fight.up(units[ui.fight_pick]):
		ui.fight_pick = 0
	_text(page, "A fight in %s, turn %d. Click one of yours (blue), then a lit square. Nothing moves until you carry out the orders." % [ui.data.fight.maps[game.fight.map].name, game.fight.turn], true)
	var across := HBoxContainer.new()
	page.add_child(across)
	var view := FightView.new()
	view.name = "Fight"
	view.setup(ui)
	across.add_child(view)
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	across.add_child(side)
	_chip(ui, side, Words.action(game, {"type": "fight_go"}), {"type": "fight_go"}).name = "FightGo"
	for i in units.size():
		if Fight.can_leave(game, i):
			_chip(ui, side, Words.action(game, {"type": "fight_leave", "who": i}), {"type": "fight_leave", "who": i})
	for u in units:
		if u.side == "us":
			_text(side, "%s: %s %s, %d of %d%s" % [(Words.crew(ui.data, u.id) if u.id == "captain" else Words.holder(game, u.id)).capitalize(), ui.data.fight.skill.names[u.get("rank", 0)], ui.data.fight.styles[u.style].name, u.hp, u.max, ", gone" if u.gone else ""])
	_text(side, "Guard beats Runner, Runner beats Pole, Pole beats Guard. Raised places strike harder. A Guard who holds still is harder to hurt. Green lights mark the doors. G, R and P beside a face give the style.")


# Expeditions (docs/plan-g19-botanicals.md): explore a site, pick finds without knowing their worth, test them, sell them to places that cannot find them.
static func _samples(ui, page: Node) -> void:
	var game = ui.game
	var kind: String = Expedition.kind_of(game)
	if game.finds.is_empty() and game.expedition.is_empty() and kind == "" and not Expedition.buys_here(game):
		return
	_text(page, "Finds", true)
	if not game.expedition.is_empty():
		_text(page, "The landing party is out. %d more may be taken, and each takes a crate of the hold. Nobody can say what they are worth until they are tested or sold." % game.expedition.left)
	else:
		var held: PackedStringArray = []
		for id in game.finds:
			held.append("%d %s%s" % [game.finds[id].raw + game.finds[id].tested, Expedition.item(ui.data, id).name.to_lower(), " (%s)" % game.known[id] if game.known.has(id) else ""])
		_text(page, "Aboard: %s." % (", ".join(held) if not held.is_empty() else "nothing"))
		var plants := _row(page)
		for id in game.finds:
			if ResourceLoader.exists("res://art/pic/things/plant-%s.webp" % id):
				_picture(plants, "things/plant-" + id, 90, 160)
		if kind != "":
			var why: String = Expedition.why_not_survey(game)
			_text(page, ui.data.expeditions.kinds[kind].get("wild_ground" if Expedition.wild_now(ui.game, ui.data.expeditions.kinds[kind], ui.game.port) else "ground") if why == "" else "Exploring: %s." % why)
			if Expedition.picked_over(game, ui.data.expeditions.kinds[kind]):
				_text(page, "The rare growth here has been taken lately; there will be no more for a while.")
		if not game.finds.is_empty() and not Expedition.buys_here(game):
			var shown: PackedStringArray = []
			for id in game.finds:
				if Expedition.kind_of_item(ui.data, id) == "botanical":
					for place in Expedition.buyers_of(game, id).slice(0, 3):
						var name: String = "%s (%s)" % [Words.port(ui.data, place), ui.data.systems[ui.data.system_of(place)].name]
						if not name in shown:
							shown.append(name)
			var cheap: bool = game.finds.keys().any(func(id): return Expedition.scrap_here(game, id))
			_text(page, "Nobody here buys finds properly. %s%s" % ["A dock hand will take plants for a low price, or they can be thrown out to free the hold." if cheap else "They can be thrown out to free the hold.", " They sell for more at: %s." % ", ".join(shown) if not shown.is_empty() else ""])
		if Expedition.buys_here(game):
			_text(page, "This place buys finds, and pays more for tested ones; %d crates of each a visit." % ui.data.expeditions.buyer_cap)
			if ui.data.expeditions.kinds.values().any(func(k): return ui.data.ports[game.port].kind in k.get("premium", {}).get("places", [])):
				_text(page, "Gene-splicing, medical and technical firms buy here, and pay whatever it takes for the scarce plants.")
			if Expedition.certified(game):
				_text(page, "Your laboratory is certified: the firms' agents take tested fine and rare plants at any market.")
			elif game.pods.has("lab") and game.lab_deal.get("firm", 0) > 0:
				_text(page, "The firms are getting to know your laboratory (%d of %d dealings). A certified one may sell through their agents at any market." % [game.lab_deal.firm, ui.data.expeditions.kinds.botanical.premium.certify])
			var visits: int = game.lab_deal.visits.get(game.port, 0)
			if not game.pods.has("lab") and visits > 0 and visits < ui.data.expeditions.deal.visits:
				_text(page, "The buyer here remembers you (%d of %d selling visits). A regular may be offered a laboratory on payments." % [visits, ui.data.expeditions.deal.visits])
		if game.visit.get("wreck", 0) == 1 and not game.pods.has("lab"):
			_text(page, "A wrecked ship lies near the growing ground, its laboratory whole. It needs a free bay, and is lost track of if the ship leaves.")
		if Expedition.backing_offered(game):
			_text(page, "The consortium behind the buyers will lend %d cr against your samples: %d cr back, out of %d%% of each sale of plants, no date and nobody sent after you." % [ui.data.expeditions.backing.loan, ui.data.expeditions.backing.repay, ui.data.expeditions.backing.share])
		if game.lab_deal.get("loan", 0) > 0:
			_text(page, "Still owed to the plant consortium: %d cr, taken from sales of plants." % game.lab_deal.loan)
		if game.lab_deal.owed > 0:
			_text(page, "Still to pay on the laboratory: %d cr, taken from sales of finds." % game.lab_deal.owed)
	var row := _row(page)
	for a in game.legal_actions():
		if a.type in ["survey", "take", "finish", "test_finds", "sell_finds", "discard_finds", "lab_deal", "salvage_lab", "take_backing"]:
			_chip(ui, row, Words.action(game, a), a)


# Where the goods would be sold: chosen on the page, else where the ship is going, else the job's place, else here.
static func sale_place(ui) -> String:
	var game = ui.game
	if ui.sale_pick != "":
		return ui.sale_pick
	if not game.voyage.is_empty() and game.voyage.to != game.port:
		return game.voyage.to
	return ui.data.jobs[game.job.id].to_port if not game.job.is_empty() else game.port


static func _finances(ui, page: Node) -> void:
	var game = ui.game
	var data = ui.data
	var place: String = sale_place(ui)
	var picture: Dictionary = Money.picture(game, place)
	_text(page, "Finances, if your goods sold at %s" % Words.port(data, place), true)
	var row := _row(page)
	for port in data.systems[data.system_of(place)].ports:
		_button(row, Words.port(data, port), ui.look_at.bind("sale_pick", port), port == place)
	var bars := FinanceView.new()
	bars.name = "Finances"
	bars.picture = picture
	page.add_child(bars)
	for side in ["have", "owe"]:
		var total: int = 0
		for part in picture[side]:
			total += part.amount
		_text(page, "%s: %d cr" % ["You have" if side == "have" else "You owe", total])
		for part in picture[side]:
			var line := HBoxContainer.new()
			page.add_child(line)
			var swatch := ColorRect.new()
			swatch.color = FinanceView.COLOURS[part.kind]
			swatch.custom_minimum_size = Vector2(14, 14)
			swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			line.add_child(swatch)
			var label := Label.new()
			var words: String = "Owed to %s, interest included" % Words.shark(part.lender) if part.has("lender") else part.label
			label.text = "%s: %d cr" % [words, part.amount]
			line.add_child(label)
	var paid: int = 0
	for good in game.cargo:
		paid += game.cargo_cost[good]
	if paid > 0:
		_text(page, "You paid %d cr for the goods aboard." % paid)


static func _money(ui, page: Node) -> void:
	var game = ui.game
	var data = ui.data
	var rules: Dictionary = data.rules
	_finances(ui, page)
	_text(page, "Day by day", true)
	var trend := TrendView.new()
	trend.name = "Trend"
	trend.setup(game.ledger)
	page.add_child(trend)
	var trading: bool = not _busy(ui, page)
	_text(page, "Crew", true)
	_text(page, "Morale %d of 5. A night on the town is expected by day %d. Waiting while docked costs %d cr a day." % [game.morale, game.next_treat, Money.wage(game)])
	if trading and game.legal_actions().has({"type": "treat"}):
		_chip(ui, _row(page), "A night on the town (%d cr): mends trust" % rules.treat_cost, {"type": "treat"})
	_text(page, "Standing", true)
	for faction in game.standing:
		_text(page, "%s: %+d standing, %d notoriety: %s" % [Words.faction(faction), game.standing[faction], game.notoriety[faction], Words.repute(game.standing[faction], game.notoriety[faction])])
	_text(page, "The bank", true)
	var bank: Dictionary = rules.bank
	if game.debts.has("bank"):
		_text(page, "You owe Quillon Bank %d cr by day %d, paid from anywhere. The day after, it takes the ship." % [game.debts.bank.owed, game.debts.bank.due])
		if trading and game.cash >= game.debts.bank.owed:
			_chip(ui, _row(page), "Repay: leaves %d cr" % (game.cash - game.debts.bank.owed), {"type": "repay", "shark": "bank"})
	else:
		_text(page, "Quillon Bank lends %d cr against %d cr within %d days, paid from anywhere. An unpaid loan loses you the ship." % [bank.loan, Money.bank_repayment(game), bank.days])
		var why: String = Money.bank_refuses(game)
		if why != "":
			_text(page, "Not now: %s." % why)
		elif trading:
			_chip(ui, _row(page), "Borrow from Quillon Bank", {"type": "borrow", "shark": "bank"})
	if game.lab_deal.get("loan", 0) > 0:
		_text(page, "Owed to the plant consortium: %d cr, taken from sales of plants." % game.lab_deal.loan)
	if game.career.get("owed", 0) > 0:
		_text(page, "Owed to Haldmark Command: %d cr, taken from what your line of work earns." % game.career.owed)
	_text(page, "Loan sharks", true)
	_text(page, "Pay late and their people come looking: the first two times a beating and your money, after that it can be your life.")
	var cheapest := 1 << 30
	for place in data.ports:
		if game.can_sail(game.port, place):
			cheapest = mini(cheapest, _fare(game, place))
	for who in rules.sharks:
		var row_text := "%s lends %d cr against %d cr within %d days." % [Words.shark(who), rules.loan_amount, Money.repayment(game), rules.loan_days]
		if game.debts.has(who):
			row_text = "You owe %s %d cr by day %d." % [Words.shark(who), game.debts[who].owed, game.debts[who].due]
		var line := HBoxContainer.new()
		page.add_child(line)
		_picture(line, "face/" + who, 120, 80)
		_text(line, row_text + " Takes payment only at %s." % Words.places(data, rules.repay_at[who]))
		if not trading:
			continue
		var row := _row(page)
		if not game.visit.borrowed.has(who):
			_chip(ui, row, "Borrow", {"type": "borrow", "shark": who})
		if game.debts.has(who) and game.cash >= game.debts[who].owed and Money.paid_here(game, who):
			_chip(ui, row, "Repay: leaves %d cr; cheapest journey %d cr" % [game.cash - game.debts[who].owed, cheapest], {"type": "repay", "shark": who})
	_text(page, "A shark lends even to one who owes already. Let a debt run late and their people come looking for you.")
	_text(page, "Repaying one of them and borrowing from the other in one visit costs extra, even if the loan is forced on you by the fare.")
	if trading and not game.debts.is_empty() and game.visit.rolled == 0:
		_chip(ui, _row(page), "Roll everything over (+%d%%)" % (rules.rollover_percent - 100), {"type": "rollover"})


static func _watch_picker(ui, page: Node) -> int:
	var last: int = Investigate.last_watch(ui.game)
	if last < 0:
		_text(page, "Nothing is on record yet: ask again tomorrow.")
		return -1
	var chosen: int = last if ui.watch_pick < 0 or ui.watch_pick > last else ui.watch_pick
	var list := OptionButton.new()
	list.name = "Watch"
	for w in last + 1:
		list.add_item(Words.watch(w).capitalize())
	list.select(chosen)
	list.item_selected.connect(func(i): ui.look_at.call_deferred("watch_pick", i))
	_row(page).add_child(list)
	return chosen


static func _ship(ui, page: Node) -> void:
	var game = ui.game
	var data = ui.data
	_text(page, "The Siebenschlaefer", true)
	_ship_state(ui, page)
	if not Faults.active_ids(game).is_empty():
		_text(page, "Repairs: your crew can patch from the Dock page (scroll down, under the jobs).")
		_text(page, Words.repair_advice(game))
		_button(_row(page), "Go to the Dock page", ui.look_at.bind("tab", "Dock")).name = "ToRepairs"
	var row := _row(page)
	for room in data.rooms:
		_pick(ui, row, Words.room(data, room), "room_pick", room)
	_found_in(ui, page, ui.room_pick)
	if not Investigate.open(game):
		_scene(page, ui.room_pick, [], 200)
		return
	if Investigate.left_today(game) <= 0:
		_text(page, "No more time for looking into things today.")
		_scene(page, ui.room_pick, [], 200)
		return
	var room: String = ui.room_pick
	row = _row(page)
	_chip(ui, row, "Inspect the %s" % Words.room(data, room), {"type": "inspect", "room": room})
	_chip(ui, row, "Check records for tampering", {"type": "read_integrity"})
	_text(page, "Records for the %s" % Words.room(data, room), true)
	var sensor: bool = room in data.spy_case.door_sensor_rooms
	var logged: bool = room in data.spy_case.logged_rooms
	var watch := _watch_picker(ui, page)
	if watch < 0:
		_scene(page, room, [], 200)
		return
	row = _row(page)
	for record in data.spy_case.ship_records:
		_chip(ui, row, data.spy_case.ship_records[record].name, {"type": "read_ship", "record": record, "watch": watch})
	row = _row(page)
	if sensor:
		_chip(ui, row, "Read the door log", {"type": "read_door", "room": room, "watch": watch})
	if logged:
		_chip(ui, row, "Read the %s" % ("ration dispenser" if room == "mess" else "bunk monitor"), {"type": "read_record", "room": room, "watch": watch})
	_scene(page, room, [], 200)


# The pictures for what the player's own inspections of this room have found.
static func _found_in(ui, page: Node, room: String) -> void:
	var names: Array = []
	for note in ui.game.notes.filter(func(n): return n.type == "inspect" and n.room == room):
		for found in note.result:
			var name: String = "evidence/trace-" + found.trace if found.has("trace") else incident_picture(ui, found.incident)
			if name != "" and not name in names:
				names.append(name)
	_shelf(page, names)


# Matched by the wording of the morning's report, which the player has in their notes.
static func incident_picture(ui, incident: int) -> String:
	for note in ui.game.notes.filter(func(n): return n.type == "report" and n.incident == incident):
		for story in ui.data.spy_case.incident_pool:
			if story.report == note.result.text:
				return "events/" + story.picture
	return ""


static func _shelf(page: Node, names: Array) -> void:
	if names.is_empty():
		return
	var row := _row(page)
	row.name = "Found"
	for name in names:
		_picture(row, name, 150, 266)


# Where this person is to be found: at their post, or confined.
static func _at_post(ui, page: Node, person: String) -> void:
	var holder: String = _holder(ui.game, person)
	if not ui.game.held.is_empty() and ui.game.held.person == person:
		_picture(page, "places/brig" if ui.game.pods.has("brig") else "events/cuffed", 200)
	elif holder != "":
		var post_room: String = {"rauth": "control", "teller": "keel", "kovac": "chart", "okoye": "cargo"}[person]
		_scene(page, post_room, [holder])


# What is wrong between the Captain and this crew member, if anything, and what can be said about it.
static func _matter(ui, page: Node, person: String) -> void:
	var game = ui.game
	var open: Dictionary = Matters.open_of(game)
	var key: String = Matters.find(game, person)
	var legal: Array = game.legal_actions()
	if key != "":
		var kind: Dictionary = Matters.kind_of(game, open[key].kind)
		var shown := {"kind": "matter_begun", "post": key, "with": open[key].get("with", ""), "matter": kind.id}
		_text(page, "A MATTER: " + Words.event(ui.data, shown, 0), true)
		if open[key].tried == game.day():
			_text(page, "You have tried today. Give it a day.")
		var row := _row(page)
		for how in ["gentle", "firm"]:
			var action := {"type": "talk", "post": person, "how": how}
			if action in legal:
				_chip(ui, row, Words.action(game, action), action)
		var together := {"type": "bring_together", "post": key}
		if together in legal:
			_chip(ui, row, Words.action(game, together), together)
	var row2 := _row(page)
	for action in [{"type": "calm_word", "post": person}, {"type": "check_room", "post": person}]:
		if action in legal:
			_chip(ui, row2, Words.action(game, action), action)


# Which film clip a crew member's face shows, if a particular one: angry when they will not speak (wrongly accused), a nod when a
# cleaning matter has just been settled with them, a smile when morale is high, curt when it is low; "" for the ordinary clips.
static func _face_look(game, person: String) -> String:
	if game.trust[person] == 0:
		return "angry"
	if game.events.any(func(e): return e.get("kind", "") == "matter_settled" and e.get("matter", "") == "cleaning" and e.get("post", "") == person):
		return "nod"
	if game.morale > 3:
		return "smile"
	if game.morale <= 1:
		return "terse"
	return ""


static func _crew(ui, page: Node) -> void:
	var game = ui.game
	var data = ui.data
	var keeper: String = Shifts.keeper(game)
	if keeper != "":
		_text(page, data.shifts.title, true)
		for line in Shifts.lines(game):
			_text(page, data.shifts.head % [Words.holder(game, keeper), line])
	var row := _row(page)
	for person in data.crew:
		_pick(ui, row, Words.holder(game, person), "person_pick", person)
	if not game.mercs.is_empty():
		_text(page, "Mercenaries aboard: %s." % ", ".join(game.mercs.map(func(m): return Losses.merc(data, m).name)))
	var person: String = ui.person_pick
	var head := HBoxContainer.new()
	page.add_child(head)
	var holder: String = _holder(game, person)
	if holder != "" or not game.hired.has(person):
		var shown: String = holder if holder != "" else person
		var face := _picture(head, "face/" + shown, 210, 150)
		var look := _face_look(game, person)
		if look != "":                               # a particular look: it replaces the ordinary ones
			if face.has_node("Clip"):
				face.get_node("Clip").free()
			Clips.attach(face, "face/%s@%s" % [shown, look])
	var mood: String = ["Will not speak to you.", "Barely civil.", "Wary.", "Speaks freely."][game.trust[person]]
	if person in game.gone:
		mood = "No longer aboard."
		if game.hired.get(person, "") != "":
			mood += " %s holds the post." % Words.candidate(data, person, game.hired[person]).name
	if not person in game.gone and data.fight.crew.has(person):
		mood += " In a fight: %s." % data.fight.skill.names[Fight.rank_of(game, person)]
	var full: String = data.crew[person].name
	if game.hired.get(person, "") != "":
		full = Words.candidate(data, person, game.hired[person]).name
		mood = Words.candidate(data, person, game.hired[person]).about
	_text(head, "%s\n%s\n%s" % [full, data.crew[person].role, mood], true)
	if person in game.gone:
		if holder != "":
			_matter(ui, page, person)       # a replacement holds the post and is the crew's to look after
		_at_post(ui, page, person)
		return
	_matter(ui, page, person)
	var answers: bool = Investigate.will_answer(game, person)
	for note in game.notes:
		if note.type in Investigate.FREE and note.person == person:
			_text(page, Words.note(data, note))
	if not Investigate.open(game):       # no inquiry running: nothing to ask or search for
		_at_post(ui, page, person)
		return
	if answers and not Investigate.asked_home(game, person):
		_chip(ui, _row(page), "Where are you from?", {"type": "ask_home", "person": person})
	if answers and Investigate.attack_talk(game) and not Investigate.asked(game, "ask_attack", person):
		_chip(ui, _row(page), "What did you make of the attack?", {"type": "ask_attack", "person": person})
	if Investigate.left_today(game) <= 0:
		_text(page, "No more time for questions today.")
		_at_post(ui, page, person)
		return
	if answers:
		_text(page, "Ask about another of the crew:")
		row = _row(page)
		for other in data.crew:
			if other != person:
				_chip(ui, row, "What gives %s away?" % Words.holder(game, other), {"type": "ask_about", "person": person, "who": other})
	var searches: Array = game.notes.filter(func(n): return n.type == "search" and n.person == person)
	var shown: Array = ["lockers/closed"]
	if not searches.is_empty():
		shown = ["lockers/" + person]
		for found in searches[-1].result:
			if found.item != "secret":
				shown.append("evidence/item-" + found.item)
	_shelf(page, shown)
	row = _row(page)
	_chip(ui, row, "Search their locker", {"type": "search", "person": person})
	for ask in Investigate.confrontations(game):
		if ask.person != person:
			continue
		var what: String = {"secret": "what was in the locker", "alibi": "the record against their story"}.get(ask.about, "")
		if ask.about == "trace":
			what = data.spy_case.trace_items[ask.ref].clue
		_chip(ui, row, "Confront: %s" % what, ask)
	if not answers:
		_at_post(ui, page, person)
		return
	var watch := _watch_picker(ui, page)
	if watch < 0:
		_at_post(ui, page, person)
		return
	row = _row(page)
	_chip(ui, row, "Where were you?", {"type": "ask_where", "person": person, "watch": watch})
	_chip(ui, row, "Who did you see?", {"type": "ask_saw", "person": person, "watch": watch})
	_at_post(ui, page, person)


# The notes, and nothing else.
static func _board(ui, page: Node) -> void:
	var game = ui.game
	_text(page, "Running silent (coming in unseen)", true)
	_text(page, "On the Map tab, pick a place. When it is one leg away, a second button under 'Set course' reads 'Run silent to ...'; for a far place, 'Follow the route, and run silent on the last leg'. It appears only when there is a reason: a market closed to you, a smuggling job, contraband, relics bound for Choir's Vigil, someone worth taking, or the blockade. A silent approach is a dive, and being found on the way loses it.")
	_text(page, "The case", true)
	var accusable: Array = Verdict.accusable(game)
	if game.day() < Verdict.first_day(game):
		_text(page, "Charges can be brought from day %d, when these first days are on record in full." % Verdict.first_day(game))
	for person in ui.data.crew:
		var support: Array = Strength.support(game.notes, person)
		var line := "%s: %s" % [Words.crew(ui.data, person), "nothing against them yet" if support.is_empty() else Strength.LEVELS[mini(support.size(), 3)]]
		if not support.is_empty():
			line += " (%s)" % "; ".join(support.map(func(k): return Strength.WORDS[k]))
		if person in game.gone:
			line += " (no longer aboard)"
		elif person in game.accused:
			line += " (already accused)"
		_text(page, line)
		if person in accusable:
			_chip(ui, _row(page), "Accuse %s (no going back)" % Words.crew(ui.data, person), {"type": "accuse", "person": person})
	_text(page, "What you have seen and been told", true)
	var row := _row(page)
	_pick(ui, row, "Everything", "board_pick", "")
	_pick(ui, row, "Reports", "board_pick", "reports")
	for person in ui.data.crew:
		_pick(ui, row, Words.holder(game, person), "board_pick", person)
	var shown := 0
	for note in ui.game.notes:
		if ui.board_pick == "reports" and note.type != "report":
			continue
		if ui.board_pick != "" and ui.board_pick != "reports" and note.get("person") != ui.board_pick and note.get("who") != ui.board_pick:
			continue
		_text(page, Words.note(ui.data, note))
		shown += 1
	if shown == 0:
		_text(page, "Nothing yet.")


# Rebuilt by playing the game's actions again, so it is the same after loading.
# How to play, for someone who has seen nothing else. Only what every game shares.
static func _help(ui, page: Node) -> void:
	var rules: Dictionary = ui.data.rules
	_text(page, "How to play", true)
	_button(_row(page), "Read your orders again", func(): ui.look_at("intro", true))
	_button(_row(page), "Open the player guide (with pictures)", ui.look_at.bind("guide", true)).name = "GuideFromHelp"
	_button(_row(page), "Report a fault (saves one file to send us)", ui.report_fault).name = "ReportFromHelp"
	_text(page, "Someone aboard is working for the enemy. Find out who before they give you away. Once they are off the ship, that chapter closes and trade goes on.")
	_text(page, "The case", true)
	_text(page, "Each morning the crew tell you what has happened aboard. That is free.")
	_text(page, "You have %d questions a day. Ask someone where they were, who they saw, or what gives a crewmate away (Crew). Read the logs and records, or inspect a room (Ship). Search a locker (Crew)." % rules.looks_per_day)
	_text(page, "Only watches that are over can be asked about, so there is little to ask on day 1. Waiting passes the time.")
	_text(page, "The Officers' Mess keeps a list of what you can do, everything you have seen and been told, and how strong the case is against each of the crew. Check the watch numbers before you join two things together.")
	_text(page, "Walking between rooms takes far less than a watch: a record shows someone was there, not that they stayed. Ask who was seen in the passage.")
	_text(page, "Records can be altered: read what matters early, and check records for tampering (Ship).")
	_text(page, "What you find, or a record that contradicts someone, can be put to them.")
	_text(page, "Searching costs %d of a crew member's %d trust and confronting %d. With none left they stop answering. A night on the town wins a little back." % [rules.trust_search_cost, rules.trust_start, rules.trust_confront_cost])
	_text(page, "A charge needs a Strong case (two kinds of evidence) and can be brought from day %d. Be sure: a wrong one costs you dearly." % ui.game_first_charge())
	_text(page, "The ship", true)
	_text(page, "Meanwhile the ship must pay its way. Take jobs (Dock), trade goods (Market) and borrow if you must (Money). A job not delivered within three days of its due day is lost, and so is your standing. Each loan shark takes payment only in certain places (Money, Map), and comes looking for a late payer. The bank takes it anywhere, but takes the ship if it is late. The crew must be paid, and a night on the town when in dock will improve morale.")
	_text(page, "A hunter may find you. Then give orders from the Helm until it passes: listening tells you when to hold still. Every other page can still be read.")
	_text(page, "Under, the ship senses only through the EAR (Emission Array Receiver) in the Signals Room. Near a sun it is blinded: an active search works, but is heard. Active searches%s raise the hunters' pursuit, and enough of it brings one after you." % (" and intercept jobs" if Jobs.knows_drones(ui.game) else ""))
	_text(page, "The Ship map shows each room and what it records, and lets you eat in the Mess or sleep in your cabin. Notes keeps your own notes on this game. On the Console you can speak to the ship; it answers, and nothing you say there changes anything.")
	_text(page, "Everything can be done with buttons. You may also type an order in the box at the foot of the screen, then press Enter or the button it offers.")


static func _log(ui, page: Node) -> void:
	var again = ui.game.get_script().new(ui.data)
	again.new_game(ui.game.game_seed)
	var lines: Array = []
	for action in ui.game.history:
		again.apply(action)
		for i in again.events.size():
			lines.append("Day %d. %s" % [again.day(), Words.event(ui.data, again.events[i], again.game_seed + again.history.size() + i)])
	lines.reverse()
	_text(page, "\n".join(lines) if not lines.is_empty() else "Nothing yet.")
