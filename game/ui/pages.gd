# The contents of each tab. Every button that changes the game carries its action.
extends RefCounted

const Losses = preload("res://core/losses.gd")
const Words = preload("words.gd")
const Yards = preload("res://core/yards.gd")
const Plot = preload("plot.gd")
const Clips = preload("clips.gd")
const Crt = preload("crt_console.gd")
const HintLight = preload("hint_light.gd")
const JobHints = preload("job_hints.gd")
const Orders = preload("res://core/orders.gd")
const Places = preload("res://core/places.gd")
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
const Blood = preload("res://core/blood.gd")
const Hack = preload("res://core/hack.gd")
const HackPage = preload("res://ui/hack_page.gd")
const RigPage = preload("res://ui/rig_page.gd")
const Rigs = preload("res://core/rigs.gd")
const Aboard = preload("res://core/aboard.gd")
const Market = preload("res://core/market.gd")
const Money = preload("res://core/money.gd")
const Chances = preload("res://core/chances.gd")
const Diary = preload("res://core/diary.gd")
const Peril = preload("res://core/peril.gd")
const Duel = preload("res://core/duel.gd")
const HeatView = preload("res://ui/heat_view.gd")
const DuelScope = preload("res://ui/duel_scope.gd")
const TrendView = preload("res://ui/trend_view.gd")
const Hunt = preload("res://core/hunt.gd")
const Moons = preload("res://core/moons.gd")
const Command = preload("res://core/command.gd")
const Mail = preload("res://core/mail.gd")
const HollowPage = preload("res://ui/hollow_page.gd")
const Gifts = preload("res://core/gifts.gd")
const Chord = preload("res://core/chord.gd")
const Scanner = preload("res://core/scanner.gd")
const Matters = preload("res://core/matters.gd")
const RadarView = preload("res://ui/radar_view.gd")
const World = preload("res://core/world.gd")
const Choir = preload("res://core/choir.gd")
const PhysicsView = preload("res://ui/physics_view.gd")
const Comms = preload("res://core/comms.gd")
const After = preload("res://core/after.gd")
const AfterPages = preload("res://ui/after_pages.gd")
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


# A line the Captain shouldn't miss, in red.
static func _alert(box: Node, words: String) -> Label:
	var label := _text(box, words)
	label.add_theme_color_override("font_color", MapView.SHUT)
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
	if action.get("dark", false) or action.get("type", "") == "go_under":
		_tint(button, SILENT[0], SILENT[1])
	elif action.get("type", "") in RISKY:
		_tint(button, Color(0.40, 0.15, 0.12), Color(0.55, 0.2, 0.15))
	elif action.get("type", "") in GAIN:
		_tint(button, Color(0.13, 0.32, 0.20), Color(0.18, 0.45, 0.28))
	return button


# Chips that cannot be taken back or put the ship at risk are red; chips that bring money in are green.
const RISKY := ["accuse", "name_spy", "fight_go", "confront", "seize", "borrow", "rollover", "break_off", "board_hunter"]
const SILENT := [Color(0.30, 0.03, 0.06), Color(0.46, 0.06, 0.10)]      # running silent: dark red, so it is never taken for the open way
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
	if ui.part_two:
		AfterPages.warning(ui, box)
		return
	_picture(box, "title", 460)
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
	_button(row, "Continue", ui.load_auto.bind(1), not FileAccess.file_exists(ui.auto_path(1)))       # the newest of the ship's own saves
	_button(row, "Load a game", ui.open_saves).name = "Saves"
	_music(ui, row)
	_button(row, "Credits", ui.look_at.bind("credits", true)).name = "Credits"
	_button(row, "Settings", ui.look_at.bind("setup", true)).name = "Settings"
	_button(row, "Guide", ui.look_at.bind("guide", true)).name = "Guide"
	var auto := _row(box)
	_button(auto, "Test Save", ui.start_test_save).name = "TestSave"
	_button(auto, "Test Save: after Hollow", ui.start_test_hollow).name = "TestHollow"
	_button(auto, ui.data.after.start.button, ui.look_at.bind("part_two", true)).name = "PartTwo"


const SETTING_NAMES := {"pay": "Job pay", "costs": "Running costs (wages, reactant, docking)", "faults": "How often things break",
	"hunters": "Hunters and warp bombs", "enemies": "Strength of the people who attack you", "thieves": "Thieves",
	"trouble": "Trouble on trips and at digs", "luck": "Lucky breaks", "offers": "How much work is on offer",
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
	var scroll := ScrollContainer.new()
	scroll.name = "SettingsPage"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(page)
	box = page      # everything but the way back scrolls
	_text(box, "SETTINGS", true)
	_text(box, "These change this game from now on, and your save keeps a note of it." if playing else "The next new game will use these.")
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
	_button(box, "Tell you when a job is on your route, just past it, or in your direction: " + JobHints.label(), func(): JobHints.set_mode(JobHints.next_mode()); ui.refresh()).name = "JobHints"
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
		return "There's no figure for custom settings, only for Easy, Normal and Hard."
	return "This is a guide, not a promise. A computer player tried every career, in %d games of %d days each (last tried on %s). It was still alive at the end of %d%% of them on %s. You can always go back to an earlier save, and it couldn't." % [int(table.games), int(table.days), table.date, int(table.presets[preset]), preset.capitalize()]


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
		_text(beside, "Come out right in FRONT of it, and space collapses on it. Come out right BEHIND it, and its drive fails.")
		_text(beside, "Green: you destroy it. Blue: you knock out its drive. Red: it catches you. A number means only if it jumps that far. Point at a square for details.")
	else:
		_text(beside, "The hunter's drive is out, and it's drifting.")
		_picture(beside, "events/duel-disabled", 220)
	if state.crippled:
		_tired_note(ui, beside)
	if not state.crippled and game.legal_actions().all(func(a): return a.type != "jump" or Duel.outlook(game, a.cell).values().all(func(k): return not k in ["destroy", "disable"])):
		_text(beside, "You can't win this turn. Jump clear, or hold still and work out what it'll do next.")
	if state.has("open") and state.turn == 0:
		_text(beside, guests_advice(game)).name = "GuestsDuel"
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
				told.append({"destroy": "destroys it", "disable": "knocks out its drive", "exposed": "leaves you exposed to it"}[looks[n]] + far)
		var button := _chip(ui, scope, "\n".join(words), a)
		button.flat = true
		button.add_theme_font_size_override("font_size", 12)
		button.position = DuelScope.square(a.cell, Duel.width(ui.data))
		button.size = Vector2.ONE * DuelScope.CELL
		var face: Array = Duel.facing(state.you, Duel.pos_of(game, a.cell))
		button.tooltip_text = "Jump here. You'll come out facing %s%s." % [_way(face), ". This " + ", and ".join(told) if not told.is_empty() else ""]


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
		_text(beside, "Stay within %d squares of it to write down what it sends. You have %d of %d so far. Listen, or creep quietly. If you sweep too often, it'll see you." % [ui.data.tracking.reach, state.got, ui.data.tracking.need])
	else:
		_text(beside, "Click a square to surface there. Green should destroy it, and blue should knock out its drive, IF it's where the hologram thinks it is. If you miss, it's a duel.")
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
			_chip(ui, compass, "SURFACE" + expect, a).tooltip_text = "Come out of subspace right here. If you aren't directly in front of it or behind it, it's a duel."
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
		var button := _button(contents, section.title, func(): scroll.scroll_vertical = int(heads[section.id].position.y))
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
		var jumps: Node = _row(page) if section.has("entries") else null      # a long section has its own row of buttons
		for entry in section.get("entries", []):
			var head := _text(page, "\n" + entry.title, true)
			_button(jumps, entry.title, func(): scroll.scroll_vertical = int(head.position.y)).name = "GoTo_" + entry.title.validate_node_name()
			_text(page, entry.text)


# What the Captain is told at the outset, and no more: Command keeps the rest to itself.
const STORY := [
	"Haldmark is losing a long war. One after another, the other nations have come under leaders who don't behave the way people do. They're calm, they're cruel, and they don't seem to feel a thing.",
	"Haldmark's answer was built in secret, on a station deep in an asteroid field. A ship like yours can slip into subspace while part of it stays in real space, and hide there. But it can't get rid of its heat while it's under, so sooner or later it has to come up.",
	"Then someone found the station. It was destroyed, and every sister ship with it. Only yours, the Siebenschlaefer, got away.",
	"Your orders come from Command. Pass for an ordinary ship. Take jobs, trade, and don't give anyone a reason to look twice. Find out what you can about the people who control the other nations, and how they can be beaten.",
	"One more thing, Captain. Command thinks there may be a spy on board.",
	"The tabs down the side are your tools. The Officers' Mess shows what you can do about the spy, and what you've done so far. Jobs shows the work you've taken on. And if you want to know about the ship, go to the Console and ask it.",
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
	elif game.voyage.is_empty() and game.yard_busy():
		where = "%s, in the yard until %s" % [where, Words.watch(game.visit.yard)]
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
		line += "   |   %s is %s" % [Words.crew(ui.data, game.held.person), "in the brig" if game.pods.has("brig") else "handcuffed in the bunk room"]
	if game.pursuit > 0:
		line += "   |   pursuit %d of %d" % [game.pursuit, ui.data.rules.pursuit_limit]
	_text(box, line, true).name = "Top"
	_music(ui, _row(box))
	if not game.dive.is_empty():     # shown on every tab while under
		var rules: Dictionary = ui.data.rules.dive
		var under := _text(box, "UNDER: you're in subspace.   %s, turn %d of %d.   Search %d of %d.   Heat %d of %d." % [
			"Waiting for the drone" if game.dive.has("drone") else "Silent running", game.dive.turn + 1, game.dive.get("turns", rules.turns), game.dive.search, rules.search_max, game.dive.heat, rules.heat_max])
		under.add_theme_color_override("font_color", Color(1.0, 0.25, 0.25))
		under.name = "Under"
		_flash(under)
	elif not game.voyage.is_empty() and game.voyage.get("dark", 0) == 1 and game.voyage.to != game.port and game.at == "":
		var quiet := _text(box, "SILENT RUNNING: you're hidden in subspace until you arrive. Choose \"Wait until arrival\" below. The other pages will open once you've docked.")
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
		said = "Ship: " + said + (Plot.next_short(game, ui.data) if Comms.hint(game).get("call", "") == "gather" else "")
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
	var busy: bool = Chances.open(game) or Rigs.out(game) or not game.fight.is_empty() or not game.expedition.is_empty()      # something has to be answered before any time can pass
	if not under and not busy and game.deciding.is_empty() and game.vacancy == "" and not Verdict.asking(game):
		_chip(ui, row, "Wait one watch", {"type": "wait", "watches": 1})
		var rest: int = game.WATCHES_PER_DAY - game.watch_of_day()
		if not game.voyage.is_empty():
			rest = mini(rest, game.voyage.arrive - game.watch)
			_chip(ui, row, "Wait it out" if game.kept_in_port() else "Wait until arrival", {"type": "wait", "watches": game.voyage.arrive - game.watch})
		var cost: String = " (%d cr wages)" % Money.wage(game) if game.voyage.is_empty() and (game.watch + rest) / game.WATCHES_PER_DAY > game.visit.get("yard", 0) / game.WATCHES_PER_DAY else ""      # the yard's days are paid for
		_chip(ui, row, "Wait until morning" + cost, {"type": "wait", "watches": rest})
	for slot in range(1, ui.SLOTS + 1):
		_button(row, "Quick save %d" % slot, ui.save_slot.bind(slot), not ui.can_save())     # not mid-scene
	_button(row, "Save and load", ui.open_saves).name = "Saves"
	_button(row, "Settings", ui.look_at.bind("setup", true)).name = "Settings"
	_button(row, "Guide", ui.look_at.bind("guide", true)).name = "Guide"
	_button(row, "Report a fault", ui.report_fault).name = "Report"
	_button(row, "Main menu", func():
		ui.game = null
		ui.message = "Start a new game, or load a saved one."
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
		"Diary": _diary(ui, page)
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
		"New World": AfterPages.case_page(ui, page)
		"Log": _log(ui, page)
		"Help": _help(ui, page)


# Says why nothing can be done here now, if so.
# On a journey: the scanner and its scope. Returns true when a leg is under way and nothing else belongs here.
static func signals_on(game) -> bool:
	return not (game.voyage.is_empty() or game.kept_in_port() or game.at != "" or not game.deciding.is_empty() or game.voyage.has("station") or not game.dive.is_empty())


# On the Dock page, a pointer only: the scanner itself is in the Signals room.
static func _sensors(ui, page: Node) -> bool:
	if signals_on(ui.game):
		_text(page, "The long-range scanner is in the Signals Room (the Signals tab).")
	return false


static func _signals(ui, page: Node) -> void:
	var game = ui.game
	if not signals_on(game):
		_text(page, "There's nothing to listen to in the Signals Room until you leave the dock.")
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
		_text(page, ("Someone is calling on the open channel." if c.kind == "distress" else "There's a ship on the scope.") + " It will fade in %d watches." % maxi(1, c.until - game.watch + 1))
	elif view.picket:
		_text(page, "There are Haldmark pickets ahead, in real space.")
	_text(page, "Scans on this trip: %d of %d. A scan takes %d watches, costs %d cr in power and rations, and wears out the equipment. Most of them find nothing. You don't have to scan at all." % [game.voyage.get("scans", 0), game.data.scanner.max_scans, game.data.scanner.cost, game.data.scanner.cost_cr])
	if Faults.has_effect(game, "scanner_out"):
		_text(page, "The scanner is burned out. A shipyard can mend it, and so can a good mechanic in a bar.")
	if Orders.on_leg(game):
		_text(page, "This is where the %s travels, so there's a good chance of finding it." % Orders.held(game).ship, true)
	var row := _row(page)
	if Scanner.can_scan(game):
		_chip(ui, row, Words.action(game, {"type": "scan"}), {"type": "scan"})
	if Scanner.can_scan_hunters(game):
		_chip(ui, row, Words.action(game, {"type": "scan", "for": "hunters"}), {"type": "scan", "for": "hunters"})
	if Scanner.can_stalk(game):
		_chip(ui, row, Words.action(game, {"type": "stalk"}), {"type": "stalk"})


# A trip in progress with nothing else to do: say so, and offer the way on (the same as Wait until arrival).
static func _journey(ui, page: Node) -> void:
	var game = ui.game
	if game.voyage.is_empty() or not (game.dive.is_empty() and game.duel.is_empty() and game.hunt.is_empty() and game.deciding.is_empty()) or game.vacancy != "" or Verdict.asking(game) or game.at != "" or Chances.open(game):
		return
	var left: int = game.voyage.arrive - game.watch
	if left <= 0:
		return
	if game.kept_in_port():
		_chip(ui, _row(page), "Wait it out", {"type": "wait", "watches": left}).name = "WaitItOut"
		return
	if Mail.can_catch(game):
		return          # asked at the top of the Dock page
	_text(page, "You're still travelling: %d watch%s to %s." % [left, "" if left == 1 else "es", Words.port(ui.data, game.voyage.to)]).name = "JourneyLine"
	if Jobs.can_go_under(game):
		var more: String = "A hunter will come looking for you, as it does on any silent run."
		if game.voyage.has("surfaced"):
			more = "Your jammer kept the hunter quiet, so no others are coming." if Jobs.jammed(game) else "The hunter may have called another one. A signals jammer would have stopped it."
		_text(page, "As things are, they'll see you arrive at %s. You can go under for the rest of the way and come in unseen, but the ship has to cool down first. %s" % [Words.port(ui.data, game.voyage.to), more]).name = "BackUnder"
		if Aboard.carrying(game):
			_text(page, guests_advice(game)).name = "GuestsUnder"
		_chip(ui, _row(page), Words.action(game, {"type": "go_under"}), {"type": "go_under"}).name = "GoUnder"
	if Scanner.can_scan_hunters(game):
		_text(page, game.data.scanner.hunters.texts.offer).name = "HunterScanLine"
		_chip(ui, _row(page), Words.action(game, {"type": "scan", "for": "hunters"}), {"type": "scan", "for": "hunters"}).name = "HunterScan"
	_chip(ui, _row(page), "Continue the journey", {"type": "wait", "watches": left}).name = "ContinueJourney"


static func _busy(ui, page: Node) -> bool:
	if ui.game.at != "":
		_text(page, "You're at the %s. Use the Station tab, or leave." % ui.data.stations[ui.game.at].name.to_lower())
	elif not ui.game.deciding.is_empty():
		_text(page, "You have a decision to make first, on the Dock page.")
	elif not ui.game.voyage.is_empty() and ui.game.voyage.get("dark", 0) == 1:
		_text(page, "You're running silent, hidden in subspace until you arrive. Choose \"Continue the journey\" or \"Wait until arrival\". The pages will open once you've docked.")
	elif ui.game.kept_in_port():
		_text(page, Plot.held(ui.game) + " You can't trade, take jobs or use the yard until then.").name = "Held"
	elif not ui.game.voyage.is_empty():
		_text(page, "You can't do that until you've docked.")
	else:
		return false
	_journey(ui, page)
	return true


static func _mind(changes: Dictionary) -> String:
	var out: Array = []
	for faction in changes:
		out.append("%s %s" % [Words.the_faction(faction), "will be pleased" if changes[faction] > 0 else "will mind"])
	return ", ".join(out)


# A job from a Haldmark place is Command's own.
static func commands(data, offer: Dictionary) -> bool:
	return data.ports[offer.from_port].faction == "haldmark"


# Out from the first chapter a drone from the liaison finds the Captain now and then, and wherever Command has a job.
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


# A message buoy that has caught up with a ship that let the story lie: who sent it, what they want, and the way there.
static func _buoy(ui, page: Node) -> void:
	var b: Dictionary = Comms.buoy(ui.game)
	if b.is_empty():
		return
	var box := VBoxContainer.new()
	box.name = "Buoy"
	page.add_child(box)
	_text(box, "A message buoy, addressed to you", true)
	if b.from == "choir":
		for line in b.lines:
			_text(box, line)
	else:
		_liaison(ui, box, "face/brandt-cover", b.lines, "")
	if b.place != "":
		_on_map(ui, _row(box), b.place, "Show %s on map" % Words.port(ui.data, b.place))
	_clear_message(ui, box)


# Put a message about the story away: nothing is lost by it, and somebody asks again in time.
static func _clear_message(ui, box: Node) -> void:
	_button(_row(box), "Clear this message", func():
		ui.act({"type": "clear_message"})
		ui.message = "You put the message away. If the story's still waiting, you'll be asked again in %d days or so." % ui.data.comms.overdue_days
		ui.refresh()).name = "ClearMessage"


# Brandt never comes to the ship: everything is said by message drone, or by the buoy that caught up with a silent ship.
static func _liaison(ui, page: Node, face: String, lines: Array, by := ", by message drone") -> void:
	var across := HBoxContainer.new()
	page.add_child(across)
	_picture(across, face, 190, 127).name = "Brandt"
	var said := VBoxContainer.new()
	said.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	across.add_child(said)
	_text(said, "%s%s. %s" % [ui.data.liaison.name, by, ui.data.liaison.post], true)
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
			return Matters.waiting(game)
		"Ship":
			return Chances.open(game) or not Faults.broken_ids(game).is_empty()
		"Officers' Mess":
			return case_ready(game)
		"Diary":
			return ui.diary_seen >= 0 and game.diary.pages.size() > ui.diary_seen or not Diary.asking(game).is_empty()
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
	_text(page, "Choose one, and Command will help you start. You can still do any of the others.")
	var groups := [["Trade and independence", ["trade", "freelance"]], ["Work that needs a fitted pod", ["bounty", "kidnap", "tracking", "mining", "skimming"]],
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
				terms.append("needs %s, %s" % [{"brig": "a brig", "antenna": "a listening rig", "mining": "a mining rig", "skimmer": "a gas skimmer"}[Career.POD[kind]], "fitted at their cost" if given else "fitted on the same terms"])
			if kind == "assassin":
				terms.append("needs a mercenary aboard")
			if kind == "marque":
				terms.append("With Haldmark's letter, you can legally attack ships of the Arc Concord and the Meridian Reaches. You'll find more of them on the scanner there, and they're worth more to you. Command will also give you prize orders: a named ship, where to find it, and good money for boarding it. Destroying a ship earns you %d cr, and nobody will hold any of it against you. It doesn't cover anyone else's ships" % ui.data.scanner.marque_bounty)
			if kind == "freelance":
				_text(page, "Freelance: you get no money from Command, and you've no loan to repay. You can still do any of this work, once you can afford the pod for it.")
			elif not terms.is_empty():
				_text(page, "%s: %s." % [Career.name_of(ui.data, kind).capitalize(), ", ".join(terms)])
	if Career.advance(game, "bounty") > 0:
		_text(page, "There's no interest on an advance, and no deadline. Command takes %d%% of what you earn until it's paid." % ui.data.rules.career.share)
	var row := _row(page)
	for group in groups:
		for kind in group[1]:
			if Career.can_take(game, kind):
				_chip(ui, row, Words.action(game, {"type": "take_career", "career": kind}), {"type": "take_career", "career": kind})


# Command's prize orders, for a Captain with the letter of marque (core/orders.gd).
static func _orders(ui, page: Node) -> void:
	var game = ui.game
	var data = ui.data
	_order_held(ui, page)
	var open: Array = Orders.offered(game)
	if open.is_empty():
		return
	_text(page, data.orders.texts.head, true).name = "PrizeOrders"
	for o in open:
		_text(page, data.orders.texts.offer % [o.ship, _ship_kind(data, o.kind), o.why, Words.port(data, o.between[0]), Words.port(data, o.between[1]), game.day() + data.orders.days, Orders.pay(game, o)])
		_your_way(ui, page, o.between, direction_targets(game, data))
		_chip(ui, _row(page), Words.action(game, {"type": "take_order", "order": o.id}), {"type": "take_order", "order": o.id})


static func _order_held(ui, page: Node) -> void:
	var game = ui.game
	var data = ui.data
	var o: Dictionary = Orders.held(game)
	if o.is_empty():
		return
	_text(page, data.orders.texts.head, true)
	_text(page, data.orders.texts.held % [o.ship, _ship_kind(data, o.kind), Words.port(data, o.between[0]), Words.port(data, o.between[1]), Orders.last_day(game), Orders.pay(game, o)]).name = "OrderHeld"
	for p in o.between:
		_on_map(ui, _row(page), p, "Show %s on map" % Words.port(data, p))


static func _ship_kind(data, id: String) -> String:
	return data.scanner.kinds.filter(func(k): return k.id == id)[0].label


# One of the orders that Mirror wants is going by: the first thing on the page, and the only thing to decide.
static func _drone_near(ui, page: Node) -> void:
	var game = ui.game
	_text(page, "A drone is going by", true)
	_text(page, game.data.moons.orders[Mail.which(game)].near).name = "OrdersNear"
	var pair := _row(page)
	_chip(ui, pair, Words.action(game, {"type": "catch_orders"}), {"type": "catch_orders"}).name = "CatchOrders"
	_chip(ui, pair, "Let it go by, and travel on", {"type": "wait", "watches": game.voyage.arrive - game.watch}).name = "LetItGo"
	_picture(page, "things/drone", 300)


static func _port(ui, page: Node) -> void:
	var game = ui.game
	var data = ui.data
	if Mail.can_catch(game):
		_drone_near(ui, page)
		return
	if Hack.active(game):
		HackPage.page(ui, page)
		return
	if Rigs.out(game):
		RigPage.page(ui, page)
		return
	if game.deciding.has("step"):
		_text(page, "Alongside the ship you've stopped, on the way to %s" % Words.port(data, game.voyage.to), true)
	elif adrift(game):
		_text(page, "In open space, out from the wrecked station", true)
	else:
		_text(page, "%s, %s" % [Words.port(data, game.port), data.ports[game.port].kind], true)
	if not game.voyage.is_empty() and game.voyage.get("from", "") != "wreck" and game.voyage.to != game.port and game.voyage.has("from") and Fuel.stop_days(game, game.voyage.from, game.voyage.to) > 0:
		_text(page, "You've stopped at a depot on the way, to take on reactant." if Fuel.at_depot(game) else "It's a long lane. You'll spend one of the days at a depot, taking on reactant.")
	_yard_wait(ui, page, " You can't leave until then, but the bar, the market and the rest are open to you.")
	if not ui.route.is_empty() and game.voyage.is_empty() and game.deciding.is_empty() and not game.yard_busy():
		var stops: Array = ui.route.map(func(p): return data.ports[p].name)
		_text(page, "You still have a route to finish: %s." % ", ".join(stops))
		_button(_row(page), "Carry on to %s" % data.ports[ui.route[0]].name, ui.carry_on).name = "CarryRoute"
		if game.deciding.is_empty() and game.vacancy == "":
			_cry(ui, page, "guides")
	if not game.job.is_empty():
		var entry: Dictionary = data.jobs[game.job.id]
		_text(page, "You're carrying: %s%s. %s" % [Words.job_name(game, game.job.id), Words.load_of(game, game.job.id), Plot.due_text(game)])
		for job in game.matters.get("jobs", []):
			_text(page, "You're also carrying: %s%s. %s" % [Words.job_name(game, job.id), Words.load_of(game, job.id), Plot.due_text(game, job)])
	_dock_picture(ui, page)
	if game.voyage.is_empty() and game.deciding.is_empty():
		AfterPages.dock(ui, page)
	if game.deciding.is_empty() and Bounty.can_deliver(game):       # a second matter that waits here: told on the Dock as well as in the Bar
		var held := Bounty.entry(game, game.prisoner.id)
		_text(page, ("%s is dead, and this is where you get paid for it: %d cr." if Bounty.kind(held) == "mark" else "You have %s aboard, under guard. Hand them over here for %d cr. You can do it in the Bar as well.") % [held.name, Bounty.pay_for(game)], true)
		_chip(ui, _row(page), Words.action(game, {"type": "deliver"}), {"type": "deliver"})
	if not game.deciding.is_empty():
		_choice(ui, page)
		return
	if game.vacancy != "":
		_vacancy(ui, page)
		return
	if Chances.open(game):
		_snag(ui, page)
		return
	if Money.short(game) and game.deciding.is_empty():
		_short(ui, page)
		return
	if Verdict.asking(game):
		_last_call(ui, page)
		return
	if game.kept_in_port():
		_text(page, Plot.held(game) + " You can't trade, take jobs or use the yard until then, but your own crew can still patch things up.", true)
		_chip(ui, _row(page), "Wait it out", {"type": "wait", "watches": game.voyage.arrive - game.watch})
		_faults(ui, page)
		return
	_ship_note(ui, page)
	if _sensors(ui, page):
		return
	if _busy(ui, page):
		return
	if Hack.can_break_in(game):
		var archive: Dictionary = game.data.moons.archives[game.port]
		_text(page, archive.get("title", "An archive for Ledger"), true)
		_text(page, archive.about[game.moons.get("doors", 0)] if archive.has("doors") else archive.situation).name = "ArchiveHere"
		_chip(ui, _row(page), Words.action(game, {"type": "break_in"}), {"type": "break_in"})
		_picture(page, "events/case-glimmer" if archive.has("doors") else "events/case-archive", 220)
	_hearth(ui, page)
	_waking(ui, page)
	_passenger(ui, page)
	_courier(ui, page)
	_moons(ui, page)
	_embed(ui, page)
	_career(ui, page)
	_orders(ui, page)
	_case_pointer(ui, page)
	_brief(ui, page)
	var offers: Array = Jobs.offers(game)
	var targets: Array = direction_targets(game, data)
	var takeable: Array = offers
	var refused := {}                # the ones that can't be taken now are still shown, each with the reason
	for offer in Jobs.candidates(game):
		if Jobs.refusal(game, offer) != "":
			refused[offer.id] = Jobs.refusal(game, offer)
	offers = Jobs.candidates(game)
	if not Career.offered(game) and not Comms.buoy(game).is_empty():
		_buoy(ui, page)
	elif not Career.offered(game) and not Career.embed_pending(game) and not Dossier.offered(game) and Dossier.here(game) == "" and not Comms.put_away(game) and brandt_calls(game, takeable):
		var lines: Array = ui.data.liaison.reminders
		_liaison(ui, page, "face/brandt-cover", [lines[liaison_line(game, lines.size())]])
		_clear_message(ui, page)
	if Expedition.kind_of(game) != "" or not game.expedition.is_empty():
		_samples(ui, page)        # planetside from the dock too; the market has it as well
	if Aboard.talked(game):
		_alert(page, "Your last passengers saw the drive, and they're telling people. Hunters are likelier to find you until about day %d." % (game.matters.talk + data.rules.guests.days)).name = "GuestsTalk"
	RigPage.here(ui, page)
	_text(page, "Jobs on offer", true)
	offers.sort_custom(func(a, b):      # Command's first, then by kind of work
		if commands(data, a) != commands(data, b):
			return commands(data, a)
		return a.type < b.type if a.type != b.type else a.id < b.id)
	if offers.is_empty():
		_text(page, "Nothing for you here." if game.job.is_empty() else "There's no other work here at the moment.")
	elif not game.job.is_empty():
		_text(page, "You already have a job. You can take another if it fits in the hold and you can still deliver everything on time.")
	var known: String = Words.reputation(game, game.port)
	if known != "" and not offers.is_empty():
		_text(page, known).name = "Reputation"
	for offer in offers:
		if commands(data, offer):
			_text(page, "Command's job", true)
		_text(page, Words.job_name(game, offer.id), true)
		_text(page, Words.from_to(data, offer.id) + ".").name = "FromTo_" + offer.id
		_text(page, Words.brief(game, offer.id))
		_text(page, "%s %d days allowed.%s Pays %s." % [Words.profile(game, offer.id), offer.days_allowed,
			" %d crates." % offer.crates if offer.crates > 1 else (" 1 crate." if offer.crates == 1 else ""), _job_pay(offer, offer.pay)]).name = "Profile"
		if offer.has("fetch"):
			_text(page, "You have to find it yourself: %d crates of %s. You have %d. The nearest places for it: %s." % [offer.fetch.crates, Words.wanted(data, offer.fetch), Rigs.held_for(game, offer.fetch), RigPage.nearest(game, data.rigs.kinds[offer.fetch.kind].sites.keys())]).name = "FetchFrom"
		var turn: String = Words.turn(data, offer)
		if turn != "":
			_text(page, turn).name = "Turn"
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
			var owner: String = Words.the_faction(data.ports[offer.from_port].faction)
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
		_text(page, "There's a shipyard here. Go to the Shipyard tab.")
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
		_text(page, "%s: %s" % [record.name, "BROKEN" if state.broken else "patched, and it won't last"], true)
		if state.broken:
			_text(page, record.text.sign)
			if game.legal_actions().has({"type": "patch", "fault": id}):
				_chip(ui, _row(page), Words.action(game, {"type": "patch", "fault": id}), {"type": "patch", "fault": id})
			else:
				_text(page, "Your crew can patch it once you've dealt with what's in front of you.").name = "PatchLater"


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
		_text(page, "It's dark and cold, but the docking ring still works. Nobody has claimed it. To claim it, you need to roll %d or better on a die, and an unhappy crew rolls worse. If you fail, you lose a day, and somebody will notice." % station.claim_roll)
		_chip(ui, _row(page), Words.action(game, {"type": "claim"}), {"type": "claim"})
	else:
		_text(page, "This is your store. It has %d of %d crates in it. Nothing gets stolen here, but the more often you come, the more people know about it." % [Stations.stored(game, id), station.capacity])
		for good in game.cargo:
			_chip(ui, _row(page), Words.action(game, {"type": "stash", "good": good, "crates": game.cargo[good]}), {"type": "stash", "good": good, "crates": game.cargo[good]})
		for good in state.stock:
			_chip(ui, _row(page), Words.action(game, {"type": "fetch", "good": good, "crates": state.stock[good]}), {"type": "fetch", "good": good, "crates": state.stock[good]})
		for pod in game.pods:
			if Pods.can_unfit(game, pod) == "" and pod in game.loaned:
				_chip(ui, _row(page), Words.action(game, {"type": "unfit", "pod": pod}), {"type": "unfit", "pod": pod})
	_text(page, "Times you've been seen here lately: %d (more than %d gets you hunted)." % [state.traffic, station.traffic_free])
	_chip(ui, _row(page), "Leave the station", {"type": "leave"})


# Where a yard works on the ship: the recycler is repaired properly, and pods are fitted and taken off.
static func _shipyard(ui, page: Node) -> void:
	var game = ui.game
	var data = ui.data
	_text(page, "Shipyard at %s" % Words.port(data, game.port), true)
	if _busy(ui, page):
		return
	if game.yard_busy():
		_picture(page, yard_picture(game), 420)
		_yard_wait(ui, page, " Their welders are all over the hull, so nothing else can be done here until then.")
		return
	if Yards.mends(data, game.port):
		_text(page, "Repairs", true)
		var any := false
		for id in data.faults:
			var state: Dictionary = game.faults[id]
			if state.broken or state.patched:
				any = true
				if data.faults[id].picture.has("broken"):
					_picture(page, data.faults[id].picture.broken if state.broken else data.faults[id].picture.patched, 160)
				_text(page, "%s: %s" % [data.faults[id].name, "BROKEN" if state.broken else "patched, and it won't last"])
				_chip(ui, _row(page), Words.action(game, {"type": "repair", "fault": id}), {"type": "repair", "fault": id})
		if not any:
			_text(page, "Nothing aboard needs the yard at the moment.")
	if Yards.mends(data, game.port):
		_text(page, "Better parts", true)
		_picture(page, "events/yard-drive", 200)
		for id in Yards.parts(data, game.port):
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
	if not Yards.full(data, game.port) and Yards.mends(data, game.port):
		_text(page, "This is a small yard. For everything else, go to %s." % " or ".join(data.rules.full_yards.map(func(p): return Words.port(data, p))))
	if game.port in data.rules.command_return_at:
		_text(page, "This is one of Command's yards. If Command has given you a pod, you can hand it back here.")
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
			_text(page, ("It can't come off now: %s." if id in game.pods else "Cannot fit it now: %s.") % why)
		else:
			var kind: String = "unfit" if id in game.pods else "fit"
			_chip(ui, _row(page), Words.action(game, {"type": kind, "pod": id}), {"type": kind, "pod": id})


# What the ship carries and what ails it: pods, faults, any sign of one coming, and the goods in a store.
static func _ship_state(ui, page: Node, faults := true) -> void:
	var game = ui.game
	var data = ui.data
	var lines: Array = []
	if not game.pods.is_empty():
		lines.append("Fitted: %s. Bays %d of %d. Hold %d crates." % [", ".join(game.pods.map(func(id): return data.pods[id].name + (" (Command's)" if id in game.loaned else ""))), Pods.bays_used(game), Pods.bays(game), Market.hold(game)])
	for id in Faults.active_ids(game) if faults else []:
		lines.append("%s: %s" % [data.faults[id].name, data.faults[id].text.sign if game.faults[id].broken else "patched, and it won't last."])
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
	if entry.has("deck") or entry.has("hack"):
		return "%d cr if it goes well" % pay
	return "about %d cr, depending on what you choose when you arrive" % pay if entry.has("decision") else "%d cr" % pay


# The job in hand: where it stands, what comes next, and what is and is not yet earned.
static func _jobs(ui, page: Node) -> void:
	var game = ui.game
	var data = ui.data
	if Dossier.collecting(game):       # once it is all in, the file is kept in the Officers' Mess
		_file(ui, page)
	_plot(ui, page)
	_order_held(ui, page)
	_bar_work(ui, page)
	_text(page, "Delivery job in hand", true)
	if game.job.is_empty():
		_text(page, "You don't have a job." if game.voyage.is_empty() else "You don't have a job. %s There'll be work to look at then." % Plot.held(game) if game.kept_in_port() else "You don't have a job. When you're docked, you'll find some here and on the Dock page.")
		_work_here(ui, page)
		_ship_state(ui, page)
		return
	var entry: Dictionary = data.jobs[game.job.id]
	_text(page, "%s%s." % [Words.job_name(game, game.job.id), Words.load_of(game, game.job.id)])
	_text(page, Words.from_to(data, game.job.id) + ".").name = "FromTo"
	_text(page, Words.brief(game, game.job.id))
	_text(page, Words.profile(game, game.job.id))
	var risk: String = Words.risk(game, game.job.id)
	if risk != "":
		_text(page, risk)
	_text(page, "Taken on day %d. %s" % [game.job.day, Plot.due_text(game)])
	_text(page, "Pays %s, once the job is done. If you're late, you'll be paid less." % _job_pay(entry, game.job.pay))
	_job_on_map(ui, page, entry)
	for job in game.matters.get("jobs", []):
		var more: Dictionary = data.jobs[job.id]
		_text(page, "Also in hand", true)
		_text(page, "%s%s." % [Words.job_name(game, job.id), Words.load_of(game, job.id)]).name = "AlsoInHand"
		_text(page, Words.from_to(data, job.id) + ".")
		_text(page, Words.brief(game, job.id))
		_text(page, "Taken on day %d. %s" % [job.day, Plot.due_text(game, job)])
		_text(page, "Pays %d cr on delivery. If you're late, you'll be paid less." % job.pay)
		if more.has("fetch"):
			_text(page, Plot.fetch_text(game, more))
		_job_on_map(ui, page, more)
	_work_here(ui, page)
	_text(page, "Where things stand", true)
	var lines: Array = []
	var under: bool = not game.dive.is_empty()
	if not game.deciding.is_empty():
		lines.append("You have a decision to make, on the Dock page.")
	elif not game.voyage.is_empty() and game.voyage.to != game.port:
		lines.append("You're on your way from %s to %s, and you'll arrive on day %d, watch %d." % [Words.port(data, game.voyage.from), Words.port(data, game.voyage.to), 1 + game.voyage.arrive / 4, game.voyage.arrive % 4 + 1])
	else:
		lines.append("Docked at %s." % Words.port(data, game.port))
	if entry.to_port != game.port or not game.voyage.is_empty():
		lines.append("The job ends at %s." % Words.port(data, entry.to_port))
	lines += Plot.job_state(game)
	lines.append("The ship is %s." % ("under (Silent Running): go to the Helm tab" if under else "on the surface, not hiding"))
	for line in lines:
		_text(page, line)
	_ship_state(ui, page)


# The work on offer where the ship is docked, on the Jobs page too: what can be taken now, and why the rest can't.
static func _work_here(ui, page: Node) -> void:
	var game = ui.game
	if game.at != "" or not game.voyage.is_empty() or not game.deciding.is_empty() or game.vacancy != "":
		return
	var all: Array = Jobs.candidates(game)
	var legal: Array = game.legal_actions().filter(func(a): return a.type == "accept").map(func(a): return a.job)
	if all.any(func(o): return Jobs.refusal(game, o) == "" and not o.id in legal):
		return          # something else has to be settled first: the Dock page says what
	_text(page, "Work on offer at %s" % Words.port(ui.data, game.port), true).name = "WorkHere"
	if all.is_empty():
		_text(page, "There's no other work here at the moment." if not game.job.is_empty() else "There's nothing here at the moment.")
	var targets: Array = direction_targets(game, ui.data)
	for offer in all:
		_map_job(ui, page, offer, targets)


static func _stopped_picture(ui, page: Node) -> void:
	var stopped := HBoxContainer.new()
	page.add_child(stopped)
	_picture(stopped, "events/lane-adrift", 220)
	if Chances.now(ui.game).picture != "events/lane-adrift":
		_picture(stopped, Chances.now(ui.game).picture, 220)


# On a journey the Dock page only points to what is wrong aboard: it is dealt with on the Ship page.
static func _ship_note(ui, page: Node) -> void:
	var broken: Array = Faults.broken_ids(ui.game)
	if broken.is_empty() or ui.game.voyage.is_empty() or ui.game.kept_in_port():
		return
	_alert(page, "Something's broken aboard: %s. You can see to it on the Ship page while you're travelling." % ", ".join(broken.map(func(id): return ui.data.faults[id].name))).name = "ShipNote"
	_button(_row(page), "Go to the Ship page", ui.look_at.bind("tab", "Ship")).name = "ToShip"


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
	elif Chances.open(game):
		_stopped_picture(ui, page)
	elif not game.dive.is_empty():
		_picture(page, _under(ui))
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


# A cost the purse cannot meet: who to borrow from, or what to sell.
static func _short(ui, page: Node) -> void:
	var game = ui.game
	var rules: Dictionary = ui.data.rules
	_text(page, "SHORT OF CASH", true)
	_text(page, "You have a bill to pay, and you're %d cr short. You can't do anything else until you've covered it." % -game.cash)
	var row := _row(page)
	for a in Money.options(game):
		if a.type == "borrow":
			var bank: bool = a.shark == "bank"
			var got: int = rules.bank.loan if bank else rules.loan_amount
			var owe: int = Money.bank_repayment(game) if bank else Money.repayment(game)
			var days: int = rules.bank.days if bank else rules.loan_days
			_text(page, "%s: you get %d cr and owe %d cr within %d days.%s" % [Words.shark(a.shark), got, owe, days, "" if bank or not game.debts.has(a.shark) else " This is added to what you already owe them."])
			_chip(ui, row, Words.action(game, a), a)
	if not game.debts.has("bank"):
		var why: String = Money.bank_refuses(game)
		if why != "":
			_text(page, "The bank won't lend to you: %s." % why)
	var sells: Array = Money.options(game).filter(func(a): return a.type != "borrow")
	if not sells.is_empty():
		_text(page, "Or sell something:", true)
		var srow := _row(page)
		for a in sells:
			_chip(ui, srow, Words.action(game, a), a)


# The ship has dropped out of warp. What is wrong, what each choice costs, and what it does to the jobs in hand.
static func _snag(ui, page: Node) -> void:
	var game = ui.game
	var s: Dictionary = Chances.now(game)
	_text(page, s.title.to_upper(), true)
	_text(page, s.text)
	for job in Jobs.held(game):
		_text(page, "%s is due on day %d. As things stand, you'll reach %s on day %d." % [Words.job_name(game, job.id), job.day + Jobs.allowed(game, job), Words.port(ui.data, game.voyage.to), 1 + game.voyage.arrive / 4])
	var row := _row(page)
	for a in Chances.moves():
		_chip(ui, row, Words.action(game, a), a)


static func _last_call(ui, page: Node) -> void:
	_text(page, "THE TIME IS UP", true)
	_text(page, ui.data.rules.last_call_text)
	_text(page, "The Board tab has what you know about each of them. You can name anyone you like. If you're wrong, it'll cost you just as much as a wrong charge, and the spy still gets away.")
	for person in Verdict.nameable(ui.game):
		var support: Array = Strength.support(ui.game.notes, person)
		_text(page, "%s: %s" % [Words.crew(ui.data, person), "nothing against them" if support.is_empty() else Strength.LEVELS[mini(support.size(), 3)] + " (" + "; ".join(support.map(func(k): return Strength.WORDS[k])) + ")"])
		_chip(ui, _row(page), Words.action(ui.game, {"type": "name_spy", "person": person}), {"type": "name_spy", "person": person})
	_chip(ui, _row(page), Words.action(ui.game, {"type": "name_none"}), {"type": "name_none"})


static func _vacancy(ui, page: Node) -> void:
	var post: String = ui.game.vacancy
	_text(page, "You need a new %s. Choose who gets the job." % ui.data.crew[post].role, true)
	for c in ui.data.replacements[post].candidates:
		var line := HBoxContainer.new()
		page.add_child(line)
		_picture(line, "face/" + c.id, 150, 100)
		_text(line, "%s. %s" % [c.name, c.about])
		_chip(ui, _row(page), "Take on %s" % c.name, {"type": "hire", "candidate": c.id})


# The big picture while under: a warp bomb this turn (several, from a warship), the ship going under, venting heat, or lying still.
static func _under(ui) -> String:
	var game = ui.game
	if game.events.any(func(e): return e.kind == "warp_bomb"):
		return "events/warp-bombs" if game.voyage.has("patrol") else "events/warp-bomb"
	if game.dive.get("turn", 0) == 0:
		return "voyage/fold-in"
	return "voyage/vent" if ui.dive_last == "vent" else "voyage/subspace"


# The orders for silent running. The figures are in the bar above, on every tab.
static func _helm(ui, page: Node) -> void:
	var game = ui.game
	var rules: Dictionary = ui.data.rules.dive
	if game.dive.is_empty():          # not under: nothing to order here
		_text(page, "There's no hunter overhead, and nothing for you to do at the helm.")
		_journey(ui, page)
		return
	_text(page, "WAITING FOR THE DRONE" if game.dive.has("drone") else "SILENT RUNNING", true)
	var post: String = Dive.on_array(game)
	var who: String = Words.holder(game, post)
	var word: String = Words.drone_word(game, ui.dive_last)
	if word != "":
		_text(page, "%s: \"%s\"" % [who, word], true).name = "DroneWord"
	_picture(page, _under(ui), 220)      # the ship going under, or venting heat while under
	var row := HBoxContainer.new()
	page.add_child(row)
	_picture(row, "after/hidden-ship" if game.dive.has("after") else "things/drone" if game.dive.has("drone") else (("things/warship" if game.voyage.get("area", 0) == 1 or game.voyage.has("blockade") else "things/prey-patrol") if game.voyage.has("patrol") else ("things/prey-raider" if game.voyage.has("raider") else "things/hunter")), 200)
	_scene(row, "signals", [_holder(game, post)], 200)
	row.get_child(-1).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text(page, "On the EAR (the Emission Array Receiver, which is all you can hear with while you're under): %s. The crew take turns." % who)
	if game.dive.has("sun"):
		_text(page, "There's a sun close by, and it's drowning out the array. You won't learn anything by listening. An active search will work, but the hunter will hear it.")
	if game.dive.known:
		_text(page, "%s has worked out the hunter's rhythm: %s" % [who, "there's a sweep this turn." if Dive.sweeping(game) else "quiet this turn."])
		if game.dive.has("drone") and not game.dive.got:
			var turns: int = game.dive.drone - game.dive.turn
			_text(page, "The drone passes " + ("this turn. Capture it now." if turns == 0 else ("in %d turn%s." % [turns, "" if turns == 1 else "s"] if turns > 0 else "no more. It's gone.")))
	else:
		_text(page, "There's a sweep every %d turns. %s to find out which." % [rules.cycle, "Search" if game.dive.has("sun") else "Listen"])
	if game.dive.has("drone") and game.dive.got:
		_text(page, "You've got the report. Now stay hidden until the end.")
	if Troubles.possible(game):
		_text(page, "Be quiet when there's a sweep. Between sweeps, drift away, and vent if you're getting hot. If you're found, or you get too hot, you'll be forced up.")
		_proximity(ui, page)
	else:
		_text(page, "If you're found, or you get too hot, you'll be forced up. You can stay quiet the whole way through. That's safe, but it isn't free.")
	if Words.stay_under(game) != "":
		_text(page, Words.stay_under(game), true).name = "StayUnder"
	_heat(ui, page, game.dive)
	for name in Dive.orders_now(game):
		var order: Dictionary = rules.orders[name]
		var span: Vector2i = Dive.range_of(game, name)
		var noise: String = "%+d" % span.x if span.x == span.y else "%+d to %+d" % [span.x, span.y]
		_chip(ui, _row(page), "%s: %s (search %s, heat %+d)" % [order.name, Dive.band(game, name), noise, Dive.heat_of(game, name, "", Dive.sweeping(game))],
			{"type": "order", "order": name})
	_trouble(ui, page)
	if Hunt.offered(game):
		_chip(ui, _row(page), "Turn round and hunt it. Find it, then surface in front of it or behind it", {"type": "hunt"})


# How close the hunter is: further off as the ship drifts away between sweeps, closer when it is loud during one. Once there are
# warp bombs about, the chance of one goes with it.
static func _proximity(ui, page: Node) -> void:
	var away: int = ui.game.dive.get("away", 0)
	var color: Color = Color(1.0, 0.3, 0.25) if away < 0 else (Color(1.0, 0.72, 0.25) if away < 2 else Color(0.35, 0.8, 0.45))
	var where: String = "It heard you, and it's close. Drift away between sweeps." if away < 0 else ["It knows roughly where you are. Drift away between sweeps.", "You're a little way from where it's looking.", "You're well away from where it's looking.", "It's looking in the wrong place."][mini(away, 3)]
	if Troubles.noisy(ui.game):
		where = "It'll hear the noise aboard on its next sweep, and come closer. Send someone to stop it."
	var bombs: String = " Chance of a warp bomb this turn: %d%%." % Peril.bomb_percent(ui.game) if Peril.bombs_on(ui.game) else ""
	var said := _text(page, "PROXIMITY of the hunter. %s%s" % [where, bombs])
	said.name = "ProximityText"
	said.add_theme_color_override("font_color", color)
	var bar := ProgressBar.new()
	bar.name = "Proximity"
	bar.max_value = 100
	bar.value = Dive.proximity(ui.game)
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 14)
	for part in [["fill", color], ["background", Color(1, 1, 1, 0.12)]]:
		var box := StyleBoxFlat.new()
		box.bg_color = part[1]
		box.set_corner_radius_all(4)
		bar.add_theme_stylebox_override(part[0], box)
	page.add_child(bar)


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
	_text(page, kind.hint + " If you send someone, that's your turn.")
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
	_console_hint(box, crt, "You can ask me about the nations, places and people we've come across, and what we've found: " + ", ".join(ShipVoice.lore_subjects(game)) + ", and more. Ask \"who do we know?\" for the people we've met or heard of, then ask about any of them by name. Ask \"what should we do next?\" for what Command wants, or \"explain the job\" for the work in hand.")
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


# What can be asked, kept behind a light: the words show while the cursor is on it.
static func _console_hint(box: Node, crt: bool, words: String) -> void:
	var light := HintLight.new()
	light.name = "ConsoleHint"
	var title := Label.new()
	title.text = "Ship Console"
	if crt:
		Crt.style(title)
		light.dressing = Crt.style
	light.setup(title, words)
	box.add_child(light)


# One line of the console: plain page text, or green on the old screen.
static func _console_line(box: Node, crt: bool, words: String, heading := false, bright := false) -> Label:
	var label := _text(box, words, heading and not crt)
	if crt:
		Crt.style(label, heading or bright)
	return label


const INK := Color(0.86, 0.88, 0.78)
const TONES := {"warm": "Kindly", "hard": "Plainly", "wry": "Drily"}


# The Captain's diary, newest page first, and the page left open when there's something to settle.
static func _diary(ui, page: Node) -> void:
	var game = ui.game
	_text(page, "THE CAPTAIN'S DIARY", true)
	var open: Dictionary = Diary.asking(game)
	if not open.is_empty():
		_text(page, open.ask).name = "DiaryAsk"
		for n in open.lines.size():
			var button := _button(page, "%s: \"%s\"" % [TONES[open.lines[n].tone], open.lines[n].text], ui.write_diary.bind(n))
			button.name = "DiaryLine%d" % n
			button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_text(page, "Or leave it, and it'll stay unwritten.")
	var pages: Array = game.diary.pages
	var today: Dictionary = Diary.today(game)
	if not today.is_empty():
		_diary_page(ui, page, today)
	if pages.is_empty() and open.is_empty() and today.is_empty():
		_text(page, "Nothing's written here yet. The Captain writes at the end of the day, when there's something to say.")
	for n in range(pages.size() - 1, maxi(-1, pages.size() - 1 - ui.diary_pages), -1):
		_diary_page(ui, page, pages[n])
	if pages.size() > ui.diary_pages:
		_button(page, "Older pages", func(): ui.diary_pages += 20; ui.refresh()).name = "OlderPages"


static func _diary_page(ui, page: Node, p: Dictionary) -> void:
	_text(page, "\nDay %d, %s" % [p.day, "on the way to %s" % Words.port(ui.data, p.to) if p.get("to", "") != "" else Words.port(ui.data, p.port)], true)
	_text(page, p.text).add_theme_color_override("font_color", INK)


static func _notes(ui, page: Node) -> void:
	_text(page, "Your own notes on this game. They're saved as you type.", true)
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
	_text(page, "The Siebenschlaefer, cut open (not to scale). Bow to the left. Choose a room, a part or a pod.", true)
	var deck := DeckView.new()
	deck.name = "Deck"
	deck.build(ui)
	page.add_child(deck)
	if ui.part_pick == "transducer" and Moons.has_transducer(ui.game):
		_transducer_told(ui, page)
	elif ui.part_pick.begins_with("pod:") and ui.part_pick.substr(4) in ui.game.pods:
		_pod_told(ui, page, ui.part_pick.substr(4))
	elif ui.part_pick in DeckView.PARTS:
		_part_told(ui, page)
	else:
		_room_told(ui, page)
	_text(page, "Latest", true).name = "UnderShip"        # the messages go under this (main.gd)
	_parts(ui, page)
	_pods(ui, page)


static func _room_told(ui, page: Node) -> void:
	var data = ui.data
	var room: String = ui.deck_pick
	_text(page, Words.room(data, room), true)
	_text(page, data.rooms[room].holds)
	_text(page, "There's a door sensor. It logs each time the door opens, but not who went through." if room in data.spy_case.door_sensor_rooms
		else "There's no door sensor, so nothing records who comes and goes.")
	if room == "mess":
		_text(page, "The ration dispenser records everyone who takes a ration.")
	if room == "bunks":
		_text(page, "The bunk monitor records who's in bed.")
	var records: Array = data.spy_case.ship_records.values().filter(func(r): return r.room == room).map(func(r): return r.name)
	if not records.is_empty():
		_text(page, "Ship records from here: %s." % ", ".join(records))
	if room == "keel" and Gifts.has(ui.game, "mirror"):
		_text(page, "The drive in here is the one that Mirror's machines built, a grain at a time, out of our old one. It takes the ship anywhere in half the time.").name = "NewDrive"
		var pair := HBoxContainer.new()
		page.add_child(pair)
		_picture(pair, "rooms/keel-mirror", 300)
		_picture(pair, "events/case-nanobots", 300)
	else:
		_scene(page, room, [], 300)
	if room in ["mess", "captain"] and ui.game.dive.is_empty() and ui.game.deciding.is_empty() and ui.game.vacancy == "":
		_routine(ui, page, room)
	_button(_row(page), "Go to this room's records (Ship)", func():
		ui.room_pick = room
		ui.look_at("tab", "Ship"))


# Inside a pod, like a room of the ship.
static func _pod_told(ui, page: Node, id: String) -> void:
	var pod: Dictionary = ui.data.pods[id]
	_text(page, pod.name, true).name = "PodHead"
	_text(page, pod.text if Pods.ready(ui.game, id) else "It's still being fitted. " + pod.text)
	_picture(page, "rooms/pod-" + id, 300)


# The parts of the ship: as built, or the better ones that were bought.
static func _parts(ui, page: Node) -> void:
	var game = ui.game
	var ids: Array = DeckView.PARTS.keys()
	_text(page, "Parts (%d of %d are better ones)" % [ids.filter(func(id): return DeckView.owned(game, id)).size(), ids.size()], true).name = "PartsHead"
	var grid := HFlowContainer.new()
	grid.name = "Parts"
	page.add_child(grid)
	for id in ids:
		var has: bool = DeckView.owned(game, id)
		var card := Button.new()
		card.name = "Card_" + id
		card.custom_minimum_size = Vector2(218, 118)
		card.disabled = ui.part_pick == id
		card.pressed.connect(ui.look_at.bind("part_pick", id))
		DeckView._glass(card, DeckView._box(DeckView.OWNED if has else Color(0.3, 0.38, 0.46), 2 if has else 1, Color(0.09, 0.12, 0.16)))
		grid.add_child(card)
		var view := TextureRect.new()
		view.texture = DeckView.part_art(game, id)
		view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		view.position = Vector2(8, 5)
		view.size = Vector2(202, 72)
		view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(view)
		for line in [[DeckView.part_name(game, id), 78, Color(0.94, 0.95, 0.97)], ["bought" if has else "as built", 96, DeckView.OWNED if has else DeckView.PLAIN]]:
			var label := Label.new()
			label.text = line[0]
			label.position = Vector2(2, line[1])
			label.size = Vector2(214, 18)
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.add_theme_font_size_override("font_size", 13)
			label.add_theme_color_override("font_color", line[2])
			label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			card.add_child(label)
			label.size = Vector2(214, 18)          # again: the first time it was measured in the larger letters


# The transducer, the worlds it has set ringing, and the web they make once the five Moons are together.
static func _transducer_told(ui, page: Node) -> void:
	var game = ui.game
	var rung: Array = Moons.ringing(game)
	var joined: Array = Chord.released(game)
	_text(page, "The atomic resonance transducer", true)
	var pair := HBoxContainer.new()
	pair.name = "TransducerPictures"
	pair.add_theme_constant_override("separation", 10)
	page.add_child(pair)
	_picture(pair, "events/transducer", 260)
	if Chord.begun(game):
		_picture(pair, "events/moons-web", 260)
	_text(page, "The ship wound this coil itself, down in the keel. It doesn't send a signal. It pushes on the lattice, and wherever you dock, the world goes on ringing after you've left.")
	_text(page, "Worlds ringing: %d of %d." % [rung.size(), ui.data.ports.size()], true).name = "Ringing"
	var systems := {}
	for p in rung:
		var where: String = ui.data.systems[ui.data.system_of(p)].name
		systems[where] = systems.get(where, []) + [Words.port(ui.data, p) + (" (in the web)" if p in joined or Chord.freed(game) else "")]
	for where in systems:
		_text(page, "%s: %s" % [where, ", ".join(systems[where])])
	_text(page, "The wave has gone. Every world is in the web." if Chord.freed(game) else "The five Moons are pushing together. %d of 7 worlds have joined them in the web, where the lattice is strongest. The rest will follow with the wave." % joined.size() if Chord.begun(game)
		else "Moons that have gone cold and can hear each other: %d of 5. When all five can, they'll push together, and join the ringing worlds into a web." % game.moons.met.size())
	var row := _row(page)
	_button(row, "What Hollow told you", ui.open_tale.bind("after")).name = "TaleAfter"
	if Chord.begun(game):
		_button(row, "The note the lattice keeps", ui.open_tale.bind("together")).name = "TaleTogether"


# The part picked: what it does, or what could be bought in its place and where.
static func _part_told(ui, page: Node) -> void:
	var game = ui.game
	var pick: String = ui.part_pick
	var part: Dictionary = ui.data.rules.upgrades[pick]
	_text(page, DeckView.part_name(game, pick), true)
	if DeckView.owned(game, pick):
		_text(page, "%s It's yours, and it's fitted." % part.text).name = "PartText"
	else:
		var yards: Array = ui.data.ports.keys().filter(func(p): return pick in Yards.parts(ui.data, p)).map(func(p): return Words.port(ui.data, p))
		_text(page, "This is as the ship was built. A yard can fit something better: %s, for %d cr. %s You can have it done at %s." % [part.name.to_lower(), part.cost, part.text, Places.listed(yards).replace(" and ", " or ")]).name = "PartText"


# The bays, and what is fitted in them.
static func _pods(ui, page: Node) -> void:
	var game = ui.game
	var bays: int = Pods.bays(ui.game)
	_text(page, "Pods (%d of %d bays in use)" % [Pods.bays_used(game), bays], true)
	for id in game.pods:
		var row := _row(page)
		if ResourceLoader.exists("res://art/pic/pods/%s.webp" % id):
			_picture(row, "pods/" + id, 110, 200)
		_text(row, "%s%s%s. %s" % [ui.data.pods[id].name, " (lent by Command)" if id in game.loaned else "", "" if Pods.ready(game, id) else " (still being fitted)", ui.data.pods[id].text])
		_button(row, "Look inside", ui.look_at.bind("part_pick", "pod:" + id)).name = "Inside_" + id
	if game.pods.is_empty():
		_text(page, "You haven't fitted any pods. A shipyard can do it.")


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
			ui.card_kind = "after_ask" if After.can_ask(game) else ui.card_kind      # one question before play goes on
			ui.look_at("card", ui.card_kind == "after_ask")).name = "ReelEnd"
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
			ui.message = "Start a new game, or load a saved one."
			ui.refresh())
		return
	if ui.data.peril.endings.has(ui.game.ending.outcome):
		_picture(box, ui.data.peril.endings[ui.game.ending.outcome].picture, 260)
		var gone := _row(box)
		_reel_button(ui, gone)
		_button(gone, "Main menu", func():
			ui.game = null
			ui.message = "Start a new game, or load a saved one."
			ui.refresh())
		return
	if ui.game.pods.has("brig"):
		_picture(box, "places/brig", 220)
		_text(box, "This is where it ends, in the brig.", true)
	else:
		_picture(box, "events/cuffed", 220)
		_text(box, "This is where it ends, in the bunk room, in handcuffs.", true)
	var row := _row(box)
	_reel_button(ui, row)
	_button(row, "Main menu", func():
		ui.game = null
		ui.message = "Start a new game, or load a saved one."
		ui.refresh())


# The spy is off the ship. The chapter closes; the game does not.
static func closed(ui, box: Node) -> void:
	match ui.card_kind:
		"after_ask":
			AfterPages.question(ui, box)
			return
		"after":
			AfterPages.card(ui, box)
			return
		"after_close":
			AfterPages.close(ui, box)
			return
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
		_text(box, "ON THE DOCK" if ui.game.voyage.is_empty() or ui.game.voyage.to == ui.game.port else "ON THE WAY", true)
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
		var pair := HBoxContainer.new()
		pair.name = "HostPictures"
		pair.add_theme_constant_override("separation", 10)
		box.add_child(pair)
		_picture(pair, "events/parasite-close", 230)
		_picture(pair, "events/parasite-freed", 230)
		var page := ScrollContainer.new()
		page.size_flags_vertical = Control.SIZE_EXPAND_FILL
		page.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		box.add_child(page)
		var told := VBoxContainer.new()
		told.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		page.add_child(told)
		for line in Words.passenger_close(ui.game):
			_text(told, line)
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
	_picture(box, "things/drone", 220)
	_text(box, "A message drone from Command: \"Good work, Captain. The agent is off your ship. There's more you'll need to know, and more we'd like you to do. We'll be in touch.\"", true)
	_picture(box, "events/lanes-open", 220)
	_text(box, "THE LANES ARE OPEN", true)
	_text(box, "Now that the spy is gone, Command has cleared your papers. You'll find the lanes out of Grenzstern on the Map, with more systems beyond them, each with its own places, prices and work. A lane takes several days, and every stretch costs you wages, fuel and a docking fee. Pick a place in another system, and the ship will plan the route and follow it, stopping whenever it needs you.")
	_text(box, "From here on, the ship is yours to run. Keep the crew paid, fed and cheerful, and look into the enemy when Command asks you to. The rest is up to you.")
	_button(_row(box), "Carry on", func(): ui.look_at("card", false)).name = "CarryOn"


# A job delivered: said on its own card, so it is not lost among the day's news.
# Who is seen enjoying themselves on a night on the town, and at what: one of those aboard, chosen by the game's number and the day.
# About one night in three has a card; on the others there's only a line (night_notice).
# A monastery or a research station has no casino: only the quieter evenings.
static func night_out(game) -> Array:
	if Rng._fnv1a("%d:night:none:%d:%d" % [game.game_seed, game.day(), game.visit.get("extra_treat", 0)]) % 3 != 0:
		return []
	var quiet: bool = not Bar.venue(game) in ["bar", "cafe"]
	var aboard: Array = Bar.companions(game).map(func(p): return game.hired.get(p, p))
	var all: Array = game.data.night.outings.filter(func(o): return o.who in aboard and (o.quiet == 1 or not quiet))
	all.sort_custom(func(a, b): return _night_key(game, a) < _night_key(game, b))
	return all.slice(0, 1)


static func _drawn(o: Dictionary) -> bool:
	return ResourceLoader.exists("res://art/pic/night/%s-%s.webp" % [o.who, o.what])


static func _night_key(game, o: Dictionary) -> int:
	return Rng._fnv1a("%d:night:%d:%d:%s:%s" % [game.game_seed, game.day(), game.visit.get("extra_treat", 0), o.who, o.what])


const EVENINGS := {"roulette": "city", "cards": "den", "drink": "night", "sing": "farm", "dice": "city", "dominoes": "hall", "wrestle": "hall", "coffee": "cafe", "garden": "garden", "view": "watch"}      # the bar picture that suits it


# The line for a night with no card: somebody else's business.
static func night_notice(game) -> String:
	var all: Array = game.data.night.notices
	return all[Rng._fnv1a("%d:night:notice:%d" % [game.game_seed, game.day()]) % all.size()]


static func _night(ui, box: Node) -> void:
	var words: Dictionary = ui.data.night
	var opens: Array = words.opens if Bar.venue(ui.game) in ["bar", "cafe"] else words.quiet_opens
	_text(box, words.title, true)
	_text(box, opens[Rng._fnv1a("%d:night:open:%d" % [ui.game.game_seed, ui.game.day()]) % opens.size()])
	var across := HBoxContainer.new()
	across.name = "Night"
	across.size_flags_vertical = Control.SIZE_EXPAND_FILL
	across.add_theme_constant_override("separation", 16)
	box.add_child(across)
	for o in ui.done.night:
		var side := VBoxContainer.new()
		side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		across.add_child(side)
		if _drawn(o):
			_picture(side, "night/%s-%s" % [o.who, o.what], 440)
			_text(side, o.text)
			continue
		# No picture of that evening yet: where it was, and their own face beside the words.
		_picture(side, "places/market-night" if o.quiet == 1 and not EVENINGS.has(o.what) else "places/bar-" + EVENINGS.get(o.what, "night"), 340)
		var under := HBoxContainer.new()
		under.add_theme_constant_override("separation", 12)
		side.add_child(under)
		var face := _picture(under, "face/" + o.who, 150, 100)
		if face.has_node("Clip"):
			face.get_node("Clip").free()
		Clips.attach(face, "face/%s@smile" % o.who)
		_text(under, o.text)
	_text(box, ui.message)
	_button(_row(box), "Carry on", func(): ui.look_at("done", {})).name = "CarryOn"


static func job_done(ui, box: Node) -> void:
	if ui.done.has("night"):
		_night(ui, box)
		return
	if ui.done.has("duel"):
		var won: bool = ui.done.duel == "destroyed"
		_picture(box, "events/duel-" + ui.done.duel, 320)
		_text(box, "THE HUNTER IS DESTROYED" if won else "WE ARE HIT", true)
		_text(box, "Space closed on it, and nothing came out." if won else "The collapse caught your ship and threw it clear. You'll have repairs to pay for.")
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
	_text(box, {"exposed": "You lay it all out, from three directions. %s doesn't deny it. You put them off the ship." % who,
		"removed": "%s denies it right to the end. You put them off the ship all the same, and you were right." % who,
		"arrested": "%s slipped off the ship before you could name them, and reported you. The ship is seized, and you and your crew are arrested." % who}[end.outcome])
	_text(box, end.reason)
	if not end.wrong.is_empty():
		_text(box, "You wrongly accused: %s." % ", ".join(end.wrong.map(func(p): return data.crew[p].name)))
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
			_choir_told(ui, page)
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
		["Ask how you'd recognise each of them: %d of %d described" % [count.call("ask_about"), crew], count.call("ask_about") >= crew, "Crew"],
		["Inspect where things happened: %d of %d rooms" % [looked, asked.size()], not asked.is_empty() and looked == asked.size(), "Ship"],
		["Read door logs and records", count.call("read_door") > 0 and count.call("read_record") > 0, "Ship"],
		["Check the records for tampering", count.call("read_integrity") > 0, "Ship"],
		["Ask where they were", count.call("ask_where") > 0, "Crew"],
		["Ask who they saw, and who passed", count.call("ask_saw") > 0, "Crew"],
		["Search lockers: %d of %d" % [count.call("search"), crew], count.call("search") >= crew, "Crew"],
		["Confront someone with what you've found", count.call("confront") > 0, "Crew"],
	]
	_text(page, "What you can do", true)
	for item in items:
		var row := HBoxContainer.new()
		page.add_child(row)
		_button(row, "Go", ui.look_at.bind("tab", item[2]))
		var label := Label.new()
		label.text = ("[done]  " if item[1] else "[    ]  ") + item[0]
		row.add_child(label)


# Said before any fight the Captain can still avoid: losing one with a hurt crew is the end.
static func _tired_note(ui, page: Node) -> void:
	if Peril.tired(ui.game):
		_text(page, "Your crew are still hurt from the last fight, and won't be themselves until day %d. They'll start with half their strength, and they won't last long. If you lose this one, you won't get away." % Peril.rested_on(ui.game)).name = "TiredWarning"


# Aboard a Snared ship. Each choice says what it costs before it is made.
static func _boarding(ui, page: Node) -> void:
	var scene: Dictionary = Jobs.scene(ui.game)
	_text(page, "BOARDING: %s." % ui.data.jobs[ui.game.job.id].boarding.target, true)
	_text(page, scene.situation)
	for i in scene.options.size():
		var option: Dictionary = scene.options[i]
		var facts: Array = []
		if option.has("roll_needed"):
			facts.append("you need to roll %d or better on a die%s; if you don't, it takes a day" % [option.roll_needed, " (yours: -1)" if ui.game.morale <= 2 else ""])
		if option.has("watches"):
			facts.append("takes a day, and the hunters notice")
		if option.get("abort", false):
			facts.append("the job is lost")
		if option.get("loot", false):
			facts.append("you have room for %d crates" % maxi(0, Market.space(ui.game)))
		if option.get("victim", false):
			facts.append("they will remember it")
		if option.get("morale", 0) < 0:
			facts.append("the crew won't like it")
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
		_text(page, "You're %d days late, so your pay is cut by %d%%." % [game.deciding.late, mini(100, game.deciding.late * ui.data.rules.late_percent_per_day)])
	_text(page, "%s. There are %d cards face down. Your chances are %s." % [kind.title, d.good + d.bad, Deck.band(game)], true).name = "DeckBand"
	_text(page, "Some of the cards are good and some are bad. Cross them out until only one kind is left. If the good ones are left, you're paid %d cr. If the bad ones are, you aren't paid, and you owe %d cr." % [Jobs.scaled(ui.data.jobs[game.job.id].pay, game.job.scale), ui.data.jobs[game.job.id].deck.fail_cost])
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
		_text(page, "You're %d days late, so your pay is cut by %d%%." % [game.deciding.late, mini(100, game.deciding.late * ui.data.rules.late_percent_per_day)])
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
			facts.append("the crew won't like it")
		if option.roll_needed > 0:
			var bonus: int = ui.data.rules.risk_bonus if game.day() <= game.nerve_until else 0
			var low: int = 1 if game.morale <= 2 else 0
			facts.append("you need to roll %d or better on a die (yours: %+d)" % [option.roll_needed, bonus - low])
			var fail: Array = []
			if option.fail_cost > 0:
				fail.append("fined %d cr" % option.fail_cost)
			fail.append("still paid" if option.paid_on_fail else "not paid")
			if not option.standing_fail.is_empty():
				fail.append(_mind(option.standing_fail))
			facts.append("if it goes wrong: " + ", ".join(fail))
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
		chart.picked_port = ui.port_pick
		chart.picked.connect(ui.show_system)
		_text(page, "The lanes. Point at a system to see the places in it, or click it for its map.", true)
		page.add_child(chart)
		_text(page, _whereabouts(ui)).name = "Whereabouts"
		var out := _row(page)
		_map_back(ui, out)
		_button(out, "Back to the system map", ui.look_at.bind("map_lanes", false)).name = "SystemMap"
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
		if view.system() != view.own_system():
			_text(page, _whereabouts(ui)).name = "Whereabouts"
		var turn := _row(page)
		_map_back(ui, turn)
		if game.lanes_open():
			_button(turn, "Zoom out: all lanes", ui.look_at.bind("map_lanes", true)).name = "ZoomOut"
		if view.system() != view.own_system():
			_button(turn, "Where the ship is", ui.show_system.bind(view.own_system())).name = "Home"
	_course(ui, page)
	_text(page, "White: your ship. Orange: where your job goes. Pale yellow: where the jobs you can take at %s go. Green: work from the bar. Red: where you can pay a debt. A red lane, or a red ring round a system: a blockade. A yellow sun marks a route that passes close to one." % Words.port(ui.data, game.port))
	if not game.job.is_empty():
		_text(page, "%s. %s. %s" % [Words.job_name(game, game.job.id), Words.from_to(ui.data, game.job.id), Plot.due_text(game)])
	for who in game.debts:
		var where: String = "anywhere" if who == "bank" else "at " + Words.places(ui.data, ui.data.rules.repay_at[who])
		_text(page, "%s: %d cr by day %d, paid %s." % [Words.shark(who), game.debts[who].owed, game.debts[who].due, where])


# The way back to the job, for a map opened with "Show on map".
static func _map_back(ui, row: Node) -> void:
	if not ui.map_back.is_empty():
		var tab: String = ui.map_back.tab
		_button(row, "Back to the job" if tab in ["Dock", "Jobs", "Bar"] else "Back to the %s page" % tab, ui.leave_map).name = "MapBack"


# Where the ship is and where the place picked is, in words, for when they are not on one map.
static func _whereabouts(ui) -> String:
	var game = ui.game
	var data = ui.data
	var at := "Your ship is at %s, in %s." % [Words.port(data, game.port), data.systems[data.system_of(game.port)].name]
	if not game.voyage.is_empty() and game.voyage.to != game.port:
		at = "Your ship is on its way to %s, in %s." % [Words.port(data, game.voyage.to), data.systems[data.system_of(game.voyage.to)].name]
	if ui.port_pick != "" and ui.port_pick != game.port:
		at += " The place you're looking at is %s, in %s." % [Words.port(data, ui.port_pick), data.systems[data.system_of(ui.port_pick)].name]
	return at


static func _course(ui, page: Node) -> void:
	_selected(ui, page)
	if ui.port_pick != "" and ui.port_pick != ui.game.port and ui.game.deciding.is_empty():
		_jobs_to(ui, page, ui.port_pick)        # below the order to set out, so that button keeps its place
	if ui.port_pick != "" and not _silent_first(ui):
		_run_silent(ui, page)
	_place(ui, page, ui.port_pick if ui.port_pick != "" else ui.game.port)
	_jobs_by_place(ui, page)
	_destinations(ui, page)


# What the place picked is like (core/places.gd); with none picked, the one the ship is at.
static func _place(ui, page: Node, port: String) -> void:
	if ui.map_system != "" and ui.port_pick == "":        # looking at another system: that is told instead
		_text(page, Places.system_line(ui.data, ui.map_system)).name = "SystemAbout"
		return
	var lines: Array = Places.about(ui.game, port)
	_text(page, lines[0], true).name = "PlaceAbout"
	_text(page, "\n".join(lines.slice(1)))
	var rig: String = Rigs.kind_at(ui.data, port)
	if rig != "":
		_text(page, ui.data.rigs.kinds[rig].map).name = "PlaceRig"


# Where the jobs on offer here go, a button for each place, those in the Captain's direction first.
static func _jobs_by_place(ui, page: Node) -> void:
	var game = ui.game
	var going: Dictionary = MapView.offers(game)
	if going.is_empty():
		return
	var targets: Array = direction_targets(game, ui.data)
	var places: Array = going.keys()
	var toward := {}
	for p in places:
		toward[p] = JobHints.direction(game, p, targets)
	places.sort_custom(func(a, b): return a < b if (toward[a] == "") == (toward[b] == "") else toward[a] != "")
	_text(page, "Where the jobs you can take at %s go" % Words.port(ui.data, game.port), true).name = "JobsByPlace"
	for p in places.filter(func(q): return toward[q] != ""):
		_text(page, toward[p])
	var row := _row(page)
	for p in places:
		_pick(ui, row, "%s: %s%s" % [Words.port(ui.data, p), MapView.counted(going[p]), " (your direction)" if toward[p] != "" else ""], "port_pick", p)


static func _destinations(ui, page: Node) -> void:
	var game = ui.game
	var row := _row(page)
	for place in ui.data.ports:
		if game.can_sail(game.port, place, true):
			_pick(ui, row, Words.port(ui.data, place) + (" (blockade: run silent)" if World.picketed(game, game.port, place) else ""), "port_pick", place)
	if game.lanes_open():
		for id in game.states:
			if game.states[id].id != "":
				var news: String = "News: " + ui.data.states[game.states[id].id].headline % ui.data.systems[id].name
				if World.blockaded(game, id):
					_alert(page, news + " You can still get in or out by running silent. It should be over by about day %d. There's well-paid work for a ship that can do it, at %s." % [game.states[id].until, " and ".join(Jobs.blockade_work(game, id).map(func(p): return Words.port(ui.data, p)))])
				else:
					_text(page, news)
		_text(page, "Farther away, over the lanes:")
		var systems := _row(page)
		for id in ui.data.systems:
			if id != ui.data.system_of(game.port):
				_pick(ui, systems, ui.data.systems[id].name, "route_system", id)
		if ui.route_system != "" and ui.data.systems.has(ui.route_system):
			_picture(page, "systems/" + ui.route_system, 180)
			_text(page, "%s: %s." % [ui.data.systems[ui.route_system].name, ui.data.systems[ui.route_system].sovereign])
			_text(page, ui.data.places.systems[ui.route_system])
			var places := _row(page)
			for place in ui.data.systems[ui.route_system].ports:
				_pick(ui, places, Words.port(ui.data, place), "port_pick", place)


# The places that work already in hand goes to: the jobs held, the story's tasks, and Command's brief on a leader.
static func direction_targets(game, data) -> Array:
	var out: Array = []
	for job in Jobs.held(game):
		var near: String = Rigs.source(game, data.jobs[job.id])
		out.append({"port": near, "label": "you have %s to find" % data.rigs.kinds[data.jobs[job.id].fetch.kind].tag} if near != "" else {"port": data.jobs[job.id].to_port, "label": "you have a delivery to make"})
	for item in Plot.plot_items(game, data):
		if item.port != "":
			out.append({"port": item.port, "label": "you have a task (%s)" % item.title})
	var leader: Dictionary = Dossier.leader(game)
	if not leader.is_empty():
		out.append({"port": leader.port, "label": "you have Command's brief to follow"})
	for mark in MapView.wanted(game):          # everything else the Map flags: whatever it shows as business is a direction to go in
		if mark.colour != MapView.DEBT and not out.any(func(t): return t.port == mark.port):
			out.append({"port": mark.port, "label": "you have something to do"})
	var ways: Dictionary = Routes.ways(game) if not out.is_empty() else {}
	for t in out:
		t["path"] = ways.get(t.port, [])
		t["ways"] = ways          # for the jobs that go further than this
	return out


# The jobs that can be taken where the ship is and end at the place picked, to take from the Map; then those that go the same way.
static func _jobs_to(ui, page: Node, to: String) -> void:
	var game = ui.game
	if game.at != "" or not game.voyage.is_empty():
		return
	var from: String = Words.port(ui.data, game.port)
	var there: String = Words.port(ui.data, to)
	var all: Array = Jobs.candidates(game)
	var straight: Array = all.filter(func(o): return o.to_port == to)
	var targets: Array = direction_targets(game, ui.data)
	_text(page, "Jobs from %s to %s" % [from, there], true).name = "JobsTo"
	if straight.is_empty():
		_text(page, "There are none at the moment. If anyone at %s has work, you'll hear about it when you dock there." % there).name = "NoJobsTo"
	for offer in straight:
		_map_job(ui, page, offer, targets)
	var ways: Dictionary = Routes.ways(game)
	var along: Array = all.filter(func(o): return o.to_port != to and (o.to_port in ways.get(to, []) or to in ways.get(o.to_port, [])))
	if along.is_empty():
		return
	_text(page, "Other jobs from %s that go the same way" % from, true).name = "JobsAlong"
	for offer in along:
		_map_job(ui, page, offer, targets)


static func _map_job(ui, page: Node, offer: Dictionary, targets: Array) -> void:
	var game = ui.game
	var why: String = Jobs.refusal(game, offer)
	_text(page, "%s. %s: %d days allowed, %d cr." % [Words.job_name(game, offer.id), Words.from_to(ui.data, offer.id), offer.days_allowed, offer.pay]).name = "MapJob_" + offer.id
	var toward: String = JobHints.direction(game, offer.to_port, targets)
	if toward != "":
		_text(page, toward, true)
	if why == "":
		_chip(ui, _row(page), "Take it", {"type": "accept", "job": offer.id}).name = "MapTake_" + offer.id
	else:
		_text(page, "Not now: %s." % why)


# The picture for what the yard is doing: each pod has its own.
static func yard_picture(game) -> String:
	var own: String = "events/yard-%s" % game.visit.get("yard_pod", game.visit.get("yard_job", "work"))
	return own if ResourceLoader.exists("res://art/pic/%s.webp" % own) else "events/yard-work"


# The yard at work on a docked ship: what on, until when, and the way to pass the time. True if it is.
static func _yard_wait(ui, page: Node, more := "") -> bool:
	var game = ui.game
	if not game.yard_busy() or not game.deciding.is_empty() or not game.fight.is_empty():
		return false
	_text(page, Plot.yard(game) + more, true).name = "YardBusy"
	_chip(ui, _row(page), "Wait until the yard has finished", {"type": "wait", "watches": game.visit.yard - game.watch}).name = "YardWait"
	return true


# What it takes to reach the place picked, and the orders to set out.
static func _selected(ui, page: Node) -> void:
	var game = ui.game
	if _busy(ui, page) or _yard_wait(ui, page, " You can set out after that."):
		return
	var to: String = ui.port_pick
	if to == "" or to == game.port:
		_text(page, "Pick a destination.")
		return
	_text(page, "Reactant costs %d cr a day here. The tanks are filled up when you leave." % Money.fuel(game, game.port))
	if not game.can_sail(game.port, to):
		var path: Array = Routes.plan(game, to)
		if path.is_empty():
			_text(page, "You can't get to %s from here.%s" % [Words.port(ui.data, to), "" if game.lanes_open() else " The lanes between systems are closed to you until the spy is off the ship."])
			return
		var sum: Dictionary = Routes.summary(game, path)
		_text(page, "Route to %s: %s. It takes %d days, and costs about %d cr in wages, fuel and docking fees." % [Words.port(ui.data, to), " then ".join(path.map(func(p): return Words.port(ui.data, p))), sum.days, sum.cost])
		var yards: Array = path.slice(0, path.size() - 1).filter(func(p): return Yards.mends(ui.data, p))
		if not yards.is_empty():
			_text(page, "You'll pass %s, which has a shipyard. If anything's broken, the ship will wait there for you." % Words.port(ui.data, yards[0]))
		_blockade_lines(ui, page, path)
		if World.picketed(game, game.port, path[0]) and not Jobs.can_run_dark(game, path[0]):
			_text(page, "You can't run silent on this leg, because there's a ship or a drone to meet on the way. Do that another way first, or give up the job.")
			return
		var label: String = "Run silent to %s, through the blockade" % Words.port(ui.data, to)
		if path.size() > 1:
			label = "%s to %s, on the way to %s" % ["Run silent" if World.picketed(game, game.port, path[0]) else "Go", Words.port(ui.data, path[0]), Words.port(ui.data, to)]
			_text(page, "The ship will go on from each stop by itself. If anything needs you on the way, press Carry on afterwards, on the Dock page.")
		if Jobs.dark_reason(game, to) in ["taking", "choir", "smuggling", "contraband", "closed", "window", "watching"]:
			_text(page, "You have a reason to arrive at %s unseen." % Words.port(ui.data, to))
			var quiet := _button(_row(page), "Follow the route, and run silent on the last leg", ui.follow.bind(path, true))
			quiet.name = "FollowRouteDark"
			_tint(quiet, SILENT[0], SILENT[1])
			_text(page, "Or go openly, and they'll see you arrive:").name = "Openly"
		var go := _button(_row(page), label, ui.follow.bind(path))
		go.name = "FollowRoute"
		if World.picketed(game, game.port, path[0]):
			_tint(go, SILENT[0], SILENT[1])
		return
	var days: int = Fuel.days(game, game.port, to)
	_text(page, "%s: %d days, %d cr (wages, fuel and docking fees)." % [Words.port(ui.data, to), days, _fare(game, to)])
	if Fuel.stop_days(game, game.port, to) > 0:
		_text(page, "It's too far for one tank of fuel, so you'll spend a day at a depot on the way. With an extended fuel tank, from a shipyard, you could go straight through.")
	if Dive.near_sun(ui.data, game.port, to):
		_text(page, "This route passes close to a sun. If you have to hide there, listening won't tell you anything.")
	if Jobs.intercepting(game, to):
		_text(page, "Halfway there, you'll go under and wait for the drone.")
	if _silent_first(ui):
		_run_silent(ui, page)
		_text(page, "Or go openly, and they'll see you arrive:").name = "Openly"
	_chip(ui, _row(page), "Set course for %s" % Words.port(ui.data, to), {"type": "travel", "to": to})


# With people aboard, the crew say what going under would cost. It's the Captain's choice (core/aboard.gd).
static func guests_advice(game) -> String:
	var who: String = Jobs.navigator(game)
	var said := "We've passengers aboard, Captain, and they don't know about the drive. If we go under, they'll see it, and they'll talk. We'd have hunters after us for weeks. I'd stay in the open, and out-jump anything that comes."
	if Aboard.guests(game).all(func(j): return j.has("seen")):
		said = "They've already seen the drive, Captain. There's no hiding it from them now, so we may as well use it."
	return "%s: \"%s\"" % [Words.person(game.data, who) if who != "" else "The Navigator", said]


# With a reason to arrive unseen, the silent run comes before the open one, and the difference is said.
static func _silent_first(ui) -> bool:
	return Jobs.can_run_dark(ui.game, ui.port_pick) and Jobs.dark_reason(ui.game, ui.port_pick) != ""


# Why part of the route has to be run silent: who is holding the lane, and for how long, so that waiting is a choice too.
static func _blockade_lines(ui, page: Node, path: Array) -> void:
	var game = ui.game
	var from: String = game.port
	var told := {}
	for p in path:
		if World.cordon(game, from, p):
			told["Haldmark's warships are holding the lane from %s to %s. No ship may pass, but yours can run silent and slip through." % [Words.port(ui.data, from), Words.port(ui.data, p)]] = true
		elif World.sealed(game, from, p):
			var shut: String = ui.data.system_of(p) if World.blockaded(game, ui.data.system_of(p)) else ui.data.system_of(from)
			told["%s is under blockade, so the lane from %s to %s is closed until about day %d. You can wait for it to open, or run silent and slip through." % [ui.data.systems[shut].name, Words.port(ui.data, from), Words.port(ui.data, p), game.states[shut].until]] = true
		from = p
	for line in told:
		_alert(page, line).name = "BlockadeWhy"
	if not told.is_empty():
		_text(page, "The ship will go under by itself when it reaches that lane. A hunter will come looking, and it may be a warship. %sIf it finds you, you'll have to out-jump it." % ("It'll drop warp bombs to shake you out. " if Peril.bombs_on(game) else ""))


# Going there unseen, where the place picked is one leg away.
static func _run_silent(ui, page: Node) -> void:
	var game = ui.game
	var to: String = ui.port_pick
	if to == "" or to == game.port or game.at != "" or not game.deciding.is_empty() or not game.voyage.is_empty() or game.yard_busy() or not game.can_sail(game.port, to):
		return
	if Jobs.can_run_dark(game, to):
		var reason: String = Jobs.dark_reason(game, to)
		var told := {"closed": "%s's market is closed to you. If you run silent, you can get to its black market.", "smuggling": "You don't want to be seen arriving with this job. If you run silent to %s, you won't be inspected.",
			"contraband": "You have goods aboard that an inspector would seize. If you run silent to %s, you won't be inspected.",
			"taking": "The person you want is at %s, behind guards. You'll never reach them if they see you dock. Run silent, and come in unseen.",
			"watching": "The ship you're looking for won't stop at %s if it sees you there. If you run silent, you can watch from hiding.",
			"window": "%s is one of the seven worlds. You have to arrive unseen, so run silent.",
			"blockade": "Haldmark's warships are across the way to %s. You'll only get through if you run silent.",
			"choir": "The Choir take relics at every lock in Choir's Vigil. If you run silent to %s, you can keep yours.",
			"": "You have nothing to hide at %s. Running silent there would upset the crew and attract hunters."}
		_text(page, (told[reason] % Words.port(ui.data, to)) + " You'll be hiding all the way in. If a hunter finds you, you'll have to come up and deal with it before you can go back under.")
		if reason != "" and not Jobs.jammed(game):
			var who: String = Jobs.navigator(game)
			_text(page, "%s: \"We haven't got a signals jammer, Captain. If we have to come up, a hunter could call its friends. %s\"" % [Words.person(ui.data, who) if who != "" else "The Navigator", "The yard here can fit one." if Upgrades.offered(game, "signals_jammer") else "It's worth getting one from a shipyard."]).name = "WantJammer"
		if Aboard.carrying(game):
			_text(page, guests_advice(game)).name = "GuestsDark"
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
		_text(page, "A trader leans over from the next stall. \"You want a round that pays? Take %s. You'd make about %d cr a crate, there and back, in %d days. If prices hold. Don't come shouting at me if they don't.\"" % [", then ".join(steps), loop.per_crate, loop.days])
		return
	var tip: Dictionary = Bar.tip(game)
	if not tip.is_empty():
		_text(page, "\"You know they'll pay more for %s at %s?\" says a traveller, eating something on a stick. \"%d a crate, and it's %d here. If prices hold.\"" % [Words.good(data, tip.good), Words.port(data, tip.to), tip.sell, tip.buy])
	elif not loop.is_empty():
		var leg: Dictionary = loop.legs[0]
		_text(page, "One of the traders says you could make a little money taking %s to %s and back." % [Words.good(data, leg.good).to_lower(), Words.port(data, leg.to)])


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
		_text(page, "Nobody here will trade with you.")
		return
	_cry(ui, page, "vendors")
	_traveller(ui, page)
	_stalls(ui, page)
	RigPage.here(ui, page)
	_samples(ui, page)


# The prices, as a lit board: a row for each good, what it costs and fetches here beside the usual price, what is aboard, and the buttons.
const BOARD := [["Goods", 96], ["To buy here", 104], ["To sell here", 104], ["Aboard", 88], ["Best seen elsewhere", 104], ["", 208]]      # as wide as the page is at 1280
const CHEAP := Color(0.45, 0.95, 0.6)
const PAYS := Color(1.0, 0.8, 0.35)
const GLOW := Color(0.45, 0.85, 1.0)


static func _stalls(ui, page: Node) -> void:
	var game = ui.game
	var here: String = ui.data.system_of(game.port)
	var cheap: Array = []
	var pays: Array = []
	var rows: Array = []
	for good in ui.data.goods:
		var r := {"good": good, "buy": Market.price(game, good, "buy"), "sell": Market.price(game, good, "sell"),
			"usual_buy": Market.average(ui.data, good, "buy", here), "usual_sell": Market.average(ui.data, good, "sell", here)}
		r["cheap"] = r.buy * 100 <= r.usual_buy * 95
		r["pays"] = r.sell * 100 >= r.usual_sell * 105
		if r.cheap:
			cheap.append(Words.good(ui.data, good).to_lower())
		if r.pays:
			pays.append(Words.good(ui.data, good).to_lower())
		rows.append(r)
	_text(page, "Free hold: %d crates." % Market.space(game), true)
	if not cheap.is_empty():
		_text(page, "Cheap here: %s." % Places.listed(cheap)).add_theme_color_override("font_color", CHEAP)
	if not pays.is_empty():
		_text(page, "Sells well here: %s." % Places.listed(pays)).add_theme_color_override("font_color", PAYS)
	var board := VBoxContainer.new()
	board.name = "Board"
	board.add_theme_constant_override("separation", 2)
	page.add_child(board)
	var top := _board_row(board, Color(0.10, 0.28, 0.40, 0.95))
	for column in BOARD:
		_board_cell(top, column[1], [[column[0], GLOW, 15]])
	for r in rows:
		var held: int = game.cargo.get(r.good, 0)
		var row := _board_row(board, Color(0.05, 0.20, 0.15, 0.9) if r.cheap else (Color(0.20, 0.15, 0.05, 0.9) if r.pays else Color(0.04, 0.10, 0.16, 0.85)))
		row.name = "Good_" + r.good
		var legal: String = ui.data.goods[r.good].legal
		_board_cell(row, BOARD[0][1], [[Words.good(ui.data, r.good), Color.WHITE, 16]] + ([] if legal == "legal" else [[legal, Color(1.0, 0.55, 0.45), 13]]))
		_board_cell(row, BOARD[1][1], [["%d cr" % r.buy + ("  cheap" if r.cheap else ""), CHEAP if r.cheap else Color.WHITE, 16], ["usually %d" % r.usual_buy, DIM, 13]])
		_board_cell(row, BOARD[2][1], [["%d cr" % r.sell + ("  high" if r.pays else ""), PAYS if r.pays else Color.WHITE, 16], ["usually %d" % r.usual_sell, DIM, 13]])
		_board_cell(row, BOARD[3][1], [["%d" % held, Color.WHITE, 16], ["paid %d each" % (game.cargo_cost[r.good] / held), DIM, 13]] if held > 0 else [["none", DIM, 15]])
		var best: Dictionary = Market.best_seen(game, r.good)
		_board_cell(row, BOARD[4][1], [["none yet", DIM, 15]] if best.is_empty() else [["%d cr" % best.price, PAYS if best.price > r.buy else Color.WHITE, 16], ["at %s" % Words.port(ui.data, best.at), DIM, 13]])
		var chips := HBoxContainer.new()
		chips.custom_minimum_size.x = BOARD[5][1]
		chips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(chips)
		for side in ["buy", "sell"]:
			var most: int = Market.can_buy(game, r.good) if side == "buy" else Market.can_sell(game, r.good)
			for n in ([1, most] if most > 1 else ([1] if most == 1 else [])):
				_chip(ui, chips, "%s %d" % [side.capitalize(), n], {"type": side, "good": r.good, "crates": n}).add_theme_font_size_override("font_size", 14)
	_text(page, "\"Usually\" is the average across %s. The best price elsewhere is the most you've seen anyone pay for it, on your own visits." % ui.data.systems[here].name)


const DIM := Color(0.62, 0.72, 0.80)


static func _board_row(board: Node, colour: Color) -> HBoxContainer:
	var panel := PanelContainer.new()
	var look := StyleBoxFlat.new()
	look.bg_color = colour
	look.border_color = Color(GLOW, 0.35)
	look.border_width_bottom = 1
	look.border_width_left = 3
	look.set_content_margin_all(5)
	look.content_margin_left = 10
	panel.add_theme_stylebox_override("panel", look)
	board.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)
	return row


# A column's worth of lines, each [words, colour, size].
static func _board_cell(row: Node, width: int, lines: Array) -> void:
	var cell := VBoxContainer.new()
	cell.custom_minimum_size.x = width
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cell.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cell.add_theme_constant_override("separation", -3)
	row.add_child(cell)
	for line in lines:
		var label := _text(cell, line[0])
		label.add_theme_color_override("font_color", line[1])
		label.add_theme_font_size_override("font_size", line[2])


# The bar: a round at a time, and the jobs heard of here.
static func _bar(ui, page: Node) -> void:
	var game = ui.game
	var venue: Dictionary = Bar.venue_info(game)
	_text(page, venue.title % Words.port(ui.data, game.port), true)
	if not Career.offered(game):
		_buoy(ui, page)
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
		_text(page, "Nobody has anything else to tell you this time." if game.visit.get("rounds", 0) >= ui.data.bar.rounds_per_visit else "You can't afford a round.")
	for post in Losses.empty_posts(game):
		_text(page, "You need a new %s. These people are looking for a ship:" % ui.data.crew[post].role)
		var hands := _row(page)
		for c in Losses.looking(game, post):
			_chip(ui, hands, Words.action(game, {"type": "sign_on", "post": post, "candidate": c.id}), {"type": "sign_on", "post": post, "candidate": c.id}).tooltip_text = c.about
	var sell := Losses.for_hire(game)
	if sell != "":
		var offer: Dictionary = Losses.merc(ui.data, sell)
		_text(page, "There's a mercenary looking for work: %s. %s They're not as good as your own crew." % [offer.name, offer.about])
		if game.cash >= ui.data.bar.merc_fee:
			_chip(ui, _row(page), Words.action(game, {"type": "hire_merc", "who": sell}), {"type": "hire_merc", "who": sell})
	if game.legal_actions().has({"type": "treat"}):
		_text(page, "The crew would love a night out, if you're paying.")
		_chip(ui, _row(page), "Take the crew out for the night (%d cr): better morale, and some trust back" % ui.data.rules.treat_cost, {"type": "treat"})
	for id in Bar.mendable(game):
		_text(page, "%s: %s. Someone here could mend it, for a price." % [ui.data.faults[id].name, "BROKEN" if game.faults[id].broken else "patched, and it won't last"])
		_chip(ui, _row(page), Words.action(game, {"type": "repair", "fault": id}), {"type": "repair", "fault": id})
	_warrants(ui, page)
	_traces(ui, page)
	var sites: Array = game.heard.filter(func(id): return id.begins_with("relic:")).map(func(id): return Words.port(ui.data, id.trim_prefix("relic:")))
	var targets: Array = direction_targets(game, ui.data)
	if not sites.is_empty():
		if game.career.get("id", "") == "relics" or game.known.keys().any(func(id): return Expedition.kind_of_item(ui.data, id) == "relic"):
			_text(page, "You've heard there are relics at: %s." % ", ".join(sites))
			_your_way(ui, page, game.heard.filter(func(id): return id.begins_with("relic:")).map(func(id): return id.trim_prefix("relic:")), targets)
		else:      # not this Captain's trade: one old story at a time
			_text(page, "You've heard about relics at %s." % sites[game.day() / Notices.TURN_DAYS % sites.size()])
	for id in game.heard:
		if not id.begins_with("relic:") and ui.data.jobs[id].from_port == game.port:
			_text(page, "You heard about a job here. %s. It's on the Dock page." % Words.from_to(ui.data, id))
			_your_way(ui, page, [ui.data.jobs[id].to_port], targets)


# Bar work that leads where the Captain is going anyway: for a job in hand, a task of the story, or the route being followed.
static func _your_way(ui, page: Node, places: Array, targets: Array) -> void:
	for line in JobHints.any_of(ui.game, places, ui.route, targets):
		_text(page, line, true).name = "BarHint"


# A ship to follow: the work on offer here, and the one in hand.
static func _traces(ui, page: Node) -> void:
	var game = ui.game
	var offer := Tracking.offered(game)
	if not offer.is_empty():
		_text(page, "Follow the %s, because %s. You'll be paid %d cr when you come back and tell your client, within %d days." % [offer.ship, offer.why, Tracking.worth(game, offer.pay), ui.data.tracking.days], true)
		_your_way(ui, page, offer.stops, direction_targets(game, ui.data))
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
			_text(page, "You'll choose who goes with you first. Your target will have friends, and will make a run for it if things go badly.")
			_chip(ui, _row(page), Words.action(game, {"type": "seize"}), {"type": "seize"})
	if not game.prisoner.is_empty():
		_prisoner_in_hand(ui, page)
		if Bounty.can_deliver(game):
			_chip(ui, _row(page), Words.action(game, {"type": "deliver"}), {"type": "deliver"})


static func _offer(ui, page: Node, offer: Dictionary) -> void:
	var game = ui.game
	if offer.is_empty():
		return
	var targets: Array = direction_targets(game, ui.data)
	var pay: int = Bounty.offer_pay(game, offer)
	var days: int = offer.get("days", ui.data.bounty.days)
	var which: String = Bounty.kind(offer)
	if which == "snatch":
		_text(page, "Illegal: %s, who %s. You'll be paid %d cr to bring them here unharmed, within %d days. People will see you do it." % [offer.name, offer.crime, pay, days], true)
	elif which == "mark":
		_text(page, "Illegal, and it's murder: %s, who %s. You'll be paid %d cr when it's done and you come back here, within %d days." % [offer.name, offer.crime, pay, days], true)
	else:
		_text(page, "Wanted alive: %s, who %s. You'll be paid %d cr for bringing them here, within %d days." % [offer.name, offer.crime, pay, days], true)
	_your_way(ui, page, offer.hides, targets)
	var choices := _row(page)
	if not Bounty.can_hold(game, offer):
		_text(page, "You'd need a mercenary aboard." if which == "mark" else "Nobody will give you this one unless you have a brig. A shipyard can fit one.")
	else:
		if which == "" and not Pods.has(game, "brig"):
			_text(page, "You don't have a brig, so they'd have to stay in the bunk room, and they might get away.")
		_chip(ui, choices, Words.action(game, {"type": "take_warrant", "warrant": offer.id}), {"type": "take_warrant", "warrant": offer.id})
	if offer.get("command", false):
		_text(page, "This is one of Command's own people, and Command sent you out here. If you do it, they'll remember. If you warn them, they'll remember that too.")
		_chip(ui, choices, Words.action(game, {"type": "report_warrant"}), {"type": "report_warrant"})


static func _warrant_in_hand(ui, page: Node) -> void:
	var game = ui.game
	var w := Bounty.entry(game, game.warrant.id)
	var seen: String = Words.port(ui.data, w.hides[game.warrant.seen_a])
	if game.warrant.seen_b != game.warrant.seen_a:
		seen += " or " + Words.port(ui.data, w.hides[game.warrant.seen_b])
	_text(page, "%s: %s. Last heard of at %s. They move on every %d days. Bring them to %s by day %d." % [{"": "Wanted", "snatch": "To be taken", "mark": "The mark"}[Bounty.kind(w)], w.name, seen, ui.data.bounty.move_days, Words.port(ui.data, w.from), game.warrant.day + w.get("days", ui.data.bounty.days)], true)


static func _prisoner_in_hand(ui, page: Node) -> void:
	var game = ui.game
	var w := Bounty.entry(game, game.prisoner.id)
	if Bounty.kind(w) != "mark":
		_picture(page, "events/kidnap-taking" if Bounty.kind(w) == "snatch" else "events/handover", 200)
	if Bounty.kind(w) == "mark":
		_text(page, "%s is dead. Claim %d cr at %s." % [w.name, Bounty.pay_for(game), Words.port(ui.data, w.from)], true)
	else:
		_text(page, "Aboard, under guard: %s. Hand them over at %s for %d cr." % [w.name, Words.port(ui.data, w.from), Bounty.pay_for(game)], true)


static func _trace_in_hand(ui, page: Node) -> void:
	var game = ui.game
	var t := Tracking.entry(game, game.trace.id)
	if game.trace.heard == 0 and Tracking.rigged(game):
		_text(page, "You're following the %s. The rig says it's at %s today. Your client will wait until day %d." % [t.ship, Words.port(ui.data, Tracking.place(game)), game.trace.day + ui.data.tracking.days], true)
	elif game.trace.heard == 0:
		var places := PackedStringArray()
		for p in (t.stops if game.trace.seen < 0 else [t.stops[game.trace.seen]]):
			places.append(Words.port(ui.data, p))
		_text(page, "You're following the %s. It was last heard of at %s. It moves on every %d days, and your client will wait until day %d." % [t.ship, " or ".join(places), ui.data.tracking.move_days, game.trace.day + ui.data.tracking.days], true)
	else:
		_text(page, "You know what the %s has been saying. Your client at %s will pay you %d cr for it. Command would pay you %d cr, from anywhere, and that would go badly for the ship's owners." % [t.ship, Words.port(ui.data, t.from), Tracking.worth(game, t.pay), Tracking.worth(game, t.command)], true)


# What was heard can be reported from the Jobs page too, not only in the bar.
static func _trace_reports(ui, page: Node) -> void:
	var ways: Array = ui.game.legal_actions().filter(func(a): return a.type in ["report_trace", "send_command"])
	if ways.is_empty():
		return
	var row := _row(page)
	row.name = "TraceReports"
	for a in ways:
		_chip(ui, row, Words.action(ui.game, a), a)


# A job's place on the map; for an order still to be filled, where to find the ore or gas comes first.
static func _job_on_map(ui, page: Node, entry: Dictionary) -> void:
	var row := _row(page)
	var near: String = Rigs.source(ui.game, entry)
	if near != "":
		_on_map(ui, row, near, "Show %s on map, for the %s" % [Words.port(ui.data, near), ui.data.rigs.kinds[entry.fetch.kind].tag])
		_on_map(ui, row, entry.to_port, "Show %s on map" % Words.port(ui.data, entry.to_port))
	else:
		_on_map(ui, row, entry.to_port)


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
		for line in (now.get("lines_dark", now.lines) if Choir.courier(game).get("seen", 1) == 0 else now.lines):
			_text(page, line)
		var row := _row(page)
		for a in game.legal_actions():
			if a.type == "choir_say":
				_chip(ui, row, now.choices[a.choice], a)
	elif not Choir.courier(game).is_empty() and not Choir.courier(game).has("done"):
		_text(page, "Command's package is in the hold. It's for Cantor, in Choir's Vigil. The Choir will take it at the lock, unless you come in unseen.")


# What can be done here for Hearth, first on the page: somebody to ask, an animal, the laboratory, or the inspector.
static func _hearth(ui, page: Node) -> void:
	var game = ui.game
	var moves: Array = Blood.moves(game)
	if moves.is_empty():
		return
	var c: Dictionary = game.data.moons.samples
	_text(page, c.guest.title if moves[0].type == "invite" else c.title, true)
	if moves[0].type == "invite":
		_text(page, c.guest.about).name = "HearthHere"
	elif moves[0].type == "compare":
		_text(page, c.ready).name = "HearthHere"
	else:
		_text(page, c.here % [Blood.people(game).size(), c.people]).name = "HearthHere"
	var shown: Array = ["case-inspector"] if moves[0].type == "invite" else ["case-laboratory"] if moves[0].type == "compare" else []
	for m in moves:
		if m.type == "sample":
			shown += {"people": ["case-sample"], "greenreach": ["case-sheep"], "quad": ["case-fox", "case-bones"]}["people" if m.of == "people" else game.port]
	var row := _row(page)
	for m in moves:
		_chip(ui, row, Words.action(game, m), m)
	var pictures := HBoxContainer.new()
	page.add_child(pictures)
	for name in shown:
		_picture(pictures, "events/" + name, 220)


# The six at Command whose orders are laid beside Ledger's calendar (core/command.gd).
static func _command(ui, page: Node) -> void:
	var game = ui.game
	var c: Dictionary = game.data.comms.command
	if not Command.open(game) or game.moons.has("cleared"):
		return
	_text(page, c.title, true)
	if game.moons.has("named"):
		_text(page, (c.ready if Command.waiting(game) else c.wait) % Words.names_of(game.data, game.moons.named)).name = "CommandWait"
		if Command.can_clear(game):
			_chip(ui, _row(page), Words.action(game, {"type": "clear_command"}), {"type": "clear_command"})
		return
	_text(page, c.ask)
	var plan: Dictionary = Command.plan(game)
	_text(page, c.marked_text % ", ".join(PackedStringArray(plan.marked.map(func(d): return str(d)))), true).name = "CommandDays"
	for p in c.people.size():
		var box := CheckBox.new()
		box.name = "Host_%d" % p
		box.text = c.person % [c.people[p], "; ".join(PackedStringArray(plan.people[p].map(func(m): return "%d to %d" % m)))]
		box.button_pressed = p in ui.host_picks
		box.toggled.connect(func(on):
			ui.host_picks.erase(p)
			if on:
				ui.host_picks.append(p)
			ui.refresh())
		page.add_child(box)
	var who: Array = ui.host_picks.duplicate()
	who.sort()
	if who.size() == 3 and Command.can_name(game):
		_chip(ui, _row(page), Words.action(game, {"type": "name_hosts", "who": who}), {"type": "name_hosts", "who": who})
	else:
		_text(page, c.pick_more % who.size()).name = "CommandMore"


# Chapter 5: the cold place, and Hollow's lessons one at a time, each with its drawing and the answers to choose from or write.
static func _moons(ui, page: Node) -> void:
	var game = ui.game
	if Moons.can_visit(game):
		_text(page, "The cold place", true)
		_text(page, "There's an old relay out on the ice, an hour's walk from the station, with a wrecked hull beside it. Nobody goes there, and it doesn't answer if you call. But something there is listening.")
		_chip(ui, _row(page), Words.action(game, {"type": "visit_moon"}), {"type": "visit_moon"})
		return
	if Moons.talking(game) and Moons.docked_at(game):
		_text(page, "The cold place", true)
		_text(page, "Hollow is waiting for you at the old relay, out on the ice.")
		_button(_row(page), "Go back to Hollow", ui.open_hollow).name = "HollowBack"
		return
	if Moons.met(game, "hollow"):
		_text(page, "The Moons", true)
		for id in game.data.moons.order:
			var state := "cold, and in touch with the others"
			if not id in game.moons.met:
				state = "waiting its turn" if id != Moons.active(game) else "%s, %d of %d" % [Moons.current(game, id).what, Moons.progress(game, id), Moons.current(game, id).need] if not Moons.complete(game, id) else "ready: take what it asked for to %s" % Words.port(game.data, game.data.moons.moons[id].place)
			_text(page, "%s (%s): %s" % [game.data.moons.moons[id].name, game.data.moons.moons[id].domain.to_lower(), state])
		if Moons.can_report(game):
			_text(page, game.data.comms.report.ask).name = "BrandtUntold"
			_chip(ui, _row(page), Words.action(game, {"type": "tell_hollow"}), {"type": "tell_hollow"})
		if Moons.to_tell(game) != "":
			var of := {"type": "tell_moon", "moon": Moons.to_tell(game)}
			_text(page, game.data.comms.reports[of.moon].ask).name = "MoonUntold"
			_chip(ui, _row(page), Words.action(game, of), of)
		_command(ui, page)
		var on: String = Moons.active(game)
		if Moons.carrier(game) != "":
			_text(page, HollowPage.told(game, game.data.moons.trials.hearth.sign)).name = "CarrierHeard"
		if on != "" and not Moons.complete(game, on):
			_picture(page, "events/trial-" + on, 200)
			_text(page, Moons.current(game, on).ask)
			if Plot.work_here(game, game.data) != "":
				_text(page, Plot.work_here(game, game.data), true).name = "MoonWorkHere"
			if Plot.work_places(game, game.data) != "":
				_text(page, Plot.work_places(game, game.data)).name = "MoonWork"
			_text(page, "When you have everything it wants, go to %s, at %s in %s." % [game.data.moons.moons[on].name, Words.port(game.data, game.data.moons.moons[on].place), game.data.systems[game.data.system_of(game.data.moons.moons[on].place)].name]).name = "MoonWhere"
		var ready: String = Moons.ready_here(game)
		if ready != "":
			_picture(page, "events/trial-" + ready, 220)      # what the Moon really looks like is kept for when it lights up
			_text(page, HollowPage.told(game, game.data.moons.trials[ready].out))
			_button(_row(page), HollowPage.told(game, game.data.moons.trials[ready].visit), ui.walk_out.bind(ready)).name = "MoonVisit"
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
			_text(page, "Attention %d of %d. Released %d of 7. For each one, come in unseen, then hold still under the hunter until the note is out. Each one costs %d cr." % [Chord.attention(game), game.data.chord.limit, Chord.released(game).size(), game.data.chord.cost])
			_text(page, "Attention goes up by 1 for each world you release, and by %d if you're found before the note is out. From %d on, hunters will find you on every run. If it gets to %d, the day is closed on you, and it's over." % [game.data.chord.failed_attention, game.data.chord.tight_at, game.data.chord.limit]).name = "AttentionTold"
		else:
			_text(page, "Nothing is watching you any more. Attention is spent. %s" % ("The war is over." if game.moons.has("peace") else "The war is running down."))
		if Chord.final(game) and not Chord.consented(game) and not Chord.can_choose(game):
			_alert(page, game.data.chord.last.ahead)
		for p in game.data.chord.order:
			_text(page, "%s, %s: %s %s" % [Words.port(game.data, p), game.data.systems[game.data.system_of(p)].name, "released." if p in Chord.released(game) else "to do.", game.data.chord.worlds[p]])
		if Chord.here(game) != "":
			if ResourceLoader.exists("res://art/pic/events/release-%s.webp" % Chord.here(game)):
				_picture(page, "events/release-" + Chord.here(game), 220)
			if Chord.can_choose(game):
				_text(page, game.data.chord.last.title, true)
				for line in game.data.chord.last.lines:
					_text(page, line)
				_alert(page, game.data.chord.last.warning)
				for i in game.data.chord.last.choices.size():
					_chip(ui, _row(page), game.data.chord.last.choices[i].label, {"type": "last_word", "choice": i})
			elif game.visit.get("black", 0) == 1:
				_text(page, game.data.chord.cost_text % game.data.chord.cost)
				if Chord.rings(game, game.port):
					_text(page, game.data.chord.ringing % Chord.hold(game))
				if Chord.can_release(game):
					_chip(ui, _row(page), Words.action(game, {"type": "release"}), {"type": "release"})
				elif game.cash < game.data.chord.cost:
					_text(page, "You have %d cr, so you can't charge the core yet." % game.cash)
			else:
				_text(page, "They saw you come in. You can only do this if you arrive unseen. Leave, and come back running silent.")


# Chapter 4: what Brandt has asked, what is still wanting, and the things that can be done about it now.
static func _passenger(ui, page: Node) -> void:
	var game = ui.game
	if game.passenger.is_empty() or Passenger.done(game):
		return
	_text(page, "One of them, alive", true)
	if not game.passenger.has("id"):
		_liaison(ui, page, "face/brandt-cover", Words.passenger_brief(game))
		_picture(page, "events/parasite-corridor", 200)
		for line in Plot.host_steps(game, ui.data):
			_text(page, line)
		var next: String = Plot.host_next(game, ui.data)
		if next != "" and next != game.port:
			_on_map(ui, _row(page), next, "Show %s on map" % Words.port(ui.data, next))
		if not game.prisoner.is_empty():
			_text(page, "You already have someone in the brig. Hand them over first.")
	else:
		_picture(page, "events/parasite-corridor", 200)
		for line in Plot.host_steps(game, ui.data):
			_text(page, line)
		if Plot.host_next(game, ui.data) not in ["", game.port]:
			_on_map(ui, _row(page), Plot.host_next(game, ui.data), "Show %s on map" % Words.port(ui.data, Plot.host_next(game, ui.data)))
	var row := _row(page)
	for a in game.legal_actions():
		if a.type in ["take_host", "assay"]:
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


# Word can be sent to Brandt wherever the ship is docked, once there is something to tell.
static func _report(ui, page: Node) -> void:
	var game = ui.game
	if Dossier.untold(game).is_empty():
		return
	_text(page, "Word for Brandt", true)
	_liaison(ui, page, "face/brandt-cover", ["\"If you have something for me, Captain, put it in a drone and send it. Please don't put your name on the outside.\""])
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
		_text(page, "Watch %s at %s. Brandt wants one thing you'd be willing to swear to." % [who.name, Words.port(ui.data, who.port)])
		_on_map(ui, _row(page), who.port, "Show on map")
	else:
		if not Dossier.closed(game) and Dossier.all_hold(game):
			_text(page, "The file holds on all four leaders. There's nothing more to collect. Brandt has it now.")
		elif not Dossier.closed(game):
			_text(page, "The chapter closes when you have a file that holds on all four leaders. You still need: %s." % ", ".join(Dossier.remaining(game).map(func(id): return ui.data.dossier.leaders[id].name)))
			_text(page, "Brandt wants two different kinds of proof about each leader. It can come from anywhere: bar talk, messages, the people who take your cargo, prisoners, relics, plant sites, or someone you're following. Report to Brandt from the Dock page.")
	for id in ui.data.dossier.leaders:
		var leader: Dictionary = ui.data.dossier.leaders[id]
		var seen: Array = game.dossier.seen.filter(func(f): return f.leader == id)
		var open: bool = who.is_empty() and Dossier.to_watch(game, id)      # nothing more is asked once the file holds
		if seen.is_empty() and not open:
			continue
		_text(page, "%s, %s%s" % [leader.name, Words.port(ui.data, leader.port), ": the file holds" if Dossier.holds(game, id) else ""], true)
		for f in seen:
			_text(page, "Day %d. %s: %s" % [f.day, ui.data.dossier.ways.get(f.way, ui.data.dossier.passive.get(f.way, {})).source, ui.data.dossier.facts[id][f.way]])
		if open:
			_text(page, "You haven't watched them yourself yet. That would count as one kind of proof.")
			_on_map(ui, _row(page), leader.port, "Show on map")


# What came of the errand to Cantor: kept with Command's file, since the errand is done.
static func _choir_told(ui, page: Node) -> void:
	if Choir.courier(ui.game).has("done"):
		var data = ui.data
		_text(page, "What the Choir told you", true)
		_text(page, "%s They sing it every night: \"%s\" The one at Scree has been waiting for longer than they've been singing." % [data.choir.told[0], data.choir.phrase]).name = "ChoirTold"


static func _plot(ui, page: Node) -> void:
	var data = ui.data
	var items: Array = Plot.plot_items(ui.game, data)
	if items.is_empty():
		return
	_text(page, "Work in hand", true)
	for item in items:
		_text(page, item.title, true)
		_text(page, item.text)
		if item.get("moon", 0) == 1 and Plot.work_here(ui.game, data) != "":
			_text(page, Plot.work_here(ui.game, data), true).name = "MoonWorkSaid"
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
		_trace_reports(ui, page)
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
	_text(page, "A fight in %s, turn %d. Click one of your people (blue), then a lit square. Nobody moves until you press \"Carry out the orders\"." % ["the yard" if game.fight.why == "after" and game.fight.map == "home" else ui.data.fight.maps[game.fight.map].name, game.fight.turn], true)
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
	_text(side, "Guard beats Runner, Runner beats Pole, and Pole beats Guard. You hit harder from raised ground. A Guard who stands still is harder to hurt. Green lights mark the doors. The G, R or P beside a face is their style.")


# Expeditions (docs/plan-g19-botanicals.md): explore a site, pick finds without knowing their worth, test them, sell them to places that cannot find them.
static func _samples(ui, page: Node) -> void:
	var game = ui.game
	var kind: String = Expedition.kind_of(game)
	var finds: Array = game.finds.keys().filter(func(id): return not Rigs.is_kind(ui.data, Expedition.kind_of_item(ui.data, id)))      # ore and gas have their own part (rig_page.gd)
	if finds.is_empty() and game.expedition.is_empty() and kind == "" and not Expedition.buys_here(game):
		return
	_text(page, "Finds", true)
	if game.expedition.has("rivals"):
		_text(page, ui.data.chances.rivals.title.to_upper(), true)
		_text(page, ui.data.chances.rivals.text)
		_tired_note(ui, page)
		var answers := _row(page)
		for how in ["share", "fight"]:
			_chip(ui, answers, Words.action(game, {"type": "rivals", "how": how}), {"type": "rivals", "how": how})
	elif not game.expedition.is_empty():
		_text(page, "The landing party is out. You can take %d more, and each one fills a crate. You won't know what they're worth until you test them or sell them." % game.expedition.left)
	else:
		var held: PackedStringArray = []
		for id in finds:
			held.append("%d %s%s" % [game.finds[id].raw + game.finds[id].tested, Expedition.item(ui.data, id).name.to_lower(), " (%s)" % game.known[id] if game.known.has(id) else ""])
		_text(page, "Aboard: %s." % (", ".join(held) if not held.is_empty() else "nothing"))
		var plants := _row(page)
		for id in finds:
			if ResourceLoader.exists("res://art/pic/things/plant-%s.webp" % id):
				_picture(plants, "things/plant-" + id, 90, 160)
		if kind != "":
			var why: String = Expedition.why_not_survey(game)
			_text(page, ui.data.expeditions.kinds[kind].get("wild_ground" if Expedition.wild_now(ui.game, ui.data.expeditions.kinds[kind], ui.game.port) else "ground") if why == "" else "Exploring: %s." % why)
			if Expedition.picked_over(game, ui.data.expeditions.kinds[kind]):
				_text(page, "Someone's already picked the rare plants here. It'll be a while before there are more.")
		if not finds.is_empty() and not Expedition.buys_here(game):
			var shown: PackedStringArray = []
			for id in finds:
				if Expedition.kind_of_item(ui.data, id) == "botanical":
					for place in Expedition.buyers_of(game, id).slice(0, 3):
						var name: String = "%s (%s)" % [Words.port(ui.data, place), ui.data.systems[ui.data.system_of(place)].name]
						if not name in shown:
							shown.append(name)
			var cheap: bool = finds.any(func(id): return Expedition.scrap_here(game, id))
			_text(page, "Nobody here pays a proper price for finds. %s%s" % ["A dock hand will give you a little for plants, or you can throw them out to make room." if cheap else "You can throw them out to make room.", " They sell for more at: %s." % ", ".join(shown) if not shown.is_empty() else ""])
		if Expedition.buys_here(game):
			_text(page, "They buy finds here, and pay more for tested ones. They'll take %d crates of each per visit." % ui.data.expeditions.buyer_cap)
			if ui.data.expeditions.kinds.values().any(func(k): return ui.data.ports[game.port].kind in k.get("premium", {}).get("places", [])):
				_text(page, "Medical and gene-splicing firms buy here, and they'll pay whatever it takes for the rarest plants.")
			if Expedition.certified(game):
				_text(page, "Your laboratory is certified, so you can sell tested fine and rare plants at any market.")
			elif game.pods.has("lab") and game.lab_deal.get("firm", 0) > 0:
				_text(page, "The firms are getting to know your laboratory (%d of %d sales). Once it's certified, you'll be able to sell to them at any market." % [game.lab_deal.firm, ui.data.expeditions.kinds.botanical.premium.certify])
			var visits: int = game.lab_deal.visits.get(game.port, 0)
			if not game.pods.has("lab") and visits > 0 and visits < ui.data.expeditions.deal.visits:
				_text(page, "The buyer here remembers you (%d of %d visits). They sometimes help a regular to buy a laboratory." % [visits, ui.data.expeditions.deal.visits])
		if game.visit.get("wreck", 0) == 1 and not game.pods.has("lab"):
			_text(page, "There's a wrecked ship near the plants, and its laboratory still works. You'd need a free bay for it. If you leave without it, you won't find it again.")
		if Expedition.backing_offered(game):
			_text(page, "The buyers' consortium will lend you %d cr against your samples. You'd owe %d cr, and they'd take %d%% of each sale of plants until it's paid. There's no deadline, and they don't send people after you." % [ui.data.expeditions.backing.loan, ui.data.expeditions.backing.repay, ui.data.expeditions.backing.share])
		if game.lab_deal.get("loan", 0) > 0:
			_text(page, "You still owe the plant consortium %d cr, taken from your sales of plants." % game.lab_deal.loan)
		if game.lab_deal.owed > 0:
			_text(page, "You still owe %d cr for the laboratory, taken from your sales of finds." % game.lab_deal.owed)
	var row := _row(page)
	for a in game.legal_actions():
		if a.type in ["survey", "take", "finish", "test_finds", "sell_finds", "discard_finds", "lab_deal", "salvage_lab", "take_backing"] and not Rigs.is_kind(ui.data, Expedition.kind_of_item(ui.data, a.get("item", ""))):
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


# Money left with the bank: out of reach of thieves, and of the Captain, except at a branch.
static func _savings(ui, page: Node, trading: bool) -> void:
	var game = ui.game
	var rules: Dictionary = ui.data.rules.bank.savings
	var held: int = Money.savings(game)
	_text(page, ("You have %d cr saved there. " % held if held > 0 else "") + "Thieves can't touch money that's in the bank, and people talk less about a ship that isn't carrying much. The bank keeps %d%% of whatever you put in. You can only use your savings at a branch. If you run short anywhere else, the bank will pay the bill, but it charges %d%% for doing it." % [rules.fee_percent, rules.draft_percent])
	_text(page, "Branches: %s." % Words.places(ui.data, rules.branches))
	var moves: Array = Money.saving_moves(game) if trading else []
	if not moves.is_empty():
		var row := _row(page)
		for a in moves:
			_chip(ui, row, Words.action(game, a), a)
	elif trading and Money.branch(game) and game.debts.has("bank"):
		_text(page, "You can't save with them until you've paid back their loan.")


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
	_text(page, "Morale is %d of 5. The crew are expecting a night on the town by day %d. Each day you stay docked costs %d cr." % [game.morale, game.next_treat, Money.wage(game)])
	if trading and game.legal_actions().has({"type": "treat"}):
		_chip(ui, _row(page), "A night on the town (%d cr): mends trust" % rules.treat_cost, {"type": "treat"})
	_text(page, "Standing", true)
	for faction in game.standing:
		_text(page, "%s: %+d standing, %d notoriety: %s" % [Words.faction(faction), game.standing[faction], game.notoriety[faction], Words.repute(game.standing[faction], game.notoriety[faction])])
	_text(page, "The bank", true)
	var bank: Dictionary = rules.bank
	if game.debts.has("bank"):
		_text(page, "You owe Quillon Bank %d cr by day %d. You can pay from anywhere. The day after that, they take the ship." % [game.debts.bank.owed, game.debts.bank.due])
		if trading and game.cash >= game.debts.bank.owed:
			_chip(ui, _row(page), "Repay: leaves %d cr" % (game.cash - game.debts.bank.owed), {"type": "repay", "shark": "bank"})
	else:
		_text(page, "Quillon Bank will lend you %d cr if you pay back %d cr within %d days. You can pay from anywhere. If you don't pay, you lose the ship." % [bank.loan, Money.bank_repayment(game), bank.days])
		var why: String = Money.bank_refuses(game)
		if why != "":
			_text(page, "Not now: %s." % why)
		elif trading:
			_chip(ui, _row(page), "Borrow from Quillon Bank", {"type": "borrow", "shark": "bank"})
	_savings(ui, page, trading)
	if game.lab_deal.get("loan", 0) > 0:
		_text(page, "You owe the plant consortium %d cr, taken from your sales of plants." % game.lab_deal.loan)
	if game.career.get("owed", 0) > 0:
		_text(page, "You owe Haldmark Command %d cr, taken from what your line of work earns." % game.career.owed)
	_text(page, "Loan sharks", true)
	_text(page, "If you pay late, their people come looking for you. The first two times, they'll beat you and take your money. After that, they may kill you.")
	var cheapest := 1 << 30
	for place in data.ports:
		if game.can_sail(game.port, place):
			cheapest = mini(cheapest, _fare(game, place))
	for who in rules.sharks:
		var row_text := "%s will lend you %d cr if you pay back %d cr within %d days." % [Words.shark(who), rules.loan_amount, Money.repayment(game), rules.loan_days]
		if game.debts.has(who):
			row_text = "You owe %s %d cr by day %d." % [Words.shark(who), game.debts[who].owed, game.debts[who].due]
		var line := HBoxContainer.new()
		page.add_child(line)
		_picture(line, "face/" + who, 120, 80)
		_text(line, row_text + " You can only pay at %s." % Words.places(data, rules.repay_at[who]))
		if not trading:
			continue
		var row := _row(page)
		if not game.visit.borrowed.has(who):
			_chip(ui, row, "Borrow", {"type": "borrow", "shark": who})
		if game.debts.has(who) and game.cash >= game.debts[who].owed and Money.paid_here(game, who):
			_chip(ui, row, "Repay: leaves %d cr; cheapest journey %d cr" % [game.cash - game.debts[who].owed, cheapest], {"type": "repay", "shark": who})
	_text(page, "A loan shark will lend to you even if you already owe money. If you pay late, their people come looking for you.")
	_text(page, "If you pay one of them back and borrow from the other on the same visit, it costs extra, even if you only borrowed to pay for the trip.")
	if trading and not game.debts.is_empty() and game.visit.rolled == 0:
		_chip(ui, _row(page), "Put it all into one loan (+%d%%)" % (rules.rollover_percent - 100), {"type": "rollover"})


static func _watch_picker(ui, page: Node) -> int:
	var last: int = Investigate.last_watch(ui.game)
	if last < 0:
		_text(page, "There's nothing on record yet. Ask again tomorrow.")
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
	if Chances.open(game):       # what has stopped the ship on its way, here as well as on the Dock page
		_stopped_picture(ui, page)
		_snag(ui, page)
	_faults(ui, page)
	_journey(ui, page)
	_ship_state(ui, page, false)
	var row := _row(page)
	for room in data.rooms:
		_pick(ui, row, Words.room(data, room), "room_pick", room)
	_found_in(ui, page, ui.room_pick)
	if not Investigate.open(game):
		_scene(page, ui.room_pick, [], 200)
		return
	if Investigate.left_today(game) <= 0:
		_text(page, "You've no more time to look into things today.")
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
			_text(page, "You've already tried today. Leave it until tomorrow.")
		var row := _row(page)
		for how in ["gentle", "firm"]:
			var action := {"type": "talk", "post": person, "how": how}
			if action in legal:
				_chip(ui, row, Words.action(game, action), action)
		var together := {"type": "bring_together", "post": key}
		if together in legal:
			_chip(ui, row, Words.action(game, together), together)
	var look := {"type": "check_room", "post": person}
	if look in legal:                          # only while there is a clue that points to them
		_chip(ui, _row(page), Words.action(game, look), look)


# What the Captain has noticed and not got to the bottom of: at the top of the Crew page, whoever is picked.
static func _crew_clues(ui, page: Node) -> void:
	var game = ui.game
	var clues: Array = Matters.clues(game)
	if clues.is_empty():
		return
	var texts: Dictionary = ui.data.matters.texts
	_text(page, texts.clue_head, true).name = "CrewClue"
	for clue in clues:
		_text(page, Words.matter_clue(ui.data, clue.matter, clue.posts.map(func(p): return Words.holder(game, p))))
	_text(page, texts.clue_wait if game.matters.get("checked", 0) == game.day() else texts.clue_how)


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
	_crew_clues(ui, page)
	var row := _row(page)
	for person in data.crew:                   # a star on whoever there is something to see to with
		_pick(ui, row, Words.holder(game, person) + (" *" if Matters.suspected(game, person) or Matters.find(game, person) != "" else ""), "person_pick", person)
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
		_text(page, "You've no more time for questions today.")
		_at_post(ui, page, person)
		return
	if answers:
		_text(page, "Ask about someone else in the crew:")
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
		var what: String = {"secret": "what was in the locker", "alibi": "the record that contradicts their story"}.get(ask.about, "")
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
	_text(page, "Pick a place on the Map tab. If you have a reason to arrive unseen, there's a dark red button above 'Set course': 'Run silent to ...', or for somewhere further off, 'Follow the route, and run silent on the last leg'. If there's a blockade on the way, the ship runs silent past it by itself. A reason might be a market that's closed to you, a smuggling job, contraband, relics for Choir's Vigil, a person you've come to capture, or the blockade. You'll be hiding all the way in, and if you're found, you lose your chance unless you go back under. If you set out openly, they'll see you arrive, even if you hide from a hunter on the way. You can still choose to run silent for the rest of the trip.")
	_text(page, "The case", true)
	var accusable: Array = Verdict.accusable(game)
	if game.day() < Verdict.first_day(game):
		_text(page, "You can charge someone from day %d, once there's enough on record." % Verdict.first_day(game))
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
	_text(page, "What you've seen and been told", true)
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
	_text(page, "Someone aboard is working for the enemy. Find out who before they give you away. Once they're off the ship, that chapter's over, and the rest of the galaxy opens up.")
	_text(page, "The case", true)
	_text(page, "Each morning, the crew tell you what's happened aboard. That doesn't cost you anything.")
	_text(page, "You have %d questions a day. Ask someone where they were, who they saw, or how they'd recognise a crewmate in the dark (Crew). Read the logs and records, or inspect a room (Ship). Search a locker (Crew)." % rules.looks_per_day)
	_text(page, "You can only ask about watches that are over, so there isn't much to ask on day 1. Waiting passes the time.")
	_text(page, "The Officers' Mess has a list of what you can do, everything you've seen and been told, and how strong the case is against each of the crew. Later on, it keeps the file you make for Command too. Check the watch numbers before you decide that two things go together.")
	_text(page, "It takes far less than a watch to walk between rooms. A record tells you that someone was there, not that they stayed. Ask who was seen in the passage.")
	_text(page, "Records can be altered. Read the important ones early, and check for tampering (Ship).")
	_text(page, "If you find something, or a record contradicts someone, you can confront them with it.")
	_text(page, "Searching someone's locker costs you %d of their %d trust, and confronting them costs %d. If they've no trust left, they stop answering you. A night on the town wins a little back." % [rules.trust_search_cost, rules.trust_start, rules.trust_confront_cost])
	_text(page, "To charge someone, you need a Strong case (two kinds of evidence), and you can't do it before day %d. Be sure. If you're wrong, it'll cost you dearly." % ui.game_first_charge())
	_text(page, "The ship", true)
	_text(page, "Meanwhile, the ship has to earn its keep. Take jobs (Dock), trade goods (Market), and borrow if you have to (Money). If a job is more than three days late, you lose it, and people think less of you. Loan sharks only take payment in certain places (Money, Map), and they come looking for you if you're late. You can pay the bank from anywhere, but if you're late it takes the ship. The crew need paying too, and a night on the town will cheer them up.")
	_text(page, "Sometimes a hunter will come looking for you. Go to the Helm and give orders until it's gone. If you listen first, you'll know when to hold still. You can still read all the other pages.")
	_text(page, "While you're under, all you have is the EAR (Emission Array Receiver) in the Signals Room. Near a sun, it can't hear anything. An active search still works, but the hunters can hear it. Active searches%s make the hunters more interested in you, and sooner or later one will come." % (" and intercept jobs" if Jobs.knows_drones(ui.game) else ""))
	_text(page, "The Ship map shows each room and what it records, the pods in the bays, and which parts are better ones you have bought. You can eat in the Mess there, or sleep in your cabin. Notes is for your own notes. On the Console you can talk to the ship. It'll answer, and nothing you say there changes anything.")
	_text(page, "You can do everything with the buttons. If you'd rather, type an order in the box at the bottom of the screen, then press Enter or the button it offers.")


static func _log(ui, page: Node) -> void:
	var game = ui.game
	var all: Array = game.told.lines
	var lines: Array = all.slice(maxi(0, all.size() - ui.log_lines)).map(func(l): return "Day %d. %s" % [l[0], l[1]])
	lines.reverse()
	_text(page, "\n".join(lines) if not lines.is_empty() else "Nothing yet.")
	if all.size() > ui.log_lines:
		_button(page, "Older entries", func(): ui.log_lines += 200; ui.refresh()).name = "OlderLog"
		return
	var before: Array = _before_log(ui)
	if not before.is_empty():
		_text(page, "Before this log was kept", true).name = "BeforeLog"
		_text(page, "Your game began with an older version that didn't write its log down. These are the trips you made and the jobs you took, the latest first. The days aren't known.")
		_text(page, "\n".join(before))


# A game begun before the Log was written down: its trips and jobs, which the save does know.
static func _before_log(ui) -> Array:
	var game = ui.game
	var out: Array = []
	for a in game.history.slice(0, game.told.from):
		if a.type == "travel" and ui.data.ports.has(a.get("to", "")):
			out.append("Set out for %s." % Words.port(ui.data, a.to))
		elif a.type == "accept" and ui.data.jobs.has(a.get("job", "")):
			out.append("Took a job: %s." % Words.job_name(game, a.job).trim_suffix("."))
	out.reverse()
	return out
