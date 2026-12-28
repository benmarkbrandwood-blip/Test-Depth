# Plays the whole of Part 2 through apply(), with real travel, wages, hunters and trouble, from "Start Part 2" or from a finished game.
# It names people only from what the player is shown: the clues, the open register, and what the guilty say. It does know which line of
# a money puzzle is right; the scenes state every rule for those, and test_mystery holds that one line alone keeps them all (docs/plan-g64-part-two.md).
#   godot --headless --path game -s tests/after_bot.gd -- from=1 count=4 preset=normal [begin=SAVE] [talk=1] [days=900] [keep=FOLDER]
# Prints one line per game. Not part of tests/run.sh.
extends "res://tests/bot.gd"

const After = preload("res://core/after.gd")
const Mystery = preload("res://core/mystery.gd")
const AfterPages = preload("res://ui/after_pages.gd")
const Comms = preload("res://core/comms.gd")
const Work = preload("res://core/work.gd")

var begin := ""
var talks := false
var keep := ""              # keep=FOLDER: a save there after each step of the story, and the last one
var been := {}


func _init() -> void:
	data.load_from("res://data")
	load("res://core/career.gd").quick = true
	repays = true
	shops = false
	style = "jobber"
	var from := 1
	var count := 1
	cap_days = 900
	for arg in OS.get_cmdline_user_args():
		var kv: PackedStringArray = arg.split("=")
		match kv[0]:
			"from": from = int(kv[1])
			"count": count = int(kv[1])
			"preset": preset = kv[1]
			"begin": begin = kv[1]
			"days": cap_days = int(kv[1])
			"talk": talks = kv[1] == "1"
			"keep": keep = kv[1]
	for s in range(from, from + count):
		_part(s)
	quit()


func _part(s: int) -> void:
	var game
	if begin != "":
		game = Save.from_text(FileAccess.get_file_as_string(begin), data).game
		game.apply({"type": "carry_on"})
	else:
		game = load("res://core/part_two.gd").build(data, s, data.rules.difficulty.presets[preset])
	var pick := Rng.new()
	pick.setup(s)
	seen_pick = pick
	shop_day = -1000
	been = {}
	var first: int = game.day()
	var odd := {}
	var seen := {}
	var most := 0
	var mended: Array = []
	var last := {}
	_told(game, odd)
	for step in 20000:
		if not game.ending.is_empty() or After.over(game) or game.day() - first > cap_days:
			break
		if step % 25 == 0 or String(last.get("type", "")).begins_with("after_"):
			var again: Dictionary = Save.from_text(Save.to_text(game), data)
			if again.game == null:
				odd["save: " + again.error] = 1
			else:
				if again.game.legal_actions() != game.legal_actions():
					odd["a loaded game offers something else after " + str(last.get("type"))] = 1
				game = again.game
		var legal: Array = game.legal_actions()
		if legal.is_empty():
			odd["no legal action"] = 1
			break
		var action: Dictionary = choose(game, legal, pick)
		last = action
		if talks:
			print("  %d %s cr %d %s" % [game.day(), game.port, game.cash, JSON.stringify(action)])
		for a in legal:
			var label: String = Words.action(game, a)
			if String(a.type).begins_with("after_") and (label == "" or "{" in label):
				odd["button for " + JSON.stringify(a)] = label
		var why: String = game.apply(action)
		if why != "":
			odd[action.type + ": " + why] = odd.get(action.type + ": " + why, 0) + 1
			if game.apply(legal[pick.between("events", 0, legal.size() - 1)]) != "":
				game.apply({"type": "wait", "watches": 1})
		for e in game.events:
			seen[e.kind] = seen.get(e.kind, 0) + 1
			if e.kind == "after_mended":
				mended.append(game.day() - first)
		most = maxi(most, game.cash)
		_told(game, odd)
		if keep != "" and String(action.type).begins_with("after_"):
			_keep(game, "%s-%d-%d" % [preset, s, step])
	if keep != "":
		_keep(game, "%s-%d-last" % [preset, s])
	var a: Dictionary = game.matters.after
	print("AFTER %s seed %d: %s in %d acts after %d days, cash %d, morale %d, mended on days %s, end step %d, wrong names %d, hired hunters %d, fights lost %d, diary %s, ending %s, odd %s" % [preset, s, "FINISHED" if After.over(game) else "not finished", game.history.size(),
		game.day() - first, game.cash, game.morale, mended, a.fin, seen.get("after_wrong", 0), seen.get("hired_hunter", 0), seen.get("after_failed", 0), game.diary.used.keys().filter(func(k): return k.begins_with("after_")), game.ending, JSON.stringify(odd)])


func _keep(game, name: String) -> void:
	var file := FileAccess.open(keep.path_join(name + ".save"), FileAccess.WRITE)
	file.store_string(Save.to_text(game))
	file.close()


# Everything that would be said is put into words, so that a missing or unfinished line is found.
func _told(game, odd: Dictionary) -> void:
	for e in game.events:
		var said: String = Words.event(data, e, -1)
		if String(e.kind).begins_with("after_") and (said == "" or "{" in said):
			odd["words for " + e.kind] = said.substr(0, 60)
	var c: Dictionary = AfterPages.card_of(game)
	if not c.is_empty() and (c.title == "" or "{" in c.title or not ResourceLoader.exists("res://art/pic/%s.webp" % c.picture)):
		odd["card"] = "%s %s" % [c.title, c.picture]
	if After.over(game) and AfterPages.close_lines(game).any(func(l): return "{" in l or l == ""):
		odd["closing card"] = 1
	Comms.hint(game)


func _free(game) -> bool:
	return game.voyage.is_empty() and game.at == "" and game.fight.is_empty() and game.hunt.is_empty() and game.duel.is_empty() and game.dive.is_empty() and game.vacancy == "" and game.deciding.is_empty() and game.expedition.is_empty()


func choose(game, legal: Array, pick) -> Dictionary:
	if _free(game):
		var step: Dictionary = _step(game, legal)
		if not step.is_empty():
			return step
	return super(game, legal, pick)


# A step of the work in hand. It asks everybody everything, tries the locks as a careful player would, and carries goods when it has them.
func _work(game, legal: Array) -> Dictionary:
	var s: Dictionary = Work.stage(game)[Work.here(game)]
	if s.has("lock"):
		return legal.filter(func(a): return a.type == "after_try")[0]
	if s.has("talk"):
		var asks: Array = legal.filter(func(a): return a.type == "after_ask")
		return asks[0] if not asks.is_empty() else {"type": "after_doubt", "ask": int(s.talk.wrong)}
	var ways: Array = legal.filter(func(a): return a.type == "after_work" and s.choices[a.choice].get("cash", 0) <= maxi(0, game.cash - 300) and (s.choices[a.choice].get("start", "") != "fight" or not Peril.tired(game)))
	return ways[(game.game_seed + game.day()) % ways.size()] if not ways.is_empty() else {}


func _step(game, legal: Array) -> Dictionary:
	if Work.here(game) >= 0:
		var doing: Dictionary = _work(game, legal)
		if not doing.is_empty():
			return doing
	for kind in ["after_terms", "after_settle"]:
		if has(legal, kind):
			var all: Array = legal.filter(func(a): return a.type == kind)
			return all[game.game_seed % all.size()]
	if After.supper(game):
		var role: String = "payer" if game.matters.after.hands.payer == "" else "squeezer"
		return {"type": "after_face", "role": role, "who": Mystery.fits(game.matters.after.case.habits, After.heard(game, role))[0]}
	if has(legal, "after_line"):
		return legal.filter(func(a): return a.type == "after_line" and Mystery.is_right(After.scene(game).puzzle, After.puzzle(game)[a.line]))[0]
	var tired: bool = Peril.tired(game)
	if has(legal, "after_do"):
		var ways: Array = legal.filter(func(a): return a.type == "after_do" and (After.scene(game).choices[a.choice].get("start", "") != "fight" or not tired) and After.scene(game).choices[a.choice].get("cash", 0) <= maxi(0, game.cash - 300))
		if not ways.is_empty():
			return ways[(game.game_seed + game.day()) % ways.size()]
	var house: Dictionary = keep_house(game, legal)
	if not house.is_empty():
		return house
	if not game.debts.is_empty() or Peril.urgent(game) and not Faults.broken_ids(game).is_empty() or not game.job.is_empty() or game.cash < 700:
		return {}
	var go: Array = After.places(game).map(func(p): return p.port)
	if After.searching(game) and After.knows(game, "bank"):
		var left: Array = Mystery.fits(game.matters.after.case.facts, After.known(game)).filter(func(id): return not id in After.now(game).ruled)
		if left.size() == 1:
			if legal.has({"type": "after_name", "who": left[0]}):
				return {"type": "after_name", "who": left[0]}
			go = [data.after.people[left[0]].port]
	go = go.filter(func(p): return p != game.port)
	return toward(game, legal, go) if not go.is_empty() else {}
