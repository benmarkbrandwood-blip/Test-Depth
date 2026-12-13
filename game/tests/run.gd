# Test runner. Use tests/run.sh, which also catches script errors and hangs.
extends SceneTree

const GameData = preload("res://core/game_data.gd")
const Game = preload("res://core/game.gd")
const Save = preload("res://core/save.gd")
const Rng = preload("res://core/rng.gd")
const Num = preload("res://core/num.gd")
const Jobs = preload("res://core/jobs.gd")
const Market = preload("res://core/market.gd")
const Investigate = preload("res://core/investigate.gd")
const SpyCase = preload("res://core/spy_case.gd")
const CaseCheck = preload("res://core/case_check.gd")

var failures := 0
var checks := 0
var data = GameData.new()


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL: ", what)


# A repeatable random list of actions, with some rolls made on the way.
func play(game, script_seed: int, from: int, to: int) -> void:
	for step in range(from, to):
		var pick = Rng.new()
		pick.setup(script_seed * 1000 + step)
		game.apply({"type": "wait", "watches": pick.between("events", 1, 9)})
		for n in pick.between("events", 0, 3):
			game.rng.between(Rng.STREAMS[pick.between("market", 0, 3)], 1, 6)


func _init() -> void:
	check(data.load_from("res://data"), "data loads: " + ", ".join(data.errors))
	if failures == 0:
		test_data()
		test_rng()
		test_clock()
		test_saves()
		test_golden_save()
		test_spy_case()
		test_checker()
		test_golden_case()
		test_travel_and_jobs()
		test_random_games()
		test_voyage()
		test_job_rules()
		test_risk_and_choice_pay()
		test_market()
		test_sharks()
		test_wound_and_choice()
		test_notes()
		test_ship()
	print("%d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func test_data() -> void:
	var expected: Dictionary = Num.whole(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/expected.json")))
	check(data.ports.size() == 6 and data.goods.size() == 10, "6 ports, 10 goods")
	check(data.jobs.size() == 10, "10 jobs")
	check(data.jobs.values().filter(func(j): return j.has("decision")).size() == 5, "5 jobs with a decision")
	check(data.rooms.size() == 8 and data.crew.size() == 4, "8 rooms, 4 crew")
	for route in expected.journey_cost:
		var p: PackedStringArray = route.split(">")
		var cost: int = data.days_between(p[0], p[1]) * (data.rules.wage_per_day + data.ports[p[0]].fuel_per_day) + data.ports[p[1]].mooring
		check(cost == expected.journey_cost[route], "journey cost " + route)
		var margin := 0
		for good in data.goods:
			margin += data.ports[p[1]].sell[good] - data.ports[p[0]].buy[good]
		check(margin == expected.trade_margin[route], "prices " + route)
	for broken in [["jobs.json", "\"union\"", "\"unoin\"", "unknown faction"], ["jobs.json", "\"from_port\": \"sanctum\"", "\"from_port\": \"haven\"", "offers no job"]]:
		var dir := OS.get_temp_dir().path_join("test-depth-data-%d" % OS.get_process_id())
		DirAccess.make_dir_recursive_absolute(dir)
		for file_name in GameData.FILES:
			var content := FileAccess.get_file_as_string("res://data/%s.json" % file_name)
			if file_name + ".json" == broken[0]:
				check(content.contains(broken[1]), "test data still has " + broken[1])
				content = content.replace(broken[1], broken[2])
			FileAccess.open(dir.path_join(file_name + ".json"), FileAccess.WRITE).store_string(content)
		var edited = GameData.new()
		check(not edited.load_from(dir) and ", ".join(edited.errors).contains(broken[3]), "bad data refused: " + broken[3])
		for file_name in GameData.FILES:
			DirAccess.remove_absolute(dir.path_join(file_name + ".json"))
		DirAccess.remove_absolute(dir)
	var bad = GameData.new()
	check(not bad.load_from("res://nowhere") and not bad.errors.is_empty(), "missing data is reported")


func test_rng() -> void:
	var expected: Dictionary = Num.whole(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/expected.json")))
	for key in expected.rng:
		var parts: PackedStringArray = key.split(":")
		var rng = Rng.new()
		rng.setup(int(parts[0]))
		for value in expected.rng[key]:
			check(rng.next(parts[1]) == value, "random stream " + key + " matches the reference")
	var a = Rng.new()
	var b = Rng.new()
	a.setup(42)
	b.setup(42)
	for n in 100:
		a.next("dice")
	for stream in ["spy", "events", "market"]:
		check(a.next(stream) == b.next(stream), "extra dice rolls leave %s alone" % stream)
	var seen: Dictionary = {}
	for n in 600:
		seen[a.between("dice", 1, 6)] = true
	check(seen.size() == 6 and seen.has(1) and seen.has(6), "between() covers 1 to 6 and nothing else")


func test_clock() -> void:
	var game = Game.new(data)
	game.new_game(1)
	check(game.day() == 1 and game.watch_of_day() == 0, "starts day 1, first watch")
	check(game.apply({"type": "wait", "watches": 5}) == "", "wait accepted")
	check(game.day() == 2 and game.watch_of_day() == 1, "5 watches is day 2, second watch")
	var before := Save.to_text(game)
	for bad in [{"type": "wait", "watches": 0}, {"type": "wait", "watches": 1.5}, {"type": "wait"}, {"type": "fly"}, {}]:
		check(game.apply(bad) != "", "refused: %s" % bad)
	check(Save.to_text(game) == before, "refused actions change nothing")


func test_saves() -> void:
	var dir := OS.get_temp_dir().path_join("test-depth-f1-%d" % OS.get_process_id())
	DirAccess.make_dir_recursive_absolute(dir)
	var path := dir.path_join("save.json")
	for s in 200:
		var one = Game.new(data)
		var two = Game.new(data)
		one.new_game(s)
		two.new_game(s)
		play(one, s, 0, 30)
		play(two, s, 0, 30)
		check(Save.to_text(one) == Save.to_text(two), "seed %d twice gives the same bytes" % s)
		var k := s % 31
		var part = Game.new(data)
		part.new_game(s)
		play(part, s, 0, k)
		check(Save.write(part, path) == "", "save written")
		var loaded: Dictionary = Save.read(path, data)
		check(loaded.game != null, "load: " + loaded.error)
		if loaded.game != null:
			play(loaded.game, s, k, 30)
			check(Save.to_text(loaded.game) == Save.to_text(one), "seed %d saved at step %d continues the same" % [s, k])
	var other = Game.new(data)
	other.new_game(1)
	var other_two = Game.new(data)
	other_two.new_game(2)
	check(Save.to_text(other) != Save.to_text(other_two), "different seeds differ")
	var text := Save.to_text(other)
	for bad in [text.replace("\"version\": 4", "\"version\": 99"), text.substr(0, 40), "[]",
			text.replace("\"cash\": 1500", "\"cash\": 1500.5"), text.replace("\"haven\"", "\"atlantis\"")]:
		var result: Dictionary = Save.from_text(bad, data)
		check(result.game == null and result.error != "", "damaged or unknown save refused")
	check(Save.read(dir.path_join("none.json"), data).game == null, "missing save refused")
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(dir)


# A save kept on disk. If the format changes, bump Save.VERSION and replace the file on purpose.
func test_golden_save() -> void:
	var game = Game.new(data)
	game.new_game(2026)
	play(game, 2026, 0, 12)
	var golden := FileAccess.get_file_as_string("res://tests/fixtures/save-v4.json")
	check(Save.to_text(game) == golden, "saving matches the version 4 file on disk")
	var loaded: Dictionary = Save.from_text(golden, data)
	check(loaded.game != null and Save.to_text(loaded.game) == golden, "the version 4 file loads and saves unchanged")
	var big = Game.new(data)
	big.new_game(9007199254740993)
	var again: Dictionary = Save.from_text(Save.to_text(big), data)
	check(again.game != null and again.game.game_seed == big.game_seed and Save.to_text(again.game) == Save.to_text(big), "a huge seed survives saving")


func test_spy_case() -> void:
	var broken := {}
	var spies := {}
	var first_report := {}   # first report -> the spies it has gone with
	var item_spies := {}
	for s in 10000:
		var made = SpyCase.generate(data, s)
		var why: String = CaseCheck.check(made)
		if why != "":
			broken[why] = broken.get(why, []) + [s]
		spies[made.spy] = spies.get(made.spy, 0) + 1
		first_report.get_or_add(made.incidents[0].report, {})[made.spy] = true
		item_spies.get_or_add(made.used_item, {})[made.spy] = true
	for why in broken:
		print("  %s: %d games, first %d" % [why, broken[why].size(), broken[why][0]])
	check(broken.is_empty(), "10,000 cases are fair")
	check(spies.size() == 4 and spies.values().min() > 2300, "each crew member is the spy about a quarter of the time: %s" % spies)
	check(first_report.size() == 12 and first_report.values().all(func(v): return v.size() == 4), "no first report gives the spy away")
	check(item_spies.size() == 4 and item_spies.values().all(func(v): return v.size() == 2), "each clue item points at two people")
	var a = SpyCase.generate(data, 77)
	var b = SpyCase.generate(data, 77)
	check(a.spy == b.spy and a.schedule == b.schedule and a.claims == b.claims and a.incidents == b.incidents and a.heard == b.heard, "same number, same case")
	var game = Game.new(data)
	game.new_game(77)
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game.case.schedule == a.schedule and loaded.game.case.spy == a.spy, "a loaded game has the same case")
	check(a.door_log(a.incidents[0].room, a.incidents[0].watch, 1).is_empty(), "today's logs cannot be read yet")
	check(a.inspect(a.incidents[3].room, 1).is_empty(), "nothing to find before it happens")


class LeakyConfront extends "res://core/spy_case.gd":
	func confront(person: String, kind: String, ref, _today: int) -> String:
		return super.confront(person, kind, ref, 30)


class LeakySearch extends "res://core/spy_case.gd":
	func search(person: String, _today: int) -> Array:
		return super.search(person, 30)


# The checker must catch cases that are wrong. Each entry damages a good case in one way.
func test_checker() -> void:
	var damage := {
		"spy has an alibi": func(c): c.schedule[c.spy][c.incidents[0].watch] = "mess",
		"story can be disproved": func(c): c.claims[c.incidents[0].watch] = "mess",
		"story cannot be disproved": func(c): c.claims[c.incidents[3].watch] = c.incidents[3].room,
		"last two": func(c):
			for i in [2, 3]:       # nobody innocent has an alibi: each alone in an unrecorded room
				var free: Array = c.data.rooms.keys().filter(func(r): return r != c.incidents[i].room and not r in ["mess", "bunks"])
				for p in c.crew:
					if p != c.spy:
						c.schedule[p][c.incidents[i].watch] = free.pop_back(),
		"first two": func(c):
			for p in c.crew:
				if p != c.spy:
					c.schedule[p][c.incidents[0].watch] = "mess",
		"both watches": func(c):
			var e: Dictionary = c.incidents[2]
			var extra: Dictionary = e.duplicate()
			extra.watch = e.window[0] if e.window[1] == e.watch else e.window[1]
			c.incidents.append(extra),
	}
	# Ways of giving the spy away early. The first two are faults in the answers, the third in the case.
	for leaky in [LeakyConfront, LeakySearch]:
		var bad = leaky.new()
		bad.data = data
		bad._build(5)
		var said: String = CaseCheck.check(bad)
		check(said.contains("too early"), "checker catches %s (said: '%s')" % [leaky.resource_name, said])
	var caught := 0
	var passed := 0
	for s in 200:
		var made = SpyCase.generate(data, s)
		var first: int = made.incidents[0].watch
		made.schedule[made.other_owner()][first] = "mess"        # clear the twin at the first incident
		caught += int(CaseCheck.check_early(made).contains("too early"))
		passed += int(CaseCheck.check(made) == "")
	check(caught == 200 and passed == 0, "a cleared twin is always caught (%d by the early rule, %d passed)" % [caught, passed])
	for expected in damage:
		var made = SpyCase.generate(data, 5)
		check(CaseCheck.check(made) == "", "case 5 starts fair")
		damage[expected].call(made)
		var why: String = CaseCheck.check(made)
		check(why.contains(expected), "checker catches '%s' (said: '%s')" % [expected, why])


# The case is not saved, so a change in the order of random rolls would rewrite existing games.
func test_golden_case() -> void:
	var golden: Dictionary = Num.whole(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/case-2026.json")))
	check(case_summary(SpyCase.generate(data, 2026)) == golden, "game 2026 has the same case as when recorded")


static func case_summary(made) -> Dictionary:
	return {"spy": made.spy, "item": made.used_item, "heard": made.heard,
		"incidents": made.incidents.map(func(e): return {"room": e.room, "watch": e.watch, "report": e.report, "claim": made.claims[e.watch]})}


# Sail and wait out the voyage.
func sail(game, to: String) -> String:
	var why: String = game.apply({"type": "travel", "to": to})
	wait_out(game)
	return why


func wait_out(game) -> void:
	while not game.voyage.is_empty():
		var why: String = game.apply({"type": "wait", "watches": 1})
		if why != "":              # a stuck game must fail a check, not hang the run
			check(false, "stuck while waiting: " + why)
			return


# A game with a sound ship and a patient crew, so that one rule can be tested at a time.
func fresh(seed_number := 1):
	var game = full_game(seed_number)
	game.fault["in"] = 0
	game.next_treat = 9999
	return game


func full_game(seed_number: int):
	var game = Game.new(data)
	game.new_game(seed_number)
	return game


func test_travel_and_jobs() -> void:
	var expected: Dictionary = Num.whole(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/expected.json")))
	for route in expected.journey_cost:
		var p: PackedStringArray = route.split(">")
		var game = fresh()
		game.port = p[0]
		check(sail(game, p[1]) == "" and game.port == p[1], "travel " + route)
		check(game.cash == 1500 - expected.journey_cost[route], "charge " + route)
		check(game.day() == 1 + data.days_between(p[0], p[1]), "days " + route)

	var game = fresh()
	check(game.apply({"type": "accept", "job": "j01"}) == "" and game.job.pay == 520, "take j01 at 520")
	check(game.apply({"type": "accept", "job": "j02"}) != "", "only one job at a time")
	var before: int = game.cash
	var fare: int = expected.journey_cost["haven>greenreach"]
	sail(game, "greenreach")
	check(game.cash == before - fare + 520 and game.job.is_empty(), "delivered on time and paid: %d" % game.cash)
	check(game.standing.brokers == 0, "one delivery does not change standing")
	sail(game, "haven")
	check(not Jobs.offers(game).any(func(o): return o.id == "j01"), "a taken job is not back after 4 days")
	game.apply({"type": "wait", "watches": 20})
	var again: Array = Jobs.offers(game).filter(func(o): return o.id == "j01")
	check(again.size() == 1 and again[0].pay in [470, 520, 570], "it returns after 8 days at 90, 100 or 110%")

	game = fresh()                                  # late: 5 days allowed, 3 days over
	game.apply({"type": "accept", "job": "j01"})
	game.apply({"type": "wait", "watches": 24})
	before = game.cash
	sail(game, "greenreach")
	check(game.cash == before - fare + 520 * 70 / 100, "3 days late pays 70 percent: %d" % (game.cash - before))

	game = fresh()
	game.standing.brokers = -1
	check(Jobs.offers(game).filter(func(o): return o.id == "j01")[0].pay == 420, "poor standing pays 80%")
	game.standing.brokers = -2
	check(Jobs.offers(game).is_empty(), "hostile: no jobs")

	game = fresh()                                  # a decision with no roll
	game.apply({"type": "accept", "job": "j02"})
	sail(game, "kilnholm")
	check(not game.deciding.is_empty(), "arrival opens the decision")
	check(sail(game, "haven") == "a decision is waiting", "nothing else until decided")
	check(moves(game).size() == 2, "two choices offered")
	check(game.apply({"type": "decide", "option": 5}) != "", "no such choice")
	before = game.cash
	check(game.apply({"type": "decide", "option": 1}) == "", "sell to the buyer")
	check(game.cash == before + 1000 and game.standing.consortium == -1 and game.standing.brokers == -1, "paid, and two factions remember")

	var passes := 0                                 # a choice that needs 3 or better
	for s in 3000:
		var g = fresh(s)
		g.apply({"type": "accept", "job": "j03"})
		sail(g, "rafe")
		g.apply({"type": "decide", "option": 1})
		var rolled: Dictionary = g.events.filter(func(e): return e.kind == "rolled")[0]
		passes += int(rolled.passed)
		check(g.nerve_until == g.day() + 5 and rolled.passed == (rolled.die >= 3), "roll %d needs 3" % rolled.die)
	check(passes > 1850 and passes < 2150, "3 or better about two times in three: %d of 3000" % passes)


# Random play using only the listed actions.
func test_random_games() -> void:
	var refused := 0
	var replays := 0
	var broken := {}
	var reached := {}
	var happened := {}
	for s in 1200:
		var game = full_game(s)
		var pick = Rng.new()
		pick.setup(s + 500000)
		var saved_at := pick.between("events", 0, 60)
		var saved := ""
		var step := 0
		while game.day() < 24:
			var legal: Array = game.legal_actions()
			if step == saved_at:
				saved = Save.to_text(game)
			var action: Dictionary = vary(game, legal[pick.between("events", 0, legal.size() - 1)], pick)
			reached[action.type] = true
			if game.apply(action) != "":      # stop: a game that refuses its own list may never end
				refused += 1
				break
			for e in game.events:
				happened[e.kind] = true
			step += 1
			if game.cash < 0:
				broken["cash below zero"] = s
			if Market.space(game) < 0:
				broken["hold overfull"] = s
			if game.morale < 0 or game.morale > 5 or game.standing.values().any(func(v): return absi(v) > 2):
				broken["morale or standing out of range"] = s
			if game.debts.values().any(func(d): return d.owed <= 0):
				broken["a debt of nothing"] = s
		var replay = full_game(s)
		for action in game.history:
			replay.apply(action)
		replays += int(Save.to_text(replay) == Save.to_text(game))
		if saved != "":
			var loaded = Save.from_text(saved, data).game
			for action in game.history.slice(saved_at):
				loaded.apply(action)
			check(Save.to_text(loaded) == Save.to_text(game), "game %d continues the same after loading" % s)
	check(broken.is_empty(), "limits held: %s" % [broken])
	check(refused == 0, "every listed action is accepted (%d refused)" % refused)
	check(replays == 1200, "every game replays to the same bytes (%d of 1200)" % replays)
	check(reached.size() == 12 + Investigate.KINDS.size(), "every kind of action was used: %s" % [reached.keys()])
	for kind in ["report", "borrowed", "refinanced", "rolled_over", "overdue", "assassin", "accident", "treat_missed",
			"recycler_failed", "seized", "patched", "repaired"]:
		check(happened.has(kind), "random games reach: " + kind)


func test_voyage() -> void:
	var game = fresh()
	game.apply({"type": "accept", "job": "j01"})
	check(game.apply({"type": "travel", "to": "sanctum"}) == "" and game.port == "haven", "departed, not arrived")
	check(moves(game) == [{"type": "wait", "watches": 1}], "only waiting while under way, apart from looking into things")
	check(game.apply({"type": "travel", "to": "rafe"}) != "" and game.apply({"type": "accept", "job": "j02"}) != "", "nothing else under way")
	var total: int = data.days_between("haven", "sanctum") * 4
	check(game.apply({"type": "wait", "watches": total + 1}) != "", "cannot wait past the arrival")
	var arrivals := 0
	for n in total:
		check(game.port == "haven", "not there early")
		game.apply({"type": "wait", "watches": 1})
		arrivals += game.events.filter(func(e): return e.kind == "arrived").size()
	check(arrivals == 1 and game.port == "sanctum" and game.voyage.is_empty() and game.day() == 5, "arrives once, on day 5")
	var part = fresh()
	part.apply({"type": "travel", "to": "sanctum"})
	part.apply({"type": "wait", "watches": 6})
	var loaded = Save.from_text(Save.to_text(part), data).game
	check(loaded != null and loaded.voyage == part.voyage, "a voyage is saved")
	check(game.rng.states.spy != SpyCase.generate(data, 1)._rng.states.spy, "the game's streams are not the case's")


# Each rule, on its own.
func test_job_rules() -> void:
	var game = fresh()                              # second ordinary delivery for a port
	for n in 2:
		game.apply({"type": "accept", "job": "j01"})
		sail(game, "greenreach")
		sail(game, "haven")
		game.apply({"type": "wait", "watches": 32})
	check(game.standing.brokers == 1, "two deliveries earn +1: %d" % game.standing.brokers)

	game = fresh()
	game.standing.guild = -2
	check(not Jobs.offers(game).any(func(o): return o.id == "j01"), "no job to a closed port")

	game = fresh()                                  # late on a decision job: 4 days allowed, 2 over
	game.apply({"type": "accept", "job": "j02"})
	game.apply({"type": "wait", "watches": 16})
	sail(game, "kilnholm")
	var before: int = game.cash
	game.apply({"type": "decide", "option": 0})
	check(game.cash == before + 700 * 80 / 100, "late decision job pays less: %d" % (game.cash - before))

	game = fresh()                                  # wait it out: two more days, paid for
	game.apply({"type": "accept", "job": "j03"})
	sail(game, "rafe")
	before = game.cash
	var day_before: int = game.day()
	game.apply({"type": "decide", "option": 0})
	check(game.cash == before + 1100 - 2 * (70 + data.ports.rafe.fuel_per_day), "the delay costs wages and fuel")
	check(game.day() == day_before and not game.voyage.is_empty(), "the delay has to be waited")
	wait_out(game)
	check(game.day() == day_before + 2 and game.port == "rafe", "two days later, same port")

	game = fresh()                                  # paying up front
	game.apply({"type": "accept", "job": "j03"})
	sail(game, "rafe")
	before = game.cash
	game.apply({"type": "decide", "option": 2})
	check(game.cash == before - 400 + 1100 and game.standing.syndicates == 1, "bribe paid, then the fee")

	game = fresh()                                  # a choice that costs morale
	game.port = "greenreach"
	game.apply({"type": "accept", "job": "j05"})
	sail(game, "saltmere")
	before = game.morale
	game.apply({"type": "decide", "option": 0})
	check(game.morale == before - 1, "carrying both costs morale: %d to %d" % [before, game.morale])

	var seen := {}
	for s in 200:                                   # failed rolls, and low morale
		for job_case in [["j03", "rafe", 1], ["j08", "greenreach", 0], ["j05", "saltmere", 2]]:
			var g = fresh(s)
			g.port = data.jobs[job_case[0]].from_port
			g.morale = 2 if s % 2 else 4
			g.apply({"type": "accept", "job": job_case[0]})
			sail(g, job_case[1])
			before = g.cash
			g.apply({"type": "decide", "option": job_case[2]})
			var rolled: Dictionary = g.events.filter(func(e): return e.kind == "rolled")[0]
			check(rolled.total == rolled.die - (1 if s % 2 else 0), "low morale takes 1 off the roll")
			if rolled.passed:
				continue
			seen[job_case[0]] = true
			if job_case[0] == "j03":
				check(g.cash == before - 300 and g.standing.union == 0, "failed bluff: fined, not paid")
			elif job_case[0] == "j08":
				check(g.cash == before and g.standing.guild == -1, "caught copying: no pay, Guild remembers")
			else:
				check(g.cash > before and g.standing.guild == -1, "paid even on a fail, Guild remembers")
	check(seen.size() == 3, "each kind of failure happened")

	game = fresh()                                  # standing stays within -2..2
	game.standing.guild = 1
	game.port = "kilnholm"
	game.apply({"type": "accept", "job": "j08"})
	sail(game, "greenreach")
	game.apply({"type": "decide", "option": 2})
	check(game.standing.guild == 2, "standing stops at 2: %d" % game.standing.guild)

	var text := Save.to_text(game)
	for bad in [text.replace("\"taken\": {\n\t\t\"j08\"", "\"taken\": {\n\t\t\"j99\""),
			Save.to_text(fresh()).replace("\"job\": {}", "\"job\": {\"id\": \"j99\", \"day\": 1, \"pay\": 5}")]:
		check(bad.contains("j99") and Save.from_text(bad, data).game == null, "an unknown job in a save is refused")


# A risky roll, taken `days_on` days after the last one.
func roll_after(days_on: int, seed_number: int) -> Dictionary:
	var game = fresh(seed_number)
	game.apply({"type": "accept", "job": "j03"})
	sail(game, "rafe")
	game.nerve_until = game.day() + 5 - days_on
	game.apply({"type": "decide", "option": 1})
	var rolled: Dictionary = game.events.filter(func(e): return e.kind == "rolled")[0]
	rolled["bonus"] = rolled.total - rolled.die
	rolled["left"] = game.nerve_until - game.day()
	return rolled


func test_risk_and_choice_pay() -> void:
	for s in 30:
		var first = fresh(s)
		first.apply({"type": "accept", "job": "j03"})
		sail(first, "rafe")
		first.apply({"type": "decide", "option": 1})
		check(first.events.filter(func(e): return e.kind == "rolled")[0].total <= 6, "no bonus on the first risk")
		check(roll_after(1, s).bonus == 1 and roll_after(5, s).bonus == 1, "+1 up to 5 days later")
		check(roll_after(6, s).bonus == 0, "gone after 5 days")
		check(roll_after(0, s).bonus == 1 and roll_after(0, s).left == 5, "never more than 1, and the 5 days restart")

	var game = fresh()                              # a choice job's pay follows standing
	game.standing.consortium = 0
	game.standing.brokers = -1
	game.apply({"type": "accept", "job": "j02"})
	check(game.job.pay == 560, "poor standing: offered at 80 percent: %d" % game.job.pay)
	sail(game, "kilnholm")
	var before: int = game.cash
	game.apply({"type": "decide", "option": 1})
	check(game.cash == before + 800, "the chosen option is scaled too: %d" % (game.cash - before))

	var seen := {}                                  # and varies when it comes round again
	for s in 60:
		var g = fresh(s)
		g.apply({"type": "accept", "job": "j02"})
		sail(g, "kilnholm")
		g.apply({"type": "decide", "option": 0})
		sail(g, "haven")
		g.apply({"type": "wait", "watches": 32})
		g.apply({"type": "accept", "job": "j02"})
		var offered: int = g.job.pay
		sail(g, "kilnholm")
		before = g.cash
		g.apply({"type": "decide", "option": 0})
		check(g.cash - before == offered, "paid what was offered: %d" % offered)
		seen[offered] = true
	check(seen.size() == 3 and seen.has_all([630, 700, 770]), "90, 100 and 110 percent: %s" % [seen.keys()])


func test_market() -> void:
	var expected: Dictionary = Num.whole(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/prices.json")))
	var wrong := 0
	var game = fresh()
	for key in expected:
		var part: PackedStringArray = key.split(":")
		game.port = part[0]
		game.standing[data.ports[part[0]].faction] = int(part[2])
		wrong += int(Market.price(game, part[1], "buy") != expected[key][0] or Market.price(game, part[1], "sell") != mini(expected[key][0], expected[key][1]))
	check(wrong == 0 and expected.size() == 180, "prices match the simulator (%d wrong of %d)" % [wrong, expected.size()])

	game = fresh()                                  # Haven: alloys 60, sold back at 53, 8 a visit
	check(game.apply({"type": "buy", "good": "alloys", "crates": 9}) != "", "no more than 8 a visit")
	check(game.apply({"type": "buy", "good": "alloys", "crates": 5}) == "" and game.cash == 1200, "bought 5")
	check(game.apply({"type": "buy", "good": "alloys", "crates": 4}) != "", "only 3 left")
	check(game.apply({"type": "sell", "good": "alloys", "crates": 2}) == "" and game.cash == 1306, "sold 2 at 53")
	check(game.cargo == {"alloys": 3} and game.cargo_cost == {"alloys": 180}, "cost follows the crates")
	game.apply({"type": "wait", "watches": 12})
	check(Market.can_buy(game, "alloys") == 3, "not restocked after 3 days")
	game.apply({"type": "wait", "watches": 4})
	check(Market.can_buy(game, "alloys") == 8, "restocked after 4")

	game = fresh()                                  # the job's crates and the trade cargo share the hold
	game.apply({"type": "accept", "job": "j01"})
	check(Market.space(game) == 8, "j01 takes 8 of 16")
	game.apply({"type": "buy", "good": "water", "crates": 8})
	check(Market.can_buy(game, "staples") == 0, "hold full")
	game = fresh()
	game.apply({"type": "buy", "good": "water", "crates": 8})
	game.apply({"type": "buy", "good": "staples", "crates": 1})
	check(not Jobs.offers(game).any(func(o): return o.id == "j01"), "no job that will not fit")

	game = fresh()                                  # demand per visit, and a new visit on arrival
	game.cargo = {"luxuries": 5}
	game.cargo_cost = {"luxuries": 500}
	check(Market.can_sell(game, "luxuries") == 2, "a port takes 2 luxuries")
	game.apply({"type": "sell", "good": "luxuries", "crates": 2})
	game.apply({"type": "wait", "watches": 4})
	check(Market.can_sell(game, "luxuries") == 0, "waiting is not a new visit")
	sail(game, "greenreach")
	check(Market.can_sell(game, "luxuries") == 2, "arriving is")
	game.standing.guild = -2
	check(Market.can_sell(game, "luxuries") == 0 and Market.can_buy(game, "water") == 0, "hostile: no market")

	var seized := 0                                 # inspections
	var at_rafe := 0
	for s in 1200:
		var g = fresh(s)
		g.cargo = {"stimulants": 2, "water": 2}
		g.cargo_cost = {"stimulants": 200, "water": 20}
		var fare: int = data.days_between("haven", "kilnholm") * 98 + 77
		sail(g, "kilnholm")
		if not g.cargo.has("stimulants"):
			seized += 1
			check(g.cash == 1500 - fare - 200 and g.cargo == {"water": 2}, "seized and fined 200, legal goods left")
		g = fresh(s)
		g.cargo = {"elixir": 1}
		g.cargo_cost = {"elixir": 100}
		sail(g, "rafe")
		at_rafe += int(not g.cargo.has("elixir"))
	check(seized > 60 and seized < 150, "about 1 journey in 12 loses restricted goods: %d of 1200" % seized)
	check(at_rafe > 400 and at_rafe < 540, "elixir is often found at Rafe: %d of 1200" % at_rafe)


func test_sharks() -> void:
	var game = fresh()
	check(game.apply({"type": "borrow", "shark": "vell"}) == "" and game.cash == 2500, "1,000 lent")
	check(game.debts.vell == {"owed": 1300, "due": 9}, "1,300 in 8 days")
	check(game.apply({"type": "borrow", "shark": "vell"}) != "", "one loan each")
	check(game.apply({"type": "repay", "shark": "vell"}) == "" and game.cash == 1200 and game.debts.is_empty(), "repaid")

	game = fresh()                                  # a cost that cannot be met forces a loan
	game.cash = 10
	sail(game, "greenreach")
	check(game.debts.has("vell") and game.cash == 1010 - 252, "borrowed to sail: %d" % game.cash)
	game.debts = {"vell": {"owed": 1300, "due": 30}, "dace": {"owed": 1300, "due": 30}}
	game.cash = 0
	game.apply({"type": "wait", "watches": 4})
	check(game.cash == 930 and game.debts.vell == {"owed": 2600, "due": 30}, "both owed: Vell lends again, same due date")

	game = fresh()                                  # late
	game.apply({"type": "borrow", "shark": "vell"})
	game.cargo = {"water": 3, "staples": 3}
	game.cargo_cost = {"water": 24, "staples": 30}
	game.apply({"type": "wait", "watches": 32})
	check(game.debts.vell.owed == 1300, "not late on day 9")
	game.apply({"type": "wait", "watches": 4})
	check(game.debts.vell == {"owed": 1630, "due": 17}, "a quarter more: %s" % [game.debts.vell])
	check(Market.space(game) == 14, "the collector took 4 of 6 crates")

	game = fresh()                                  # rollover
	game.apply({"type": "borrow", "shark": "vell"})
	check(game.apply({"type": "rollover"}) == "" and game.debts == {"dace": {"owed": 1760, "due": 9}}, "rolled at +35: %s" % [game.debts])
	check(game.apply({"type": "rollover"}) != "", "once a visit")

	game = fresh()                                  # borrowing from one to pay the other, both orders
	game.apply({"type": "borrow", "shark": "vell"})
	sail(game, "greenreach")
	game.apply({"type": "borrow", "shark": "dace"})
	game.apply({"type": "repay", "shark": "vell"})
	check(game.debts.dace.owed == 1760, "borrow then repay costs the rollover: %d" % game.debts.dace.owed)
	game = fresh()
	game.apply({"type": "borrow", "shark": "vell"})
	sail(game, "greenreach")
	game.apply({"type": "repay", "shark": "vell"})
	game.apply({"type": "borrow", "shark": "dace"})
	check(game.debts.dace.owed == 1760, "repay then borrow costs it too: %d" % game.debts.dace.owed)
	game = fresh()
	game.apply({"type": "borrow", "shark": "vell"})
	sail(game, "greenreach")
	game.apply({"type": "repay", "shark": "vell"})
	sail(game, "haven")
	game.apply({"type": "borrow", "shark": "dace"})
	check(game.debts.dace.owed == 1300, "a later visit is an ordinary loan")

	var tries := [0, 0, 0]                          # assassins: both owed, a big debt, a small one
	var wounds := 0
	var cases := [{"vell": {"owed": 1300, "due": 30}, "dace": {"owed": 1300, "due": 30}},
		{"vell": {"owed": 2300, "due": 30}}, {"vell": {"owed": 2290, "due": 30}}]
	for s in 600:
		for i in 3:
			var g = fresh(s)
			g.debts = cases[i].duplicate(true)
			g.apply({"type": "travel", "to": "greenreach"})
			while g.port != "greenreach":          # stop at arrival: a wound must still be waited out
				g.apply({"type": "wait", "watches": 1})
			for e in g.events:
				if e.kind == "assassin":
					tries[i] += 1
					if e.wounded:
						wounds += 1
						check(g.day() == 3 and g.cash == 1500 - 252 - 300 and moves(g) == [{"type": "wait", "watches": 1}], "wounded: 300, and laid up")
						wait_out(g)
						check(g.day() == 5 and g.port == "greenreach", "two days later")
					else:
						check(g.morale == 3, "escaped: shaken")
	check(tries[0] > 60 and tries[1] > 60 and tries[2] == 0 and wounds > 0, "who is hunted: %s, %d wounded" % [tries, wounds])


# Wounded on arrival while a choice is waiting.
func test_wound_and_choice() -> void:
	var found := 0
	for s in 600:
		var game = fresh(s)
		game.apply({"type": "accept", "job": "j03"})
		game.debts = {"vell": {"owed": 1300, "due": 30}, "dace": {"owed": 1300, "due": 30}}
		game.apply({"type": "travel", "to": "rafe"})
		for n in 12:
			game.apply({"type": "wait", "watches": 1})
		if game.deciding.is_empty() or game.voyage.is_empty():
			continue
		found += 1
		check(game.legal_actions()[0].type == "decide" and game.apply({"type": "decide", "option": 0}) == "", "can still decide")
		wait_out(game)
		check(game.day() == 8 and game.deciding.is_empty(), "both delays served, 2 and 2: day %d" % game.day())
	check(found > 0, "a wound met a waiting choice %d times" % found)


# Everything a game offers apart from investigating.
func moves(game) -> Array:
	return game.legal_actions().filter(func(a): return not a.type in Investigate.KINDS)


func vary(game, action: Dictionary, pick) -> Dictionary:
	if not action.type in Investigate.KINDS or action.type == "confront":
		return action
	var out := action.duplicate()
	if out.has("person"):
		out.person = game.case.crew[pick.between("events", 0, game.case.crew.size() - 1)]
	if out.has("watch"):
		out.watch = pick.between("events", 0, Investigate.last_watch(game))
	if out.has("room"):
		var rooms: Array = data.rooms.keys()
		if out.type == "read_door":
			rooms = data.spy_case.door_sensor_rooms
		elif out.type == "read_record":
			rooms = data.spy_case.logged_rooms
		out.room = rooms[pick.between("events", 0, rooms.size() - 1)]
	return out


func look(game, action: Dictionary) -> Variant:
	check(game.apply(action) == "", "can do %s" % [action])
	return game.notes.filter(func(n): return n.type == action.type).back().result


func test_notes() -> void:
	var game = fresh(7)
	check(game.apply({"type": "ask_where", "person": "kovac", "watch": 0}) != "", "nothing past on day 1")
	check(game.apply({"type": "inspect", "room": "nowhere"}) != "", "no such room")
	for n in 5:
		look(game, {"type": "ask_about", "person": "kovac"})
	check(game.apply({"type": "read_integrity"}) != "" and Investigate.examples(game).is_empty(), "five a day")
	game.apply({"type": "wait", "watches": 4})
	check(Investigate.left_today(game) == 5 and game.notes.back().type == "report", "a new day: five more, and a report")
	check(game.apply({"type": "ask_where", "person": "kovac", "watch": 4}) != "", "today is not yet on record")
	check(game.apply({"type": "read_door", "room": "mess", "watch": 0}) != "", "the mess has no door sensor")

	# every note is what the case says on the day it was taken
	var wrong := 0
	var alibis := 0
	for s in 200:
		var g = fresh(s)
		var spy: String = g.case.spy
		g.apply({"type": "wait", "watches": 16})          # day 5: all four reported
		check(g.notes.filter(func(n): return n.type == "report").map(func(n): return n.day) == [2, 3, 4, 5], "four reports, each dated its own morning")
		check(Investigate.confrontations(g).is_empty(), "nothing to confront anyone with")
		var w: int = g.case.incidents[2].watch
		var said: String = look(g, {"type": "ask_where", "person": spy, "watch": w})
		check(Investigate.confrontations(g).is_empty(), "a claim alone is not enough")
		if said in data.spy_case.logged_rooms:
			var there: Array = look(g, {"type": "read_record", "room": said, "watch": w})
			var ask := {"type": "confront", "person": spy, "about": "alibi", "ref": 2}
			if not spy in there and ask in Investigate.confrontations(g):
				alibis += 1
				check(look(g, ask) == "I must have the watch wrong.", "caught out, the spy slips")
		g.apply({"type": "wait", "watches": 4})
		var room: String = g.case.incidents[0].room
		var trace := {"type": "confront", "person": spy, "about": "trace", "ref": g.case.used_item}
		check(g.apply(trace) != "", "no clue to show before it is found")
		look(g, {"type": "inspect", "room": room})
		check(look(g, trace) == "Half the ship uses that.", "shown the clue they used")
		look(g, {"type": "search", "person": spy})
		for n in g.notes:
			match n.type:
				"ask_where": wrong += int(n.result != g.case.ask_where(n.person, n.watch, n.day))
				"read_record": wrong += int(n.result != g.case.room_record(n.room, n.watch, n.day))
				"inspect": wrong += int(n.result != g.case.inspect(n.room, n.day))
				"search": wrong += int(n.result != g.case.search(n.person, n.day))
		var loaded = Save.from_text(Save.to_text(g), data).game
		check(loaded != null and loaded.notes == g.notes, "notes are saved")
	check(wrong == 0, "every note matches the case (%d wrong)" % wrong)
	check(alibis > 100, "the spy's later alibi can be broken: %d of 200" % alibis)

	var agreed := 0                                       # a record that bears someone out offers nothing
	for s in 200:
		var g = fresh(s)
		g.apply({"type": "wait", "watches": 16})
		var w: int = g.case.incidents[2].watch
		for person in g.case.crew:
			var room: String = g.case.schedule[person][w]
			if person == g.case.spy or not room in data.spy_case.logged_rooms:
				continue
			look(g, {"type": "ask_where", "person": person, "watch": w})
			look(g, {"type": "read_record", "room": room, "watch": w})
			agreed += 1
			check(Investigate.confrontations(g).is_empty(), "no quarrel with a story the record bears out")
			break
	check(agreed > 150, "such cases came up: %d" % agreed)

	var early = fresh(3)                                  # notes are dated: what could not be seen then is not added later
	early.apply({"type": "wait", "watches": 4})
	look(early, {"type": "search", "person": early.case.spy})
	early.apply({"type": "wait", "watches": 16})
	check(not early.notes.filter(func(n): return n.type == "search")[0].result.any(func(f): return f.get("recent", false)), "an early search stays as it was")


func test_ship() -> void:
	var game = fresh()                              # treats
	game.next_treat = 8
	game.apply({"type": "wait", "watches": 28})     # day 8
	check(game.morale == 4 and game.apply({"type": "treat"}) == "" and game.next_treat == 16 and game.morale == 4, "the due treat")
	check(game.apply({"type": "treat"}) == "" and game.morale == 5, "one extra")
	game.morale = 3
	check(game.apply({"type": "treat"}) != "", "only one extra a visit")
	game.apply({"type": "wait", "watches": 32})     # day 16
	check(game.morale == 3, "not yet missed")
	game.apply({"type": "wait", "watches": 4})
	check(game.morale == 2 and game.next_treat == 24, "missed: morale falls")
	game = fresh()
	game.next_treat = 8
	game.apply({"type": "wait", "watches": 20})     # day 6: two days early counts
	game.apply({"type": "treat"})
	check(game.next_treat == 16, "bought early")

	var accidents := 0
	for s in 600:
		for low in [2, 3]:
			var g = fresh(s)
			g.morale = low
			sail(g, "greenreach")
			var had: bool = g.events.any(func(e): return e.kind == "accident")
			check(not had or (low == 2 and g.cash == 1500 - 252 - 150), "accidents only when miserable, costing 150")
			accidents += int(had)
	check(accidents > 240 and accidents < 360, "half of miserable arrivals: %d of 600" % accidents)

	var first := {}                                 # the recycler
	for s in 60:
		var g = full_game(s)
		g.next_treat = 9999
		var when: int = g.fault["in"]
		first[when] = true
		for n in when:
			check(g.fault.broken == 0, "not broken early")
			sail(g, ["greenreach", "haven"][n % 2])
		check(g.fault.broken == 1 and g.morale == 3, "fails on journey %d" % when)
	check(first.size() == 3, "on any of the first three")
	game = fresh()
	game.fault = {"broken": 1, "patched": 0, "in": 0}
	game.port = "greenreach"
	check(not Jobs.offers(game).any(func(o): return o.id == "j05"), "no passengers while broken")
	sail(game, "haven")
	check(game.morale == 3, "another point each journey")
	var before: int = game.cash
	check(game.apply({"type": "repair"}) != "", "not at Haven")
	check(game.apply({"type": "patch"}) == "" and game.cash == before - 120, "patched for 120")
	for n in 2:
		sail(game, ["greenreach", "haven"][n])
	check(game.fault.broken == 0, "holds two journeys")
	sail(game, "kilnholm")
	check(game.fault.broken == 1, "fails again on the third")
	game.cash = 1000
	check(game.apply({"type": "repair"}) == "" and game.cash == 600, "repaired for 400")
	for n in 6:
		sail(game, ["haven", "kilnholm"][n % 2])
	check(game.fault.broken == 0, "stays repaired")

	game = fresh()                                  # wages while waiting
	before = game.cash
	game.apply({"type": "wait", "watches": 3})
	check(game.cash == before, "nothing within a day")
	game.apply({"type": "wait", "watches": 9})
	check(game.cash == before - 3 * 70, "three days' wages")
	game = fresh()                                  # no charges at sea
	game.apply({"type": "borrow", "shark": "vell"})
	game.debts.vell.due = 2
	game.apply({"type": "travel", "to": "sanctum"})
	before = game.cash
	game.apply({"type": "wait", "watches": 12})
	check(game.cash == before and game.debts.vell.owed == 1300, "no wages or collectors under way")

	var bad := Save.to_text(fresh()).replace("\"cargo\": {}", "\"cargo\": {\"gold\": 1}").replace("\"cargo_cost\": {}", "\"cargo_cost\": {\"gold\": 1}")
	check(bad.contains("gold") and Save.from_text(bad, data).game == null, "unknown goods in a save are refused")
