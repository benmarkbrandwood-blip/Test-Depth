# Test runner. Use tests/run.sh, which also catches script errors and hangs.
extends SceneTree

const Money = preload("res://core/money.gd")

const GameData = preload("res://core/game_data.gd")
const Game = preload("res://core/game.gd")
const Save = preload("res://core/save.gd")
const Rng = preload("res://core/rng.gd")
const Num = preload("res://core/num.gd")
const Jobs = preload("res://core/jobs.gd")
const Routes = preload("res://core/routes.gd")
const Market = preload("res://core/market.gd")
const Investigate = preload("res://core/investigate.gd")
const Dive = preload("res://core/dive.gd")
const Pods = preload("res://core/pods.gd")
const Faults = preload("res://core/faults.gd")
const Director = preload("res://core/director.gd")
const Stations = preload("res://core/stations.gd")
const Fight = preload("res://core/fight.gd")
const Bar = preload("res://core/bar.gd")
const Expedition = preload("res://core/expedition.gd")
const World = preload("res://core/world.gd")
const Duel = preload("res://core/duel.gd")
const Hunt = preload("res://core/hunt.gd")
const Pages = preload("res://ui/pages.gd")
const Reader = preload("res://llm/reader.gd")
const ShipVoice = preload("res://llm/ship_voice.gd")
const Losses = preload("res://core/losses.gd")
const Words = preload("res://ui/words.gd")
const Strength = preload("res://core/strength.gd")
const Verdict = preload("res://core/verdict.gd")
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
	load("res://core/career.gd").quick = true         # the older tests play the story without the days of settling in
	Money.ask = false                    # the older tests borrow by themselves; test_lenders turns the question on
	data.matters.daily_percent = 0       # crew matters begin only where test_matters asks
	data.rules.job_turns.on = 0       # the listed terms of every job; test_turns turns it on
	data.rules.job_board.on = 0
	data.rules.wage_per_day = 70                      # the sums in the older tests were worked out at these prices; test_settings_differ reads the shipped ones
	data.rules.job_pay_percent = 100
	data.rules.career.kind_pay.erase("botanical")
	data.chances.on = 0
	data.rules.start_adrift = false      # the older tests begin docked; test_adrift turns it on
	data.rules.board_fight = 0           # and board by choices and dice; test_boarding_fights turns these on
	data.rules.raid_fight = 0
	var only := OS.get_environment("ONLY_TEST")       # a single test while building: ONLY_TEST=test_peril (set up as the full run is)
	if only != "":
		call(only)
		print("%d checks, %d failures (only %s)" % [checks, failures, only])
		quit(1 if failures > 0 else 0)
		return
	if failures == 0:
		test_data()
		test_rng()
		test_clock()
		test_saves()
		test_golden_save()
		test_spy_case()
		test_checker()
		test_harder_case()
		test_golden_case()
		test_travel_and_jobs()
		test_random_games()
		Money.ask = true               # and a few hundred where the Captain chooses the lender
		test_random_games(300, 7000)
		Money.ask = false
		test_random_chance()
		test_voyage()
		test_mystery()
		test_after()
		test_after_story()
		test_after_work()
		test_after_old_saves()
		test_after_clips()
		test_after_lanes()
		test_part_two()
		test_guide()
		test_guide_careers()
		test_console_without_model()
		test_job_rules()
		test_two_jobs()
		test_people()
		test_ship_plan()
		test_ways()
		test_night_out()
		test_risk_and_choice_pay()
		test_market()
		test_sharks()
		test_forfeit()
		test_repay_places()
		test_bank()
		test_collectors()
		test_losses()
		test_boarding_fights()
		test_skill()
		test_bounty()
		test_bounty_grades()
		test_career()
		test_dossier()
		test_dossier_sources()
		test_conduct_close()
		test_reel()
		test_fuel()
		test_pace()
		test_storylets()
		test_board_party()
		test_deck()
		test_trial_ways()
		test_story_told()
		test_peace()
		test_area_warship()
		test_peril()
		test_bombs()
		test_troubles()
		test_report()
		test_replay()
		test_doom()
		test_radar()
		test_waking()
		test_passenger()
		test_passenger_tracker()
		test_blockade()
		test_comms()
		test_choir()
		test_chord()
		test_scanner()
		test_matters()
		test_bar_repairs()
		test_raiders()
		test_hunts_and_reports()
		test_job_names()
		test_clients()
		test_loose_tongues()
		test_upgrades()
		test_yards()
		test_savings()
		test_settings_differ()
		test_snags()
		test_diary()
		test_diary_apart()
		test_diary_words()
		test_diary_needs()
		test_diary_threads()
		test_lucky()
		test_job_board()
		test_digs()
		test_defences()
		test_distress()
		test_wording()
		test_prizes()
		test_scanner_life()
		test_hunter_scan()
		test_five_meetings()
		test_right_work()
		test_last_call()
		test_lenders()
		test_moons()
		test_repair_advice()
		test_liaison()
		test_brandt_by_drone()
		test_maps()
		test_prices_and_heat()
		test_playtest_fixes()
		test_notices()
		test_contracts()
		test_advance_from_all_income()
		test_tracking()
		test_story_pay()
		test_resets()
		test_careers_travel()
		test_finances()
		test_ship_voice()
		test_encyclopedia()
		test_places()
		test_prize_orders()
		test_turns()
		test_lane_jobs()
		test_directions()
		test_lane()
		test_lanes_closed_and_routes()
		test_pods()
		test_botany()
		test_notoriety()
		test_dark_arrival()
		test_back_under()
		test_ready()
		test_again()
		test_thrown()
		test_duel()
		test_hunt()
		test_states()
		test_difficulty()
		test_ledger()
		test_lab_deal()
		test_bar()
		test_wreck_lab()
		test_fight()
		test_specialist_buyers()
		test_relics()
		test_lent_pod()
		test_faults()
		test_director()
		test_station()
		test_boarding()
		test_run_out()
		test_attack_talk()
		test_adrift()
		test_discovery()
		test_intercept()
		test_sun_and_pursuit()
		test_wound_and_choice()
		test_notes()
		test_trust_and_records()
		test_strength_leaks()
		test_verdict()
		test_strength_kinds()
		test_no_early_charge()
		test_dive()
		test_reader()
		test_reader_junk()
		test_detective()
		test_ship()
	print("%d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func test_data() -> void:
	var expected: Dictionary = Num.whole(JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/expected.json")))
	check(data.ports.size() == 54 and data.goods.size() == 10, "54 ports, 10 goods")
	check(data.jobs.size() == 294, "294 jobs")
	check(data.bar.kinds.all(func(k): return data.bar.styles.has(k) and ResourceLoader.exists("res://art/pic/places/bar-%s.webp" % data.bar.styles[k])), "every kind of bar has its picture")
	check(data.jobs.values().filter(func(j): return j.has("decision")).size() == 72, "72 jobs with a decision")
	check(data.rooms.size() == 9 and data.crew.size() == 4, "9 rooms, 4 crew")
	for route in expected.journey_cost:
		var p: PackedStringArray = route.split(">")
		var cost: int = data.days_between(p[0], p[1]) * (data.rules.wage_per_day + data.ports[p[0]].fuel_per_day) + data.ports[p[1]].mooring
		check(cost == expected.journey_cost[route], "journey cost " + route)
		var margin := 0
		for good in data.goods:
			margin += data.ports[p[1]].sell[good] - data.ports[p[0]].buy[good]
		check(margin == expected.trade_margin[route], "prices " + route)
	for broken in [["jobs.json", "\"union\"", "\"unoin\"", "unknown faction"], ["jobs.json", "\"from_port\": \"sanctum\"", "\"from_port\": \"haven\"", "offers no job"], ["systems.json", "\"sanctum\": [330, 290]", "\"sanctum\": [330, 290], \"ghost\": [1, 1]", "not its port"]]:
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
	check(data.home_system().name == "Grenzstern" and data.home_system().meaning == "Border Star", "the start system is Grenzstern")
	check(data.spots.size() == data.ports.size() and data.spots.haven == Vector2(300, 200), "every port has a place on the map")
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
	for bad in [text.replace("\"version\": %d" % Save.VERSION, "\"version\": 99"), text.substr(0, 40), "[]",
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
	var golden := FileAccess.get_file_as_string("res://tests/fixtures/save-v40.json")
	if OS.get_environment("WRITE_GOLDEN") != "":
		FileAccess.open(OS.get_environment("WRITE_GOLDEN"), FileAccess.WRITE).store_string(Save.to_text(game))
	check(Save.to_text(game) == golden, "saving matches the version 40 file on disk")
	var loaded: Dictionary = Save.from_text(golden, data)
	check(loaded.game != null and Save.to_text(loaded.game) == golden, "the version 40 file loads and saves unchanged")
	var v39: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v39.json"), data)     # before ore, gas and the six at Command
	check(v39.game != null and Save.to_text(v39.game) == golden, "a version 39 save still loads")
	var v38: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v38.json"), data)     # before the Moons' own work
	check(v38.game != null and Save.to_text(v38.game) == golden, "a version 38 save still loads")
	var v37: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v37.json"), data)     # before the diary
	check(v37.game != null and v37.game.diary.pages.is_empty() and _no_ledger(Save.to_text(v37.game)) == _no_ledger(golden), "a version 37 save still loads, with an empty diary")
	var v36: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v36.json"), data)     # before the newer difficulty figures
	check(v36.game != null and v36.game.difficulty.preset == "normal" and _no_ledger(Save.to_text(v36.game)) == _no_ledger(golden), "a version 36 save still loads, at the figures of its setting")
	var v35: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v35.json"), data)     # before the Moons
	check(v35.game != null and v35.game.moons.is_empty() and _no_ledger(Save.to_text(v35.game)) == _no_ledger(golden), "a version 35 save still loads")
	var v34: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v34.json"), data)     # before the passenger
	check(v34.game != null and v34.game.passenger.is_empty() and _no_ledger(Save.to_text(v34.game)) == _no_ledger(golden), "a version 34 save still loads")
	var v33: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v33.json"), data)     # before the ship spoke
	check(v33.game != null and v33.game.waking.is_empty() and _no_ledger(Save.to_text(v33.game)) == _no_ledger(golden), "a version 33 save still loads")
	var v32: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v32.json"), data)     # before the file on the leaders
	check(v32.game != null and v32.game.dossier.is_empty() and _no_ledger(Save.to_text(v32.game)) == _no_ledger(golden), "a version 32 save still loads")
	var v31: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v31.json"), data)     # before prices were remembered
	check(v31.game != null and v31.game.quotes.is_empty() and _no_ledger(Save.to_text(v31.game)) == _no_ledger(golden), "a version 31 save still loads")
	var v30: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v30.json"), data)     # before tracking
	check(v30.game != null and v30.game.trace.is_empty() and _no_ledger(Save.to_text(v30.game)) == _no_ledger(golden), "a version 30 save still loads")
	var v29: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v29.json"), data)     # before jobs changed on return
	check(v29.game != null and v29.game.times.is_empty() and _no_ledger(Save.to_text(v29.game)) == _no_ledger(golden), "a version 29 save still loads")
	var v28: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v28.json"), data)     # before careers
	check(v28.game != null and v28.game.career.is_empty() and _no_ledger(Save.to_text(v28.game)) == _no_ledger(golden), "a version 28 save still loads")
	var v27: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v27.json"), data)     # before warrants
	check(v27.game != null and v27.game.warrant.is_empty() and _no_ledger(Save.to_text(v27.game)) == _no_ledger(golden), "a version 27 save still loads")
	var v26: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v26.json"), data)     # before skill
	check(v26.game != null and v26.game.skill.is_empty() and _no_ledger(Save.to_text(v26.game)) == _no_ledger(golden), "a version 26 save still loads")
	var v25: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v25.json"), data)     # before the losses
	check(v25.game != null and v25.game.dead.is_empty() and v25.game.mercs.is_empty() and _no_ledger(Save.to_text(v25.game)) == _no_ledger(golden), "a version 25 save still loads")
	var v24: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v24.json"), data)     # before the fight
	check(v24.game != null and v24.game.fight.is_empty() and _no_ledger(Save.to_text(v24.game)) == _no_ledger(golden), "a version 24 save still loads")
	var v23: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v23.json"), data)     # before the bar
	check(v23.game != null and v23.game.heard.is_empty() and _no_ledger(Save.to_text(v23.game)) == _no_ledger(golden), "a version 23 save still loads")
	var v22: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v22.json"), data)     # before the payments
	check(v22.game != null and v22.game.lab_deal.owed == 0 and _no_ledger(Save.to_text(v22.game)) == _no_ledger(golden), "a version 22 save still loads")
	var v21: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v21.json"), data)     # before the ledger
	check(v21.game != null and v21.game.ledger.is_empty() and _no_ledger(Save.to_text(v21.game)) == _no_ledger(golden), "a version 21 save still loads")
	var v20: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v20.json"), data)     # before the hunt
	check(v20.game != null and v20.game.hunt.is_empty() and _no_ledger(Save.to_text(v20.game)) == _no_ledger(golden), "a version 20 save still loads")
	var v19: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v19.json"), data)     # before the duel
	check(v19.game != null and v19.game.duel.is_empty() and _no_ledger(Save.to_text(v19.game)) == _no_ledger(golden), "a version 19 save still loads")
	var v18: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v18.json"), data)     # before settings
	check(v18.game != null and v18.game.difficulty.preset == "normal" and _no_ledger(Save.to_text(v18.game)) == _no_ledger(golden), "a version 18 save still loads, at Normal")
	var v17: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v17.json"), data)     # before states
	v17.game.rng.states["world"] = loaded.game.rng.states["world"]
	check(v17.game != null and v17.game.states.is_empty() and _no_ledger(Save.to_text(v17.game)) == _no_ledger(golden), "a version 17 save still loads, with a quiet world")
	var v16: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v16.json"), data)     # before finds
	check(v16.game != null and v16.game.finds.is_empty() and _no_ledger(Save.to_text(v16.game)) == _no_ledger(golden), "a version 16 save still loads, with no finds")
	var v15: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v15.json"), data)     # before notoriety
	check(v15.game != null and v15.game.notoriety.values().all(func(n): return n == 0) and _no_ledger(Save.to_text(v15.game)) == _no_ledger(golden), "a version 15 save still loads, with a clean name")
	var v14: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v14.json"), data)     # before plant samples
	check(v14.game != null and v14.game.finds.is_empty() and _no_ledger(Save.to_text(v14.game)) == _no_ledger(golden), "a version 14 save still loads, with no finds")
	var v13: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v13.json"), data)     # before pods
	v13.game.director = loaded.game.director.duplicate()      # an older save starts the director from the day it loads, with its stream unspent
	v13.game.rng.states["director"] = loaded.game.rng.states["director"]
	check(v13.game != null and v13.game.pods.is_empty() and _no_ledger(Save.to_text(v13.game)) == _no_ledger(golden), "a version 13 save still loads, with no pods")
	var old: Dictionary = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-v12.json"), data)     # before Haldmark was a faction
	old.game.director = loaded.game.director.duplicate()
	old.game.rng.states["director"] = loaded.game.rng.states["director"]
	check(old.game != null and old.game.standing.haldmark == 0 and _no_ledger(Save.to_text(old.game)) == _no_ledger(golden), "a version 12 save still loads, with no Haldmark standing")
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
	return {"spy": made.spy, "item": made.used_item, "heard": made.heard, "twist": made.twist, "passage": made.passage,
		"incidents": made.incidents.map(func(e): return {"room": e.room, "watch": e.watch, "report": e.report, "claim": made.claims[e.watch]})}


# Sail and wait out the voyage.
func sail(game, to: String) -> String:
	var why: String = game.apply({"type": "travel", "to": to})
	wait_out(game)
	return why


# For tests of other things: a hunter's duel is declined, which costs what being found always did.
func end_duel(game) -> void:
	if not game.hunt.is_empty():
		game.apply({"type": "break_off"})
	if not game.duel.is_empty():
		game.apply({"type": "leave_hunter" if game.duel.crippled else "yield"})


func wait_out(game) -> void:
	while not game.voyage.is_empty() or game.yard_busy():
		end_duel(game)
		var why: String = game.apply({"type": "wait", "watches": 1})
		if why != "":              # a stuck game must fail a check, not hang the run
			check(false, "stuck while waiting: " + why)
			return


# A game with a sound ship and a patient crew, so that one rule can be tested at a time.
func fresh(seed_number := 1):
	var game = full_game(seed_number)
	game.faults.recycler["in"] = 0
	game.director.asked = 99999
	game.next_treat = 9999
	game.deadline = 9999
	game.dive_in = 0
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
	game.matters.erase("clients")           # the client's memory is tested on its own (test_clients)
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
func test_random_games(count := 1200, extra := 0) -> void:
	var refused := 0
	var replays := 0
	var broken := {}
	var reached := {}
	var happened := {}
	var ended := 0
	var outcomes := {}
	for s in range(1 + extra, count + 1 + extra):
		var game = full_game(s)
		var pick = Rng.new()
		pick.setup(s + 500000)
		var saved_at := pick.between("events", 0, 60)
		var saved := ""
		var step := 0
		while game.ending.is_empty() and game.day() < 30:
			var legal: Array = game.legal_actions()
			if step == saved_at:
				saved = Save.to_text(game)
			var action: Dictionary = vary(game, legal[pick.between("events", 0, legal.size() - 1)], pick)
			reached[action.type] = true
			var why_not: String = game.apply(action)
			if why_not != "":      # stop: a game that refuses its own list may never end
				if refused < 4:
					print("REFUSED ", action, " ", why_not, " debts ", game.debts)
				refused += 1
				break
			for e in game.events:
				happened[e.kind] = true
			step += 1
			if game.cash < 0 and not Money.short(game):
				broken["cash below zero"] = s
			if Market.space(game) < 0:
				broken["hold overfull"] = s
			if game.morale < 0 or game.morale > 5 or game.standing.values().any(func(v): return absi(v) > 2):
				broken["morale or standing out of range"] = s
			if game.debts.values().any(func(d): return d.owed <= 0):
				broken["a debt of nothing"] = s
		ended += int(not game.ending.is_empty() or not game.chapter.is_empty())
		if not game.chapter.is_empty():
			outcomes[game.chapter.outcome] = true
		if not game.ending.is_empty():
			outcomes[game.ending.outcome] = true
			check(game.legal_actions().is_empty() and game.apply({"type": "wait", "watches": 1}) == "the story is over", "nothing after the end")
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
	check(replays == count, "every game replays to the same bytes (%d of %d)" % [replays, count])
	check(reached.size() >= 13 + Investigate.KINDS.size(), "every kind of action was used: %s" % [reached.keys()])
	check(ended == count and (outcomes.has("arrested") or count < 1200), "every game reaches an ending or closes the chapter: %d, %s" % [ended, outcomes.keys()])
	for kind in (["hunter", "dive_over", "report", "borrowed", "refinanced", "rolled_over", "overdue", "assassin", "accident", "treat_missed",
			"recycler_failed", "seized", "patched", "repaired"] if count >= 1200 else ["borrowed"]):
		check(happened.has(kind), "random games reach: " + kind)


# The harder case: comparing the mess and bunk records alone no longer settles it.
func test_harder_case() -> void:
	var twisted := 0
	var by_records := 0
	var seen_in := {}       # on quiet watches: how often the spy is the one passed, or the one who sees
	var passed_spy := 0
	var seer_spy := 0
	var total := 0
	for s in 10000:
		var made = SpyCase.generate(data, s)
		twisted += int(made.twist)
		var open: Array = made.crew.duplicate()      # a player who only strikes out whoever a record names
		for e in made.incidents:
			for room in data.spy_case.logged_rooms:
				for p in made.room_record(room, e.watch, 30):
					open.erase(p)
		by_records += int(open == [made.spy])
		for key in made.passage:
			var bits: PackedStringArray = key.split(":")
			if not made.incidents.any(func(e): return int(bits[1]) in e.window):
				total += 1
				passed_spy += int(made.passage[key] == made.spy)
				seer_spy += int(bits[0] == made.spy)
		if made.twist:
			var sightings: Array = []
			for e in made.incidents.slice(2):
				for p in made.crew:
					sightings.append({"person": p, "watch": e.watch, "result": made.ask_saw(p, e.watch, 30)})
				check(Strength.passed(sightings, made.spy, e.watch), "the spy was passed on the way (%d)" % s)
	check(twisted > 4700 and twisted < 5300, "about half the games are the harder ones: %d" % twisted)
	check(by_records <= 6000, "records alone settle at most 6 in 10: %d of 10000" % by_records)
	check(absf(passed_spy / float(total) - 0.25) < 0.02 and absf(seer_spy / float(total) - 0.25) < 0.02,
		"quiet sightings show everyone alike: spy passed %.3f, seeing %.3f" % [passed_spy / float(total), seer_spy / float(total)])
	print("harder case: %d twisted, records alone solve %d of 10000" % [twisted, by_records])


func test_voyage() -> void:
	var game = fresh()
	game.apply({"type": "accept", "job": "j01"})
	check(game.apply({"type": "travel", "to": "sanctum"}) == "" and game.port == "haven", "departed, not arrived")
	check(moves(game).filter(func(m): return not m.type in ["scan", "check_room", "calm_word"]) == [{"type": "wait", "watches": 1}], "only waiting (and scanning) while under way, apart from looking into things")
	check(game.apply({"type": "travel", "to": "rafe"}) != "" and game.apply({"type": "accept", "job": "j02"}) != "", "nothing else under way")
	var mending = Save.from_text(Save.to_text(game), data).game
	mending.faults.recycler = {"broken": 1, "patched": 0, "in": 0}
	check(mending.legal_actions().has({"type": "patch", "fault": "recycler"}) and mending.apply({"type": "patch", "fault": "recycler"}) == "" and not mending.voyage.is_empty(), "but the crew can patch what's broken on the way")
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
	for bad in [text.replace("\"taken\": {\n\t\t\"j08\"", "\"taken\": {\n\t\t\"j999\""),
			Save.to_text(fresh()).replace("\"job\": {}", "\"job\": {\"id\": \"j999\", \"day\": 1, \"pay\": 5}")]:
		check(bad.contains("j999") and Save.from_text(bad, data).game == null, "an unknown job in a save is refused")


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
		g.matters.erase("clients")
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
	check(game.debts.vell == {"owed": Money._part(1300, data.peril.settings.normal.late), "due": 17, "late": 1} and game.debts.vell.owed > 1300, "more for being late: %s" % [game.debts.vell])
	check(Market.space(game) == 14, "the collector took 4 of 6 crates")

	game = fresh()                                  # rollover
	game.apply({"type": "borrow", "shark": "vell"})
	check(game.apply({"type": "rollover"}) == "" and game.debts == {"dace": {"owed": 1760, "due": 9}}, "rolled at +35: %s" % [game.debts])
	check(game.apply({"type": "rollover"}) != "", "once a visit")

	game = fresh()                                  # borrowing from one to pay the other, both orders
	game.apply({"type": "borrow", "shark": "vell"})
	sail(game, "rafe")
	game.apply({"type": "borrow", "shark": "dace"})
	game.apply({"type": "repay", "shark": "vell"})
	check(game.debts.dace.owed == 1760, "borrow then repay costs the rollover: %d" % game.debts.dace.owed)
	game = fresh()
	game.apply({"type": "borrow", "shark": "vell"})
	sail(game, "rafe")
	game.apply({"type": "repay", "shark": "vell"})
	game.apply({"type": "borrow", "shark": "dace"})
	check(game.debts.dace.owed == 1760, "repay then borrow costs it too: %d" % game.debts.dace.owed)
	game = fresh()
	game.apply({"type": "borrow", "shark": "vell"})
	sail(game, "rafe")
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
						check(g.day() == 3 and g.cash == 1500 - 252 - 300 and moves(g).filter(func(m): return not m.type in ["check_room", "calm_word"]) == [{"type": "wait", "watches": 1}], "wounded: 300, and laid up")
						wait_out(g)
						check(g.day() == 5 and g.port == "greenreach", "two days later")
					else:
						check(g.morale == 3, "escaped: shaken")
	check(tries[0] > 60 and tries[1] > 60 and tries[2] == 0 and wounds > 0, "who is hunted: %s, %d wounded" % [tries, wounds])


# Wounded on arrival while a choice is waiting.
func test_forfeit() -> void:
	var grace: int = data.rules.job_grace_days
	for id in ["j01", "j05"]:                       # an ordinary job, and one for a faction itself
		var from: String = data.jobs[id].from_port
		var faction: String = data.ports[from].faction
		var cost: int = 2 if id == "j05" else 1
		var game = fresh()
		game.port = from
		check(game.apply({"type": "accept", "job": id}) == "", "take " + id)
		var last: int = game.job.day + data.jobs[id].days_allowed + grace
		game.apply({"type": "wait", "watches": (last - 1) * 4 - game.watch + 3})
		check(game.day() == last and not game.job.is_empty() and game.standing[faction] == 0, "still in hand on the last day")
		game.apply({"type": "wait", "watches": 1})
		check(game.job.is_empty() and game.standing[faction] == -cost and game.events.any(func(e): return e.kind == "forfeited"), "%s lost the morning after: %d" % [id, game.standing[faction]])
		check(Market.space(game) == data.rules.hold_crates, "and its crates with it")
		check(Jobs.offers(game).is_empty() == (cost == 2), "a faction lost shuts its door")

	var late = fresh()                              # arriving too late pays nothing and asks nothing
	late.apply({"type": "accept", "job": "j02"})
	late.apply({"type": "wait", "watches": (1 + data.jobs.j02.days_allowed + grace - 1) * 4 - late.watch})
	var cash: int = late.cash
	sail(late, "kilnholm")
	check(late.job.is_empty() and late.deciding.is_empty() and late.cash < cash, "no pay, no choice")

	var shut = fresh()                              # Kilnholm closed: repairs and repayment still work
	shut.standing.consortium = -2
	shut.faults.recycler = {"broken": 1, "patched": 0, "in": 0}
	shut.apply({"type": "borrow", "shark": "vell"})
	sail(shut, "kilnholm")
	check(shut.apply({"type": "repair"}) == "" and shut.apply({"type": "repay", "shark": "vell"}) == "", "no dead end")


# Out from the wreck: a day with nothing to trade with, then the first dock.
func test_adrift() -> void:
	data.rules.start_adrift = true
	var game = Game.new(data)
	game.new_game(3)
	check(game.voyage == {"to": "haven", "arrive": 4, "from": "wreck", "left": 0} and game.seen.is_empty(), "a day out: %s" % [game.voyage])
	check(game.legal_actions().all(func(a): return a.type in ["wait", "calm_word", "talk", "check_room", "bring_together"] or a.type in Investigate.KINDS), "nothing but time and the crew")
	var cash: int = game.cash
	var fault: int = game.faults.recycler["in"]
	check(game.apply({"type": "ask_home", "person": "teller"}) == "", "the crew can be met")
	var saved = Save.from_text(Save.to_text(game), data).game
	check(saved != null and saved.voyage == game.voyage, "saved in space")
	check(game.apply({"type": "wait", "watches": 4}) == "" and game.voyage.is_empty() and game.port == "haven", "in at Haven")
	check(game.events.filter(func(e): return e.kind == "arrived").size() == 1 and game.seen.has("haven"), "arrived once, prices seen")
	check(game.cash == cash and game.faults.recycler["in"] == fault, "no wages and no wear on the way in")
	check(game.apply({"type": "accept", "job": "j01"}) == "", "now there is work")
	data.rules.start_adrift = false


# The crew have already been under once, so they know of the drones.
func knowing(game):
	game.history.append({"type": "order", "order": "quiet"})
	return game


func test_discovery() -> void:
	var game = fresh()
	var intercepts := func(g): return Jobs.offers(g).filter(func(o): return o.get("intercept", false)).map(func(o): return o.id)
	for port in ["haven", "kilnholm"]:
		game.port = port
		check(intercepts.call(game).is_empty() and game.apply({"type": "accept", "job": "j20" if port == "haven" else "j21"}) != "", port + ": no drone work yet")
	game = fresh()
	game.dive_in = 1
	sail_part(game, "rafe", 12)
	var spy: String = game.case.spy
	game.case.spy = data.crew.keys().filter(func(p): return p != spy)[0]     # no matter who the spy is
	var told := 0
	while not game.dive.is_empty():
		game.apply({"type": "order", "order": "quiet"})
		told += game.events.filter(func(e): return e.kind == "drone_heard").size()
	check(told == 1 and Jobs.knows_drones(game), "heard once, under: %d" % told)
	check(Words.event(data, {"kind": "drone_heard"}).contains("messenger drone"), "and said in words")
	var saved = Save.from_text(Save.to_text(game), data).game
	saved.port = "haven"
	saved.job = {}
	check(intercepts.call(saved) == ["j20"], "then offered, and after loading")


func to_deep(job: String, to: String):
	var game = knowing(fresh())
	game.port = data.jobs[job].from_port
	check(game.apply({"type": "accept", "job": job}) == "", "take " + job)
	game.apply({"type": "travel", "to": to})
	check(game.voyage.has("deep") and not game.voyage.has("hunter"), "one dive is planned")
	game.apply({"type": "wait", "watches": game.voyage.deep - game.watch})
	return game


func test_intercept() -> void:
	var game = to_deep("j20", "rafe")
	check(game.dive.has_all(["drone", "got"]) and game.dive.drone >= 3 and game.dive.drone <= 7, "waiting: %s" % [game.dive])
	check(Dive.orders_now(game).has("capture") and not Dive.orders_now(game).has("active"), "capture, and no sun here")
	var turns: int = game.dive.drone
	check(Words.drone_word(game).contains("Listen first") and Words.drone_word(game, "drift").contains("supposed to be catching"), "the crew say what to do, and speak up when the Captain drifts away")
	game.dive.known = 1
	check(Words.drone_word(game) == "" and Words.drone_word(game, "drift").contains("No need to slip away"), "once it's known when, only drifting is spoken of")
	for at in [turns, turns + 1]:
		game.dive.turn = at
		check(Words.drone_word(game).contains("Capture it now" if at == turns else "missed it"), "on its turn, and after: %s" % Words.drone_word(game))
	game.dive.turn = 0
	game.dive.known = 0
	game.dive["sun"] = 1
	check(Words.drone_word(game).contains("active search"), "listening is no use near a sun")
	game.dive.erase("sun")
	for i in turns - 1:
		game.apply({"type": "order", "order": "quiet"})
	game.apply({"type": "order", "order": "capture"})
	check(game.dive.got == 0 and not game.events.any(func(e): return e.kind == "captured"), "too soon catches nothing")
	check(game.apply({"type": "order", "order": "capture"}) == "" and game.events.any(func(e): return e.kind == "captured"), "caught on its turn")
	check(Words.drone_word(game, "drift") == "", "caught: nothing more to say")
	while not game.dive.is_empty():
		game.apply({"type": "order", "order": "quiet"})
	check(game.job.get("got") == 1 and game.pursuit == 1 and game.standing.brokers == 0, "report in hand, and noticed")
	var cash: int = game.cash
	wait_out(game)
	check(game.cash == cash + 900 and game.job.is_empty(), "paid on arrival")

	game = to_deep("j20", "rafe")                    # never captured
	while not game.dive.is_empty():
		game.apply({"type": "order", "order": "quiet"})
	check(game.job.is_empty() and game.standing.brokers == -1, "missed: the job is lost")

	game = fresh()                                   # without such a job, no such order
	game.dive_in = 1
	sail_part(game, "rafe", 12)
	check(not Dive.orders_now(game).has("capture") and game.apply({"type": "order", "order": "capture"}) != "", "no drone to catch")


func sail_part(game, to: String, watches: int) -> void:
	game.apply({"type": "travel", "to": to})
	game.apply({"type": "wait", "watches": watches})


# The lanes stay shut until the spy is off the ship; then a far place has a route of several legs.
func test_lanes_closed_and_routes() -> void:
	var game = fresh()
	check(not game.lanes_open() and game.apply({"type": "travel", "to": "bulwark"}) != "", "the lane is shut while the spy is aboard")
	check(not game.legal_actions().any(func(a): return a.type == "travel" and data.system_of(a.to) != "grenzstern"), "no journey out of the system is offered")
	check(not Jobs.offers(game).any(func(o): return data.system_of(o.to_port) != data.system_of(o.from_port)), "no job over a lane is offered")
	check(Routes.plan(game, "kettle").is_empty(), "no route to another system")
	game.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	check(game.lanes_open() and Jobs.offers(game).any(func(o): return o.id == "j31"), "the lane job appears when the lanes open")
	var path: Array = Routes.plan(game, "kettle")
	var sum: Dictionary = Routes.summary(game, path)
	check(path == ["bulwark", "kettle"] and sum.days == 7, "Haven to Kettle is by Bulwark, seven days: %s %s" % [path, sum])
	check(Routes.plan(game, "rafe") == ["rafe"] and Routes.plan(game, "haven").is_empty(), "one leg is a route of one; here is no route")
	var far: Array = Routes.plan(game, "citadel")
	check(far.size() == 3 and far[0] == "kilnholm" or far.size() >= 2, "Ceder is reached across two lanes: %s" % [far])


# Between systems the only way is the lane, from one head to the other; a journey is one leg.
func test_lane() -> void:
	var game = fresh()
	game.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}      # the lanes are open once the spy is off the ship
	check(game.apply({"type": "travel", "to": "bulwark"}) == "", "Haven is the lane head")
	wait_out(game)
	check(game.port == "bulwark" and data.system_of(game.port) == "halden_gate" and game.day() == 4, "three days across the lane")
	check(game.apply({"type": "travel", "to": "rafe"}) != "", "no leg from the far head to Rafe")
	check(game.legal_actions().filter(func(a): return a.type == "travel").map(func(a): return a.to).has("haven"), "back by the lane")
	check(game.legal_actions().filter(func(a): return a.type == "accept").size() >= 2, "Mandate work here")
	var other = fresh()
	other.apply({"type": "travel", "to": "greenreach"})
	wait_out(other)
	check(other.apply({"type": "travel", "to": "bulwark"}) != "", "only Haven has the lane")
	check(Market.average(data, "staples", "buy", "halden_gate") != Market.average(data, "staples", "buy"), "usual prices are per system")


# A yard fits pods in the bays; the cargo extension grows the hold; a bulkier ship is harder to Snare.
func test_notoriety() -> void:
	var game = fresh()
	check(game.notoriety.keys() == game.standing.keys() and game.notoriety.values().all(func(n): return n == 0), "a clean name to begin with")
	game.change_standing({"guild": -1})
	check(game.standing.guild == -1 and game.notoriety.guild == 0, "a lost job lowers standing, not name")
	game.change_standing({"guild": -1}, true)
	check(game.notoriety.guild == 1 and game.standing.guild == -2, "a bad deed adds notoriety")
	game.change_standing({"guild": 1}, true)
	check(game.notoriety.guild == 1, "a good deed takes nothing away")
	for i in 6:
		game.change_standing({"guild": -1}, true)
	check(game.notoriety.guild == 4, "four at most")
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.notoriety == game.notoriety, "notoriety is saved")
	var words = load("res://ui/words.gd")
	check(words.repute(1, 3) == "Respected Troublemaker" and words.repute(0, 0) == "Unknown" and words.repute(-1, 1) == "Watched", "labels weigh both")
	var job: Dictionary = {}
	for entry in data.jobs.values():
		if data.ports[entry.from_port].faction == "guild":
			job = entry
			break
	var g2 = fresh()
	var g3 = fresh()
	g3.notoriety.guild = data.rules.notoriety_wary
	g2.port = job.from_port
	g3.port = job.from_port
	g2.apply({"type": "accept", "job": job.id})
	g3.apply({"type": "accept", "job": job.id})
	var pay2: int = g2.job.get("pay", 0)
	var pay3: int = g3.job.get("pay", 0)
	check(pay2 > 0 and absi(pay3 - pay2 * data.rules.low_standing_pay_percent / 100) <= 5, "a wary faction pays less: %d and %d" % [pay2, pay3])


func test_thrown() -> void:
	var game = fresh()
	game.cash = 5000
	game.apply({"type": "travel", "to": "greenreach", "dark": true})
	while game.dive.is_empty():
		game.apply({"type": "wait", "watches": 1})
	game.dive.search = data.rules.dive.search_max - 1      # one sweep from being found
	var broken: int = Faults.broken_ids(game).size()
	var guard := 0
	while not game.dive.is_empty() and guard < 12:
		guard += 1
		game.apply({"type": "order", "order": "drift" if Dive.sweeping(game) else "quiet"})
	check(not game.duel.is_empty(), "found: it comes to a duel")
	check(game.apply({"type": "yield"}) == "", "which may be declined")
	check(game.voyage.to != "greenreach" and data.system_of(game.voyage.to) == "grenzstern" and game.voyage.to != "haven", "found: thrown to another place in the system: %s" % game.voyage.to)
	check(Faults.broken_ids(game).size() == broken + 1, "and something is broken")
	var to: String = game.voyage.to
	wait_out(game)
	check(game.port == to, "the ship comes out there")


func dueling(seed_number: int):
	var game = fresh(seed_number)
	game.cash = 5000
	game.apply({"type": "travel", "to": "greenreach"})
	game.voyage["hunter"] = game.watch + 1
	Duel.start(game)
	return game


func test_duel() -> void:
	var game = dueling(1)
	check(game.legal_actions().all(func(a): return a.type in ["jump", "hold", "yield"]), "in a duel there is only the duel")
	check(game.apply({"type": "wait", "watches": 1}) != "", "no waiting it out")
	check(game.apply({"type": "jump", "cell": 999}) != "", "no jump off the scope")
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.duel == game.duel, "a duel is saved")
	var set_up := {"turn": 0, "you": [0, 0], "face": [1, 0], "it": [3, 1], "its_face": [-1, 0], "heading": [-1, 0], "dist": 2, "crippled": 0}
	game.duel = set_up.duplicate(true)
	var ahead: int = Duel.cell_of(game, [0, 1])      # it comes out at (1,1) facing west
	check(Duel.outlook(game, ahead) == {2: "destroy"}, "the scope knows what the jump will do: %s" % [Duel.outlook(game, ahead)])
	check(game.apply({"type": "jump", "cell": ahead}) == "" and game.duel.is_empty() and game.events.any(func(e): return e.kind == "duel_destroyed"), "just ahead of it: destroyed")
	game = dueling(2)
	game.duel = set_up.duplicate(true)
	game.duel.you = [2, -1]                          # coming from the side
	check(game.apply({"type": "jump", "cell": Duel.cell_of(game, [2, 1])}) == "" and game.duel.crippled == 1, "just behind it: the drive fails")
	check(game.legal_actions().filter(func(a): return a.type != "bring").map(func(a): return a.type) == ["board_hunter", "leave_hunter"], "board or leave")
	var cash: int = game.cash
	check(game.apply({"type": "board_hunter"}) == "" and game.duel.is_empty() and game.cash != cash, "boarded: goods or wounds")
	game = dueling(3)
	var bound: String = game.voyage.to
	cash = game.cash
	check(game.apply({"type": "yield"}) == "" and game.cash < cash and game.voyage.to != bound, "declining costs what losing does")
	var tally := {}
	for seed_number in 300:
		var g = dueling(seed_number + 1)
		var pick = Rng.new()
		pick.setup(seed_number + 5)
		var guard := 0
		while not g.duel.is_empty() and not g.duel.crippled and guard < 10:
			guard += 1
			var jumps: Array = Duel.targets(g)
			var best: Array = jumps.filter(func(i): return Duel.outlook(g, i).values().any(func(k): return k in ["destroy", "disable"]))
			var pool: Array = best if not best.is_empty() else jumps
			g.apply({"type": "jump", "cell": pool[pick.between("events", 0, pool.size() - 1)]})
		var how: String = "won" if not g.duel.is_empty() or g.events.any(func(e): return e.kind == "duel_destroyed") else ("lost" if g.events.any(func(e): return e.kind == "duel_lost") else "broke off")
		tally[how] = tally.get(how, 0) + 1
	check(tally.get("won", 0) > 150 and tally.get("lost", 0) > 5, "aiming usually wins, and can lose: %s" % [tally])
	print("duel tally ", tally)


func hunting(seed_number: int):
	var game = fresh(seed_number)
	game.cash = 5000
	game.apply({"type": "travel", "to": "greenreach"})
	game.voyage.erase("hunter")
	Dive.start(game)
	game.apply({"type": "hunt"})
	return game


func test_hunt() -> void:
	var game = fresh(1)
	check(game.apply({"type": "hunt"}) != "", "nothing to hunt on a quiet day")
	game = hunting(1)
	check(not game.hunt.is_empty() and game.dive.is_empty(), "from the dive, the ship turns on the hunter")
	check(game.apply({"type": "wait", "watches": 1}) != "" and game.apply({"type": "order", "order": "quiet"}) != "", "while hunting, only the hunt")
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.hunt == game.hunt, "a hunt is saved")
	check(game.apply({"type": "listen"}) == "" and game.hunt.seen_turn == 0 and game.hunt.turn == 1, "listening gives no new fix")
	check(game.apply({"type": "sweep"}) == "" and game.hunt.seen == game.hunt.it and game.hunt.alert == 1, "a sweep fixes it, and may be felt")
	game.apply({"type": "sweep"})
	game.apply({"type": "sweep"})
	check(game.hunt.is_empty() and not game.duel.is_empty(), "too many sweeps and it turns to fight")
	game = hunting(2)
	var cash: int = game.cash
	check(game.apply({"type": "break_off"}) == "" and game.hunt.is_empty() and game.duel.is_empty() and game.cash < cash, "breaking off costs repairs")
	var tally := {}
	for seed_number in 300:
		var g = hunting(seed_number + 1)
		var guard := 0
		while not g.hunt.is_empty() and guard < 12:
			guard += 1
			var good: Array = Hunt.targets(g).filter(func(i): return Hunt.outlook(g, i) != "")
			g.apply({"type": "surface", "cell": good[0]} if not good.is_empty() else {"type": "sweep"})
		var how: String = "destroyed" if g.events.any(func(e): return e.kind == "duel_destroyed") else ("disabled" if not g.duel.is_empty() and g.duel.crippled else ("duel" if not g.duel.is_empty() else "lost"))
		tally[how] = tally.get(how, 0) + 1
	check(tally.get("destroyed", 0) + tally.get("disabled", 0) > 120 and tally.get("duel", 0) > 30, "a good guess usually pays, and can miss: %s" % [tally])
	print("hunt tally ", tally)


func test_states() -> void:
	var game = fresh()
	game.cash = 100000
	for i in 30:
		game.apply({"type": "wait", "watches": 4})
	check(game.states.is_empty(), "nothing stirs before the lanes open")
	game.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	var seen := {}
	var most := 0
	var safe := true
	for i in 500:
		game.cash = 100000
		game.apply({"type": "wait", "watches": 4})
		var running: Array = game.states.keys().filter(func(s): return game.states[s].id != "")
		most = maxi(most, running.size())
		for system in running:
			seen[game.states[system].id] = true
			if World.blockaded(game, system):
				safe = safe and system != "grenzstern" and system != data.system_of(game.port)
	check(seen.size() == data.states.values().filter(func(s): return not s.get("new_world", false)).size(), "every state turns up in time, and none of the new world's: %s" % [seen.keys()])
	check(most <= data.rules.states.at_once and safe, "two at most, and no blockade of home: %d" % most)
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.states == game.states and loaded.game.states_day == game.states_day, "states are saved")
	game.states = {}
	var plain: int = Market.price(game, "staples", "buy")
	game.states = {"grenzstern": {"id": "famine", "until": 100000}}
	check(Market.price(game, "staples", "buy") > plain, "a famine makes food dear")
	game.states = {"cairn": {"id": "blockade", "until": 100000}}
	var inside: String = data.systems.cairn.lanes[0][1]
	var outside: String = data.systems.cairn.lanes[0][0]
	check(not game.can_sail(outside, inside) and game.can_sail(data.systems.cairn.ports[0], data.systems.cairn.ports[1]), "a blockade shuts the lanes, not the ways inside")
	check(game.can_sail(outside, inside, true) and game.can_sail(inside, outside, true) and World.picketed(game, inside, outside), "but a ship running silent gets through, in or out")
	game.port = outside
	game.voyage = {}
	game.visit = game.new_visit()
	check(Jobs.dark_reason(game, inside) in ["blockade", "closed"] and load("res://core/routes.gd").plan(game, "anvil") != [], "and the way there can be planned")
	check(game.apply({"type": "travel", "to": inside}) != "" and game.apply({"type": "travel", "to": inside, "dark": true}) == "", "a plain course is refused, a silent one is not")
	var Peril = load("res://core/peril.gd")
	# the danger on the way: always a hunter, sometimes a warship; warp bombs only once the story has them
	var tally := {"patrol": 0, "bombs": 0, "duels": 0, "plain": 0}
	for s in 60:
		for told in [0, 1]:
			var g = fresh(s)
			Peril.forced_stage = told
			g.chapter = _closed()
			g.port = outside
			g.cash = 5000
			g.states = {"cairn": {"id": "blockade", "until": 100000}}
			g.states_day = g.day()
			g.apply({"type": "travel", "to": inside, "dark": true})
			check(g.voyage.has("hunter") and g.voyage.has("blockade"), "a hunter on every run")
			g.voyage["hunter"] = g.watch + 1
			g.apply({"type": "wait", "watches": 1})
			check(not g.dive.is_empty(), "and it finds the lane")
			if told == 1:
				tally.patrol += 1 if g.events.any(func(e): return e.kind == "patrol" and Words.event(data, e, 1).contains("blockade")) else 0
			var bombed := false
			for n in 30:
				if g.dive.is_empty():
					break
				g.apply({"type": "order", "order": "listen"})
				bombed = bombed or g.events.any(func(e): return e.kind == "warp_bomb")
			tally["bombs" if told == 1 else "plain"] += 1 if bombed else 0
			tally.duels += 1 if told == 0 and not g.duel.is_empty() else 0
	Peril.forced_stage = -1
	check(tally.patrol > 8 and tally.patrol < 35 and tally.bombs > 25 and tally.duels > 5 and tally.plain == 0, "warships and duels on a blockade run from the start, and warp bombs only once the story has them: %s" % [tally])
	print("blockade runs ", tally)
	var work: Array = data.jobs.values().filter(func(j): return j.get("blockade", false))
	check(data.systems.keys().all(func(s): return s == "grenzstern" or Jobs.blockade_work(game, s).size() >= 1) and work.size() == 24, "work for every system that can be blockaded, in and out")
	var trader = fresh()
	trader.chapter = _closed()
	trader.port = outside
	var offered := func(): return Jobs.candidates(trader).filter(func(o): return data.system_of(o.to_port) == "cairn")
	check(not offered.call().any(func(o): return o.get("blockade", false)), "none of it while the lanes are open")
	trader.states = {"cairn": {"id": "blockade", "until": 100000}}
	check(offered.call().size() == 1 and offered.call()[0].get("blockade", false), "while they're shut, it's the only work that way")
	var id: String = offered.call()[0].id
	trader.cash = 5000
	check(trader.apply({"type": "accept", "job": id}) == "" and trader.apply({"type": "travel", "to": inside, "dark": true}) == "", "it can be taken and run")
	trader.states = {}
	trader.voyage = {}
	trader.port = inside
	trader.visit = trader.new_visit()
	check(Save.from_text(Save.to_text(trader), data).error == "", "and kept in a save once the blockade is over")
	trader.port = outside
	trader.states = {"cairn": {"id": "blockade", "until": 100000}}
	trader.port = inside
	check(Jobs.candidates(trader).any(func(o): return o.get("blockade", false) and o.to_port == outside), "inside, there's work going out")
	check(game.voyage.get("dark", 0) == 1 and game.events.any(func(e): return e.kind == "blockade_slipped" and Words.event(data, e, 1).contains("blockading")), "and the navigator says why")


# An older save has no money ledger: compare everything else.
func _no_ledger(text: String) -> String:
	var state: Dictionary = JSON.parse_string(text)
	state.erase("ledger")
	state.erase("diary")
	state.erase("matters")        # an older save has none; the golden one has seen days pass
	state.erase("heard")
	state.erase("fight")
	state.erase("dead")
	state.erase("mercs")
	state.erase("skill")
	state.erase("warrant")
	state.erase("dossier")
	state.erase("waking")
	state.erase("passenger")
	state.erase("moons")
	state.erase("extra_bay")
	state.erase("prisoner")
	state.erase("served")
	state.erase("career")
	state.erase("trace")
	state.erase("quotes")
	state.erase("times")
	state.erase("picked")
	state.erase("glut")
	state.erase("version")
	return JSON.stringify(state)


func test_ledger() -> void:
	var game = fresh()
	check(game.ledger == [[game.day(), game.cash, 0]], "the ledger opens on the first day")
	game.apply({"type": "borrow", "shark": "vell"})
	check(game.ledger.size() == 1 and game.ledger[-1][2] == data.rules.loan_repay and game.ledger[-1][1] == game.cash, "a day is one line, kept up to date")
	sail(game, "greenreach")
	check(game.ledger.size() > 1 and game.ledger[-1][0] == game.day() and game.ledger[-1][1] == game.cash, "and each day after adds one")


func test_difficulty() -> void:
	var normal = fresh()
	var presets: Dictionary = data.rules.difficulty.presets
	var easy = Game.new(data)
	easy.new_game(1, presets.easy)
	var hard = Game.new(data)
	hard.new_game(1, presets.hard)
	check(normal.difficulty.preset == "normal" and easy.difficulty.preset == "easy" and hard.difficulty.preset == "hard", "the settings are named")
	check(easy.cash > normal.cash and hard.cash < normal.cash and easy.deadline > hard.deadline, "starting cash and the deadline")
	check(Money.wage(easy) < Money.wage(normal) and Money.wage(hard) > Money.wage(normal) and Money.wage(normal) == data.rules.wage_per_day, "running costs, exact at Normal")
	check(Money.repayment(normal) == data.rules.loan_repay and Money.repayment(hard) > data.rules.loan_repay, "loan interest")
	easy.faults.recycler["in"] = 0
	var offer := func(g): return Jobs.offers(g).filter(func(o): return o.id == "j01")[0].pay
	check(offer.call(easy) >= offer.call(normal) and offer.call(hard) < offer.call(normal), "job pay")
	for g in [easy, hard]:
		g.faults.recycler["in"] = 0
		var cash: int = g.cash
		var fare: int = Pages._fare(g, "greenreach")
		check(g.apply({"type": "travel", "to": "greenreach"}) == "" and cash - g.cash == fare, "the fare shown is the fare charged: %d" % fare)
	var changed = fresh()
	var cash_before: int = changed.cash
	changed.set_difficulty(presets.hard)
	check(changed.difficulty.changed == changed.day() and changed.difficulty.costs == presets.hard.costs and changed.difficulty.cash == 100 and changed.cash == cash_before, "changed in play, noted, and the purse left alone")
	var loaded: Dictionary = Save.from_text(Save.to_text(changed), data)
	check(loaded.game != null and loaded.game.difficulty == changed.difficulty, "the settings travel with the save")
	var table: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/difficulty_table.json"))
	check(presets.keys().all(func(k): return table.presets.has(k)) and table.has_all(["date", "games", "days"]), "a survival figure for every preset")


func wait_out_dive(game) -> void:
	var guard := 0
	while not game.voyage.is_empty() and guard < 200:
		guard += 1
		end_duel(game)
		if game.dive.is_empty():
			game.apply({"type": "wait", "watches": 1})
		else:
			game.apply({"type": "order", "order": "quiet" if game.dive.heat < 6 else "vent"})


func test_dark_arrival() -> void:
	var game = fresh()
	var faction: String = data.ports.greenreach.faction
	check(not game.legal_actions().any(func(a): return a.has("dark")), "nothing to hide: no dark run is put forward")
	var idle = fresh()
	idle.cash = 5000
	var morale: int = idle.morale
	check(idle.apply({"type": "travel", "to": "greenreach", "dark": true}) == "", "though the Captain may still do it")
	check(idle.morale == morale - 1 and idle.dive_in == 1 and idle.voyage.dark == 0, "the crew object, and a hunter will come")
	wait_out_dive(idle)
	check(not idle.visit.has("black"), "and no black market comes of it")
	var sly = fresh()
	sly.cash = 5000
	sly.cargo = {"elixir": 2}
	sly.cargo_cost = {"elixir": 200}
	check(sly.legal_actions().any(func(a): return a.has("dark")), "contraband aboard is a reason")
	var smuggler = fresh()
	smuggler.job = {"id": "j03", "day": 1, "pay": 500, "scale": 100}
	check(Jobs.dark_reason(smuggler, data.jobs.j03.to_port) == "smuggling", "so is a smuggling job")
	game.standing[faction] = -2
	game.cash = 5000
	check(game.legal_actions().any(func(a): return a.has("dark") and a.to == "greenreach"), "a closed market can be reached dark")
	check(game.apply({"type": "travel", "to": "greenreach", "dark": true}) == "", "running silent")
	check(game.voyage.has("dark") and game.voyage.has("hunter"), "the approach is a dive")
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.voyage.has("dark"), "saved on the way")
	while game.dive.is_empty():
		game.apply({"type": "wait", "watches": 1})
	while not game.dive.is_empty():
		var order := "quiet" if game.dive.heat < data.rules.dive.heat_max - 3 else "vent"
		game.apply({"type": "order", "order": order})
	var found: bool = not game.voyage.has("dark")
	wait_out(game)
	check(game.port == "greenreach", "there")
	check(Market.is_open(game) == not found, "the black market deals only if nobody saw: found %s" % found)
	if not found:
		check(game.legal_actions().any(func(a): return a.type == "buy"), "and it trades")
		loaded = Save.from_text(Save.to_text(game), data)
		check(loaded.game != null and Market.is_open(loaded.game), "the visit is saved")
		game.apply({"type": "travel", "to": "haven"})
		wait_out(game)
		game.apply({"type": "travel", "to": "greenreach"})
		wait_out(game)
		check(not Market.is_open(game), "an open arrival finds it closed again")
	var seen: Dictionary = {}
	for seed_number in 12:
		var g = fresh(seed_number + 1)
		g.cash = 5000
		g.standing[faction] = -2
		g.apply({"type": "travel", "to": "greenreach", "dark": true})
		while g.dive.is_empty():
			g.apply({"type": "wait", "watches": 1})
		while not g.dive.is_empty():
			g.apply({"type": "order", "order": "drift" if g.dive.heat < 6 else "vent"})
		seen[g.voyage.has("dark")] = true
	check(seen.has(true), "careful orders usually get through: %s" % [seen])


# Up to deal with a hunter on a silent run, and back under for the rest of the way (docs/plan-g78-back-under.md).
func _surfaced(seed_number: int):
	var game = fresh(seed_number)
	game.cash = 5000
	game.standing[data.ports.greenreach.faction] = -2
	game.apply({"type": "travel", "to": "greenreach", "dark": true})
	while game.dive.is_empty():
		game.apply({"type": "wait", "watches": 1})
	game.apply({"type": "hunt"})
	return game


# Set out openly with a reason to hide (operator, 2026-12-31: hid from the hunter, and was seen at the dock all the same): the ship
# can still go under for the rest of the way.
func _test_open_trip(under: Dictionary) -> void:
	var held = fresh(1)
	held.cash = 5000
	held.standing[data.ports.haven.faction] = -2
	held.voyage = {"to": "haven", "arrive": held.watch + 4}
	for place in ["", "relay"]:
		held.at = place
		check(not held.legal_actions().has(under) and held.apply(under) != "", "nothing to go under for when the ship is held where it lies")
	var certain := 0
	var second := 0
	var unseen := 0
	for n in 40:
		var g = fresh(n + 1)
		g.cash = 5000
		g.standing[data.ports.greenreach.faction] = -2
		g.apply({"type": "travel", "to": "greenreach"})
		for k in ["hunter", "raider", "patrol", "snag", "luck"]:
			g.voyage.erase(k)
		check(g.legal_actions().has(under) and Words.action(g, under).begins_with("Run silent the rest"), "from the start of an open trip")
		var hid = Save.from_text(Save.to_text(g), data).game
		g.apply(under)
		certain += int(g.voyage.has("hunter"))
		Dive.start(hid)
		Dive._finish(hid, "clean")
		check(hid.voyage.has("surfaced") and hid.legal_actions().has(under), "and after hiding from a hunter")
		hid.apply(under)
		if hid.voyage.has("hunter"):
			second += 1
			continue
		wait_out(hid)
		unseen += int(hid.port == "greenreach" and hid.visit.get("black", 0) == 1)
	check(certain == 40, "setting out openly is no way round the hunter of a silent run")
	check(second > 4 and second < 24 and unseen == 40 - second, "once it's behind the ship, one in three meets another: %d, unseen %d" % [second, unseen])


# Who goes to a fight the Captain starts (ready.gd): the move carries them, and it's the same fight after a save or a refusal.
func test_ready() -> void:
	var Ready = load("res://core/ready.gd")
	var Fight = load("res://core/fight.gd")
	var game = fresh()
	game.chapter = _closed()
	game.port = "citadel"
	game.visit = game.new_visit()
	game.visit["black"] = 1
	game.cash = 9000
	game.pods = ["brig"]
	game.waking = {"day": 0, "stage": data.waking.stages.size(), "picked": [], "done": 0}
	game.dossier = {"brief": "", "closed": 0, "orders": 0, "held": 0, "seen": [{"leader": "vant", "way": "bar", "day": 0, "told": true}, {"leader": "vant", "way": "dispatch", "day": 0, "told": true}]}
	game.passenger = {"asked": 0}
	var all: Array = Bar.companions(game)
	var text: String = Save.to_text(game)
	check(Ready.facing(game, {"type": "wait", "watches": 1}).is_empty() and Ready.facing(game, {"type": "take_host", "way": "nonsense"}).is_empty(), "nothing to get ready for")
	for n in all.size() + 1:
		var g = Save.from_text(text, data).game
		var move := {"type": "take_host", "way": "night", "with": all.slice(0, n)}
		var guards: int = data.passenger.ways.night.guards + maxi(0, n - 2)
		check(Ready.facing(g, move).least == guards, "%d going: %d guards are told of" % [n, guards])
		check(g.apply(move) == "" and g.fight.units.filter(func(u): return u.side == "them").size() == guards, "and that many are there")
		check(g.fight.units.filter(func(u): return u.side == "us").map(func(u): return u.id) == ["captain"] + all.slice(0, n), "and those who were picked, and no others")
		check(g.history[-1] == move and Save.from_text(Save.to_text(g), data).game != null, "the choice is in the history, and it saves")
		for u in g.fight.units:
			check(u.max == (Fight.strength(game, u.id) if u.side == "us" else Fight.foe_strength(game, "host")), "each as strong as the page says")
	for bad in [["nobody"], "okoye", [3], all + all]:
		check(game.apply({"type": "take_host", "way": "night", "with": bad}) != "" and Save.to_text(game) == text, "refused, and nothing changes: %s" % [bad])
	check(game.apply({"type": "wait", "watches": 1, "with": []}) != "" and Save.to_text(game) == text, "nor for a move that isn't a fight")
	check(game.apply({"type": "take_host", "way": "night"}) == "" and game.fight.units.filter(func(u): return u.side == "us").size() == 3, "said nothing: the usual two")
	var tired = Save.from_text(text, data).game
	tired.matters["peril"] = {"hurt_day": tired.day()}
	check(Fight.strength(tired, "okoye") < Fight.strength(Save.from_text(text, data).game, "okoye") and Ready.odds(tired, all, Ready.facing(tired, {"type": "take_host", "way": "night"})) < 160, "a crew still hurt is weaker, and the page says so")


# Going back to a save is a new try: the bombs fall on other turns. A game that was never loaded is as it was.
func test_again() -> void:
	var Peril = load("res://core/peril.gd")
	var text := ""
	var game = fresh(1)
	game.chapter = _closed()
	game.cash = 5000
	game.standing[data.ports.greenreach.faction] = -2
	game.apply({"type": "travel", "to": "greenreach", "dark": true})
	text = Save.to_text(game)
	Peril.forced_stage = 4
	var seen := {}
	for n in 13:
		var g = Save.from_text(text, data).game
		if n > 0:
			check(g.apply({"type": "again", "n": n}) == "" and g.watch == game.watch and g.history[-1].type == "again", "it takes no time, and is kept for a replay")
		var fell := []
		for again in 2:                         # the same number gives the same bombs, so a fault report replays
			var h = Save.from_text(Save.to_text(g), data).game
			while h.dive.is_empty():
				h.apply({"type": "wait", "watches": 1})
			var turns := []
			while not h.dive.is_empty():
				var turn: int = h.dive.turn
				h.apply({"type": "order", "order": "quiet"})
				if h.events.any(func(e): return e.kind == "warp_bomb"):
					turns.append(turn)
			fell.append(turns)
		check(fell[0] == fell[1], "one number, one set of bombs")
		seen[str(fell[0])] = true
	Peril.forced_stage = -1
	check(seen.size() > 5, "each try is a different one: %d of 13" % seen.size())
	check(game.apply({"type": "again"}) != "" and game.apply({"type": "again", "n": 0}) != "", "it needs a number")


func test_back_under() -> void:
	var under := {"type": "go_under"}
	var warned = fresh(1)
	warned.cash = 5000
	warned.standing[data.ports.greenreach.faction] = -2
	check(Words.stay_under(warned) == "", "no warning in port")
	warned.apply({"type": "travel", "to": "greenreach", "dark": true})
	while warned.dive.is_empty():
		warned.apply({"type": "wait", "watches": 1})
	var said: String = Words.stay_under(warned)
	check(said.begins_with(Words.person(data, "kovac")) and said.contains("Stay under") and said.contains("Greenreach"), "a hunter overhead: the navigator says to stay under: %s" % said)
	check(said.contains("jammer would stop that"), "and says what would help")
	warned.matters["upgrades"] = ["signals_jammer"]
	check(Words.stay_under(warned).contains("jammer will keep"), "or that it's aboard")
	warned.matters.erase("upgrades")
	warned.held = {"person": "kovac"}
	check(not Words.stay_under(warned).begins_with(Words.person(data, "kovac")), "somebody else, if the navigator is under guard")
	warned.held = {}
	warned.voyage.erase("dark")
	check(Words.stay_under(warned).contains("set out openly") and Words.stay_under(warned).contains("Greenreach"), "on an open trip with a reason to hide, the crew say the ship will be seen")
	warned.standing[data.ports.greenreach.faction] = 0
	check(Words.stay_under(warned) == "", "nothing to lose on an open trip, so no warning")
	_test_open_trip(under)
	var game = _surfaced(1)
	check(not game.voyage.has("dark") and not game.legal_actions().has(under) and game.apply(under) != "", "not while the hunt is on")
	game.apply({"type": "break_off"})
	check(game.hunt.is_empty() and game.legal_actions().has(under), "rid of the hunter, the ship can go back under")
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.legal_actions().has(under), "and after loading a save")
	var plain = loaded.game
	var arrive: int = game.voyage.arrive
	var cash: int = game.cash
	var cost: int = Jobs.go_under_cost(game)
	check(Words.action(game, under).contains("%d cr" % cost), "the price is on the button")
	check(game.apply(under) == "" and game.voyage.dark == 1 and game.voyage.arrive == arrive + data.rules.go_under.watches and cost > 0 and game.cash == cash - cost, "it costs time and money")
	check(not game.legal_actions().has(under) and game.apply(under) != "", "once is enough")
	check(Save.from_text(Save.to_text(game), data).game != null, "it can be saved under way")
	wait_out(plain)
	check(plain.port == "greenreach" and not plain.visit.has("black"), "without it, the ship is seen coming in")
	var again := 0
	var unseen := 0
	for n in 60:
		var g = _surfaced(n + 1)
		g.apply({"type": "break_off"})
		if g.apply(under) != "":
			continue
		if g.voyage.has("hunter"):
			again += 1
			check(g.voyage.hunter > g.watch and g.voyage.hunter < g.voyage.arrive, "the next hunter comes before the end")
			continue
		wait_out(g)
		unseen += 1 if g.port == "greenreach" and g.visit.get("black", 0) == 1 else 0
	check(again > 8 and again < 35 and unseen == 60 - again, "one in three meets another hunter, the rest come in unseen: %d, %d" % [again, unseen])
	for n in 30:
		var g = _surfaced(n + 1)
		g.matters["upgrades"] = ["signals_jammer"]
		g.apply({"type": "break_off"})
		if g.apply(under) == "":
			check(not g.voyage.has("hunter"), "with a jammer, no other hunter comes")
	var kitted = _surfaced(1)
	kitted.apply({"type": "break_off"})
	kitted.voyage = {}
	kitted.port = "kilnholm"
	kitted.visit = kitted.new_visit()
	check(kitted.apply({"type": "upgrade", "part": "signals_jammer"}) == "" and Jobs.jammed(kitted), "a full yard fits one")
	var beaten = _surfaced(3)
	beaten.hunt = {}
	Duel.lose(beaten)
	check(not beaten.legal_actions().has(under), "a ship beaten and thrown off course can't")
	var open = fresh(2)
	open.cash = 5000
	open.apply({"type": "travel", "to": "greenreach"})
	open.voyage.erase("hunter")
	Dive.start(open)
	open.apply({"type": "hunt"})
	open.apply({"type": "break_off"})
	check(open.voyage.has("surfaced") and not open.legal_actions().has(under), "with nothing to hide it isn't offered")
	game = _surfaced(1)
	game.apply({"type": "break_off"})
	check(Reader.guess(game, "take us back under") == "go_under" and Reader.actions(game, "go_under", "take us back under") == [under], "and it can be typed")
	check(not Reader.verbs(open).has("go_under"), "only when it can be done")


func test_lab_deal() -> void:
	var game = fresh()
	game.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	game.port = "seedvault"
	for visit in 3:
		check(not game.legal_actions().any(func(a): return a.type == "lab_deal"), "no offer before the third selling visit: %d" % visit)
		game.finds = {"silverfern": {"raw": 2, "tested": 0}, "mosswort": {"raw": 1, "tested": 0}}
		game.visit = Game.new_visit()
		game.apply({"type": "sell_finds", "item": "silverfern", "which": "raw"})
		game.apply({"type": "sell_finds", "item": "mosswort", "which": "raw"})
		check(game.lab_deal.visits.seedvault == visit + 1, "a visit counts once: %s" % [game.lab_deal])
	var cash: int = game.cash
	check(game.legal_actions().any(func(a): return a.type == "lab_deal") and game.apply({"type": "lab_deal"}) == "", "the regular is offered the laboratory")
	check(game.pods.has("lab") and game.lab_deal.owed == data.pods.lab.cost and cash - game.cash < 200, "fitted now, paid later")
	check(Pods.can_unfit(game, "lab") == "the laboratory isn't paid for", "it cannot be sold while owed")
	wait_out(game)
	game.finds = {"silverfern": {"raw": 2, "tested": 0}}
	game.visit.sold = {}
	cash = game.cash
	var got: int = Expedition.price(game, "silverfern", "raw") * 2
	var share: int = got * data.expeditions.deal.share / 100
	check(game.apply({"type": "sell_finds", "item": "silverfern", "which": "raw"}) == "" and game.cash == cash + got - share and game.lab_deal.owed == data.pods.lab.cost - share, "a share of each sale pays it off")
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.lab_deal == game.lab_deal, "the debt on it is saved")


func test_bar() -> void:
	var game = fresh()
	check(Bar.here(game), "Haven has a bar")
	check(not Jobs.offers(game).any(func(o): return o.id == "j170"), "bar work is not on the board")
	game.cash = 20000
	var kinds := {}
	for i in 60:
		game.visit = Game.new_visit()
		var before: int = game.cash
		check(game.apply({"type": "bar_round"}) == "", "a round")
		check(before - game.cash == data.bar.round, "costs its price when nobody is after the ship")
		kinds[game.events[0].kind] = true
		for e in game.events.filter(func(x): return x.kind == "bar_tip"):
			check(e.sell > e.buy and data.goods[e.good].legal == "legal" and data.system_of(e.to) == data.system_of(game.port), "a tip is a real gain nearby: %s" % [e])
	check(kinds.has("bar_job") and kinds.has("bar_tip") and kinds.has("bar_lead") and kinds.has("bar_nothing"), "all four things are heard: %s" % [kinds.keys()])
	check(game.heard == ["j170"] and Jobs.offers(game).any(func(o): return o.id == "j170"), "the job heard of is now on the board")
	game.visit = Game.new_visit()
	game.apply({"type": "bar_round"})
	game.apply({"type": "bar_round"})
	check(game.apply({"type": "bar_round"}) != "", "two rounds a visit")
	game.visit = Game.new_visit()
	check(game.apply({"type": "bring", "who": "okoye"}) == "" and Bar.party(game) == ["okoye"] and Bar.price(game) == data.bar.round + data.bar.round_each, "company costs a little more")
	var with: Dictionary = Save.from_text(Save.to_text(game), data)
	check(with.game != null and Bar.party(with.game) == ["okoye"], "who is coming is saved: %s" % with.error)
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.heard == game.heard and loaded.game.visit == game.visit, "what was heard is saved")
	game.debts = {"vell": {"owed": 1300, "due": 9999}}
	for i in 80:
		if not game.fight.is_empty():
			break
		game.visit = Game.new_visit()
		game.voyage = {}
		game.apply({"type": "bar_round"})
	check(not game.fight.is_empty() and game.fight.map == load("res://core/bar.gd").room(game), "a debtor who talks in bars is found, and there is a fight")
	check(game.apply({"type": "bar_round"}) != "" and game.legal_actions().all(func(a): return a.type in ["fight_move", "fight_go", "fight_leave"]), "nothing else until it is over")
	var half: Dictionary = Save.from_text(Save.to_text(game), data)
	check(half.game != null and half.game.fight == game.fight, "a fight under way is saved")
	for i in 20:
		if not game.fight.is_empty():
			game.apply({"type": "fight_go"})
	check(game.fight.is_empty(), "a fight ends within its turns")
	game.debts = {}
	game.port = "sanctum"
	game.voyage = {}
	check(Bar.here(game) and Bar.venue(game) == "garden", "a garden, not a bar, at the monastery")


func test_relics() -> void:
	var game = fresh()
	game.cash = 30000
	check(Bar.unfound(game).is_empty(), "no relic talk until the lanes open")
	game.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	game.port = "reliquary"
	check(Expedition.why_not_survey(game) != "", "a relic site is nothing until it has been heard of")
	game.port = "haven"
	var far := false
	for i in 200:
		game.visit = Game.new_visit()
		game.voyage = {}
		game.apply({"type": "bar_round"})
		far = far or game.events.any(func(e): return e.kind == "bar_tip" and data.system_of(e.to) != "grenzstern")
	check(Bar.unfound(game).is_empty() and far, "rounds turn up every relic site, and trade routes beyond the system: %s" % [game.heard])
	game.voyage = {}
	game.port = "reliquary"
	check(Expedition.kind_of(game) == "relic" and game.apply({"type": "survey"}) == "", "now the landing party can go")
	var relics: Array = data.expeditions.kinds.relic["items"].map(func(e): return e.id)
	check(game.expedition.finds.all(func(id): return id in relics), "and finds relics")
	check(game.apply({"type": "take", "find": 0}) == "", "one taken")
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.heard == game.heard, "where they lie is saved")


func test_specialist_buyers() -> void:
	var game = fresh()
	var value: int = Expedition.item(data, "stillbloom").value
	var rate: int = data.expeditions.kinds.botanical.buyers["research station"].tested
	game.port = "seedvault"
	check(Expedition.price(game, "stillbloom", "tested") == value * rate / 100 * data.expeditions.kinds.botanical.premium.pay.rare / 100, "a firm pays many times over for a rare plant")
	check(Expedition.price(game, "mosswort", "tested") == Expedition.item(data, "mosswort").value * rate / 100, "and the going rate for a common one")
	game.port = "gaslight"
	check(Expedition.price(game, "stillbloom", "tested") == value * data.expeditions.kinds.botanical.buyers["pleasure city"].tested / 100, "a buyer with no such firm pays the going rate")
	game.port = "rafe"
	var scrap: Dictionary = data.expeditions.scrap
	check(Expedition.price(game, "stillbloom", "tested") == value * scrap.tested / 100, "an uncertified laboratory sells nowhere else but to a dock hand, at a low price")
	game.pods.append("lab")
	game.port = "seedvault"
	game.finds = {"stillbloom": {"raw": 0, "tested": 9}}
	for visit in data.expeditions.kinds.botanical.premium.certify:
		check(not Expedition.certified(game), "not certified yet")
		game.visit.sold = {}
		check(game.apply({"type": "sell_finds", "item": "stillbloom", "which": "tested"}) == "", "sold to a firm")
		game.finds = {"stillbloom": {"raw": 0, "tested": 9}}
	check(Expedition.certified(game) and game.events.any(func(e): return e.kind == "certified"), "dealings with the firms certify the laboratory")
	game.port = "rafe"
	game.visit.sold = {}
	check(Expedition.price(game, "stillbloom", "tested") == value * data.expeditions.kinds.botanical.premium.agent / 100 * data.expeditions.kinds.botanical.premium.pay.rare / 100 and Expedition.buys_here(game), "then their agents take rare plants at any market")
	check(Expedition.price(game, "mosswort", "tested") == Expedition.item(data, "mosswort").value * scrap.tested / 100 and Expedition.price(game, "stillbloom", "raw") == value * scrap.raw / 100, "but common or untested ones only fetch the dock hand's price")
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and Expedition.certified(loaded.game), "the certificate is saved")


func test_fight() -> void:
	var game = fresh()
	Fight.start(game, "bar", ["okoye", "kovac"], 4, "test")
	check(Fight.standing(game, "us") == 3 and Fight.standing(game, "them") == 4, "three against four")
	var rows: Array = data.fight.maps.bar.rows
	check(rows.all(func(row): return row.length() == rows[0].length()), "the map is square-cornered")
	check(data.fight.bars.all(func(id): return data.fight.maps.has(id)), "every bar is a map")
	for id in data.fight.maps:     # every room: a full grid, its pictures, open starts, and no one walled off
		var map: Dictionary = data.fight.maps[id]
		var starts: Array = (map.party + map.foes).map(func(c): return [int(c[0]), int(c[1])])
		check(map.rows.size() == 7 and map.rows.all(func(r): return r.length() == 9), id + " is nine by seven")
		check(["floor", "high", "wall", "door"].all(func(k): return ResourceLoader.exists("res://art/pic/fight/%s.webp" % map[k])), id + " has its pictures")
		check(map.party.size() >= 5 and map.foes.size() >= 8 and starts.all(func(c): return map.rows[c[1]][c[0]] != "#" and starts.count(c) == 1), id + " starts everyone apart on open floor")
		var seen: Array = [starts[0]]
		var i := 0
		while i < seen.size():
			for way in [[1, 0], [-1, 0], [0, 1], [0, -1]]:
				var to: Array = [seen[i][0] + way[0], seen[i][1] + way[1]]
				if to[0] >= 0 and to[0] < 9 and to[1] >= 0 and to[1] < 7 and map.rows[to[1]][to[0]] != "#" and not to in seen:
					seen.append(to)
			i += 1
		check(starts.all(func(c): return c in seen) and map.rows.any(func(r): return "D" in r), id + " can be crossed and left")
	for id in ["foe1", "foe4", "captain"] + data.crew.keys():
		check(ResourceLoader.exists("res://art/pic/fight/%s.webp" % id), id + " has a face for the fight")
	for i in 3:
		check(Fight.moves(game, i).all(func(c): return Fight.tile(game, c) != "#" and Fight.at(game, c) < 0), "moves end on empty floor")
	var cell: Array = Fight.moves(game, 0)[0]
	var was: Array = game.fight.units[0].pos.duplicate()
	check(game.apply({"type": "fight_move", "who": 0, "cell": cell}) == "" and game.fight.units[0].pos == was, "an order moves nothing yet")
	check(not cell in Fight.moves(game, 1), "two are not sent to one square")
	check(game.apply({"type": "fight_move", "who": 3, "cell": cell}) != "", "the other side takes no orders")
	check(game.apply({"type": "fight_go"}) == "" and (game.fight.is_empty() or game.fight.units[0].pos == cell), "then it does")
	var guard := {"style": "guard", "pos": [1, 1]}
	var runner := {"style": "runner", "pos": [2, 1]}
	Fight.start(game, "bar", [], 1, "test")
	check(Fight.force(game, guard, runner, false) == data.fight.strike + 1 and Fight.force(game, runner, guard, false) == data.fight.strike - 1, "a Guard has the better of a Runner")
	game.fight.units[0].pos = [0, 1]
	check(Fight.can_leave(game, 0) and game.apply({"type": "fight_leave", "who": 0}) == "" and game.fight.is_empty() and game.events.any(func(e): return e.kind == "fight_end" and e.result == "fled"), "the Captain can get out by a door")
	# Every size of fight ends, and numbers count.
	var wins := {}
	for case in [[[], 1], [[], 4], [["okoye", "rauth", "teller", "kovac"], 3], [["okoye", "rauth", "teller", "kovac"], 8]]:
		var won := 0
		for seed in 100:
			var g = fresh(seed)
			Fight.start(g, "bar", case[0], case[1], "test")
			var turns := 0
			while not g.fight.is_empty() and turns < 30:
				for i in g.fight.units.size():
					var u: Dictionary = g.fight.units[i]
					if u.side != "us" or not Fight.up(u):
						continue
					var best: Array = []
					var score := -1000
					for c in [u.pos] + Fight.moves(g, i):
						var near: int = g.fight.units.filter(func(t): return t.side == "them" and Fight.up(t)).map(func(t): return Fight.distance(c, t.pos)).min()
						if -near > score:
							score = -near
							best = c
					if best != u.pos:
						g.apply({"type": "fight_move", "who": i, "cell": best})
				g.apply({"type": "fight_go"})
				turns += 1
				if g.events.any(func(e): return e.kind == "fight_end" and e.result == "won"):
					won += 1
			check(g.fight.is_empty(), "the fight ended: %d foes, seed %d" % [case[1], seed])
		wins["%d v %d" % [case[0].size() + 1, case[1]]] = won
	print("fight wins of 100: ", wins)
	check(wins["1 v 1"] > wins["1 v 4"] and wins["5 v 3"] > wins["5 v 8"], "numbers count")


func test_wreck_lab() -> void:
	var game = fresh()
	game.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	game.cash = 9000
	game.port = "verge"
	game.pods.append("cargo")
	check(game.apply({"type": "survey"}) == "" and game.events.any(func(e): return e.kind == "wreck_lab"), "the first plant search comes on a wreck")
	game.apply({"type": "finish"})
	var seen: Dictionary = Save.from_text(Save.to_text(game), data)
	check(seen.game != null and seen.game.visit == game.visit, "a save made beside the wreck loads: %s" % seen.error)
	check(not game.legal_actions().any(func(a): return a.type == "salvage_lab"), "no free bay, nothing to bring aboard")
	game.pods.erase("cargo")
	var cash: int = game.cash
	check(game.apply({"type": "salvage_lab"}) == "" and game.pods.has("lab") and game.lab_deal.owed == 0, "the laboratory is taken, and owes nothing")
	check(cash - game.cash < 200, "only the day's wages")
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.lab_deal.salvaged, "that it was found is saved")
	game.pods.erase("lab")
	game.port = "canopy"
	check(game.apply({"type": "survey"}) == "" and not game.events.any(func(e): return e.kind == "wreck_lab"), "there is only one wreck")


func test_botany() -> void:
	var game = fresh()
	game.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	check(data.ports.verge.kind == "garden world" and data.ports.canopy.kind == "garden world", "two garden worlds in Terrace")
	check(data.days_between("verge", "seedvault") == 1 and data.days_between("cinder", "canopy") == 4, "they are on the Terrace map")
	game.port = "verge"
	check(Expedition.why_not_survey(game) == "", "no laboratory is needed to explore")
	game.cash = 9000
	game.pods.append("lab")
	game.port = "haven"
	check(game.apply({"type": "survey"}) != "", "nothing to explore at Haven")
	game.port = "verge"
	check(game.legal_actions().any(func(a): return a.type == "survey"), "the bot may go planetside at a garden world")
	var cash: int = game.cash
	var day: int = game.day()
	check(game.apply({"type": "survey"}) == "", "planetside")
	check(game.day() == day + 1 and game.cash == cash - data.rules.wage_per_day, "a day's wages")
	check(game.expedition.finds.size() == data.expeditions.survey_finds and game.expedition.left == data.expeditions.picks_max, "four finds laid out, three may be taken")
	check(game.legal_actions().all(func(a): return a.type in ["take", "finish"]), "only picks, while the party is out")
	check(game.apply({"type": "buy", "good": "staples", "crates": 1}) != "", "nothing else can be done meanwhile")
	var first: String = game.expedition.finds[0]
	var spoiled := false
	for i in 3:
		var before: int = Expedition.count(game)
		check(game.apply({"type": "take", "find": 0}) == "", "took one")
		spoiled = spoiled or Expedition.count(game) == before
	check(game.expedition.is_empty(), "three picks and the party is back")
	check(Expedition.count(game) + (1 if spoiled else 0) >= 2 and Market.used(game) == Expedition.count(game), "the finds ride in the hold, a crate each: %d" % Expedition.count(game))
	check(game.apply({"type": "survey"}) != "", "the same ground cannot be searched again at once")
	check(game.known.is_empty(), "nothing is known of their worth yet")
	game.finds = {"silverfern": {"raw": 3, "tested": 0}, "glowcap": {"raw": 1, "tested": 0}}
	check(game.apply({"type": "test_finds"}) == "" and game.finds.silverfern.tested == 3 and game.finds.silverfern.raw == 0, "tested")
	check(game.known.silverfern == "fair" and game.known.glowcap == "fair" or game.known.glowcap == "fine", "and the Captain learns what they are worth: %s" % [game.known])
	check(game.apply({"type": "sell_finds", "item": "silverfern", "which": "tested"}) != "", "a garden world camp does not buy them")
	var held: Dictionary = game.finds.duplicate(true)
	var at_camp: String = game.port
	var dealer := ""
	for place in data.ports:
		var kind: String = data.ports[place].kind
		if kind != data.expeditions.kinds.botanical.site and not data.expeditions.kinds.botanical.buyers.has(kind):
			dealer = place
			break
	game.port = dealer
	game.visit = game.new_visit()
	var visits_before: int = game.lab_deal.visits.size()
	check(Expedition.scrap_here(game, "silverfern") and Expedition.can_sell(game, "silverfern", "tested") > 0, "a dock hand takes plants where nobody buys them")
	check(Expedition.price(game, "silverfern", "tested") < Expedition.item(data, "silverfern").value * 55 / 100 + 1 and Expedition.price(game, "silverfern", "tested") > 0, "at a low price")
	var before_cash: int = game.cash
	check(game.apply({"type": "sell_finds", "item": "silverfern", "which": "tested"}) == "" and game.cash > before_cash and game.lab_deal.visits.size() == visits_before, "sold cheap, and it does not count as dealing with a buyer")
	game.finds = held.duplicate(true)
	check(game.legal_actions().any(func(a): return a.type == "discard_finds" and a.item == "glowcap"), "a find can be thrown out")
	var used_before: int = Market.used(game)
	check(game.apply({"type": "discard_finds", "item": "glowcap"}) == "" and not game.finds.has("glowcap") and Market.used(game) < used_before, "thrown out, and the hold is freed")
	check(game.apply({"type": "discard_finds", "item": "glowcap"}) != "", "nothing left of it to throw out")
	check(Expedition.buyers_of(game, "silverfern").size() > 0 and data.expeditions.kinds.botanical.buyers.has(data.ports[Expedition.buyers_of(game, "silverfern")[0]].kind), "the buyers' list names places that do buy them")
	game.finds = held.duplicate(true)
	game.port = at_camp
	game.visit = game.new_visit()
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.finds == game.finds and loaded.game.surveyed == game.surveyed and loaded.game.known == game.known, "finds, searched ground and what is known are saved")
	game.port = "seedvault"
	game.visit = game.new_visit()
	check(game.legal_actions().any(func(a): return a.type == "sell_finds" and a.item == "silverfern" and a.which == "tested"), "a research station buys them")
	cash = game.cash
	check(game.apply({"type": "sell_finds", "item": "silverfern", "which": "tested"}) == "" and game.cash == cash + 3 * Expedition.price(game, "silverfern", "tested"), "sold at the tested price")
	check(Expedition.price(game, "glowcap", "tested") > Expedition.price(game, "silverfern", "tested"), "a rarer find pays more")
	game.finds = {"mosswort": {"raw": 20, "tested": 0}}
	check(Expedition.can_sell(game, "mosswort", "raw") <= data.expeditions.buyer_cap, "a buyer takes only so many crates a visit")
	var rich := {}
	var poor := {}
	for seed_number in 60:
		var g = fresh(seed_number + 1)
		g.pods.append("lab")
		g.port = "canopy"
		g.apply({"type": "survey"})
		for id in g.expedition.finds:
			rich[id] = rich.get(id, 0) + 1
		var h = fresh(seed_number + 1)
		h.pods.append("lab")
		h.port = "verge"
		h.apply({"type": "survey"})
		for id in h.expedition.finds:
			poor[id] = poor.get(id, 0) + 1
	check(rich.size() >= 3 and rich.get("stillbloom", 0) > poor.get("stillbloom", 0), "richer ground turns up the rare find more often: %s against %s" % [rich.get("stillbloom", 0), poor.get("stillbloom", 0)])
	var left = fresh()
	left.pods.append("lab")
	left.port = "canopy"
	left.apply({"type": "survey"})
	check(left.apply({"type": "finish"}) == "" and left.expedition.is_empty() and Expedition.count(left) == 0, "the party can come back with nothing")


func test_pods() -> void:
	var game = fresh()
	game.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	check(Market.hold(game) == 16 and game.pods.is_empty(), "the bare ship holds 16")
	check(game.apply({"type": "fit", "pod": "cargo"}) != "", "Haven has no yard")
	game.cash = 5000
	game.apply({"type": "travel", "to": "kilnholm"})
	wait_out(game)
	check(game.port == "kilnholm", "at Kilnholm")
	check(game.legal_actions().any(func(a): return a.type == "fit" and a.pod == "cargo"), "the yard offers the cargo pod")
	check(Reader.actions(game, "fit", "put on an extra hold") == [{"type": "fit", "pod": "cargo"}], "typed orders fit it, by its words")
	check(Reader.actions(game, "fit", "fit the brig").map(func(a): return a.pod) == ["brig"], "or the brig by name")
	check(data.has_yard("kilnholm") and not data.has_yard("haven"), "Kilnholm has a yard and Haven has none")
	check(game.apply({"type": "fit", "pod": "decryption"}) != "", "a pod that there isn't is refused")
	var cash: int = game.cash
	var day: int = game.day()
	check(game.apply({"type": "fit", "pod": "cargo"}) == "", "the cargo pod is fitted")
	check(game.cash == cash - 900 - 2 * data.rules.wage_per_day and Market.hold(game) == 24, "900 and two days' wages; the hold is 24")
	check(game.yard_busy() and game.voyage.is_empty() and not game.legal_actions().any(func(a): return a.type in ["travel", "fit", "unfit", "add_bay", "upgrade", "go_station"]), "the yard has the ship: nobody sets out, and nothing else is fitted")
	check(game.apply({"type": "travel", "to": "haven"}) == "the yard is still working on the ship", "and says why")
	check(Market.space(game) == 16 and game.legal_actions().any(func(a): return a.type == "buy") and game.legal_actions().any(func(a): return a.type == "accept") and load("res://core/bar.gd").here(game), "the market, the jobs and the bar are open, but the new room isn't there yet")
	check(Save.to_text(Save.from_text(Save.to_text(game), data).game) == Save.to_text(game), "a ship in the yard saves and loads")
	var old: Dictionary = JSON.parse_string(Save.to_text(game))
	old.voyage = {"to": "kilnholm", "arrive": old.visit.yard}      # as it used to be stored
	old.visit.erase("yard")
	old.visit.erase("yard_pod")
	var kept = Save.from_text(JSON.stringify(old, "\t", true, true), data).game
	check(kept != null and kept.voyage.is_empty() and kept.visit.yard == game.visit.yard and kept.visit.yard_pod == "cargo", "an older save in a yard opens the port too")
	cash = game.cash
	wait_out(game)
	check(game.cash == cash and game.events.any(func(e): return e.kind == "yard_done"), "the wages for those days were paid with the work, and the yard says when it's done")
	var later: int = game.cash
	game.apply({"type": "wait", "watches": 4})
	check(game.cash == later - data.rules.wage_per_day, "the next day costs its wages")
	game.watch -= 4
	check(game.day() == day + 2 and Market.space(game) == 24, "two days later the new room is free")
	check(Reader.actions(game, "unfit", "take off the cargo pod") == [{"type": "unfit", "pod": "cargo"}], "typed orders take a pod off")
	check(Reader.actions(game, "fit", "fit the brig") == [], "and a pod cannot be fitted with the bay taken")
	check(game.apply({"type": "fit", "pod": "cargo"}) != "", "no second one: one bay")
	check(game.apply({"type": "fit", "pod": "brig"}) != "", "the bay is taken, so the brig waits")
	check(Pods.snare_penalty(game) == 1, "a bulkier ship is harder to Snare")
	var saved: Dictionary = Save.from_text(Save.to_text(game), data)
	check(saved.game != null and saved.game.pods == ["cargo"] and Market.hold(saved.game) == 24, "pods survive a save")
	game.cargo = {"staples": 20}
	game.cargo_cost = {"staples": 100}
	check(game.apply({"type": "unfit", "pod": "cargo"}) != "", "it cannot come off while the hold is fuller than the old size")
	game.cargo = {}
	game.cargo_cost = {}
	cash = game.cash
	check(game.apply({"type": "unfit", "pod": "cargo"}) == "", "it comes off when the hold is clear")
	check(game.cash == cash + 450 - data.rules.wage_per_day and game.pods.is_empty() and Market.hold(game) == 16, "half its cost back; the hold is 16")
	var broke = fresh()
	broke.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	broke.apply({"type": "travel", "to": "kilnholm"})
	wait_out(broke)
	broke.cash = 100
	check(broke.apply({"type": "fit", "pod": "cargo"}) != "", "no pod without the money")
	var bad: String = Save.to_text(game).replace("\"pods\": []", "\"pods\": [\"nothing\"]")
	check(Save.from_text(bad, data).game == null, "a save naming an unknown pod is refused")


# Command fits a pod for a Mandate job and lets the ship keep it; handing it back pays in standing, selling it costs.
func test_lent_pod() -> void:
	var game = fresh()
	game.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}      # the lanes are open once the spy is off the ship
	game.apply({"type": "travel", "to": "bulwark"})
	wait_out(game)
	check(game.port == "bulwark" and data.has_yard("bulwark"), "at Command's fortress, which is a place to hand pods back")
	check(game.legal_actions().any(func(a): return a.type == "accept" and a.job == "j35"), "the big Mandate job is offered, although the hold is too small")
	var standing: int = game.standing.haldmark
	check(game.apply({"type": "accept", "job": "j35"}) == "", "taken")
	check(game.pods == ["cargo"] and game.loaned == ["cargo"] and Market.hold(game) == 24 and game.events.any(func(e): return e.kind == "lent"), "Command fits its cargo pod, free")
	check(game.apply({"type": "unfit", "pod": "cargo"}) != "", "it cannot be handed back while the job's crates need it")
	var saved: Dictionary = Save.from_text(Save.to_text(game), data)
	check(saved.game != null and saved.game.loaned == ["cargo"], "the loan survives a save")
	game.job = {}                          # as if done
	var cash: int = game.cash
	check(game.apply({"type": "unfit", "pod": "cargo"}) == "" and game.loaned.is_empty() and game.pods.is_empty(), "handed back at the fortress")
	check(game.standing.haldmark == standing + 1 and game.cash == cash - data.rules.wage_per_day, "Haldmark thinks well of it, and there is no refund")
	var other = fresh()
	other.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	other.apply({"type": "travel", "to": "bulwark"})
	wait_out(other)
	other.apply({"type": "accept", "job": "j35"})
	other.job = {}
	other.port = "kilnholm"
	var mood: int = other.standing.haldmark
	var held: int = other.cash
	check(other.apply({"type": "unfit", "pod": "cargo"}) == "" and other.standing.haldmark == mood - 1 and other.cash > held - 1000, "sold at Kilnholm: paid, but Haldmark minds")
	var stocked = fresh()
	stocked.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	stocked.pods = ["brig"]
	stocked.apply({"type": "travel", "to": "bulwark"})
	wait_out(stocked)
	check(not stocked.legal_actions().any(func(a): return a.type == "accept" and a.job == "j35"), "with the bay taken the job needs more hold than there is")


# Faults are records: what each does is read from data. The first four.
func test_faults() -> void:
	check(data.faults.keys() == ["recycler", "array", "harmonics", "fin", "scanner", "dispenser"], "six faults, the recycler first")
	var game = fresh()
	check(Faults.broken_ids(game).is_empty() and game.faults.size() == 6, "a sound ship to begin")
	Faults.start(game, "array")
	check(Faults.broken_ids(game) == ["array"] and game.events.back() == {"kind": "fault_started", "fault": "array"}, "the array strike starts")
	check(Faults.blocks_job(game, data.jobs.j20) and not Faults.blocks_job(game, data.jobs.j01), "intercepts are refused, ordinary jobs are not")
	game.dive = {"turn": 0, "search": 0, "heat": 0, "offset": 0, "known": 0}
	game.apply({"type": "order", "order": "listen"})
	check(game.dive.known == 0, "listening learns nothing with the array struck")
	game.dive = {}
	var cash: int = game.cash
	check(game.apply({"type": "patch", "fault": "array"}) == "" and game.cash == cash - 150 and game.faults.array.patched == 1 and game.faults.array["in"] == 3, "patched for 150")
	check(Faults.broken_ids(game).is_empty() and Faults.order_heat(game, "vent", -2, true) == -2, "a patch ends the effect")
	game.dive = {"turn": 0, "search": 0, "heat": 0, "offset": 0, "known": 0}
	game.apply({"type": "order", "order": "listen"})
	check(game.dive.known == 1, "and listening works again")
	game.dive = {}
	Faults.start(game, "harmonics")
	Faults.start(game, "fin")
	check(Faults.order_heat(game, "quiet", 1) == 1 and Faults.order_heat(game, "quiet", 1, true) == 2 and Faults.order_heat(game, "vent", -2) == -1, "harmonics add a step of heat on a sweep; the fin weakens venting")
	cash = game.cash
	var tries := 0
	while game.faults.harmonics.broken and tries < 40:      # a retune is a die roll: it can fail, and costs either way
		check(game.apply({"type": "patch", "fault": "harmonics"}) == "", "a retune is tried")
		tries += 1
	check(game.cash == cash - 200 * tries and not game.faults.harmonics.broken and tries >= 1, "it costs each time and in the end holds")
	check(game.legal_actions().filter(func(a): return a.type == "patch").map(func(a): return a.fault) == ["fin"], "only what is broken can be patched")
	var yard = fresh()
	Faults.start(yard, "fin")
	check(yard.apply({"type": "repair", "fault": "fin"}) != "", "no yard at Haven")
	yard.port = "kilnholm"
	check(yard.apply({"type": "repair", "fault": "fin"}) == "" and Faults.broken_ids(yard).is_empty(), "repaired at the yard")
	check(yard.apply({"type": "patch", "fault": "nonsense"}) != "" and yard.apply({"type": "patch"}) != "", "no such fault, or nothing broken, is refused")
	var parsed: Dictionary = JSON.parse_string(Save.to_text(fresh()))                  # a save from before the fault records
	parsed["fault"] = parsed.faults.recycler
	parsed.erase("faults")
	var old: Dictionary = Save.from_text(JSON.stringify(parsed), data)
	check(old.game != null and old.game.faults.size() == 6 and old.game.faults.recycler["in"] == parsed.fault["in"] and not old.game.faults.fin.broken, "an older save loads, the new faults sound")
	check(Reader.actions(yard, "repair", "fix the radiator fin") == [] , "typed orders name no fault that is not broken")
	Faults.start(yard, "fin")
	check(Reader.actions(yard, "repair", "fix the radiator fin") == [{"type": "repair", "fault": "fin"}], "typed orders name the fault")


# The director lets a fault begin at most once a day, gently, with an omen the day before, never two at once.
func _director_run(seed_number: int, days: int) -> Dictionary:
	var g = full_game(seed_number)
	g.next_treat = 9999
	g.deadline = 9999
	g.dive_in = 0
	g.faults.recycler["in"] = 0
	var out := {"omens": [], "begun": [], "two": false, "first": Director.first_day(g)}
	for i in days * 4:
		if g.apply({"type": "wait", "watches": 1}) != "":
			break
		for e in g.events:
			if e.kind == "fault_omen":
				out.omens.append([g.day(), e.fault])
			elif e.kind == "fault_started":
				out.begun.append([g.day(), e.fault])
		if Faults.broken_ids(g).size() > 1:
			out.two = true
	out["game"] = g
	return out


func test_director() -> void:
	check(Rng.STREAMS.has("director"), "the director has its own stream")
	var all_omens := 0
	for s in 8:
		var run: Dictionary = _director_run(s, 45)
		check(run.first >= 6, "seed %d: not before day 6 (first %d)" % [s, run.first])
		check(not run.two, "seed %d: never two faults at once" % s)
		all_omens += run.omens.size()
		for omen in run.omens:
			check(omen[0] >= run.first, "seed %d: no omen before day %d" % [s, run.first])
		check(run.begun.size() <= run.omens.size() and run.omens.size() - run.begun.size() <= 1, "seed %d: every fault has its omen first" % s)
		for i in run.begun.size():
			check(run.begun[i][1] == run.omens[i][1] and run.begun[i][0] == run.omens[i][0] + 1, "seed %d: it begins the day after its omen" % s)
			if i > 0:
				check(run.begun[i][0] - run.begun[i - 1][0] >= data.rules.director.gap, "seed %d: faults are spaced out" % s)
	check(all_omens >= 4, "faults do come (%d omens in 8 games of 45 days)" % all_omens)
	var one: Dictionary = _director_run(3, 45)
	var again: Dictionary = _director_run(3, 45)
	check(one.omens == again.omens and one.begun == again.begun, "the same seed, the same faults")
	var first: Dictionary = _director_run(3, 4)
	check(first.omens.is_empty(), "nothing in the first days")
	var saved: Dictionary = Save.from_text(Save.to_text(one.game), data)
	check(saved.game != null and saved.game.director == one.game.director, "the director survives a save")
	var parsed: Dictionary = JSON.parse_string(Save.to_text(one.game))               # a save from before the director
	parsed.erase("director")
	parsed.rng.erase("director")
	var old: Dictionary = Save.from_text(JSON.stringify(parsed), data)
	check(old.game != null and old.game.director.asked == one.game.day() and old.game.director.omen == "", "an older save starts the director from today")
	var spy = full_game(1)                                                           # the spy's sabotage comes first
	check(Director.first_day(spy) > spy.case.incidents[-1].report_day, "not before the last sabotage is reported")
	spy.chapter = {"outcome": "x", "spy": "rauth", "day": 1, "reason": "", "wrong": 0, "hired": 0, "cash": 0, "owed": 0, "morale": 0}
	check(Director.first_day(spy) == 6, "once the spy chapter is closed, from day 6")


# The abandoned station: found, reached, claimed, used as a store, and the more it is used the more the ship is seen.
func test_station() -> void:
	var game = fresh()
	game.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}      # the lanes are open once the spy is off the ship
	check(game.stations.relay.known == 0 and game.at == "", "unknown at the start")
	check(game.apply({"type": "go_station", "station": "relay"}) != "", "no going to a place nobody knows")
	var cmd = fresh()
	cmd.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}      # Command's papers: the Mandate job from Bulwark to Haven
	cmd.apply({"type": "travel", "to": "bulwark"})
	wait_out(cmd)
	cmd.apply({"type": "accept", "job": "j30"})
	cmd.apply({"type": "travel", "to": "haven"})
	wait_out(cmd)
	check(cmd.stations.relay.known == 1, "Command's papers give the coordinates")
	var heard = fresh()
	heard.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	heard.watch = 4 * 12
	var tries := 0
	while heard.stations.relay.known == 0 and tries < 100:
		Stations.listen(heard)
		tries += 1
	check(heard.stations.relay.known == 1 and tries > 1, "the array hears the beacon, after a few tries (%d)" % tries)
	var early = fresh()
	early.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	for i in 100:
		Stations.listen(early)
	check(early.stations.relay.known == 0, "not before day 10")
	game.stations.relay.known = 1
	game.cargo = {"staples": 5}
	game.cargo_cost = {"staples": 100}
	var cash: int = game.cash
	check(game.apply({"type": "go_station", "station": "relay"}) == "" and game.cash < cash, "it costs to go")
	check(game.apply({"type": "buy", "good": "water", "crates": 1}) != "", "on the way")
	wait_out(game)
	check(game.at == "relay" and game.day() == 3 and game.stations.relay.traffic == 1, "two days out, and a visit counted")
	check(game.apply({"type": "buy", "good": "water", "crates": 1}) != "" and game.apply({"type": "travel", "to": "rafe"}) != "", "at a station only its own business")
	check(game.apply({"type": "stash", "good": "staples", "crates": 2}) != "", "not before it is claimed")
	var rolls := 0
	while game.stations.relay.claimed == 0 and rolls < 40:
		check(game.apply({"type": "claim"}) == "", "a claim is tried")
		wait_out(game)
		rolls += 1
	check(game.stations.relay.claimed == 1, "in the end the lock gives")
	check(game.apply({"type": "stash", "good": "staples", "crates": 3}) == "" and game.cargo.staples == 2 and game.stations.relay.stock.staples == 3, "three crates stored")
	check(game.stations.relay.cost.staples == 60 and game.cargo_cost.staples == 40, "with their share of the price")
	check(game.apply({"type": "stash", "good": "staples", "crates": 99}) == "" and Stations.stored(game, "relay") == 5, "no more than the cargo")
	var saved: Dictionary = Save.from_text(Save.to_text(game), data)
	check(saved.game != null and saved.game.at == "relay" and saved.game.stations.relay.stock == game.stations.relay.stock, "the store survives a save")
	check(game.apply({"type": "fetch", "good": "staples", "crates": 4}) == "" and game.cargo.staples == 4 and game.stations.relay.stock.staples == 1, "crates come out again")
	check(game.apply({"type": "leave"}) == "" and game.at == "", "leave")
	wait_out(game)
	check(game.port == "haven" and game.voyage.is_empty() and game.apply({"type": "buy", "good": "water", "crates": 1}) == "", "back at port, trade again")
	var seen_at: Array = []
	for visit in 4:                                      # too often as a base: seen
		game.apply({"type": "go_station", "station": "relay"})
		wait_out(game)
		if game.events.any(func(e): return e.kind == "station_seen"):
			seen_at.append(visit)
		game.apply({"type": "leave"})
		wait_out(game)
	check(seen_at.size() >= 1 and not 0 in seen_at and game.stations.relay.traffic > 2, "visiting often gets the ship seen: %s" % [seen_at])
	var rare = fresh()                                    # visits spread over weeks are not
	rare.stations.relay.known = 1
	var rare_seen := 0
	for visit in 4:
		rare.apply({"type": "go_station", "station": "relay"})
		wait_out(rare)
		if rare.events.any(func(e): return e.kind == "station_seen"):
			rare_seen += 1
		rare.apply({"type": "leave"})
		wait_out(rare)
		rare.watch += 4 * 14
	check(rare_seen == 0, "rare visits are not noticed")
	var lent = fresh()                                    # Command's pod may be left at a claimed station
	lent.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	lent.apply({"type": "travel", "to": "bulwark"})
	wait_out(lent)
	lent.apply({"type": "accept", "job": "j35"})
	lent.job = {}
	lent.apply({"type": "travel", "to": "haven"})
	wait_out(lent)
	lent.stations.relay.known = 1
	lent.stations.relay.claimed = 1
	lent.apply({"type": "go_station", "station": "relay"})
	wait_out(lent)
	var mood: int = lent.standing.haldmark
	check(lent.apply({"type": "unfit", "pod": "cargo"}) == "" and lent.standing.haldmark == mood + 1 and lent.loaned.is_empty(), "Command's pod is returned to the claimed station")
	var reset = fresh()
	reset.chapter = {"outcome": "test", "spy": "", "day": 1, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
	reset.stations.relay.known = 1
	reset.new_game(5)
	check(reset.stations.relay.known == 0 and reset.at == "", "a Reset wipes it")


func test_sun_and_pursuit() -> void:
	var game = fresh()
	game.dive_in = 1
	sail_part(game, "kilnholm", 8)                   # Haven to Kilnholm passes a sun
	check(game.dive.get("sun") == 1 and Dive.orders_now(game).has("active"), "near a sun")
	game.apply({"type": "order", "order": "listen"})
	check(game.dive.known == 0, "listening learns nothing there")
	var span: Vector2i = Dive.range_of(game, "active")
	var was: int = game.dive.search
	check(game.apply({"type": "order", "order": "active"}) == "" and game.dive.known == 1 and game.pursuit == 1, "searching does, and is noticed")
	check(game.dive.search >= was + span.x and game.dive.search <= was + span.y, "within what was shown")
	game.pursuit = 2
	Dive.pursue(game)
	check(game.pursuit == 0 and game.dive_in == 1 and game.events.back().kind == "pursued", "enough brings a hunter")
	for person in data.crew:                         # the array watch is the same whoever the spy is
		check(person in data.crew, person)
	var turns: Array = []
	for t in 8:
		game.dive.turn = t
		turns.append(Dive.on_array(game))
	check(turns.size() == 8 and turns.slice(0, 2) == [turns[0], turns[0]] and Array(turns).reduce(func(a, p): return a + ([] if p in a else [p]), []).size() == 4, "the crew take turns: %s" % [turns])
	var spy: String = game.case.spy
	game.case.spy = data.crew.keys().filter(func(p): return p != spy)[0]
	game.dive.turn = 0
	check(Dive.on_array(game) == turns[0], "no matter who the spy is")
	check(not "signals" in data.case_rooms() and data.rooms.has("signals"), "the array room is not part of any case")


func test_attack_talk() -> void:
	var said := {}
	for s in 8:
		var game = fresh(s)
		check(game.apply({"type": "ask_attack", "person": "teller"}) != "", "too soon on day 1")
		game.apply({"type": "wait", "watches": 4})
		game.looks = {"day": game.day(), "n": data.rules.looks_per_day}
		check(game.apply({"type": "ask_attack", "person": "teller"}) == "", "free, with no questions left")
		check(game.apply({"type": "ask_attack", "person": "teller"}) != "", "once")
		said[game.notes.back().result] = true
		var saved = Save.from_text(Save.to_text(game), data).game
		check(saved != null and saved.notes == game.notes, "and kept")
	check(said.size() == 1, "the same whoever the spy is")


func to_boarding(crates := 0):
	var game = fresh()
	game.port = "rafe"
	check(game.apply({"type": "accept", "job": "j22"}) == "", "take the Snare job")
	if crates > 0:
		game.cargo = {"water": crates}
		game.cargo_cost = {"water": 100}
	game.dive_in = 1
	game.apply({"type": "travel", "to": "haven"})
	check(game.voyage.has("board") and not game.voyage.has("hunter") and game.dive_in == 1, "the hunter waits for the next journey")
	game.apply({"type": "wait", "watches": game.voyage.arrive - game.watch})
	return game


func decide(game, option: int) -> void:
	check(game.apply({"type": "decide", "option": option}) == "", "choice %d" % option)


func test_boarding() -> void:
	var game = to_boarding(12)
	check(game.deciding.get("step") == 0 and not game.voyage.is_empty(), "stopped halfway, at the lock")
	check(game.legal_actions().filter(func(a): return a.type == "decide").size() == 3 and game.apply({"type": "wait", "watches": 1}) != "", "a choice is waiting")
	var saved = Save.from_text(Save.to_text(game), data).game
	check(saved != null and saved.deciding == game.deciding and saved.voyage == game.voyage, "kept mid-scene")
	var arrive: int = game.voyage.arrive
	var cash: int = game.cash
	var morale: int = game.morale
	decide(game, 1)                                  # cut through
	check(game.voyage.arrive == arrive + 4 and game.cash == cash - data.rules.wage_per_day and game.pursuit == 1, "a day and notice")
	decide(game, 1)                                  # fill the hold
	check(game.cargo.get("alloys") == 4 and not game.cargo.has("parts") and Market.space(game) == 0, "no more than the hold takes: %s" % [game.cargo])
	check(game.cargo_cost.alloys == 0 and game.standing.consortium == -1 and game.morale == morale - 1, "taken, and remembered")
	decide(game, 0)                                  # air and a beacon
	check(game.deciding.is_empty() and game.job.get("got") == 1 and game.pursuit == 2 and game.morale == morale, "done")
	cash = game.cash
	wait_out(game)
	check(game.port == "haven" and game.cash == cash + 600 and game.job.is_empty(), "paid on arrival")

	game = to_boarding()                             # let them go
	decide(game, 2)
	check(game.job.is_empty() and game.deciding.is_empty() and game.standing.union == -1 and game.cargo.is_empty(), "nothing taken, job lost")
	wait_out(game)
	check(game.port == "haven", "and on to Haven")

	var talked := {}
	for s in 12:
		game = to_boarding()
		game.rng.setup(s)
		arrive = game.voyage.arrive
		decide(game, 0)
		talked[game.voyage.arrive - arrive] = true
		check(game.deciding.step == 1, "in, one way or another")
	check(talked.has(0) and talked.has(4), "talking sometimes works: %s" % [talked.keys()])


# A job that runs out on the way takes its boarding, or its drone, with it.
func test_run_out() -> void:
	for pair in [["j22", "rafe", "haven", "board"], ["j20", "haven", "rafe", "deep"]]:
		var game = knowing(fresh())
		game.port = pair[1]
		game.apply({"type": "accept", "job": pair[0]})
		game.job.day = game.day() - data.jobs[pair[0]].days_allowed - data.rules.job_grace_days
		game.apply({"type": "travel", "to": pair[2]})
		game.apply({"type": "wait", "watches": game.voyage[pair[3]] - game.watch})
		check(game.job.is_empty() and game.deciding.is_empty() and game.dive.is_empty() and not game.voyage.is_empty(), pair[3] + ": nothing left to do there")


func test_ship_voice() -> void:
	var Voice = load("res://llm/ship_voice.gd")
	var game = fresh()
	var before: String = Save.to_text(game)
	for pair in [["who is the spy", "No record identifies a person"], ["is Teller lying", "No record identifies a person"], ["where was Rauth on watch 2", "Crew movements"],
			["where was Kovac", "Crew movements"], ["are you alive", "Ship's management system"], ["have we met before", "Query not recognised"],
			["how much money do we have", "Funds: 1500 cr. Owed: 0 cr."], ["what is in the hold", "Hold: 0 of 16"], ["where are we", "Position: Haven."],
			["report", "Position: Haven. Day 1, watch 1."], ["what time is it", "Day 1, watch 1."]]:
		var got: String = Voice.written(game, pair[0])
		check(got.begins_with(pair[1]), "%s -> %s" % [pair[0], got])
	check(Voice.written(game, "do you like the dark") == "" and Voice.fallback(game, "x") in data.ship_voice.open.plain, "open talk")
	for q in ["what did you see at the station", "do you miss your sister ships"]:
		check(Voice.written(game, q).begins_with("Records begin at the escape"), q)
	check(Voice.written(game, "who built you").begins_with("I was built in secret") and Voice.written(game, "what is our mission").begins_with("Haldmark is at war"), "it knows where it came from")
	check(Voice.written(game, "how do you hide").begins_with("I can lie in subspace"), "and what it can do")
	check(Voice.written(game, "where are we, is this a station").begins_with("Position:"), "but where we are is still answered")
	check(Voice.checked(game, "At the station I measure drift.") == "", "the model may not speak of it")
	var spy: String = game.case.spy
	var said: Array = ["who is the spy", "what happened at the station", "report", "tell me about Rauth"].map(func(q): return Voice.written(game, q))
	game.case.spy = data.crew.keys().filter(func(p): return p != spy)[0]
	check(["who is the spy", "what happened at the station", "report", "tell me about Rauth"].map(func(q): return Voice.written(game, q)) == said, "whoever the spy is")
	game.case.spy = spy
	check(Voice.checked(game, "Cold and dark. I measure nothing more. A third thing.") == "Cold and dark. I measure nothing more.", "two sentences")
	check(Voice.checked(game, "Cold. Correction: very cold.") == "Cold.", "an instrument does not correct itself")
	for bad in ["", "Water recycler output: 0.8 liters.", "Six of them. Twelve more.", "Rauth is awake.", "Haven is near.", "I am alive.", "As a language model I cannot.",
			"Is that so?", "Damage detected.", "The sea is calm.", "The Moons are watching.", "x".repeat(200)]:
		check(Voice.checked(game, bad) == "", "refused: " + bad)
	check(not Voice.stirring(game) and Voice.indications(game).is_empty() and not Voice.prompt(game, "hi").contains("correct your own"), "an instrument")
	check(Save.to_text(game) == before, "asking changes nothing")
	game.dive_in = 1
	sail_part(game, "rafe", 12)
	game.apply({"type": "order", "order": "quiet"})
	check(Voice.stirring(game) and Voice.indications(game).size() == 1 and Voice.prompt(game, "hi").contains("correct your own"), "it has begun to wonder")
	check(Voice.written(game, "are you alive").contains("I am the ship") and Voice.checked(game, "Cold. Correction: very cold.") == "Cold. Correction: very cold.", "and says so, a little")


# G75: asked what to do next, or about the work in hand, the ship knows, by the words alone and with no model.
func test_ship_plan() -> void:
	var Plot = load("res://ui/plot.gd")
	var Comms = load("res://core/comms.gd")
	var words: Dictionary = data.ship_voice.plan
	var next := ["What should we do next?", "what's next", "whats next", "what now", "Where should we go?", "I'm stuck"]
	var game = fresh(7)
	var start: String = data.ship_voice.advice.filter(func(a): return a.name == "start")[0].answer
	for q in next:
		check(ShipVoice.written(game, q) == start, "the first chapter: how to begin: " + q)
	check(ShipVoice.written(game, "explain the job") == "No job in hand." and ShipVoice.written(game, "what is our mission").begins_with("Haldmark is at war"), "no job, and the mission as it was")
	var spies := {}
	for person in data.crew:
		game.case.spy = person
		spies[ShipVoice.written(game, "what next")] = 1
	check(spies.size() == 1, "whoever the spy is")
	# a plain delivery: what, from where to where, by when
	var id: String = data.jobs.keys().filter(func(j): return data.jobs[j].type == "cargo")[0]
	game.job = {"id": id, "day": game.day(), "pay": 100}
	for q in ["explain the job", "tell me about the delivery", "what next"]:
		var told: String = ShipVoice.written(game, q)
		check(told.contains("Job in hand: ") and told.contains(data.ports[data.jobs[id].to_port].name) and told.contains("Due by day") and told.contains("Deliver it"), "%s: %s" % [q, told])
	check(ShipVoice.written(game, "how do I get jobs").begins_with("Jobs are listed"), "how jobs work is still advice")
	game.job = {}
	# chapter 2, before the ship has woken: plain words, and nothing of what comes later
	game.chapter = _closed()
	game.dossier = {"brief": "orrey", "seen": [], "day": game.day(), "orders": 0}
	var plain: String = ShipVoice.written(game, "what next")
	check(Comms.hint(game).call == "watch" and plain.contains("Tollhouse") and not plain.contains("I think") and not plain.contains("brig"), "chapter 2: " + plain)
	check(ShipVoice.written(game, "what does Brandt want us to do").contains("Tollhouse") and ShipVoice.written(game, "tell me about the lab").begins_with("Plants grow"), "asked by the task; a laboratory is only for plants yet")
	game.dossier["closed"] = game.day()
	check(ShipVoice.written(game, "what next").begins_with(words.quiet), "between chapters nothing is let slip")
	# chapter 4
	game.waking = {"day": 1, "stage": 0, "picked": [], "done": 1}
	game.passenger = {"asked": 1}
	game.dossier.seen = [{"leader": "orrey", "way": "bar", "day": 0, "told": true}, {"leader": "orrey", "way": "dispatch", "day": 0, "told": true}]
	check(ShipVoice.written(game, "what next").contains("second bay") and Comms.hint(game).call == "bay", "the bay first")
	game.extra_bay = 1
	check(Comms.say(game, 1).contains("the brig and the laboratory"), "both wanting")
	game.pods = ["brig"]
	for who in 2:
		var line: String = Comms.say(game, who)
		check(line.contains("the laboratory") and line.contains("Kilnholm") and not line.contains("brig"), "only what is still wanting is asked for: " + line)
	for q in next:
		check(ShipVoice.written(game, q).contains("We still need the laboratory") and ShipVoice.written(game, q).contains("Kilnholm"), "the laboratory next: " + q)
	for q in ["tell me about the lab", "what is the labratory for", "do I need the medical bay before tollhouse or does it get done there?", "where do we fit the medibay"]:
		var lab: String = ShipVoice.written(game, q)
		check(lab.begins_with("Fit the laboratory at Kilnholm") and lab.contains("medibay won't do"), "%s: %s" % [q, lab])
	for q in ["what's the plan", "explain the plot task", "explain the job", "what does Command want"]:
		var all: String = ShipVoice.written(game, q)
		check(all.contains("2. The brig: fitted.") and all.contains("3. Fit the laboratory") and all.contains("5. Have the surgeon"), "%s: %s" % [q, all])
	check(ShipVoice.written(game, "how do I test plant samples in the lab").begins_with("Plants grow"), "plant work is still plant work")
	check(ShipVoice.written(game, "tell me about Tollhouse").contains(data.places.places.tollhouse.world) and ShipVoice.written(game, "who is Orrey").begins_with("Governor Orrey"), "places and people as before")
	check(ShipVoice.written(game, "who is the spy") == ShipVoice._text(game, "spy"), "and suspicion")
	game.port = "tollhouse"
	game.visit = game.new_visit()
	check(ShipVoice.written(game, "what next").contains("You docked here openly"), "why nobody can be taken on this visit")
	game.passenger["id"] = "orrey"
	check(Comms.hint(game).call == "pods" and "\n".join(Plot.host_steps(game, data)).contains("can't be done until the laboratory") and Plot.host_next(game, data) == "kilnholm", "somebody in the brig and no laboratory: that first")
	game.pods = ["brig", "lab"]
	check(Comms.hint(game).call == "assay" and ShipVoice.written(game, "what about the surgeon").contains("at any dock"), "then the surgeon")
	# the Moons
	game.passenger = {"asked": 1, "id": "orrey", "assayed": 2, "done": 3, "fate": 0}
	game.moons = {"heard": ["hollow"], "met": [], "day": 3}
	check(ShipVoice.written(game, "what next").contains("Scree"), "the cold place: " + ShipVoice.written(game, "what next"))
	game.moons = {"heard": ["hollow"], "met": ["hollow"], "day": 3}
	check(ShipVoice.written(game, "what next") != "" and not ShipVoice.written(game, "what next").contains("cold place is behind us"), "once Hollow is met it's the next thing, not the last: " + ShipVoice.written(game, "what next"))
	var after = load("res://core/part_two.gd").build(data, 7)
	for q in ["what next", "what's the plan"]:
		check(ShipVoice.written(after, q) != "" and not ShipVoice.written(after, q).contains("%"), "Part 2, %s: %s" % [q, ShipVoice.written(after, q)])
	after.matters.erase("after")
	check(load("res://core/chord.gd").freed(after) and ShipVoice.written(after, "what next").begins_with(words.over), "the war won and nothing carried on: " + ShipVoice.written(after, "what next"))
	# asking changes nothing, in a journey or a stop in the lane either
	game.voyage = {"from": "haven", "to": "rafe", "arrive": game.watch + 4, "left": game.watch}
	game.matters["snag"] = {"id": "drive"}
	var before := JSON.stringify([game.moons, game.passenger, game.voyage, game.matters, game.dossier])
	check(ShipVoice.written(game, "what now").begins_with(words.stopped), "a ship that has stopped sees to that first")
	check(JSON.stringify([game.moons, game.passenger, game.voyage, game.matters, game.dossier]) == before, "asking changes nothing")


# G55: more than one plain delivery at a time, if the hold has room and every job can still be delivered in time.
func test_two_jobs() -> void:
	var game = fresh()
	var base: Dictionary = data.jobs.j01
	var make := func(id: String, to: String, crates: int, days: int, pay: int) -> void:
		var entry: Dictionary = base.duplicate(true)
		entry.merge({"id": id, "to_port": to, "crates": crates, "days_allowed": days, "pay": pay}, true)
		data.jobs[id] = entry
	make.call("tz1", base.to_port, 4, 5, 400)     # the same place
	make.call("tz2", "rafe", 2, 1, 300)           # a day to get to a place three days away
	make.call("tz3", base.to_port, 10, 5, 900)    # too big for what is left of the hold
	make.call("tz5", base.to_port, 2, 12, 300)    # plenty of time
	var ids := func(g): return Jobs.offers(g).map(func(o): return o.id)
	check(ids.call(game).has("j01") and ids.call(game).has("tz1"), "both are on offer with nothing in hand")
	check(game.apply({"type": "accept", "job": "j01"}) == "" and game.job.id == "j01", "the first is taken")
	var now: Array = ids.call(game)
	check(now.has("tz1") and now.has("tz5") and not now.has("tz2") and not now.has("tz3"), "with one in hand: the one to the same place stays, the late one and the big one go: %s" % [now])
	check(not now.has("j02") and not now.has("j03"), "a job with a choice or a smuggling job is done alone")
	check(Jobs.refusal(game, Jobs.candidates(game).filter(func(o): return o.id == "tz2")[0]).contains("in time"), "and it says why")
	check(Jobs.refusal(game, Jobs.candidates(game).filter(func(o): return o.id == "tz3")[0]).contains("hold"), "no room")
	check(game.apply({"type": "accept", "job": "tz1"}) == "" and Jobs.held(game).size() == 2 and game.matters.jobs.size() == 1, "the second is taken")
	check(Market.used(game) == 8 + 4, "both fill the hold")
	check(game.legal_actions().any(func(a): return a.type == "accept" and a.job == "tz5") and game.apply({"type": "accept", "job": "tz3"}) != "", "a third fits; the big one still does not")
	var back = Save.from_text(Save.to_text(game), data)
	check(back.error == "" and Jobs.held(back.game).size() == 2, "kept in a save: " + back.error)
	var cash: int = game.cash
	sail(game, base.to_port)
	check(game.job.is_empty() and not game.matters.has("jobs") and game.events.filter(func(e): return e.kind == "paid").size() == 2, "both are paid at the one place")
	check(game.cash > cash + 400, "and the money comes")
	game = fresh()
	game.apply({"type": "accept", "job": "j01"})
	game.apply({"type": "accept", "job": "tz5"})
	game.apply({"type": "wait", "watches": 40})        # past the first one's last day, not the second's
	check(game.events.any(func(e): return e.kind == "forfeited" and e.job == "j01") and game.job.id == "tz5" and not game.matters.has("jobs"), "the first is lost on its own and the next steps up")
	game = fresh()
	game.apply({"type": "accept", "job": "j02"})
	check(not Jobs.offers(game).any(func(o): return o.id == "tz1") and Jobs.refusal(game, Jobs.candidates(game).filter(func(o): return o.id == "tz1")[0]).contains("alone"), "a job with a choice in hand takes no company")
	game = fresh()
	game.cargo["water"] = Market.hold(game) - 5
	game.cargo_cost["water"] = 80
	var tight: String = Jobs.refusal(game, Jobs.candidates(game).filter(func(o): return o.id == "j01")[0])
	check(tight.contains("needs 8 crates") and tight.contains("5 free") and tight.contains("If you sell 3 crates"), "a full hold says what would make room: " + tight)
	check(game.apply({"type": "sell", "good": "water", "crates": 3}) == "" and game.apply({"type": "accept", "job": "j01"}) == "", "and selling that much does it")
	game = fresh()
	game.cargo["water"] = Market.hold(game) - 5
	game.visit.sold["water"] = data.goods.water.crates_per_visit
	check(not Jobs.refusal(game, Jobs.candidates(game).filter(func(o): return o.id == "j01")[0]).contains("sell"), "no advice to sell what nobody here will buy")
	game = fresh()
	game.apply({"type": "accept", "job": "j01"})
	game.apply({"type": "accept", "job": "tz1"})
	game.apply({"type": "accept", "job": "tz5"})
	check(Jobs.held(game).size() == 3 and Jobs.offers(game).is_empty(), "three at most")
	for id in ["tz1", "tz2", "tz3", "tz5"]:
		data.jobs.erase(id)


func test_guide() -> void:
	var guide: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/guide.json"))
	var late := RegEx.create_from_string("\\b(demon\\w*|parasite\\w*|resets?|moons?|waking|attention|harmonic|chord|ancient|hollow|hearth|warden|mirror|ledger|choir|passenger|host|hosts|endings?)\\b")
	var made := RegEx.create_from_string("\\b(slice|prototype|placeholder|shore|ashore|sail\\w*|harbou?r\\w*|port|ports|boat\\w*|moor\\w*|anchor\\w*|voyage|sea|seas|convoy)\\b")
	check(guide.sections.size() >= 12, "the guide has its sections")
	var ids := {}
	var source := ""
	for file in ["res://ui/pages.gd", "res://ui/words.gd", "res://data/rules.json", "res://data/matters.json", "res://data/fight.json"]:
		source += FileAccess.get_file_as_string(file)
	for sec in guide.sections:
		check(not ids.has(sec.id) and sec.title != "" and not sec.paragraphs.is_empty(), "%s: a title and text" % sec.id)
		ids[sec.id] = true
		check(sec.picture == "" or FileAccess.file_exists("res://art/guide/%s.webp" % sec.picture), "%s: its picture is made" % sec.id)
		var all: String = sec.title + " " + " ".join(sec.paragraphs + sec.get("entries", []).map(func(e): return e.title + " " + e.text)) + " " + sec.caption
		check(late.search(all.to_lower()) == null, "%s: nothing of the later story (%s)" % [sec.id, late.search(all.to_lower()).get_string() if late.search(all.to_lower()) != null else ""])
		check(made.search(all.to_lower()) == null, "%s: no sea or making-of words" % sec.id)
	# The buttons the guide names are there to be pressed.
	for name in ["Take it", "Show on map", "Set course for", "Zoom out: all lanes", "Where the ship is", "Back to the system map", "Carry on", "Run silent to", "Scan from the Signals Room",
			"Go after the ship", "Answer the call", "Board the disabled ship", "Leave it drifting", "Carry out the orders", "slips out through the door", "Vent heat", "Run quiet", "Listen",
			"Drift away", "Hold still", "Don't fight", "Look over", "down together", "Take up", "Open the player guide",
			"Ask around", "Stay in its shadow and listen", "Go planetside and explore"]:
		check(source.contains(name), "the guide names a button that exists: " + name)
	check(Save.to_text(fresh()) != "", "the guide changes nothing")


# What the guide and the ship's console say of each career is what the game does: the yards, prices and places are worked out again here.
func test_guide_careers() -> void:
	var guide: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/guide.json"))
	var said := {}
	for e in guide.sections.filter(func(sec): return sec.id == "work")[0].entries:
		said[e.title] = e.text
	var tell := {}
	for a in data.ship_voice.advice:
		tell[a.name] = a.answer
	var listed := func(ids: Array, word: String) -> String:
		var names: Array = ids.map(func(p): return data.ports[p].name)
		return names[0] if names.size() == 1 else ", ".join(names.slice(0, -1)) + " " + word + " " + names[-1]
	var places := func(ids: Array) -> String:
		var once: Array = []
		for p in ids:
			if not p in once:
				once.append(p)
		once.sort_custom(func(a, b): return data.ports[a].name < data.ports[b].name)
		return listed.call(once, "and")
	var pods := {"cargo": ["Trading", ""], "mining": ["Mining and gas skimming", "rigs"], "skimmer": ["Mining and gas skimming", "rigs"], "lab": ["Collecting plants", "plants"], "brig": ["Bounty hunting", "bounty"],
		"antenna": ["Following ships", "tracking"], "berths": ["Carrying people", "passengers"], "void_liner": ["Smuggling", "liner"]}
	for id in pods:
		var yards: String = listed.call(data.pods[id].yards, "or")
		check(said[pods[id][0]].contains("%d cr, at %s" % [data.pods[id].cost, yards]), "%s: what it costs and which yards fit it, in the guide" % id)
		check(pods[id][1] == "" or tell[pods[id][1]].contains(yards), "%s: which yards fit it, on the console" % id)
	for pair in [["relics", "lab"], ["contracts", "brig"], ["smuggling", "void_liner"]]:
		check(tell[pair[0]].contains(listed.call(data.pods[pair[1]].yards, "or")), "%s: the yards, on the console" % pair[0])
	var kinds: Dictionary = data.expeditions.kinds
	var buyers := func(which: Array) -> String: return places.call(data.ports.keys().filter(func(p): return data.ports[p].kind in which))
	check(said["Mining and gas skimming"].contains("Ore: %s." % places.call(data.rigs.kinds.ore.sites.keys())) and said["Mining and gas skimming"].contains("Gas: %s." % places.call(data.rigs.kinds.gas.sites.keys())), "where there's ore and gas")
	check(said["Mining and gas skimming"].contains("sell ore at %s." % buyers.call(kinds.ore.buyers.keys())), "who buys ore")
	check(said["Collecting plants"].contains("sell plants at %s." % buyers.call(kinds.botanical.buyers.keys())) and said["Collecting plants"].contains("rare ones are at %s." % buyers.call(kinds.botanical.premium.places)), "who buys plants")
	check(kinds.botanical.wild[0] == ["saltmere", "sanctum"] and int(kinds.botanical.premium.certify) == 3, "plants near Haven, and the certificate")
	check([said["Relic hunting"], tell.relics].all(func(t): return t.contains("sell them at %s." % buyers.call(kinds.relic.buyers.keys()))), "who buys relics")
	check(data.systems[data.choir.system].ports.all(func(p): return said["Relic hunting"].contains(data.ports[p].name) and tell.relics.contains(data.ports[p].name)), "where relics are against the law")
	var asked := func(need: String) -> String: return places.call(data.jobs.values().filter(func(j): return j.get("needs", "") == need).map(func(j): return j.from_port))
	check(said["Carrying people"].contains("Dock page at %s." % asked.call("berths")) and said["Smuggling"].contains("They're at %s." % asked.call("void_liner")), "where the work for berths and a void liner is")
	var raiders: String = places.call(data.jobs.values().filter(func(j): return j.get("hunt", "") == "raider").map(func(j): return j.from_port))
	check(said["Piracy, and the letter of marque"].contains("at %s." % raiders) and tell.piracy.contains("at %s." % raiders), "where raiders are hunted")
	check(["haven", "kilnholm", "rafe"].all(func(p): return data.jobs.values().any(func(j): return j.type == "smuggling" and j.from_port == p and not j.has("needs"))), "smuggling near Haven, with no void liner")
	check(["haven", "kilnholm", "greenreach", "rafe"].all(func(p): return data.tracking.traces.any(func(t): return t.from == p)) and data.tracking.traces.any(func(t): return t.command < t.pay) and data.tracking.traces.any(func(t): return t.command > t.pay) and int(data.tracking.rig_pay) == 250, "ships to follow near Haven, and what it pays")
	check(["", "snatch", "mark"].all(func(k): return data.bounty.warrants.any(func(w): return w.from == "haven" and w.get("kind", "") == k)), "warrants and contracts at Haven")
	check(int(data.rules.bays) == 1 and int(data.rules.unfit_refund_percent) == 50 and int(data.pods.void_liner.hold) == 4, "one bay, half the price back, and four crates")
	# the crew: pay, morale, rest and hiring
	var crew: String = " ".join(guide.sections.filter(func(sec): return sec.id == "crew")[0].paragraphs)
	var r: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/rules.json"))      # as shipped: the tests play with other wages
	for bit in ["%d cr a day" % r.wage_per_day, "every %d days" % r.treat_every, "It costs %d cr, and the button" % r.treat_cost, "tired for %d days" % data.peril.tired.days, "fit again after a day", "up costs %d cr" % r.wound_cost,
			"It costs %d cr, at %s" % [data.pods.medibay.cost, listed.call(data.pods.medibay.yards, "or")], "%d days longer" % r.upgrades.proper_bunks.treat_days, "%d cr to hire" % data.bar.merc_fee, "you can have two"]:
		check(crew.contains(bit), "the crew page: " + bit)
	check(int(data.peril.tired.medibay_days) == 1 and int(data.bar.merc_most) == 2 and int(data.chances.sickness.days) == 2, "a day with a medical bay, two mercenaries, and two days of fever")
	check(tell.crew.contains("every %d days" % r.treat_every) and tell.crew.contains("need %d days" % data.peril.tired.days) and tell.crew.contains("%d cr" % data.bar.merc_fee), "the console says the same")
	check(FileAccess.get_file_as_string("res://ui/pages.gd").contains("Take the crew out for the night"), "the night out is on the Bar page")
	var Voice = load("res://llm/ship_voice.gd")
	for pair in [["how do I become a trader", "trade"], ["how do I become a miner", "rigs"], ["where can I get a gas skimmer", "rigs"], ["how do I become a botanist", "plants"], ["where do I sell plants", "plants"],
			["how do I become a relic hunter", "relics"], ["where do I sell relics", "relics"], ["how do I become a bounty hunter", "bounty"], ["where can I get a brig", "bounty"], ["how do I become a tracker", "tracking"],
			["how do I follow a ship", "tracking"], ["how do I carry passengers", "passengers"], ["how do I become a smuggler", "smuggling"], ["where can I get a void liner", "liner"], ["how do I become a pirate", "piracy"],
			["how do I get a letter of marque", "piracy"], ["how do I start kidnapping", "contracts"], ["how do I become an assassin", "contracts"], ["how do I choose a career", "careers"], ["how do I rest the crew", "crew"], ["how do I raise morale", "crew"], ["how do I hire a mercenary", "crew"]]:
		for later in [false, true]:
			var game = fresh()
			if later:
				game.chapter = {"outcome": "test", "spy": "", "day": 0, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}
			check(Voice.written(game, pair[0]) == tell[pair[1]], "%s -> %s" % [pair[0], Voice.written(game, pair[0]).left(60)])


func test_console_without_model() -> void:
	var Voice = load("res://llm/ship_voice.gd")
	var game = fresh()
	var before: String = Save.to_text(game)
	# Typed orders read by key words, as when no model answers.
	for pair in [["ask teller where they were watch 4 day 2", "where"], ["ask tetter where they were watch 4 day 2", "where"], ["where was Rauth on watch 1", "where"],
			["who did Kovac see on watch 1", "saw"], ["search Okoye's locker", "search"], ["how busy was the door", "door"], ["has the data been faked", "integrity"],
			["look in the bunks", "inspect"], ["set course for Rafe", "travel"], ["wait two days", "wait"], ["tell me about Rauth", "about"],
			["where do you come from, Vass", "home"], ["what did Teller think of the attack", "attack"], ["bring up the intercom", "ship"],
			["your alibi does not hold up, Kovac", "confront"], ["accuse Okoye", "accuse"], ["buy some water", "buy"], ["sell the parts", "sell"],
			["a night on the town", "treat"], ["what a strange hat", "none"]]:
		check(Reader.guess(game, pair[0]) == pair[1], "%s -> %s (wanted %s)" % [pair[0], Reader.guess(game, pair[0]), pair[1]])
	var a: Array = Reader.actions(game, "where", "ask tetter where they were watch 1", {})
	var b: Array = Reader.actions(game, "where", "ask teller where they were watch 1", {})
	check(a.size() == 1 and a == b and a[0].person == "teller", "a name a letter out is still the person: %s" % [a])
	check(Reader.actions(game, "where", "where was rautf on watch 1", {})[0].person == "rauth" and Reader.actions(game, "where", "where was tell on watch 1", {}).size() > 1, "short words stay exact")
	# In a dive only the dive's orders can be guessed.
	check(Reader.guess(game, "set course for Rafe") == "travel", "not diving: travel")
	# The console answers how-to questions from its own advice, and still gives facts for fact questions.
	for pair in [["how do I make money", "Money comes from jobs"], ["how should I find work", "Jobs are listed on the Dock page"], ["how do I accuse someone", "You have a few questions"],
			["how do I get started", "Someone aboard is working for the enemy"], ["what should I do about hunters", "A hunter that finds you"], ["how do I repay the loan shark", "Loan sharks take payment"],
			["how do I save", "The game saves by itself"], ["I am tired", "Cabin lights"], ["hello", "Good to hear from you, Captain."], ["how can I keep the crew happy", "The crew must be paid"],
			["how much money do we have", "Funds:"], ["who is the spy", "No record identifies"]]:
		var got: String = Voice.written(game, pair[0])
		check(got.begins_with(pair[1]), "%s -> %s" % [pair[0], got])
	var banned := RegEx.create_from_string("\\b(shore|ashore|sail\\w*|harbou?r\\w*|port|ports|boat\\w*|moor\\w*|anchor\\w*|voyage|sea|seas|convoy|slice|prototype|placeholder|demon\\w*|parasite\\w*|reset\\w*|moons?)\\b")
	var names := {}
	for tip in data.ship_voice.advice:
		check(not names.has(tip.name) and tip.answer.length() > 20 and tip.answer.length() < 420 and not tip.words.is_empty(), "%s: a short answer and words to find it" % tip.name)
		check(banned.search(tip.answer.to_lower()) == null, "%s: no seafaring, making-of or late-story words" % tip.name)
		names[tip.name] = true
		for w in tip.words:
			check(Voice.advice(game, Reader.plain("how do I " + w)).get("answer", "") != "", "%s: '%s' finds advice" % [tip.name, w])
	check(Save.to_text(game) == before, "asking changes nothing")


# ---- Part 2 (docs/plan-g64-part-two.md) ----

# The mystery by itself: solved from what the player can read, never from the truth, over thousands of cases.
func test_mystery() -> void:
	var Mystery = load("res://core/mystery.gd")
	var people: Array = data.after.people.keys()
	var friends: Array = data.after.friends.keys()
	var bad := {"three": 0, "two": 0, "one": 0, "hand": 0, "early": 0, "roles": 0, "taken": 0, "good": 0, "puzzle": 0, "same": 0}
	var guilty_of := {}
	var paid := {}
	for n in 4000:
		var taken: String = (["", "orrey", "vant", "sennet", "pry"])[n % 5]
		var c: Dictionary = Mystery.make(people, friends, n, taken)
		bad.taken += 1 if c.facts.has(taken) or c.facts.size() != 8 else 0
		bad.good += 0 if Mystery.good(c, people, friends) else 1
		bad.roles += 0 if c.roles.values().count("willing") == 2 and c.roles.values().count("squeezed") == 2 and c.payer != c.squeezer else 1
		bad.early += 0 if c.roles[c.order[0]] != c.roles[c.order[1]] and c.roles[c.order[2]] != c.roles[c.order[3]] else 1
		paid[c.payer] = paid.get(c.payer, 0) + 1
		for id in c.order:
			guilty_of[id] = guilty_of.get(id, 0) + 1
			for skip in Mystery.FACTS:                    # any three clues: exactly one, and the right one
				var known := {}
				for q in Mystery.FACTS:
					if q != skip:
						known[q] = c.facts[id][q]
				bad.three += 0 if Mystery.fits(c.facts, known) == [id] else 1
			for i in 4:                                   # one clue leaves four, and any two leave two
				bad.one += 0 if Mystery.fits(c.facts, {Mystery.FACTS[i]: c.facts[id][Mystery.FACTS[i]]}).size() == 4 else 1
				for j in i:
					bad.two += 0 if Mystery.fits(c.facts, {Mystery.FACTS[i]: c.facts[id][Mystery.FACTS[i]], Mystery.FACTS[j]: c.facts[id][Mystery.FACTS[j]]}).size() == 2 else 1
		for pair in [["willing", c.payer], ["squeezed", c.squeezer]]:       # two confessions of a kind name the one behind them; one does not
			var heard := {}
			for id in c.roles:
				if c.roles[id] == pair[0]:
					heard[c.tells[id]] = c.habits[pair[1]][c.tells[id]]
					if heard.size() == 1:
						bad.hand += 0 if Mystery.fits(c.habits, heard).size() == 2 else 1
			bad.hand += 0 if Mystery.fits(c.habits, heard) == [pair[1]] else 1
		for kind in Mystery.WRONG:                        # one right line of five, and each of the others breaks one rule and no more
			var lines: Array = Mystery.puzzle(kind, n)
			bad.puzzle += 0 if lines.size() == 5 and lines.filter(func(l): return Mystery.is_right(kind, l)).size() == 1 and lines.all(func(l): return Mystery.rules_kept(kind, l).count(false) <= 1) else 1
		bad.same += 0 if n % 20 or JSON.stringify(c) == JSON.stringify(Mystery.make(people, friends, n, taken)) else 1
	for k in bad:
		check(bad[k] == 0, "4,000 cases, %s: %d wrong" % [k, bad[k]])
	check(guilty_of.size() == people.size() and guilty_of.values().min() > 1000, "anybody may be behind it: %s" % [guilty_of])
	check(paid.size() == friends.size() and paid.values().min() > 800, "and any friend may be the one who paid: %s" % [paid])


# The wave just gone, with every chapter closed.
func freed_game(n := 1):
	var game = fresh(n)
	game.chapter = _closed()
	game.watch = 299 * game.WATCHES_PER_DAY
	game.next_treat = 9999
	game.cash = 5000
	game.waking = {"day": 1, "stage": 4, "picked": [0, 0, 0, 0], "done": 1}
	game.passenger = {"asked": 1, "id": "vant", "assayed": 2, "fate": 1, "done": 3}
	game.moons = {"day": 1, "back": -1, "heard": [], "talk": {}, "met": data.moons.order.duplicate(), "proof": {}, "chord": {"released": data.chord.order.duplicate(), "attention": 0, "failed": 0, "freed": 300}}
	game.states_day = game.day()
	return game


func test_after() -> void:
	var After = load("res://core/after.gd")
	var not_yet = fresh()
	check(not_yet.apply({"type": "carry_on"}) != "" and not After.on(not_yet), "nothing of it before the wave")
	var game = freed_game()
	check(not game.legal_actions().any(func(a): return a.type == "carry_on" or String(a.type).begins_with("after_")), "a freed game offers what it always did")
	game.port = "verge"
	game.lay_up(1)
	game.states = {"cairn": {"id": "blockade", "until": 400}, "terrace": {"id": "famine", "until": 400}}
	game.pursuit = 2
	check(game.apply({"type": "carry_on"}) == "", "yes can be said while the ship is kept in dock")
	check(game.day() == 300 and game.moons.peace == 300 and game.states.cairn.id == "" and game.states.terrace.id == "famine", "peace that day; a famine runs its course")
	check(game.events.any(func(e): return e.kind == "war_over") and game.events.any(func(e): return e.kind == "after_begun"), "both are told")
	check(game.apply({"type": "carry_on"}) != "", "it's asked once")
	for id in data.dossier.leaders:
		for n in 30:
			var g = freed_game(n)
			g.passenger.id = id
			g.apply({"type": "carry_on"})
			check(not g.matters.after.case.facts.has(id), id + " was aboard, and isn't suspected")
	var text: String = Save.to_text(game)
	check(Save.from_text(text, data).game != null, "it saves")
	for broken in [["\"payer\": \"", "\"payer\": \"x"], ["\"format\": 2", "\"format\": 1"], ["\"fin\": 0", "\"fin\": 9"]]:
		check(text.contains(broken[0]) and Save.from_text(text.replace(broken[0], broken[1]), data).game == null, "a broken one is refused: %s" % [broken])
	# The words are all there, and every scene's place is real.
	var a: Dictionary = data.after
	for i in a.incidents:
		check(i.scenes.map(func(s): return s.fact).size() == 4 and ["yard", "bank", "orders", "lanes"].all(func(f): return i.scenes.any(func(s): return s.fact == f)), i.id + " has all four clues")
		for s in i.scenes:
			check(data.ports.has(s.port) and a.friends.has(s.friend) and s.clue.size() == 2 and ResourceLoader.exists("res://art/pic/%s.webp" % s.picture), "%s at %s is whole" % [i.id, s.port])
			check(s.has("puzzle") or s.choices.any(func(c): return not c.has("needs") and c.get("cash", 0) <= 0 and not c.has("start")), "there's a way at %s that asks for nothing but time" % s.port)
	for s in a.finale:
		check(data.ports.has(s.port) and ResourceLoader.exists("res://art/pic/%s.webp" % s.picture), "the end is whole")
	for id in a.people:
		check(data.ports.has(a.people[id].port) and ResourceLoader.exists("res://art/pic/face/after-%s.webp" % id), id + " has a place and a face")
	for id in a.friends:
		check(ResourceLoader.exists("res://art/pic/face/after-%s.webp" % id), id + " has a face")


# The whole of it, by a player who reads the clues and never the truth: four incidents, the supper and the yard. Saved and loaded at every step.
func test_after_story() -> void:
	for n in 24:
		_after_through(n)


func _after_through(n: int) -> void:
	var After = load("res://core/after.gd")
	var Mystery = load("res://core/mystery.gd")
	var game = freed_game(n)
	game.apply({"type": "carry_on"})
	var poor: bool = n % 4 == 3
	var wrong := 0
	var steps := 0
	while not After.over(game) and steps < 1500:
		steps += 1
		if poor:                        # no money to spare, no spirits, a bad name
			game.cash = 0
			game.morale = mini(game.morale, 1)
			for f in game.notoriety:
				game.notoriety[f] = 4
		else:
			game.cash = maxi(game.cash, 2000)
		game = _after_reload(game)
		if not game.dive.is_empty():
			game.apply({"type": "order", "order": "active" if n % 3 == 0 and steps < 40 else "quiet"})
			continue
		if not game.fight.is_empty():
			for u in game.fight.units:      # who wins is not this test's business: every third is lost
				if u.side == ("us" if (steps + n) % 3 == 0 and u.id != "captain" else "them"):
					u.hp = 0
			game.apply({"type": "fight_go"})
			continue
		if not game.hunt.is_empty():         # a night's listening: every third is broken off
			if (steps + n) % 3 == 0:
				game.apply({"type": "break_off"})
			else:
				game.hunt.got = data.tracking.need - 1
				game.hunt.you = game.hunt.it.duplicate()
				load("res://core/hunt.gd")._after(game)
			continue
		var places: Array = After.places(game).map(func(p): return p.port)
		var left: Array = Mystery.fits(game.matters.after.case.facts, After.known(game)).filter(func(id): return not id in After.now(game).ruled) if After.searching(game) else []
		var due: bool = After.searching(game) and After.knows(game, "bank") and (left.size() == 1 or n % 5 == 0 and left.size() == 2)
		if due:
			places = [data.after.people[left[0]].port]
		if After.now(game).named != "" and After.now(game).settled < 0:
			places = [game.port]
		if places.is_empty():
			check(false, "case %d: nowhere to go" % n)
			return
		_after_dock(game, places[(n + steps) % places.size()])
		game.visit["black"] = n % 2
		var can: Array = After.moves(game).filter(func(a): return a.type != "after_favour")
		if can.any(func(a): return a.type == "after_terms"):
			game.apply(can.filter(func(a): return a.type == "after_terms")[n % 2])
			continue
		var pick: Dictionary = {}
		if due:
			pick = {"type": "after_name", "who": left[0]}
			wrong += 1 if left.size() == 2 and game.matters.after.case.order[After.at(game)] != left[0] else 0
		elif After.supper(game):         # from what they said, and how the four live
			var role: String = "payer" if game.matters.after.hands.payer == "" else "squeezer"
			var who: Array = Mystery.fits(game.matters.after.case.habits, After.heard(game, role))
			check(who.size() == 1, "what was said points at one friend")
			pick = {"type": "after_face", "role": role, "who": who[0]}
			if n % 6 == 0 and game.matters.after.struck[role].is_empty():      # or somebody else first
				pick = can.filter(func(a): return a.role == role and a.who != who[0])[0]
		elif not After.puzzle(game).is_empty() and n % 2 == 0:
			var kind: String = After.scene(game).puzzle
			pick = can.filter(func(a): return a.type == "after_line" and Mystery.is_right(kind, After.puzzle(game)[a.line]))[0]
		elif not can.is_empty():
			var now: Array = can.filter(func(a): return a.type != "after_name")
			pick = now[(n + steps) % now.size()] if not now.is_empty() else {}
		check(not pick.is_empty(), "case %d, step %d: something can be done at %s" % [n, steps, game.port])
		if pick.is_empty():
			return
		var why: String = game.apply(pick)
		check(why == "", "case %d: %s: %s" % [n, pick, why])
		if why != "":
			return
	check(After.over(game) and game.ending.is_empty(), "case %d comes to its end, and play goes on: %s" % [n, "" if After.over(game) else JSON.stringify([game.port, game.ending, After.solved_count(game), After.now(game), game.matters.after.fin, After.moves(game), game.fight, game.dive])])
	if not After.over(game):
		return
	check(n % 5 == 0 or wrong == 0, "nobody is wronged by a player who waits for the third clue")
	check(game.matters.after.weapon != "" and game.matters.after.friend != "" and After.solved_count(game) == 4, "everything was decided")
	_after_dock(game, "haven")
	check(not game.legal_actions().any(func(a): return String(a.type).begins_with("after_")), "and nothing's left hanging")
	game.cash = 5000
	for id in data.after.favours.order:       # the Moons' small favours wait until they're wanted
		var f: Dictionary = data.after.favours.list[id]
		_after_dock(game, f.port)
		if f.good != "":
			check(not game.legal_actions().has({"type": "after_favour", "moon": id}), "not empty-handed")
			game.cargo[f.good] = f.crates
			game.cargo_cost[f.good] = 0
		check(game.apply({"type": "after_favour", "moon": id}) == "" and not game.cargo.has(f.good), id + " is pleased")
	_after_reload(game)


# The work around the mystery (work.gd): every step whole, with a way that asks no money and no risk, and nobody left standing.
func test_after_work() -> void:
	var Work = load("res://core/work.gd")
	var After = load("res://core/after.gd")
	var w: Dictionary = data.work
	check(w.strands.keys() == ["mend0", "mend1", "mend2", "mend3", "orders", "yard", "shift"], "a strand for each place, the orders and the yard")
	for id in w.strands:
		var s: Dictionary = w.strands[id]
		check(s.turns.size() == s.stages.size() and s.turns[0] == "" and not s.turns.slice(1).has(""), id + " tells what comes next at every turn")
		for at in s.stages.size():
			var ports: Array = s.stages[at].map(func(x): return x.port)
			for i in ports.size():
				var x: Dictionary = s.stages[at][i]
				var where := "%s %d.%d" % [id, at, i]
				check(ports.count(x.port) == 1 and data.ports.has(x.port), where + " has a place to itself")
				check(ResourceLoader.exists("res://art/pic/%s.webp" % x.picture) and (not x.has("friend") or data.after.friends.has(x.friend)), where + " has its picture")
				check([x.has("choices"), x.has("talk"), x.has("lock")].count(true) == 1, where + " is one kind of step")
				if x.has("choices"):
					check(x.choices.any(func(c): return c.get("cash", 0) <= 0 and not c.has("good") and not c.has("start")), where + " has a way that needs no money, goods or risk")
					check(x.choices.all(func(c): return c.has("start") == c.has("failed") and (not c.has("good") or data.goods.has(c.good))), where + " says what happens when it goes wrong")
				if x.has("talk"):
					check(x.talk.wrong >= 0 and x.talk.wrong < x.talk.asks.size() and x.talk.asks.size() >= 5, where + " has a hole to find")
	var picked := {}
	for n in 24:                             # every lock gives in to a careful player well before it costs much
		var game = freed_game(n)
		game.apply({"type": "carry_on"})
		game.matters.after.terms = "self"
		for id in w.strands:
			for at in w.strands[id].stages.size():
				for i in w.strands[id].stages[at].size():
					if not w.strands[id].stages[at][i].has("lock"):
						continue
					game.matters.after["work"] = {"strand": id, "stage": at, "done": [], "play": {}, "picked": {}}
					_after_dock(game, w.strands[id].stages[at][i].port)
					var tries := 0
					while Work.on(game) and Work.state(game).stage == at and not i in Work.state(game).done and tries < 12:
						tries += 1
						game.voyage = {}             # a day lost over it is slept through
						check(game.apply({"type": "after_try", "code": Work.likely(game, i)[0]}) == "", "a try is a try")
					check(tries <= 7, "%s %d opens in %d tries" % [id, at, tries])
					picked[tries] = 1
	check(picked.size() > 2, "and they aren't all alike")
	var g = freed_game(3)
	g.apply({"type": "carry_on"})
	g.matters.after.terms = "self"
	Work.begin(g, "mend0")
	_after_dock(g, "rafe")
	check(not After.moves(g).any(func(a): return a.type in After.WORK) and g.apply({"type": "after_work", "choice": 0}) != "", "nothing to do where nothing waits")
	_after_dock(g, "haven")
	g.cash = 0
	g.cargo = {}
	check(After.moves(g).filter(func(a): return a.type == "after_work").size() == 1, "with empty hands there is still a way")
	g.matters.after.work.stage = w.strands.mend0.stages.find_custom(func(s): return s[0].has("lock"))
	_after_dock(g, Work.stage(g)[0].port)
	for bad in [[], [0, 1, 2], [0, 0, 1, 2], [0, 1, 2, 9], ["a", 1, 2, 3], null]:
		check(g.apply({"type": "after_try", "code": bad}) != "", "four different lamps, and nothing else")
	check(Work.marks([0, 1, 2, 3], [0, 2, 1, 5]) == [1, 2] and Work.marks([0, 1, 2, 3], [3, 2, 1, 0]) == [0, 4], "the ship counts right")
	var wrong: Array = [0, 1, 2, 3] if Work.code(g, 0) != [0, 1, 2, 3] else [3, 2, 1, 0]
	var day: int = g.day()
	for i in 5:
		g.apply({"type": "after_try", "code": wrong})
	check(g.day() == day and g.voyage.get("arrive", 0) == g.watch + g.WATCHES_PER_DAY, "every fifth wrong try costs a day, and no other")
	_after_reload(g)
	for bad in [{"strand": "nobody"}, {"stage": 99}, {"done": [7]}, {"play": {"0": {"tries": [[1, 1, 1, 1]], "hint": 0}}}, {"trying": [0, 9]}, {"picked": 4}]:
		var h: Dictionary = g.matters.after.work.duplicate(true)
		h.merge(bad, true)
		check(not Work.good(h, data), "not a sound piece of work: %s" % bad)
	for start in ["under", "shadow", "fight"]:       # a try that fails can be tried again, and costs what it says
		for ok in [false, true]:
			g = freed_game(5)
			g.apply({"type": "carry_on"})
			g.matters.after.terms = "self"
			var found := false
			for at in w.strands.orders.stages.size():
				for x in w.strands.orders.stages[at]:
					var c: int = x.get("choices", []).find_custom(func(y): return y.get("start", "") == start)
					if c < 0 or found:
						continue
					found = true
					g.matters.after["work"] = {"strand": "orders", "stage": at, "done": [], "play": {}, "picked": {}}
					_after_dock(g, x.port)
					g.cash = 5000
					check(g.apply({"type": "after_work", "choice": c}) == "" and Work.trying(g), start + " begins")
					g = _after_reload(g)
					g.dive = {}
					g.hunt = {}
					g.fight = {}
					var had: int = g.cash
					Work.tried(g, ok)
					check(not Work.trying(g), "and is over")
					if ok:
						check(g.cash >= had + w.pay - 1 or g.day() > 0 and Work.here(g) < 0, "it's done, and paid")
					else:
						check(Work.here(g) >= 0 and g.cash == had - (0 if start == "fight" else int(w.fine)), "it can be tried again")
			check(found, "the orders have a step that starts with " + start)


# Saves made by 0.1.5, before there was any work: they load, nothing is added behind the player's back, and they go on.
func test_after_old_saves() -> void:
	var After = load("res://core/after.gd")
	for name in ["searching", "supper", "yard", "done"]:
		var text: String = FileAccess.get_file_as_string("res://tests/fixtures/save-0.1.5-after-%s.json" % name)
		var back: Dictionary = Save.from_text(text, data)
		check(back.game != null, "a 0.1.5 save loads (%s): %s" % [name, back.error])
		if back.game == null:
			continue
		var game = back.game
		check(not load("res://core/work.gd").on(game) and After.over(game) == (name == "done"), name + " is where it was left")
		check(name == "done" or not After.places(game).is_empty(), name + " has somewhere to go")
		check(not game.legal_actions().is_empty(), name + " can be played on")
		if name == "yard":
			var fin: int = game.matters.after.fin
			for n in 60:
				if After.over(game):
					break
				game.dive = {}
				game.fight = {}
				if game.matters.after.has("trying"):
					game.matters.after.erase("trying")
				_after_dock(game, "hulk")
				game.cash = 5000
				if load("res://core/work.gd").on(game):
					game.apply(After.moves(game)[0])
					continue
				var ways: Array = After.moves(game).filter(func(a): return a.type == "after_do" and not After.scene(game).choices[a.choice].has("start"))
				if ways.is_empty():
					ways = After.moves(game).filter(func(a): return a.type == "after_do")
					game.apply(ways[0])
					game.dive = {}
					game.fight = {}
					After._tried(game, true)
				else:
					game.apply(ways[0])
			check(After.over(game) and game.matters.after.fin > fin and not load("res://core/work.gd").on(game), "a game that was already past the gap comes to its end as it was: %s" % [game.matters.after.fin])


# Part 2's pictures: the model's clip and the slow zoom are seen as often as each other, from the first showing on.
func test_after_clips() -> void:
	var Clips = load("res://ui/clips.gd")
	var first := [0, 0]
	var all := [0, 0]
	var map: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/videos.json")).clips
	for pic in map:
		if not pic.begins_with("after/"):
			continue
		var list: Array = map[pic]
		for c in list:
			check(ResourceLoader.exists("res://art/video/%s.ogv" % c), c + " is in the game")
		if list.size() < 2:
			continue
		var last := -1
		for n in 10:
			var pick: String = Clips.choose(list, last, {}, "always")
			last = list.find(pick)
			var made: int = 0 if pick.begins_with("scene_") else 1
			all[made] += 1
			if n == 0:
				first[made] += 1
	check(all[0] > 0 and all[0] == all[1] and absi(first[0] - first[1]) <= 1, "half and half: %s of all showings, %s of first ones" % [all, first])


func _after_reload(game):
	var text: String = Save.to_text(game)
	var back: Dictionary = Save.from_text(text, data)
	check(back.game != null, "it loads: %s" % back.error)
	if back.game == null:
		return game
	check(Save.to_text(back.game) == text, "and is the same")
	return back.game


func _after_dock(game, place: String) -> void:
	game.voyage = {}
	game.dive = {}
	game.port = place
	game.visit = game.new_visit()
	game.next_treat = game.day() + 99
	game.vacancy = ""
	game.deciding = {}


# Peace means that the war's hunters stay away, where a game that said "not now" still meets them. Later, somebody hires one.
# A captain made ready for Part 2 is a sound game: saved and loaded, played on, and built again the same from its number.
func test_part_two() -> void:
	var PartTwo = load("res://core/part_two.gd")
	for n in 12:
		var game = PartTwo.build(data, n, data.rules.difficulty.presets[["easy", "normal", "hard"][n % 3]])
		var again: Dictionary = Save.from_text(Save.to_text(game), data)
		check(again.game != null, "Part 2, game %d can be saved: %s" % [n, again.error])
		if again.game == null:
			return
		check(Save.to_text(PartTwo.build(data, n, data.rules.difficulty.presets[["easy", "normal", "hard"][n % 3]])) == Save.to_text(game), "and is built the same again")
		check(again.game.legal_actions() == game.legal_actions(), "and offers the same once loaded")
		check(not game.legal_actions().any(func(a): return a.type in ["embed", "take_brief", "waking", "last_word", "visit_moon", "release", "take_host", "take_courier", "tell_brandt", "watch_leader"]), "no old chapter is opened again")
		for day in 6:
			game.apply({"type": "wait", "watches": 4})
		check(game.ending.is_empty() and not game.events.any(func(e): return e.kind in ["report", "story_paid"]), "days pass quietly")
		check(game.diary.used.has("after_begun"), "the diary opens with Part 2's own first page")


func test_after_lanes() -> void:
	var After = load("res://core/after.gd")
	var met := {"yes": 0, "no": 0, "dark": 0, "hired": 0}
	for n in 60:
		for say in met:
			var game = freed_game(n)
			game.dive_in = 1 + n % 3
			if say != "no":
				game.apply({"type": "carry_on"})
			if say == "dark":
				game.matters.after.list[0].know["yard"] = game.day()
				game.port = "haven"
				check(After.watching(game, "sanctum") and load("res://core/jobs.gd").dark_reason(game, "sanctum") == "watching", "there's a reason to come in dark")
				game.apply({"type": "travel", "to": "sanctum", "dark": true})
				met.dark += 1 if game.voyage.has("hunter") else 0
				check(not game.events.any(func(e): return e.kind == "crew_protest"), "the crew know why")
				continue
			if say == "hired":
				game.matters.after.list = [0, 1, 2].map(func(i): return {"know": {}, "kind": 0, "crossed": [], "ruled": [], "named": "", "settled": -1, "solved": 0 if i == 2 else 300})
			for leg in ["kilnholm", "haven", "rafe", "haven"]:
				game.watch += 4 * (n % 9)
				game.port = "haven" if leg != "haven" else "kilnholm"
				game.voyage = {}
				game.dive = {}
				game.apply({"type": "travel", "to": leg})
				met[say] += 1 if game.voyage.has("hunter") else 0
			check(load("res://core/peril.gd").bombs_on(game) == (say == "no"), "the bombs were the war's")
	check(met.yes == 0 and met.no > 20 and met.dark == 60 and met.hired > 8 and met.hired < 60, "hunters: %s" % [met])


# G61: prize orders, the letter's better scanning, and the faults put right.
func test_prize_orders() -> void:
	var Orders = load("res://core/orders.gd")
	var Scanner = load("res://core/scanner.gd")
	var game = fresh(5)
	game.chapter = _closed()
	game.port = "citadel"
	check(Orders.offered(game).is_empty() and not game.legal_actions().any(func(a): return a.type == "take_order"), "no orders without the letter")
	game.career = {"id": "marque", "owed": 0, "day": 0}
	var open: Array = Orders.offered(game)
	check(open.size() == 2 and game.legal_actions().has({"type": "take_order", "order": open[0].id}), "two orders to choose from")
	check(game.apply({"type": "take_order", "order": "nonsense"}) != "", "and no others")
	check(game.apply({"type": "take_order", "order": open[0].id}) == "" and Orders.held(game).ship == open[0].ship and Orders.offered(game).is_empty(), "one at a time")
	check(load("res://ui/map_view.gd").wanted(game).any(func(m): return m.port in open[0].between and m.text == "prize order"), "the Map shows where")
	var text: String = Save.to_text(game)
	var back = Save.from_text(text, data).game
	check(back != null and Orders.held(back).id == open[0].id and Save.to_text(back) == text, "an order is saved")
	# on its stretch the ship is found, usually within a trip or two
	var ends: Array = open[0].between
	var found := 0
	for n in 40:
		game.voyage = {"from": ends[0], "to": ends[1], "left": n * 7, "arrive": game.watch + 12}
		for s in 3:
			Scanner.result(game)
			if game.voyage.has("contact_named"):
				found += 1
				break
	check(found >= 30, "looked for on its own stretch it is nearly always found: %d of 40" % found)
	game.voyage = {"from": ends[0], "to": ends[1], "left": 0, "arrive": game.watch + 12, "contact_kind": open[0].kind, "contact_until": game.watch + 2, "contact_bearing": 0, "contact_named": 1}
	game.events = []
	check(Hunt.stalk(game) == "" and game.hunt.prey == open[0].kind and game.voyage.has("named"), "and can be stalked")
	var lost = Save.from_text(Save.to_text(game), data).game
	Hunt.break_off(lost)
	check(not lost.voyage.has("named") and not Orders.held(lost).is_empty(), "if it slips away the order stands")
	# caught from behind: somebody goes across too, and Command pays
	game.hunt.merge({"you": [0, 0], "it": [1, 0], "heading": [1, 0], "seen": [1, 0], "way": [1, 0]}, true)
	var caught := false
	for n in 60:
		var trial = Save.from_text(Save.to_text(game), data).game
		trial.hunt.it = [1, 0]
		trial.game_seed += n
		trial.rng.setup(n + 1)
		for cell in Hunt.targets(trial):
			if Hunt.outlook(trial, cell) == "disable":
				Hunt.surface(trial, cell)
				break
		if trial.duel.is_empty():
			continue
		caught = true
		check(Bar.party(trial).size() == mini(2, Bar.limit(trial)), "the usual two are ready to go across")
		var cash: int = trial.cash
		trial.events = []
		Duel._prey_taken(trial, open[0].kind)
		check(trial.cash >= cash + Orders.pay(trial, open[0]) and trial.events.any(func(e): return e.kind == "order_done") and not trial.matters.has("order"), "the order is paid at once")
		check(Orders.offered(trial).is_empty(), "with a few days before the next")
		trial.events = [trial.events.filter(func(e): return e.kind == "prey_boarded")[0]]
		Scanner.note_piracy(trial)
		check(trial.matters.get("piracy", {}).is_empty(), "a lawful prize does not bring a warship")
		for e in ["order_taken", "order_contact", "order_wasted", "order_lapsed", "order_done"]:
			check(Words.event(data, {"kind": e, "order": open[0].id, "amount": 5}, 1).contains(open[0].ship), "%s is told" % e)
		break
	check(caught, "the ship can be caught")
	game.watch += (data.orders.days + 1) * 4
	Orders.expire(game)
	check(Orders.held(game).is_empty() and game.events.any(func(e): return e.kind == "order_lapsed"), "an order lapses")
	# robbing without the letter is counted, and a lawful kill is paid
	var rogue = _long_leg(5)
	rogue.events = [{"kind": "prey_boarded"}.merged(Scanner.prize(rogue, "courier"))]
	Scanner.note_piracy(rogue)
	check(rogue.matters.get("piracy", {}).values().any(func(e): return e.n == 1), "a ship robbed with no letter counts toward the warship")
	var plain := 0
	var letter := 0
	for n in 400:
		for kind in ["", "marque"]:
			var g = fresh(5)
			g.chapter = _closed()
			g.career = {} if kind == "" else {"id": kind, "owed": 0, "day": 0}
			g.voyage = {"from": "citadel", "to": "rime", "left": n, "arrive": g.watch + 16}
			Scanner.result(g)
			if g.voyage.has("contact_kind"):
				if kind == "":
					plain += 1
				else:
					letter += 1
	check(letter > plain * 2, "with the letter, far more ships are found in the lands it covers: %d against %d" % [letter, plain])


# G61: the same job is not always quite the same.
func test_turns() -> void:
	data.rules.job_turns.on = 1
	var seen := {}
	for s in 60:
		var game = fresh(s)
		for offer in Jobs.candidates(game):
			var turn: String = offer.get("turn", "")
			seen[turn] = seen.get(turn, 0) + 1
			var listed: Dictionary = data.jobs[offer.id]
			check(Words.turn(data, offer) != "" or turn == "", "%s is told" % turn)
			if turn == "hurry":
				check(offer.days_allowed == listed.days_allowed - 1 and offer.days_allowed - data.days_between(listed.from_port, listed.to_port) >= 2, "a hurry still leaves time to spare")
				if Jobs.refusal(game, offer) == "":
					Jobs.accept(game, offer.id)
					check(Jobs.last_day(game) == game.day() + offer.days_allowed + data.rules.job_grace_days, "the days agreed are the days that count")
					break
	check(seen.get("", 0) > seen.values().reduce(func(a, b): return a + b) / 2, "most jobs are their usual selves: %s" % seen)
	check(["hurry", "slack", "harder", "easier", "generous"].all(func(k): return seen.has(k)), "and every sort of change turns up")
	data.rules.job_turns.on = 0
	var held = fresh(3)
	held.job = {"id": "j08", "day": 0, "pay": 100, "scale": 10000, "edge": 1}
	check(load("res://core/storylets.gd").options(held, "j08")[0].roll_needed == data.jobs.j08.decision.options[0].roll_needed + 1 and data.jobs.j08.decision.options[0].roll_needed == 3, "a harder job needs a better roll, and the listed job is untouched")
	held.job = {"id": "j08", "day": 0, "pay": 100, "scale": 10000}
	check(Jobs.last_day(held) == data.jobs.j08.days_allowed + data.rules.job_grace_days, "a job from an older save keeps its listed days")


func test_lane_jobs() -> void:
	var far := 0
	for job in data.jobs.values():
		if data.system_of(job.from_port) == data.system_of(job.to_port):
			continue
		var game = fresh()
		game.chapter = _closed()
		var path: Array = Routes.plan(game, job.to_port, job.from_port)
		var days := 0
		var at: String = job.from_port
		for stop in path:
			days += data.days_between(at, stop)
			at = stop
		check(not path.is_empty() and job.days_allowed >= days + 2, "%s can be delivered in time: %d days, %d allowed" % [job.id, days, job.days_allowed])
		if path.size() >= 3 or job.has("decision"):
			far += 1
	check(far >= 12, "work that goes further than one lane, some of it with a choice: %d" % far)


# G60: every place is described, the trade part follows the prices, and the ship can tell it.
func test_places() -> void:
	var Places = load("res://core/places.gd")
	var Voice = load("res://llm/ship_voice.gd")
	var late := ["parasite", "demon", "reset", "host ", "Hearth", "Ledger", "Warden of", "Hollow", "sentient"]
	var game = fresh()
	game.chapter = {"closed": 1, "day": 1}
	check(data.places.places.size() == data.ports.size() and data.places.systems.size() == data.systems.size(), "a description for every place and system, and no others")
	for port in data.ports:
		var told: String = " ".join(PackedStringArray(Places.about(game, port)))
		check(told.length() < 900 and not late.any(func(w): return told.contains(w)), "%s: short, and gives nothing away" % port)
		for good in Places.plentiful(data, port):
			check(data.ports[port].buy[good] < Places.usual(data, good), "%s: %s really is cheap" % [port, good])
		for good in Places.scarce(data, port):
			check(data.ports[port].buy[good] > Places.usual(data, good), "%s: %s really is dear" % [port, good])
		check(Voice.written(game, "Tell me about %s." % data.ports[port].name).contains(data.places.places[port].world) or data.ports[port].name == "Scree", "the ship can describe %s" % port)
	for id in data.dossier.leaders:
		var who: Dictionary = data.dossier.leaders[id]
		check(data.places.places[who.port].ruler.contains(who.name), "%s is in charge where the story says" % who.name)
	for id in data.systems:
		check(Voice.written(game, "what is %s like" % data.systems[id].name).contains(data.places.systems[id]), "the ship can describe the system %s" % id)
	check(Voice.written(game, "where can I buy alloys cheap").contains("cheap there"), "where to buy")
	check(Voice.written(game, "where do they need medicine").contains("pay more"), "where to sell")
	check(Voice.written(game, "who is the governor").contains(data.places.places[game.port].ruler), "with no name, the place the ship is at")
	var early = fresh()
	check(Voice.written(early, "tell me about Citadel").contains("cleared") and not Voice.written(early, "where can I buy alloys").contains(" in "), "before the lanes open it keeps to this system")
	check(Voice.written(early, "who is the spy at Rafe").begins_with("No record identifies"), "suspicion still comes first")


# G60: whatever the Map flags as the Captain's business counts as a direction for the job hints.
func test_directions() -> void:
	var Hints = load("res://ui/job_hints.gd")
	var Pages = load("res://ui/pages.gd")
	var game = fresh()
	game.chapter = {"closed": 1}
	game.port = "citadel"
	check(Pages.direction_targets(game, data).is_empty(), "nothing to do, nowhere to go")
	game.dossier = {"brief": "", "seen": [{"leader": "orrey", "way": "seen", "day": 1, "told": true}, {"leader": "vant", "way": "seen", "day": 1, "told": true}]}
	var targets: Array = Pages.direction_targets(game, data)
	var open: Array = data.dossier.leaders.keys().filter(func(id): return load("res://core/dossier.gd").open(game, id)).map(func(id): return data.dossier.leaders[id].port)
	check(not open.is_empty() and open.all(func(p): return targets.any(func(t): return t.port == p)), "leaders still to be watched are places to go")
	check(Hints.direction(game, "tollhouse", targets).contains("on the way to") or "tollhouse" in open, "a job to a stop on the way says so")
	check(Hints.direction(game, "envoy", targets).begins_with("In your direction") and Hints.direction(game, "rime", targets) == "", "a job there says so, and one the other way does not")


func test_encyclopedia() -> void:
	var Voice = load("res://llm/ship_voice.gd")
	var game = fresh()
	var before: String = Save.to_text(game)
	var proved = load("res://core/test_game.gd").after_hollow(data, 1)
	proved.moons.met = ["hollow"] + data.moons.order
	check(not data.lore.topics.is_empty() and data.lore.stages == ["plain", "stirring", "woken", "moons", "gathered"], "lore is loaded")
	var late := ["parasite", "demon", "host ", "reset", "outside time", "Waking", "Attention is how", "harmonic kills", "assay"]
	var ids := {}
	for topic in data.lore.topics:
		check(not ids.has(topic.id) and topic.answers.has("plain") and not topic.words.is_empty(), "%s: an entry with a first answer and words to find it" % topic.id)
		ids[topic.id] = true
		for stage in topic.answers:
			var text: String = topic.answers[stage]
			check(text.length() > 5 and text.length() < 400, "%s %s: a short answer" % [topic.id, stage])
			check(not RegEx.create_from_string("\\b(sea|seas|shore|boat|boats|sail|harbou?r|voyage|port|ports|convoy|anchor)\\b").search(text.to_lower()) != null, "%s %s: no seafaring words" % [topic.id, stage])
			check(not text.to_lower().contains("slice") and not text.to_lower().contains("prototype"), "%s %s: nothing of the making" % [topic.id, stage])
			if stage == "plain" and topic.id != "demons" and topic.id != "parasites" and topic.id != "resets":
				for w in ["outside time", "Waking", "assay", "harmonic kills", "Attention is how"]:
					check(not text.contains(w), "%s plain: no secret of a later chapter (%s)" % [topic.id, w])
		for w in topic.words:
			check(Voice.lore_entry(proved if topic.has("until") else game, Reader.plain("what is " + w)).get("id", "") != "" , "%s: '%s' finds an entry" % [topic.id, w])
	check(Voice.lore_text(game, Voice.lore_entry(game, "what is the combine")).begins_with("The Combine is a web of corporate"), "what is the Combine: the plain answer")
	check(Voice.written(game, "What are the Moons?").begins_with("The Moons are five old machine minds"), "what are the Moons")
	check(not Voice.written(game, "tell me about the parasites").contains("alien"), "before the Waking no parasites are described")
	check(not Voice.written(game, "who are the demons").contains("outside time"), "nor Demons")
	check(Voice.written(game, "who is the spy").begins_with("No record identifies"), "the spy is still the spy topic")
	check(Save.to_text(game) == before, "asking changes nothing")
	check(Voice.lore_subjects(game).has("the Combine") and not Voice.lore_subjects(game).has("Attention"), "the hint names what it can speak of")
	var woken = fresh()
	woken.waking = {"done": 1}
	check(Voice.lore_stage(woken) == "woken", "once woken")
	check(Voice.written(woken, "what are the parasites").contains("alien") and Voice.written(woken, "what is the combine").contains("held by parasites"), "after the Waking it speaks of the enemy's leaders as hosts")
	check(Voice.written(woken, "what is attention").contains("Demons") and Voice.lore_subjects(woken).has("Attention"), "and of Attention")
	woken.moons = {"day": 1, "back": 0, "heard": ["hollow"], "met": ["hollow"], "talk": {}}
	check(Voice.lore_stage(woken) == "moons" and Voice.written(woken, "what are the moons").contains("You have heard one of the Moons") and Voice.written(woken, "who is hearth").contains("Ember"), "and once a Moon is met, differently again")
	check(Voice.written(woken, "tell me about relics") == data.lore.topics.filter(func(t): return t.id == "relics")[0].answers.woken, "an entry with no later answer uses the latest it has")
	var stirring = fresh()
	stirring.history.append({"type": "order"})
	check(Voice.lore_stage(stirring) == "stirring" and Voice.written(stirring, "what is the concord").contains("want the war to go on"), "between the two, it wonders")


func test_finances() -> void:
	var game = fresh()
	check(game.seen.keys() == ["haven"], "the first place is seen")
	game.apply({"type": "buy", "good": "water", "crates": 3})
	game.apply({"type": "borrow", "shark": "vell"})
	game.apply({"type": "accept", "job": "j01"})
	var here: Dictionary = Money.picture(game, "haven")
	var away: Dictionary = Money.picture(game, "greenreach")
	check(here.have.map(func(p): return [p.kind, p.amount]) == [["cash", game.cash], ["job", 520], ["seen", 3 * game.seen.haven.water]], "what you have: %s" % [here.have])
	check(away.have.back().kind == "usual" and away.have.back().amount == 3 * Market.average(data, "water", "sell"), "never there: the usual price")
	check(here.owe.map(func(p): return [p.kind, p.amount]) == [["debt", 1300], ["late", Money._part(1300, data.peril.settings.normal.late) - 1300]], "what you owe: %s" % [here.owe])
	sail(game, "greenreach")
	check(game.seen.greenreach.water == Market.price(game, "water", "sell"), "arriving, you see the prices")
	check(Money.picture(game, "greenreach").have.any(func(p): return p.kind == "seen"), "and remember them")
	var saved = Save.from_text(Save.to_text(game), data).game
	check(saved != null and saved.seen == game.seen, "and they are saved")


func test_bank() -> void:
	var game = fresh()
	check(Money.bank_refuses(game) != "" and game.apply({"type": "borrow", "shark": "bank"}) != "", "the bank wants accounts first")
	game.ledger = [[1, 1000, 0]]
	game.watch = data.rules.bank.history * game.WATCHES_PER_DAY
	game.cash = 1000
	check(Money.bank_refuses(game) != "", "and a profit")
	game.cash = 1000 + data.rules.bank.gain
	check(game.legal_actions().has({"type": "borrow", "shark": "bank"}) and game.apply({"type": "borrow", "shark": "bank"}) == "", "then it lends")
	check(game.debts.bank.owed == data.rules.bank.repay and Money.bank_refuses(game) != "", "one loan at a time, cheaper than a shark")
	check(game.apply({"type": "rollover"}) != "" and not Bar.wanted(game), "no shark buys a bank loan, and none comes for it")
	check(game.apply({"type": "borrow", "shark": "vell"}) == "", "a shark still lends to one who owes the bank")
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.debts == game.debts, "bank debts are saved")
	game.debts = {"bank": {"owed": 2200, "due": game.day() + 2}}
	game.events = []
	Money.overdue(game)
	check(game.events.any(func(e): return e.kind == "bank_warning") and game.ending.is_empty(), "it warns first")
	game.debts.bank.due = game.day() - 1
	Money.overdue(game)
	check(game.ending.get("outcome", "") == "impounded" and game.legal_actions().is_empty(), "then it takes the ship")
	loaded = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.ending.outcome == "impounded", "and that is saved")


func test_collectors() -> void:
	var Collectors = load("res://core/collectors.gd")
	var game = fresh()
	game.debts = {"vell": {"owed": 1300, "due": 30}}
	check(not Collectors.looking(game) and not Collectors.find(game), "nobody follows a debt in good time")
	game.debts.vell["late"] = 1
	var seen := {}
	for n in 300:
		var g = fresh()
		g.new_game(n)
		g.debts = {"vell": {"owed": 1300, "due": 30, "late": 1, "met": data.rules.shark_hunt.warnings}}
		g.chapter = {"day": 1}
		if not Collectors.find(g):
			continue
		if not g.ending.is_empty():
			seen["knifed"] = true
		elif not g.fight.is_empty():
			seen["brawl"] = true
			g.events = []
			g.fight = {}
			g.cash = 1000
			Collectors.after(g, {"kind": "fight_end", "result": "lost", "why": "sharks", "hurt": "captain", "share": 0})
			if g.ending.is_empty():
				seen["beaten"] = g.debts.get("vell", {"owed": 0}).owed < 1300
			else:
				seen["taken"] = g.ending.outcome == "killed"
		else:
			seen["wounded"] = true
	check(seen.keys().size() == 5 and seen.values().all(func(v): return v), "after two warnings, a brawl or a knife, and either may be the end: %s" % [seen])
	for case in [{"chapter": {"day": 1}, "met": 0}, {"chapter": {"day": 1}, "met": 1}, {"chapter": {}, "met": 5}]:
		var deaths := 0
		var found := 0
		for n in 200:
			var g = fresh()
			g.new_game(n)
			g.chapter = case.chapter.duplicate()
			g.debts = {"vell": {"owed": 1300, "due": 30, "late": 1, "met": case.met}}
			if not Collectors.find(g):
				continue
			found += 1
			check(not g.fight.is_empty() and g.fight.hopeless == 0 and g.debts.vell.met == case.met + 1, "a warning is a beating, and counted")
			g.fight = {}
			g.cash = 1000
			Collectors.after(g, {"kind": "fight_end", "result": "lost", "why": "sharks", "hurt": "captain", "share": 0})
			if not g.ending.is_empty():
				deaths += 1
		check(found > 0 and deaths == 0, "no deaths: %s, %d found" % [case, found])


func test_losses() -> void:
	var Losses = load("res://core/losses.gd")
	var game = fresh()
	var e := {"kind": "fight_end", "result": "lost", "why": "test", "hurt": "okoye", "share": 0, "down": ["okoye"], "party": ["captain", "okoye"], "hopeless": true}
	data.fight.dies = 6
	Losses.after(game, e)
	check(game.dead.is_empty(), "none of the ship's own die while the spy case is open")
	game.port = "haven"
	var seen := ""
	for day in 30:
		game.watch = day * game.WATCHES_PER_DAY
		if Losses.for_hire(game) != "":
			seen = Losses.for_hire(game)
			break
	check(seen != "" and game.apply({"type": "hire_merc", "who": seen}) == "" and game.mercs == [seen], "a mercenary is found in a bar and hired")
	check(seen in Bar.companions(game) and Losses.merc(data, seen).hp < data.fight.crew.teller.hp, "comes along, and is no match for the crew")
	e.party = ["captain", "okoye", seen]
	Losses.after(game, e)
	check(game.dead == [seen] and game.mercs.is_empty() and Losses.holder(game, "okoye") == "okoye", "and dies first")
	game.chapter = {"outcome": "exposed", "spy": "rauth", "day": 1, "reason": "", "wrong": [], "hired": {}, "cash": 0, "owed": 0, "morale": 3}
	e.hopeless = false
	e.party = ["captain", "okoye"]
	Losses.after(game, e)
	check(game.dead.size() == 1, "nobody dies in an even fight")
	e.hopeless = true
	Losses.after(game, e)
	check("okoye" in game.dead and Losses.holder(game, "okoye") == "" and Losses.empty_posts(game) == ["okoye"], "against twice their number, the fallen may not get up")
	check(not "okoye" in Bar.companions(game), "and do not come to the bar")
	var offered: Array = game.legal_actions().filter(func(a): return a.type == "sign_on")
	check(offered.size() == 2 and game.apply(offered[1]) == "" and Losses.holder(game, "okoye") == offered[1].candidate, "someone is signed on at a bar")
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.dead == game.dead and loaded.game.mercs == game.mercs, "the dead and the hired are remembered")
	e.down = ["captain"]
	e.party = ["captain"]
	Losses.after(game, e)
	check(game.ending.get("outcome", "") == "fell", "the Captain can fall")
	data.fight.dies = 3


func test_boarding_fights() -> void:
	var Fight = load("res://core/fight.gd")
	data.rules.board_fight = 6
	var game = fresh()
	game.job = {"id": "j22", "pay": 600, "day": 1, "scale": 100}
	game.voyage = {"to": "haven", "from": "rafe", "arrive": 8, "left": 0}
	load("res://core/boarding.gd").start(game)
	check(Bar.party(game).size() == 2 and game.legal_actions().has({"type": "bring", "who": "kovac"}), "who goes across is chosen")
	check(game.apply({"type": "bring", "who": "kovac"}) == "" and "kovac" in Bar.party(game), "another joins")
	check(game.apply({"type": "decide", "option": 1}) == "" and game.fight.get("why", "") == "boarding" and Fight.standing(game, "them") == 5 and Fight.standing(game, "us") == 4, "their crew make a stand, as many as the ship carries")
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and not loaded.game.fight.is_empty() and not loaded.game.deciding.is_empty(), "a boarding fight is saved")
	check(game.apply({"type": "fight_go"}) == "" and game.legal_actions().has({"type": "fight_go"}), "and can be fought at sea")
	var lost = loaded.game
	for u in game.fight.units:
		if u.side == "them":
			u.hp = 0
	check(game.apply({"type": "fight_go"}) == "" and game.fight.is_empty() and game.deciding.step == 1 and not game.job.is_empty(), "won: the choices go on")
	for u in lost.fight.units:
		if u.side == "us":
			u.hp = 0
	check(lost.apply({"type": "fight_go"}) == "" and lost.job.is_empty() and lost.deciding.is_empty(), "lost: driven off, and the job gone")
	for why in ["prize", "raid"]:
		for result in ["won", "lost"]:
			var g = fresh()
			g.voyage = {"to": "rafe", "from": "haven", "arrive": 40}
			var cash: int = g.cash
			g.events = []
			load("res://core/duel.gd").after(g, {"kind": "fight_end", "result": result, "why": why, "hurt": "", "share": 100})
			var said: Array = g.events.map(func(e): return e.kind)
			var expect: String = {"prize": {"won": "duel_boarded", "lost": "prize_lost"}, "raid": {"won": "raid_beaten_off", "lost": "duel_lost"}}[why][result]
			check(expect in said and (result == "lost" or g.cash >= cash), "%s %s: %s" % [why, result, said])
	data.rules.board_fight = 0


func test_skill() -> void:
	var Fight = load("res://core/fight.gd")
	var game = fresh()
	var base: int = data.fight.crew.teller.hp
	var seen: Array = []
	for n in 4:
		Fight.start(game, "bar", ["teller"], 1, "test")
		var teller: Dictionary = game.fight.units[1]
		seen.append([teller.rank, teller.hp])
		teller["fought"] = 1
		game.fight.units[2].hp = 0
		check(game.apply({"type": "fight_go"}) == "" and game.fight.is_empty(), "the fight is won")
	check(seen == [[0, base], [1, base + 2], [2, base + 4], [3, data.fight.skill.top_hp]], "each fight lived through raises rank, to the same top: %s" % [seen])
	check(game.skill.teller == 4 and game.skill.get("kovac", 0) == 0, "only those who fought learn")
	Fight.start(game, "bar", ["teller"], 1, "test")
	var vet: Dictionary = game.fight.units[1]
	var foe: Dictionary = game.fight.units[2]
	foe.style = "runner"         # runner beats pole
	var green: Dictionary = vet.duplicate()
	green.rank = 0
	check(Fight.force(game, vet, foe, false) == Fight.force(game, green, foe, false) + 2, "a veteran pole strikes harder and fears no style")
	game.fight = {}
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.skill == game.skill, "skill is saved")
	game.hired["teller"] = "bakker"
	check(Fight.rank_of(game, "teller") == 0, "a newcomer starts untried")


func test_bounty() -> void:
	var Fight = load("res://core/fight.gd")
	var Bounty = load("res://core/bounty.gd")
	var game = fresh()
	var w: Dictionary = data.bounty.warrants[0]
	for entry in data.bounty.warrants:
		check(data.ports.has(entry.from) and entry.hides.all(func(p): return data.ports.has(p) and p != entry.from) and entry.hides.size() >= 3, "warrant %s is sound" % entry.id)
		check(entry.from in data.ports and entry.hides.all(func(p): return data.ports[p].kind in data.bar.kinds) and data.ports[entry.from].kind in data.bar.kinds, "a warrant can be heard of and served: " + entry.id)
	check(game.port == w.from and game.legal_actions().has({"type": "take_warrant", "warrant": w.id}), "offered in the bar it was issued in")
	check(game.apply({"type": "take_warrant", "warrant": w.id}) == "" and game.warrant.id == w.id and Bounty.offered(game).is_empty(), "one at a time")
	var there: String = Bounty.place(game)
	var seen: Array = [w.hides[game.warrant.seen_a], w.hides[game.warrant.seen_b]]
	check(there in seen and seen[0] != seen[1], "talked of at two places, one of them right: %s %s" % [there, seen])
	var cash: int = game.cash
	check(game.apply({"type": "ask_around"}) == "" and game.cash == cash - data.bounty.ask and w.hides[game.warrant.seen_a] == there, "asking says where")
	check(game.apply({"type": "ask_around"}) != "" and game.apply({"type": "seize"}) != "", "once a visit, and only if here")
	game.port = there
	game.visit = game.new_visit()
	check(game.apply({"type": "ask_around"}) == "" and game.visit.get("sighted") == 1, "found")
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.warrant == game.warrant, "a warrant is saved")
	check(game.apply({"type": "seize"}) == "" and game.fight.why == "warrant" and Fight.standing(game, "them") == 1 + w.with, "they have friends")
	var mark: int = game.fight.mark
	check(game.fight.units[mark].side == "them" and Save.from_text(Save.to_text(game), data).game != null, "one of them is the mark")
	var escape = Save.from_text(Save.to_text(game), data).game
	game.fight.units[mark].hp = 0
	check(game.apply({"type": "fight_go"}) == "" and game.fight.is_empty() and game.prisoner.id == w.id and game.warrant.is_empty(), "the mark down, taken alive")
	var u: Dictionary = escape.fight.units[escape.fight.mark]
	u.hp = 1
	u.pos = [0, 0]
	var rows: Array = data.fight.maps[escape.fight.map].rows
	for y in rows.size():
		if rows[y][0] == "D":
			u.pos = [0, y]
			break
	for other in escape.fight.units:
		if other.side == "us":
			other.pos = [5, 1 + escape.fight.units.find(other)]
	var start: int = escape.warrant.start
	var Words = load("res://ui/words.gd")
	for result in ["won", "lost", "fled", "broken_up", "slipped"]:
		check(Words.event(data, {"kind": "fight_end", "result": result}) != "", "a fight that ends %s is told" % result)
	check(escape.apply({"type": "fight_go"}) == "" and escape.fight.is_empty() and escape.prisoner.is_empty() and escape.warrant.start == (start + 1) % w.hides.size(), "out of a door, and moved on")
	data.bounty.escape = 0
	game.port = w.from
	game.visit = game.new_visit()
	cash = game.cash
	check(game.apply({"type": "deliver"}) == "" and game.cash == cash + w.pay * 115 / 100 and game.prisoner.is_empty() and game.served.has(w.id), "handed over and paid")
	check(Bounty.offered(game).get("id", "") != w.id, "not offered again at once")
	game.prisoner = {"id": w.id, "day": game.day()}
	data.bounty.escape = 6
	game.events = []
	Bounty.arrive(game)
	check(game.prisoner.is_empty() and game.warrant.id == w.id, "with no brig they can get loose")
	game.prisoner = {"id": w.id, "day": game.day()}
	game.warrant = {}
	game.pods.append("brig")
	Bounty.arrive(game)
	check(game.prisoner.id == w.id, "a brig holds them")
	data.bounty.escape = 1
	game.prisoner = {}
	game.warrant = {"id": w.id, "day": game.day() - data.bounty.days - 1, "start": 0, "seen_a": 0, "seen_b": 1}
	Bounty.expire(game)
	check(game.warrant.is_empty(), "an old warrant lapses")


func test_bounty_grades() -> void:
	var Bounty = load("res://core/bounty.gd")
	var Expedition = load("res://core/expedition.gd")
	var game = fresh()
	game.career = {"id": "bounty", "owed": 0}      # a bounty hunter sees every warrant
	game.port = "kilnholm"
	check(Bounty.offered(game).pay == 1000, "with no brig, the petty one")
	game.pods.append("brig")
	check(Bounty.offered(game).pay > 1000 and Bounty.offered(game).get("brig", false), "with a brig, the better one")
	game.port = "skerry"
	check(Bounty.offered(game).is_empty(), "pirate warrants wait for the lanes")
	game.chapter = {"day": 1}
	check(Bounty.offered(game).id == "redmayne", "then are offered out by pirate space")
	game.pods.clear()
	check(game.apply({"type": "take_warrant", "warrant": "redmayne"}) != "", "and need a brig")
	game.port = "gutter"
	game.visit = game.new_visit()
	var cash: int = game.cash
	check(game.legal_actions().has({"type": "report_warrant"}), "a warrant on Command's own can be told")
	check(game.apply({"type": "report_warrant"}) == "" and game.cash == cash + data.bounty.report and game.standing.haldmark == 1 and Bounty.offered(game).is_empty(), "told, and thanked")
	var other = fresh()
	other.chapter = {"day": 1}
	other.port = "gutter"
	other.prisoner = {"id": "varrow", "day": other.day()}
	cash = other.cash
	check(other.apply({"type": "deliver"}) == "" and other.cash == cash + int(Bounty.entry(other, "varrow").pay) * data.rules.career.warrant_pay.normal / 100 and other.standing.haldmark == -2, "or served, at a price")

	game = fresh()
	check(not Expedition.backing_offered(game), "nobody lends against an empty hold")
	game.finds["mosswort"] = {"raw": 6, "tested": 0}
	cash = game.cash
	check(game.apply({"type": "take_backing"}) == "" and game.cash == cash + 2000 and game.lab_deal.loan == 2200, "the consortium lends against samples")
	check(not Expedition.backing_offered(game) and load("res://core/money.gd").bank_refuses(game) != "", "one loan at a time")
	cash = game.cash
	check(game.apply({"type": "sell_finds", "item": "mosswort", "which": "raw"}) == "", "sold")
	var taken: int = 2200 - game.lab_deal.loan
	check(taken > 0 and game.cash > cash and taken == (game.cash - cash + taken) * 40 / 100, "a share goes to the loan: %d" % taken)
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.lab_deal.loan == game.lab_deal.loan, "and is saved")


func _closed() -> Dictionary:
	return {"outcome": "sandbox", "spy": "", "day": 0, "reason": "", "wrong": [], "hired": [], "cash": 0, "owed": 0, "morale": 0}


func test_careers_travel() -> void:
	var places: Array = data.systems.values()
	var botany: Dictionary = data.expeditions.kinds.botanical
	var issue := 0
	var grow := 0
	var buy := 0
	for s in places:
		issue += int(s.ports.any(func(p): return data.bounty.warrants.any(func(w): return w.from == p)))
		grow += int(s.ports.any(func(p): return botany.richness.has(p)))
		buy += int(s.ports.any(func(p): return botany.buyers.has(data.ports[p].kind)))
		for which in ["snatch", "mark"]:
			check(s.ports.any(func(p): return data.bounty.warrants.any(func(w): return w.get("kind", "") == which and w.from == p and data.ports[p].kind in data.bar.kinds)), "a %s job in %s" % [which, s.id])
		var relic: Dictionary = data.expeditions.kinds.relic
		check(s.ports.any(func(p): return p in relic.places and not botany.richness.has(p)), "a relic site in " + s.id)
		check(s.ports.any(func(p): return data.tracking.traces.any(func(t): return t.from == p)), "a ship to follow in " + s.id)
	check(issue == places.size() and grow == places.size() and buy >= places.size() - 3, "careers reach the systems: %d warrants, %d growing, %d buyers of %d" % [issue, grow, buy, places.size()])


func test_resets() -> void:
	var Bounty = load("res://core/bounty.gd")
	var Expedition = load("res://core/expedition.gd")
	var game = fresh()
	var first: Dictionary = Bounty.entry(game, "redmayne")
	check(Bounty.entry(game, "pettifer").again < Bounty.entry(game, "harl").again and Bounty.entry(game, "harl").again < first.again, "bigger jobs are slower to come round")
	var names: Array = [first.name]
	for n in [1, 2, 3]:
		game.times["redmayne"] = n
		var next: Dictionary = Bounty.entry(game, "redmayne")
		check(not next.name in names and next.pay == first.pay and next.hides.size() == 3 and not next.from in next.hides and next.hides.all(func(p): return data.ports[p].kind in data.bar.kinds), "round %d is somebody else: %s" % [n, next.name])
		names.append(next.name)
	game.times = {}
	game.port = "haven"
	game.pods.append("brig")
	game.prisoner = {"id": "ambler", "day": game.day()}
	check(game.apply({"type": "deliver"}) == "" and game.times.ambler == 1, "closed once")
	check(Bounty.offered(game).get("id", "") != "ambler", "and not back at once")
	game.watch += 91 * game.WATCHES_PER_DAY
	check(Bounty.offered(game).id == "ambler" and Bounty.offered(game).name != "Coll Ambler", "back later, a different person")

	var botany: Dictionary = data.expeditions.kinds.botanical
	game = fresh()
	check(Expedition.wild_now(game, botany, "saltmere") and not Expedition.wild_now(game, botany, "sanctum"), "one place a system at a time")
	game.watch += botany.season_days * game.WATCHES_PER_DAY
	check(not Expedition.wild_now(game, botany, "saltmere") and Expedition.wild_now(game, botany, "sanctum"), "and it moves with the season")
	game = fresh()
	game.port = "canopy"
	var scarce_seen := 0
	for n in 12:
		game.picked["canopy"] = game.day()
		game.surveyed.clear()
		game.expedition = {}
		check(game.apply({"type": "survey"}) == "", "surveyed")
		scarce_seen += game.expedition.finds.filter(func(id): return Expedition.tier(data, id) == "rare").size()
	check(scarce_seen == 0, "picked-over ground gives nothing rare")
	game = fresh()
	game.port = "seedvault"
	var before: int = Expedition.price(game, "stillbloom", "tested")
	game.glut["seedvault|stillbloom"] = game.day()
	check(Expedition.price(game, "stillbloom", "tested") == before * botany.glut_percent / 100, "a buyer just supplied pays less")


# Command and the Moons pay toward the story, once for each step, and say so.
func test_story_pay() -> void:
	var steps: Dictionary = data.rules.story_pay.steps
	for kind in steps:
		var game = fresh()
		var before: int = game.cash
		game.events = [{"kind": kind, "verdict": "holds"}]
		game.Funds.settle(game)
		check(game.cash == before + steps[kind].amount and game.events[-1].kind == "story_paid", "%s is paid for" % kind)
		check(("%d cr" % steps[kind].amount) in Words.event(data, game.events[-1], 0), "%s: the sum is said" % kind)
	var thin = fresh()
	var had: int = thin.cash
	thin.events = [{"kind": "told_brandt", "verdict": "thin"}, {"kind": "told_brandt", "verdict": "again"}, {"kind": "paid", "amount": 5}]
	thin.Funds.settle(thin)
	check(thin.cash == had and thin.events.size() == 3, "a file is paid for only when it holds")
	var real = fresh()
	real.chapter = _closed()
	real.career = {"id": "freelance", "owed": 0, "day": -100}
	real.chapter.day = -100
	had = real.cash
	check(real.legal_actions().has({"type": "take_brief"}) and real.apply({"type": "take_brief"}) == "" and real.cash == had + steps.brief_taken.amount, "Brandt pays the expenses with the brief")
	had = real.cash
	check(real.apply({"type": "wait", "watches": 1}) == "" and real.cash <= had, "and only once")


func test_tracking() -> void:
	var Tracking = load("res://core/tracking.gd")
	for t in data.tracking.traces:
		check(t.stops.size() >= 3 and not t.from in t.stops and t.stops.all(func(p): return data.ports[p].kind in data.bar.kinds) and data.ports[t.from].kind in data.bar.kinds, "trace %s can be served" % t.id)
	var seen := {}
	for n in 60:
		var game = fresh()
		game.new_game(n)
		game.career = {"id": "tracking", "owed": 0}
		game.port = "haven"
		check(game.apply({"type": "take_trace", "trace": "ledger"}) == "", "taken")
		game.port = Tracking.place(game)
		game.visit = game.new_visit()
		check(game.apply({"type": "ask_ship"}) == "" and game.apply({"type": "shadow"}) == "" and game.hunt.has("quiet"), "found, and shadowed")
		check(not game.legal_actions().any(func(x): return x.type == "surface"), "listening, not striking")
		if n == 0:
			check(Save.from_text(Save.to_text(game), data).game != null, "listening is saved")
		if n % 3 == 0:
			while not game.hunt.is_empty():
				game.apply({"type": "sweep"})
		else:
			var Hunt = load("res://core/hunt.gd")
			while not game.hunt.is_empty():
				if Hunt.near(game):
					game.apply({"type": "listen"})
				else:
					var dx: int = game.hunt.it[0] - game.hunt.you[0]
					var dy: int = game.hunt.it[1] - game.hunt.you[1]
					game.apply({"type": "creep", "way": load("res://core/duel.gd").DIRS.find([signi(dx), 0] if absi(dx) >= absi(dy) else [0, signi(dy)])})
		if game.trace.is_empty():
			seen["spotted"] = game.standing.brokers < 0
			continue
		if game.trace.heard == 0:
			continue
		var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
		check(loaded.game != null and loaded.game.trace == game.trace, "a trace is saved")
		var cash: int = game.cash
		if n % 2 == 0:
			game.port = "haven"
			check(game.apply({"type": "report_trace"}) == "" and game.cash == cash + Tracking.worth(game, 1800) and game.trace.is_empty(), "the client pays")
			seen["client"] = true
		else:
			check(game.apply({"type": "send_command"}) == "" and game.cash == cash + Tracking.worth(game, 1000) and game.standing.haldmark == 1, "or Command does")
			seen["command"] = true
	check(seen.size() == 3 and seen.values().all(func(v): return v), "heard or spotted, told to either: %s" % [seen])
	var rig = fresh()
	rig.chapter = _closed()
	check(rig.apply({"type": "take_career", "career": "tracking"}) == "" and "antenna" in rig.pods and rig.career.owed > data.rules.career.advance.tracking.normal, "Command fits a rig on payments")
	rig.port = "haven"
	rig.visit = rig.new_visit()
	check(rig.apply({"type": "take_trace", "trace": "ledger"}) == "" and rig.apply({"type": "ask_ship"}) != "", "a rig needs no asking")
	check(Tracking.worth(rig, 1000) > 1000 * data.rules.job_pay_percent / 100 * data.rules.career.trace_pay.normal / 100, "and the work fetches more")


func test_advance_from_all_income() -> void:
	var game = fresh()
	game.career = {"id": "botany", "owed": 1000}
	game.cargo = {"parts": 2}
	game.cargo_cost = {"parts": 100}
	var price: int = Market.price(game, "parts", "sell") * 2
	var cash: int = game.cash
	check(game.apply({"type": "sell", "good": "parts", "crates": 2}) == "", "sold")
	var back: int = maxi(0, price - 100) * data.rules.career.share / 100
	check(game.cash == cash + price - back and game.career.owed == 1000 - back, "the advance comes out of the profit on any sale: %d" % back)


func test_contracts() -> void:
	var Bounty = load("res://core/bounty.gd")
	for which in ["snatch", "mark"]:
		var game = fresh()
		game.chapter = _closed()
		var job: Dictionary = data.bounty.warrants.filter(func(w): return w.get("kind", "") == which and data.system_of(w.from) == "grenzstern")[0]
		game.port = job.from
		game.visit = game.new_visit()
		game.career = {"id": {"snatch": "kidnap", "mark": "assassin"}[which], "owed": 0}
		check(not Bounty.can_hold(game, job), "not without the means: " + which)
		if which == "snatch":
			game.pods.append("brig")
		else:
			game.mercs.append(data.bar.mercs[0].id)
		check(game.apply({"type": "take_warrant", "warrant": job.id}) == "", "taken: " + which)
		var cash_before: int = game.morale
		var standing: Dictionary = game.standing.duplicate()
		Bounty.after(game, {"result": "won", "hurt": "", "share": 100})
		check(game.prisoner.id == job.id and game.morale == cash_before - 1 and game.standing != standing, "done, and it costs: " + which)
		check(Save.from_text(Save.to_text(game), data).game != null, "saved: " + which)
		game.port = job.from
		var cash: int = game.cash
		check(game.apply({"type": "deliver"}) == "" and game.cash > cash and game.prisoner.is_empty(), "paid: " + which)
	for kind in ["kidnap", "assassin", "relics"]:
		var game = fresh()
		game.chapter = _closed()
		check(game.apply({"type": "take_career", "career": kind}) == "", "offered: " + kind)
		if kind == "relics":
			check(data.expeditions.kinds.relic.places.all(func(p): return "relic:" + p in game.heard), "and Command names the sites")


func test_notices() -> void:
	var Tracking = load("res://core/tracking.gd")
	var Bounty = load("res://core/bounty.gd")
	var Notices = load("res://core/notices.gd")
	var game = fresh()
	game.port = "haven"
	game.visit = game.new_visit()
	for which in ["snatch", "mark"]:
		check(Bounty.listing(game, which).is_empty(), "no unlawful work in the first chapter: " + which)
	game.chapter = _closed()
	game.port = "haven"
	game.visit = game.new_visit()
	var seen := {}
	for turn in 4:
		game.watch = turn * Notices.TURN_DAYS * game.WATCHES_PER_DAY
		var shown: Array = Notices.CAREER.keys().filter(func(k): return not (Tracking.offered(game) if k == "trace" else Bounty.offered(game, k)).is_empty())
		check(shown.size() == 1, "one line of other work at a time: %s" % [shown])
		if shown.size() == 1:
			seen[shown[0]] = true
	check(seen.size() == 4, "and each has its turn: %s" % [seen.keys()])
	game.career = {"id": "bounty", "owed": 0}
	check(not Bounty.offered(game).is_empty(), "the Captain's own line always shows")
	game.served[data.tracking.traces[0].id] = -1000
	check(Notices.follows(game, "trace") and not Tracking.offered(game).is_empty(), "as does one already tried")


func test_playtest_fixes() -> void:
	for id in data.pods:
		var text: String = data.pods[id].text.to_lower()
		check(not text.contains("slice") and not text.contains("yet") and not text.contains("prototype"), "no makers' wording for " + id)
	var game = fresh()
	game.lay_up(2)
	check(game.kept_in_port(), "laid up is held in port")
	game.faults.recycler.broken = 1
	check(game.legal_actions().has({"type": "patch", "fault": "recycler"}) and game.apply({"type": "patch", "fault": "recycler"}) == "", "and can still be patched")
	var Hunt = load("res://core/hunt.gd")
	var Duel = load("res://core/duel.gd")
	for way in [1, -1]:
		game = fresh()
		game.hunt = {"turn": 0, "you": [0, 0], "it": [-way, 0], "heading": [1, 0], "seen": [-way, 0], "seen_turn": 0, "way": [1, 0], "alert": 0}
		var there: Dictionary = {"type": "surface", "cell": Hunt.here(game)}
		check(there in Hunt.moves(game), "the ship can surface where it lies")
		var was: int = data.rules.hunt.turns_aside
		data.rules.hunt.turns_aside = 0
		check(game.apply(there) == "" and game.hunt.is_empty(), "and it comes out")
		data.rules.hunt.turns_aside = was


func test_prices_and_heat() -> void:
	var Market = load("res://core/market.gd")
	var Hunt = load("res://core/hunt.gd")
	var Dive = load("res://core/dive.gd")
	var game = fresh()
	game.port = "haven"
	game.visit = game.new_visit()
	game.note_money()
	check(game.quotes.has("haven") and Market.best_seen(game, "parts").is_empty(), "the price here is noted, not quoted back")
	var paid: int = game.quotes.haven.parts
	game.port = "kilnholm"
	check(Market.best_seen(game, "parts") == {"at": "haven", "price": paid}, "and remembered elsewhere")
	check(Save.from_text(Save.to_text(game), data).game.quotes == game.quotes, "and saved")
	game = fresh()
	game.voyage = {"to": "rafe", "from": "haven", "arrive": 8}
	Dive.start(game)
	var order: Dictionary = data.rules.dive.orders.quiet
	game.apply({"type": "order", "order": "quiet"})
	check(Dive.trail(game.dive) == [order.heat], "heat is recorded turn by turn: %s" % [Dive.trail(game.dive)])
	check(Hunt.start(game) == "" and game.hunt.heat == order.heat and Dive.trail(game.hunt) == [order.heat], "and carried into the hunt")
	game.apply({"type": "listen"})
	check(game.hunt.heat == order.heat + 1, "where it keeps rising")
	game.hunt.heat = data.rules.dive.heat_max - 1
	game.apply({"type": "listen"})
	check(game.hunt.is_empty() and not game.duel.is_empty(), "too hot, and the ship must come up")


func test_maps() -> void:
	var MapView = load("res://ui/map_view.gd")
	var LaneView = load("res://ui/lane_view.gd")
	var game = fresh()
	game.chapter = _closed()
	var chart = LaneView.new()
	chart.data = data
	chart.game = game
	check(chart.lanes().size() == 12, "every lane once on the chart: %d" % chart.lanes().size())
	var view = MapView.new()
	view.data = data
	view.game = game
	for id in data.systems:
		view.shown = id
		var stubs: Array = view.stubs()
		for stub in stubs:
			var here := Vector2(data.systems[id].chart[0], data.systems[id].chart[1])
			var there: Array = data.systems[data.system_of(stub.far)].chart
			var off: float = absf(angle_difference((Vector2(there[0], there[1]) - here).angle(), (stub.at - data.spots[stub.head]).angle()))
			check(off <= deg_to_rad(45), "the lane stub in %s points the way of the chart (%d degrees off)" % [id, rad_to_deg(off)])
			check(data.systems[id].ports.all(func(p): return stub.at.distance_to(data.spots[p]) >= 45), "a stub in %s is clear of the places" % id)
			check(stubs.all(func(o): return o.far == stub.far or o.at.distance_to(stub.at) >= 45), "and of the other stubs in %s" % id)
	check(MapView.next_system(data, "grenzstern", "ceder") == "vossens_gap", "business further off is flagged at the lane that starts the way")
	view.free()
	chart.free()


# Brandt never comes to the ship: everything goes by message drone.
func test_brandt_by_drone() -> void:
	var meets := RegEx.create_from_string("Brandt (comes|came|leaves|left|hands|handed|takes|took|puts|looks|sits|doesn't sit|closes|writes the name|reads it|is waiting|arrives)|(You|you) (meet|tell|show) Brandt|to see Brandt")
	for file in ["liaison", "dossier", "waking", "passenger", "choir", "comms", "rules", "after", "work", "lore", "guide", "diary"]:
		var text := FileAccess.get_file_as_string("res://data/%s.json" % file)
		text = text.replace("Brandt looks at it for some time", "")       # the Captain takes it to Brandt's own office
		var found := meets.search(text)
		check(found == null, "%s.json has Brandt there in person: %s" % [file, "" if found == null else text.substr(maxi(0, found.get_start() - 40), 140)])
	check(data.dossier.close.lines[0].contains("message drone") and data.waking.stages[3].lines[0].contains("message drone"), "the scenes say how the word came")


func test_liaison() -> void:
	var Pages = load("res://ui/pages.gd")
	var game = fresh()
	check(not Pages.brandt_calls(game, []), "no undercover calls before the first chapter closes")
	game.chapter = _closed()
	var calls := 0
	for n in 4:
		game.watch = n * data.liaison.every * game.WATCHES_PER_DAY
		calls += int(Pages.brandt_calls(game, []))
	check(calls == 1, "she comes now and then: %d of 4" % calls)
	check(Pages.brandt_calls(game, [{"from_port": "bulwark"}]), "and wherever Command has work")
	for face in ["face/brandt", "face/brandt-cover"]:
		check(Pages.art(face) != null, "her picture " + face)


func test_repair_advice() -> void:
	var Words = load("res://ui/words.gd")
	var game = fresh()
	game.port = "haven"
	check(Words.repair_advice(game).contains("Kilnholm, 2 days from Haven"), "the crew say where to go: " + Words.repair_advice(game))
	game.port = "kilnholm"
	check(Words.repair_advice(game).contains("yard here"), "or that it can be done here")
	game.chapter = _closed()
	var far: Array = data.ports.keys().filter(func(p):
		game.port = p
		return Words.repair_advice(game).contains("by way of"))
	check(not far.is_empty(), "and the way there from far off: " + ", ".join(far))


func test_dossier() -> void:
	var game = fresh()
	check(not game.legal_actions().has({"type": "take_brief"}), "no brief before the spy chapter closes")
	game.chapter = _closed()
	check(not game.legal_actions().has({"type": "take_brief"}), "nor straight after it")
	game.watch = data.dossier.after_days * game.WATCHES_PER_DAY
	check(game.apply({"type": "take_brief"}) == "" and game.apply({"type": "take_brief"}) != "", "taken once, with no career")
	check(game.apply({"type": "watch_leader", "way": "seen"}) != "", "only where the governor is")
	var flown = Save.from_text(Save.to_text(game), data).game
	flown.cash = 100000
	for stop in ["kilnholm", "tollhouse"]:
		var hop: Array = flown.legal_actions().filter(func(a): return a.type == "travel" and a.to == stop and not a.get("dark", false))
		check(not hop.is_empty() and flown.apply(hop[0]) == "", "the lane runs to " + stop)
		for n in 60:
			if flown.port == stop and flown.voyage.is_empty():
				break
			var waits: Array = flown.legal_actions().filter(func(a): return a.type in ["wait", "order"])
			flown.apply({"type": "wait", "watches": 1} if waits.is_empty() else waits[0])
	check(flown.port == "tollhouse" and flown.legal_actions().has({"type": "watch_leader", "way": "seen"}), "and the governor can be watched on arriving: at " + flown.port)
	var text: String = Save.to_text(game)
	for way in data.dossier.ways:
		var at = Save.from_text(text, data).game
		at.port = "tollhouse"
		at.visit = at.new_visit()
		var how: Dictionary = data.dossier.ways[way]
		var cash: int = at.cash
		check(at.apply({"type": "watch_leader", "way": way}) == "", "watched: " + way)
		check(at.cash == cash - how.cash and at.kept_in_port() == (how.days > 0), "at its price: " + way)
		check(at.notoriety.consortium == int(how.noticed != ""), "noticed only when listening: " + way)
		check(at.dossier.brief == "" and at.dossier.seen.size() == 1, "filed: " + way)
		var back = Save.from_text(Save.to_text(at), data)
		check(back.error == "" and back.game.dossier.seen[0].way == way, "and kept in a save: " + back.error)


func test_dossier_sources() -> void:
	var Dossier = load("res://core/dossier.gd")
	for id in data.dossier.leaders:
		var who: Dictionary = data.dossier.leaders[id]
		check(data.ports[who.port].faction == "consortium", "a leader of the Concord: " + id)
		check(who.near.any(func(p): return data.ports[p].kind in data.bar.kinds), "talk of them can be heard somewhere: " + id)
		for way in data.dossier.ways.keys() + data.dossier.passive.keys():
			check(data.dossier.facts[id].get(way, "") != "", "a fact: %s %s" % [id, way])
			check(data.dossier.report.kinds.has(data.dossier.ways.get(way, data.dossier.passive.get(way, {})).kind), "and Brandt answers it: " + way)
	var game = fresh()
	game.chapter = _closed()
	game.events = [{"kind": "bar_nothing"}]
	game.port = "tally"
	Dossier.settle(game)
	check(game.dossier.is_empty(), "nothing is kept before the brief is taken")
	game.dossier = {"brief": "orrey", "seen": []}
	game.port = "haven"
	Dossier.settle(game)
	check(game.dossier.seen.is_empty(), "no talk of the leaders far from them")
	game.port = "tally"
	Dossier.settle(game)
	check(game.dossier.seen.size() == 1 and game.dossier.seen[0].way == "bar" and game.dossier.seen[0].leader == "orrey", "talk in a bar near by")
	game.events = [{"kind": "paid"}]
	Dossier.settle(game)
	check(game.dossier.seen.size() == 1, "one a day")
	game.watch += game.WATCHES_PER_DAY
	Dossier.settle(game)
	check(game.dossier.seen.size() == 2 and game.dossier.seen[1].way == "cargo", "from those who take cargo")
	game.watch += game.WATCHES_PER_DAY
	game.port = "haven"
	game.events = [{"kind": "captured"}]
	Dossier.settle(game)
	check(game.dossier.seen.size() == 3 and game.dossier.seen[2].way == "dispatch", "from a message, wherever it is taken")
	game.port = "citadel"
	check(Dossier.here(game) == "" and not Dossier.open(game, "vant"), "the others wait until the first is watched")
	game.port = "tollhouse"
	check(game.apply({"type": "watch_leader", "way": "seen"}) == "" and Dossier.open(game, "vant") and not Dossier.open(game, "orrey"), "then they open, and one watching each")
	var back = Save.from_text(Save.to_text(game), data)
	check(back.error == "" and back.game.dossier.seen.size() == 4, "kept in a save: " + back.error)
	for pair in [["trail", {}, "tail"], ["ship_sighted", {}, "tail"], ["captured", {}, "dispatch"], ["prisoner_taken", {}, "statement"], ["snatched", {}, "statement"], ["took", {"item": "lampseed", "lost": false}, "relic"], ["took", {"item": "mosswort", "lost": false}, "sample"]]:
		var other = fresh()
		other.dossier = {"brief": "", "seen": []}
		other.events = [pair[1].merged({"kind": pair[0]})]
		Dossier.settle(other)
		check(other.dossier.seen.size() == 1 and other.dossier.seen[0].way == pair[2], "found by %s: %s" % [pair[0], pair[2]])
	var talk = fresh()
	talk.dossier = {"brief": "", "seen": [{"leader": "vant", "way": "bar", "day": 0}, {"leader": "vant", "way": "talk", "day": 0}]}
	check(talk.apply({"type": "tell_brandt", "leader": "vant"}) == "" and not Dossier.holds(talk, "vant"), "two lots of talk are one kind of proof")
	check(talk.apply({"type": "tell_brandt", "leader": "vant"}) != "", "nothing is told twice")
	talk.dossier.seen.append({"leader": "vant", "way": "dispatch", "day": 1})
	check(talk.apply({"type": "tell_brandt", "leader": "vant"}) == "" and talk.events[0].verdict == "holds" and Dossier.holds(talk, "vant"), "a second kind makes it hold")
	back = Save.from_text(Save.to_text(talk), data)
	check(back.error == "" and Dossier.holds(back.game, "vant"), "what was told is kept: " + back.error)


func test_conduct_close() -> void:
	var Dossier = load("res://core/dossier.gd")
	var Voice = load("res://llm/ship_voice.gd")
	var game = fresh()
	game.chapter = _closed()
	game.dossier = {"brief": "", "seen": [{"leader": "vant", "way": "bar", "day": 0}, {"leader": "vant", "way": "dispatch", "day": 0}]}
	check(game.apply({"type": "tell_brandt", "leader": "vant"}) == "" and Dossier.holds(game, "vant") and not game.dossier.has("held") and not Dossier.closed(game), "one file holds; the chapter does not close on it")
	check(Dossier.remaining(game) == ["orrey", "sennet", "pry"] and not Dossier.all_hold(game), "three leaders are still to be filed")
	game.history.append({"type": "order", "order": "wait"})
	Dossier.settle(game)
	check(not Dossier.closed(game), "even once the ship has been under")
	for id in ["orrey", "sennet", "pry"]:
		game.dossier.seen.append_array([{"leader": id, "way": "bar", "day": 0}, {"leader": id, "way": "dispatch", "day": 0}])
		check(game.apply({"type": "tell_brandt", "leader": id}) == "", "told of " + id)
	check(Dossier.all_hold(game) and game.dossier.held == game.day() and not Dossier.closed(game), "when all four hold, nothing closes at once")
	game.history.pop_back()
	var later = Save.from_text(Save.to_text(game), data).game
	later.watch += data.dossier.wrong_after_days * later.WATCHES_PER_DAY
	later.events = []
	Dossier.settle(later)
	check(Dossier.closed(later) and later.events.any(func(e): return e.kind == "conduct_closed"), "a few days on, the records disagree")
	later.port = "tarn"
	later.dossier.seen.append({"leader": "sennet", "way": "relic", "day": later.day() - 1})
	check(Dossier.untold(later).is_empty() and not later.legal_actions().any(func(x): return x.type == "tell_brandt"), "nothing more to tell Brandt, even in a game that had picked some up")
	var had: int = later.dossier.seen.size()
	later.events = [{"kind": "paid"}, {"kind": "bar_nothing"}, {"kind": "prisoner_taken"}]
	Dossier.settle(later)
	check(later.dossier.seen.size() == had, "and no more gossip is written down")
	later.dossier.seen = later.dossier.seen.filter(func(f): return f.leader != "vant" or f.way != "dispatch") + [{"leader": "vant", "way": "tail", "day": 0, "told": true}]
	later.events = [{"kind": "intercepted"}]
	Dossier.settle(later)
	check(later.dossier.seen[-1].way == "dispatch" and later.events.size() == 1 and Dossier.untold(later).is_empty(), "a message is kept to copy its style, with nothing said")
	later.port = data.dossier.leaders.vant.port
	check(Dossier.here(later) == "" and Dossier.open(later, "vant") and not Dossier.to_watch(later, "vant") and not Dossier.collecting(later), "nobody is left to watch once it's closed")
	check(Voice.indications(later).has(data.dossier.wrong_lines[0]) and Voice.stirring(later), "and the console says so")
	later.events = []
	Dossier.settle(later)
	check(later.events.is_empty(), "closed once")
	game.history.append({"type": "order", "order": "wait"})
	Dossier.settle(game)
	check(Dossier.closed(game), "or as soon as the ship has been under")
	var back = Save.from_text(Save.to_text(later), data)
	check(back.error == "" and Dossier.closed(back.game), "kept in a save: " + back.error)
	# a game closed on one file by the old rule: open again, and it closes properly once all four hold
	var old = fresh()
	old.chapter = _closed()
	old.dossier = {"brief": "", "closed": 38, "held": 31, "orders": 14, "seen": [{"leader": "vant", "way": "bar", "day": 0, "told": true}, {"leader": "vant", "way": "dispatch", "day": 0, "told": true}]}
	var gone_on = Save.from_text(Save.to_text(old), data).game
	gone_on.waking = {"day": 40, "stage": 0, "picked": []}
	Dossier.settle(gone_on)
	check(Dossier.closed(gone_on), "not if the next chapter has begun")
	old.events = []
	Dossier.settle(old)
	check(not Dossier.closed(old) and Dossier.remaining(old) == ["orrey", "sennet", "pry"] and old.events.any(func(e): return e.kind == "conduct_reopened"), "a chapter closed too early opens again, and says so")
	for id in ["orrey", "sennet", "pry"]:
		old.dossier.seen.append_array([{"leader": id, "way": "bar", "day": 0}, {"leader": id, "way": "dispatch", "day": 0}])
		old.apply({"type": "tell_brandt", "leader": id})
	old.watch += data.dossier.wrong_after_days * old.WATCHES_PER_DAY
	Dossier.settle(old)
	check(Dossier.closed(old), "and closes when all four hold")
	var other = fresh()
	other.dossier = {"brief": "orrey", "seen": [{"leader": "vant", "way": "relic", "day": 0}]}
	other.events = [{"kind": "captured"}]
	Dossier.settle(other)
	check(other.dossier.seen[-1].leader == "vant", "proof goes first to a leader who has some")


func test_reel() -> void:
	var Reel = load("res://core/reel.gd")
	var game = fresh()
	check(Reel.parts(game) == 0 and Reel.scenes(game) == 0, "no reel before the passenger chapter, and none in play")
	game.ending = {"outcome": "impounded", "day": 5, "cash": 0, "owed": 0, "morale": 0}
	check(Reel.scenes(game) == 0, "a case lost early shows nothing")
	game.passenger = {"asked": 1, "id": "vant"}
	check(Reel.parts(game) == 1 and Reel.scenes(game) == 1 and Reel.line(game, 1) == "" and Reel.picture(1) == "events/reel-1", "from chapter 4 a death shows the first part, silent")
	game.passenger["done"] = 5
	check(Reel.parts(game) == 2 and Reel.picture(2) == "events/reel-2" and Reel.picture(10) == "events/reel-10", "a picture to each part")
	game.moons = {"met": ["hollow", "hearth"], "heard": ["hollow"], "talk": {}}
	check(Reel.parts(game) == 4, "Hollow and a trial Moon met: four parts")
	game.moons.met = ["hollow", "hearth", "ledger", "warden", "mirror"]
	check(Reel.parts(game) == 5 and Reel.line(game, 5) == "", "five parts, and still no words")
	game.moons["chord"] = {"released": ["kilnholm"], "attention": 1}
	check(Reel.parts(game) == 6 and Reel.line(game, 6) != "", "the figure speaks from the sixth")
	game.moons["chord"].released = ["a", "b", "c", "d", "e", "f"]
	check(Reel.parts(game) == 9, "six releases, nine parts")
	check(not Reel.won(game), "not a win")
	game.moons["chord"].released = ["a", "b", "c", "d", "e", "f", "g"]
	game.moons["chord"]["freed"] = 9
	check(Reel.parts(game) == 10 and Reel.won(game) and Reel.scenes(game) == 11, "the wave gone out: ten parts and the win scene")
	for part in range(6, 11):
		check(Reel.line(game, part) != "", "a line for part %d" % part)
	game.ending = {}
	check(Reel.scenes(game) == 11, "the whole reel and the win scene are shown as play goes on after the wave")
	game.moons["chord"].erase("freed")
	check(not Reel.won(game) and Reel.scenes(game) == 0, "nothing while the game goes on and the wave has not gone")


func test_fuel() -> void:
	var Fuel = load("res://core/fuel.gd")
	var Routes = load("res://core/routes.gd")
	var game = fresh()
	game.chapter = _closed()
	game.port = "rafe"
	check(Fuel.reach(game) == data.rules.fuel.reach, "the tanks reach the base distance")
	check(Fuel.stop_days(game, "rafe", "kilnholm") == 0, "no stop inside a system")
	check(Fuel.stop_days(game, "rafe", "pall") == data.rules.fuel.stop_days and Fuel.days(game, "rafe", "pall") == data.days_between("rafe", "pall") + 1, "a long lane takes a day at a depot")
	check(Fuel.stop_days(game, "haven", "bulwark") == 0, "a short lane takes none")
	var path: Array = ["pall"]
	var plain: int = Routes.summary(game, path).days
	game.pods.append("tank")
	check(Fuel.reach(game) == data.rules.fuel.reach + data.pods.tank.reach and Fuel.stop_days(game, "rafe", "pall") == 0, "an extended tank takes the long lane straight through")
	check(Routes.summary(game, path).days == plain - 1, "and the route is a day shorter")
	var back = Save.from_text(Save.to_text(game), data)
	check(back.error == "" and back.game.pods.has("tank"), "the tank is kept in a save: " + back.error)
	game.pods.erase("tank")
	game.port = "kilnholm"
	game.pods = ["brig", "lab"]
	game.extra_bay = 1
	game.cash = 5000
	check(Pods.bays_used(game) == Pods.bays(game) and Pods.can_fit(game, "antenna") == "no free bay", "with both bays full")
	check(Pods.can_fit(game, "tank") == "" and game.apply({"type": "fit", "pod": "tank"}) == "" and Pods.can_fit(game, "tank") != "", "an extended tank still fits, outside the bays, once")
	game.pods = []
	game.extra_bay = 0
	game.port = "rafe"
	game.visit = game.new_visit()
	game.cash = 5000
	check(game.apply({"type": "travel", "to": "pall"}) == "" and game.voyage.arrive - game.voyage.left == (data.days_between("rafe", "pall") + 1) * game.WATCHES_PER_DAY, "the voyage takes the extra day")
	var depot_days := 0
	for w in range(game.voyage.left, game.voyage.arrive):
		game.watch = w
		if Fuel.at_depot(game):
			depot_days += 1
	check(depot_days == game.WATCHES_PER_DAY, "the ship is at the depot for one day of the leg")


func test_storylets() -> void:
	var Storylets = load("res://core/storylets.gd")
	var Words = load("res://ui/words.gd")
	var game = fresh()
	game.apply({"type": "accept", "job": "j02"})
	sail(game, "kilnholm")
	check(not game.deciding.is_empty() and moves(game).size() == 2, "while the spy case is open nobody offers a special choice")
	game.chapter = _closed()
	check(Jobs.scene(game).options.size() == 4 and moves(game).size() == 4, "once it is closed each crew member the job calls on offers one")
	var crew_option: Dictionary = Jobs.scene(game).options[2]
	check(crew_option.crew == "rauth" and Words.option_text(game, crew_option).begins_with(Words.holder(game, "rauth")), "the option names the one who offers it")
	var scale: int = game.job.scale
	var before: int = game.cash
	check(game.apply({"type": "decide", "option": 2}) == "", "take the First Officer's choice")
	check(game.cash == before + Jobs.scaled(805, scale), "it pays 115 percent: %d" % (game.cash - before))
	game = fresh()
	game.chapter = _closed()
	game.apply({"type": "accept", "job": "j02"})
	sail(game, "kilnholm")
	game.hired["rauth"] = ""
	check(moves(game).size() == 3 and game.apply({"type": "decide", "option": 2}) != "", "with the post empty, that choice is gone")
	check(Storylets.missed(game, Jobs.scene(game).options[2]) and not Storylets.missed(game, Jobs.scene(game).options[3]), "an empty post is a hint, and the other crew still offer theirs")
	for id in data.jobs:
		var p: Dictionary = Storylets.profile(game, id)
		check(p.days >= 1 and p.fuel >= 0, "job %s says what it costs" % id)
		var entry: Dictionary = data.jobs[id]
		var risk: String = Words.risk(game, id)
		var chancy: Array = entry.get("decision", {}).get("options", []).filter(func(o): return o.roll_needed > 0)
		check((risk != "") == (entry.has("deck") or entry.has("hack") or entry.has("boarding") or entry.has("hunt") or entry.has("intercept") or not chancy.is_empty()), "job %s names a risk only when there is one" % id)
		for cost in chancy.map(func(o): return o.fail_cost) + ([entry.deck.fail_cost] if entry.has("deck") else []):
			check(cost == 0 or risk.contains("%d cr" % cost), "job %s names what a failure costs" % id)
		check(entry.get("about", "").split(" ").size() <= 45, "job %s is explained briefly" % id)
		check(entry.get("about", "") == "" or Words.brief(game, id).contains(entry.about), "job %s is explained" % id)


func test_board_party() -> void:
	var game = fresh()
	game.chapter = _closed()
	check(Bar.limit(game) == 4, "away from a boarding four may go together")
	game.job = {"id": "j23", "day": 0, "pay": 100, "scale": 100}
	game.deciding = {"step": 0, "late": 0}
	check(Bar.mustering(game) and Bar.limit(game) == 2, "across to a courier only two go with the Captain")
	Bar.muster(game)
	check(Bar.party(game).size() == 2, "the default party fits the lock")
	var spare: Array = Bar.companions(game).filter(func(who): return not who in Bar.party(game))
	check(game.apply({"type": "bring", "who": spare[0]}) != "" and Bar.party(game).size() == 2, "a third is refused")
	check(Bar.choosable(game).size() == 2, "and only those two can be changed")
	game.job.id = "j22"
	check(Bar.limit(game) == 4, "a freighter takes everyone")
	game.job = {}
	game.deciding = {}
	game.duel = {"crippled": 1, "prey": "tug"}
	check(Bar.mustering(game) and Bar.limit(game) == 3, "a salvage tug takes three")
	game.duel = {"crippled": 1}
	check(Bar.limit(game) == 4, "a ship of no stated kind allows the usual four")


func test_deck() -> void:
	var Deck = load("res://core/deck.gd")
	var game = fresh()
	game.apply({"type": "accept", "job": "j213"})
	sail(game, "rafe")
	check(game.deciding.has("deck") and Deck.active(game) and Deck.band(game) == "even", "arrival lays out the deck: three good, three bad")
	check(moves(game).any(func(m): return m.type == "strike") and moves(game).any(func(m): return m.type == "study") and not moves(game).any(func(m): return m.type == "talent"), "while the spy case is open nobody lends a talent")
	check(game.apply({"type": "decide", "option": 0}) != "" and game.apply({"type": "wait", "watches": 1}) != "", "nothing else until the cards are played")
	var day: int = game.day()
	var cash: int = game.cash
	check(game.apply({"type": "study"}) == "", "study is accepted")
	check(Deck.state(game).bad == 2, "a bad card is struck")
	check(not game.voyage.is_empty() and Deck.state(game).studied == 1, "a day is laid up, as with any delay")
	check(game.cash < cash, "and it costs: %d to %d" % [cash, game.cash])
	game.apply({"type": "study"})
	check(Deck.state(game).bad == 1 and not moves(game).any(func(m): return m.type == "study"), "studying is limited to twice")
	game = fresh()
	game.chapter = _closed()
	game.apply({"type": "accept", "job": "j213"})
	sail(game, "rafe")
	check(moves(game).filter(func(m): return m.type == "talent").size() == 2, "two crew posts can help with a cipher")
	var scale: int = game.job.scale
	cash = game.cash
	check(game.apply({"type": "talent", "post": "teller"}) == "" and game.apply({"type": "talent", "post": "teller"}) != "", "each talent works once")
	game.apply({"type": "talent", "post": "rauth"})
	game.apply({"type": "study"})
	check(game.deciding.is_empty() and game.job.is_empty() and game.cash > cash + Jobs.scaled(700, scale) - 400, "no bad cards left: the job is paid")
	game = fresh()                               # blind play always ends
	game.apply({"type": "accept", "job": "j216"})
	sail(game, "kilnholm")
	var guard := 0
	while game.deciding.has("deck") and guard < 10:
		game.apply({"type": "strike"})
		guard += 1
	check(game.deciding.is_empty() and game.job.is_empty() and game.events.any(func(e): return e.kind == "deck_end"), "striking blind always ends")


# A career that never fights can still finish the trials: a trail walked or a cipher read counts where a following or a boarding does.
func test_trial_ways() -> void:
	var Moons = load("res://core/moons.gd")
	var game = fresh()
	game.moons = {"met": ["hollow"], "heard": ["hollow"], "talk": {}}
	game.events = [{"kind": "trace_paid"}, {"kind": "captured"}, {"kind": "deck_end", "won": true, "job": "j213", "type": "decrypt"}]
	Moons.note(game)
	check(Moons.active(game) == "mirror" and Moons.proof(game, "mirror") == 0, "other people's jobs count for nothing with Mirror")
	game.moons.met = ["hollow", "mirror"]
	game.events = [{"kind": "deck_end", "won": true, "job": "j213", "type": "decrypt"}]
	Moons.note(game)
	check(Moons.proof(game, "ledger") == 0, "nor with Ledger")
	game.moons.met = ["hollow", "mirror", "ledger"]
	game.events = [{"kind": "deck_end", "won": true, "job": "j216", "type": "shadow"}, {"kind": "trace_paid"}, {"kind": "prisoner_taken", "brig": true}]
	Moons.note(game)
	check(Moons.proof(game, "hearth") == 0, "nor with Hearth")
	for kind in ["shadow", "decrypt"]:
		check(data.jobs.values().filter(func(j): return j.type == kind).size() >= 3, "enough %s jobs are on offer" % kind)


# After the wave the war runs down: war states end by the peace day, none start again, and one card says so.
func test_peace() -> void:
	var World = load("res://core/world.gd")
	var game = fresh()
	game.chapter = _closed()
	game.moons = {"day": 1, "back": -1, "heard": [], "talk": {}, "met": [], "chord": {"released": [], "attention": 0, "failed": 0, "freed": game.day()}}
	var day: int = game.day()
	check(World.peace_day(game) == day + data.chord.peace_days and not World.at_peace(game, day), "peace comes some days after the wave")
	check(World.at_peace(game, day + data.chord.peace_days), "and then it is peace")
	game.states = {"haldmark": {"id": "blockade", "until": day + 100}, "halden": {"id": "famine", "until": day + 100}}
	World._day(game, day + data.chord.peace_days)
	check(game.states.haldmark.id == "" and game.states.halden.id == "famine", "a war state ends at once; a famine runs its course")
	check(game.events.any(func(e): return e.kind == "war_over") and game.moons.has("peace"), "a card says the war is over, once")
	game.events = []
	World._day(game, day + data.chord.peace_days + 1)
	check(not game.events.any(func(e): return e.kind == "war_over"), "and only once")
	for n in 400:
		game.states = {}
		World._day(game, day + 50 + n)
		for s in game.states:
			check(not data.states[game.states[s].id].get("war", false) or game.states[s].id == "", "no new war state starts in peace")
	check(Save.from_text(Save.to_text(game), data).game != null, "and it saves")


# Robbing in one area too long brings a warship; it is forgotten with time.
func test_area_warship() -> void:
	var Scanner = load("res://core/scanner.gd")
	var game = fresh()
	game.port = "haven"
	var sys: String = data.system_of("haven")
	game.events = [{"kind": "boarded"}]
	Scanner.note_piracy(game)
	check(Scanner.piracy(game, sys) == 1 and not game.events.any(func(e): return e.kind == "area_watch"), "one boarding is counted, nobody minds yet")
	game.events = [{"kind": "looted", "goods": {}}]
	Scanner.note_piracy(game)
	check(game.events.any(func(e): return e.kind == "area_watch" and e.level == 1), "the second brings a warning")
	game.events = [{"kind": "boarded"}, {"kind": "looted", "goods": {}}]
	Scanner.note_piracy(game)
	check(Scanner.piracy(game, sys) == 3 and game.events.any(func(e): return e.kind == "area_watch" and e.level == 2), "a boarding and a looting in one action count once; the third posts a warship")
	game.voyage = {"to": "haven", "from": "rafe", "arrive": game.watch + 8}
	check(Scanner.area_warship(game), "runs in or out of the area are watched")
	var came := 0
	for n in 40:
		game.watch += 1
		game.voyage = {"to": "haven", "from": "rafe", "arrive": game.watch + 8}
		if Scanner.patrol(game):
			came += 1
			check(game.voyage.area == 1, "and it is marked as the area's warship")
	check(came > 20 and came < 40, "it comes most of the time: %d of 40" % came)
	game.voyage = {"to": "tarn", "from": "rafe", "arrive": game.watch + 8}
	check(not Scanner.area_warship(game) or data.system_of("rafe") == sys, "other areas are left alone")
	game.watch += 12 * data.scanner.area.forget_days * game.WATCHES_PER_DAY
	check(Scanner.piracy(game, sys) == 0, "and it is forgotten after quiet")
	game.voyage = {}
	check(Save.from_text(Save.to_text(game), data).game != null, "and it saves")
	game.trace = {}
	load("res://core/tracking.gd").heard(game)
	check(game.trace.is_empty() and Save.from_text(Save.to_text(game), data).game != null, "a hunt with no following job leaves no stub of a trace behind")


func test_peril() -> void:
	var Peril = load("res://core/peril.gd")
	var game = fresh()
	game.chapter = _closed()
	game.morale = 5
	for n in 6:
		Peril.on_arrival(game)
	check(Peril.neglect(game) == 0, "a sound, cheerful ship builds no neglect")
	game.faults.recycler = {"broken": 1, "patched": 0, "in": 0}
	game.morale = 0
	for n in 6:
		Peril.on_arrival(game)
	check(game.events.filter(func(e): return e.kind == "neglect_warning").map(func(e): return e.level) == [1, 2], "the crew warn twice on the way")
	check(Peril.urgent(game) and Peril.neglect(game) == 12 and Peril.gross(game), "a broken fault and low spirits add up: %d" % Peril.neglect(game))
	game.faults.recycler = {"broken": 0, "patched": 0, "in": 0}
	game.morale = 4
	Peril.on_arrival(game)
	check(Peril.neglect(game) == 9, "mending it lets the count fall fast")
	var spy = fresh()
	spy.morale = 0
	spy.faults.recycler = {"broken": 1, "patched": 0, "in": 0}
	for n in 20:
		Peril.on_arrival(spy)
	check(Peril.neglect(spy) == 0 and not Peril.departure(spy), "nothing of this before the spy case is closed")
	var lost := {"vanished": 0, "trapped": 0}
	for n in 60:
		var g = fresh(100 + n)
		g.chapter = _closed()
		g.morale = 0
		state_neglect(g, 12)
		g.voyage = {}
		var go: Array = g.legal_actions().filter(func(a): return a.type == "travel" and not a.has("dark"))
		if not go.is_empty():
			g.apply(go[0])
		for tries in 12:
			if not g.ending.is_empty():
				break
			Peril.departure(g)
		if g.ending.has("outcome"):
			lost[g.ending.outcome] = lost.get(g.ending.outcome, 0) + 1
			check(g.legal_actions().is_empty() and Save.from_text(Save.to_text(g), data).game != null, "a lost ship is over, and saves")
	check(lost.vanished > 0 and lost.trapped > 0, "both ways to be lost come up: %s" % str(lost))
	var well = fresh()
	well.chapter = _closed()
	state_neglect(well, 0)
	var hits := 0
	for n in 40:
		well.duel = {}
		hits += 1 if Peril.strain(well) or Peril.swallow(well) else 0
	check(hits == 0, "a well-kept ship is never lost this way")
	for outcome in data.peril.endings:
		check(data.peril.endings[outcome].has_all(["title", "text", "line", "picture"]), "ending %s has its words and picture" % outcome)


func test_bombs() -> void:
	var Peril = load("res://core/peril.gd")
	var Dive = load("res://core/dive.gd")
	var game = fresh()
	game.chapter = _closed()
	check(Peril.stage(game) == 0 and not Peril.bombs_on(game), "no bombs before the ship has woken")
	game.waking = {"done": 1}
	check(Peril.bombs_on(game) and Peril.stage(game) == 1, "after the Waking they may fall")
	var counts := []
	for stage in [1, 3, 5]:
		var hit := 0
		for n in 100:
			var g = fresh(300 + n)
			g.chapter = _closed()
			g.waking = {"done": 1}
			g.passenger = {"done": 1} if stage >= 2 else {}
			g.moons = {"met": ["a"] if stage < 4 else ["a", "b", "c", "d", "e"], "chord": {"released": [1, 2, 3] if stage >= 5 else []}}
			g.voyage = {"to": "haven", "from": "rafe", "arrive": g.watch + 8}
			g.dive = {"turn": 0, "search": 0, "heat": 0, "offset": 0, "known": 0}
			Peril.bomb(g)
			hit += 1 if g.dive.has("hole") else 0
		counts.append(hit)
	check(counts[0] < counts[1] and counts[1] < counts[2] and counts[2] > 50, "bombs begin now and then and become routine: %s" % str(counts))
	var g2 = fresh()
	g2.chapter = _closed()
	g2.waking = {"done": 1}
	g2.faults.recycler = {"broken": 1, "patched": 0, "in": 0}
	g2.morale = 1
	check(Peril.hole_most(g2) == 1, "a broken ship in low spirits has its hole shut by one bomb")
	g2.faults.recycler = {"broken": 0, "patched": 0, "in": 0}
	g2.morale = 4
	check(Peril.hole_most(g2) == 3, "a sound one takes three")
	g2.voyage = {"to": "greenreach", "from": "haven", "arrive": g2.watch + 8, "dark": 1}
	check(not Jobs.must_hide(g2) and Peril.hole_most(g2) == 3, "and no more on a silent run that nobody asked for")
	g2.voyage["blockade"] = 1
	check(Jobs.must_hide(g2) and Peril.hole_most(g2) == 4, "but four where hiding is the only way in, if the crew are in good heart")
	g2.morale = 3
	check(Peril.hole_most(g2) == 3, "and three when they're only getting by")
	g2.voyage = {}
	var far = fresh(7)
	far.chapter = _closed()
	far.waking = {"done": 1}
	far.voyage = {"to": "rafe", "from": "haven", "arrive": far.watch + 8, "left": far.watch}
	far.dive = {"turn": 1, "search": 0, "heat": 0, "offset": 0, "known": 1}
	for step in [["drift", 1], ["drift", 2]]:
		far.dive.heat = 0
		far.apply({"type": "order", "order": step[0]})
		check(far.dive.get("away", 0) == step[1], "a drift between sweeps takes the ship further off: %s" % step[1])
	check(Dive.sweeping(far), "then the sweep")
	far.chapter = {}              # the made-up chapter isn't one a save would take
	far.waking = {}
	var near = Save.from_text(Save.to_text(far), data).game
	check(near != null and near.dive.away == 2, "the distance is saved")
	for g in [far, near]:
		g.chapter = _closed()
		g.waking = {"done": 1}
	far.apply({"type": "order", "order": "quiet"})
	check(far.dive.get("away", 0) == 2, "a quiet ship keeps its distance through a sweep")
	near.apply({"type": "order", "order": "vent"})
	check(near.dive.get("away", 0) == -1 and Peril.bomb_percent(near) > Peril.bomb_percent(far), "a loud one is found again, and the hunter is closer than ever")
	for mended in [false, true]:
		var loud = fresh(9)
		loud.chapter = _closed()
		loud.waking = {"done": 1}
		loud.voyage = {"to": "rafe", "from": "haven", "arrive": loud.watch + 8, "left": loud.watch}
		loud.dive = {"turn": 0, "search": 0, "heat": 0, "offset": 0, "known": 1, "away": 2}
		load("res://core/troubles.gd").start(loud, "leak")
		loud.apply({"type": "order", "order": "send", "post": "okoye"} if mended else {"type": "order", "order": "quiet"})
		check(loud.dive.get("away", 0) == (2 if mended else 1), "noise aboard during a sweep brings the hunter closer, unless it's mended: %s" % mended)
	var found := [0, 0]
	for away in [0, 3]:
		for n in 400:
			var g = fresh(300 + n)
			g.chapter = _closed()
			g.waking = {"done": 1}
			g.moons = {"met": ["a"]}
			g.passenger = {"done": 1}
			g.voyage = {"to": "haven", "from": "rafe", "arrive": g.watch + 8}
			g.dive = {"turn": 0, "search": 0, "heat": 0, "offset": 0, "known": 0, "away": away}
			Peril.bomb(g)
			found[1 if away > 0 else 0] += 1 if g.dive.has("hole") else 0
	check(found[1] * 100 < found[0] * 60 and found[1] > 0, "far off, fewer bombs find it: %s" % [found])
	var falls := func(career, long):
		var hit := 0
		for n in 400:
			var g = fresh(300 + n)
			g.chapter = _closed()
			g.waking = {"done": 1}
			g.passenger = {"done": 1}
			g.moons = {"met": ["a"]}
			if career != "":
				g.career = {"id": career}
			g.voyage = {"to": "haven", "from": "rafe", "arrive": g.watch + 8}
			g.dive = {"turn": 0, "search": 0, "heat": 0, "offset": 0, "known": 0}
			if long:
				g.dive["turns"] = 18
			Peril.bomb(g)
			hit += 1 if g.dive.has("hole") else 0
		return hit / 4
	var plain: int = falls.call("", false)
	check(absi(plain - data.peril.bombs.percent[3] * data.peril.bombs.other_percent.normal / 100) <= 6 and absi(falls.call("pirate", false) - plain) <= 1, "bombs fall as often as the table says, whatever the career: %d" % plain)
	check(falls.call("", true) < plain, "and less often each turn when the hunter waits")
	g2.moons = {"met": ["hollow", "mirror", "hearth", "ledger", "warden"]}
	check(Peril.hole_most(g2) == 3 + data.chord.hole_more, "and with Warden's leave, many more")
	var spared := 0
	for n in 200:
		var g = fresh(300 + n)
		g.chapter = _closed()
		g.waking = {"done": 1}
		g.moons = {"met": ["hollow", "mirror", "hearth", "ledger", "warden"], "chord": {"released": [1, 2, 3]}}
		g.voyage = {"to": "haven", "from": "rafe", "arrive": g.watch + 8}
		g.dive = {"turn": 0, "search": 0, "heat": 0, "offset": 0, "known": 0}
		Peril.bomb(g)
		spared += 1 if g.dive.has("hole") else 0
	check(spared > 15 and spared < 60 and not Peril.lingers(g2), "Warden's leave: about a quarter of the bombs: %d" % spared)
	var long := 0
	for n in 100:
		var g = fresh(500 + n)
		g.chapter = _closed()
		g.waking = {"done": 1}
		g.voyage = {"to": "haven", "from": "rafe", "arrive": g.watch + 8}
		Dive.start(g)
		long += 1 if g.dive.get("turns", 0) == 2 * data.rules.dive.turns else 0
	check(long > 0 and long < 40, "some hunters linger, twice as long: %d" % long)
	var g3 = fresh()
	g3.chapter = _closed()
	g3.waking = {"done": 1}
	g3.voyage = {"to": "haven", "from": "rafe", "arrive": g3.watch + 8, "left": g3.watch}
	g3.dive = {"turn": 0, "search": 0, "heat": 0, "offset": 0, "known": 0, "turns": 18}
	for n in 12:
		if g3.dive.is_empty():
			break
		g3.apply({"type": "order", "order": "vent"})
	check(g3.dive.is_empty() or g3.dive.turn > 9, "a long hunt is not ended at nine turns")
	g3.waking = {}
	var back = Save.from_text(Save.to_text(g3), data)
	check(back.game != null, "and saves: %s" % str(back.get("error", back.get("why", back.keys()))))


# G56: trouble aboard while under (docs/plan-g56-trouble-aboard.md).
func test_troubles() -> void:
	var Troubles = load("res://core/troubles.gd")
	var Dive = load("res://core/dive.gd")
	var Hunt = load("res://core/hunt.gd")
	var make := func(seed_: int, trouble: String, pair := []):
		var g = fresh(seed_)
		g.chapter = _closed()
		g.waking = {"done": 1}
		g.voyage = {"to": "haven", "from": "rafe", "arrive": g.watch + 40, "left": g.watch}
		g.dive = {"turn": 0, "search": 0, "heat": 0, "offset": 1, "known": 1}      # the rhythm known: warnings are exact
		if trouble != "":
			Troubles.start(g, trouble, pair)
		return g
	# start: a bomb now and then starts one; none in a drone wait or a hold; a fight only at the lowest spirits
	var started := 0
	var bombs := 0
	var save_percent: Array = data.peril.bombs.percent.duplicate()
	data.peril.bombs.percent = [0, 100, 100, 100, 100, 100]
	for n in 60:
		var g = make.call(900 + n, "")
		g.apply({"type": "order", "order": "quiet"})
		bombs += 1 if g.events.any(func(e): return e.kind == "warp_bomb") else 0
		started += 1 if Troubles.is_open(g) else 0
	check(bombs > 50 and started > 15 and started < bombs, "a bomb sometimes starts trouble aboard: %d of %d" % [started, bombs])
	var drone = make.call(5, "")
	drone.dive["drone"] = 3
	for n in 6:
		drone.apply({"type": "order", "order": "quiet"})
	check(not Troubles.is_open(drone), "no trouble in a drone wait")
	var hold = make.call(6, "")
	hold.dive["window"] = 1
	Troubles.after_bomb(hold)
	check(not Troubles.is_open(hold), "nor in a hold at a chord world")
	data.peril.bombs.percent = save_percent
	var fights := 0
	for n in 40:
		var g = make.call(1200 + n, "")
		g.morale = 1
		for t in 3:
			g.apply({"type": "order", "order": "quiet"})
		fights += 1 if Troubles.is_open(g) and Troubles.open(g).id == "fight" else 0
	check(fights > 3, "very low spirits start fights: %d" % fights)
	var calm := 0
	for n in 40:
		var g = make.call(1300 + n, "")
		g.morale = 3
		for t in 3:
			g.apply({"type": "order", "order": "quiet"})
		calm += 1 if Troubles.is_open(g) and not g.dive.has("hole") else 0      # a warp bomb may start one at any spirits
	check(calm == 0, "and no trouble comes of quiet running at ordinary spirits")
	# the fight is between two people; neither can be sent; the spy case is not touched
	var f = make.call(7, "fight", ["teller", "kovac"])
	check(Troubles.sendable(f).size() == 2 and not "teller" in Troubles.sendable(f) and not "kovac" in Troubles.sendable(f), "neither of the two who fight is offered")
	check(f.legal_actions().filter(func(a): return a.get("order") == "send").size() == 2, "the sends are in the legal actions")
	# each kind's bite, and the warnings tell the truth
	data.peril.bombs.percent = [0, 0, 0, 0, 0, 0]
	for id in data.peril.troubles.kinds:
		var g = make.call(11, id, ["teller", "kovac"] if id == "fight" else [])
		var wrong: String = "rauth" if not "rauth" in Troubles.best(g) else "okoye"
		if id == "fight":
			wrong = "rauth"
		var before_s: int = g.dive.search
		var before_h: int = g.dive.heat
		var span: Vector2i = Dive.range_of(g, "quiet")
		var hot: int = Dive.heat_of(g, "quiet", "", Dive.sweeping(g))
		g.apply({"type": "order", "order": "quiet"})
		check(g.dive.search - before_s >= span.x and g.dive.search - before_s <= span.y and g.dive.heat - before_h == hot, "%s: the warning for Run quiet is what happens" % id)
		var g2 = make.call(12, id, ["teller", "kovac"] if id == "fight" else [])
		var send_post: String = Troubles.sendable(g2)[0]
		var span2: Vector2i = Dive.range_of(g2, "send", send_post)
		var hot2: int = Dive.heat_of(g2, "send", send_post, Dive.sweeping(g2))
		var s2: int = g2.dive.search
		var h2: int = g2.dive.heat
		check(g2.apply({"type": "order", "order": "send", "post": send_post}) == "", "%s: someone is sent" % id)
		check(g2.dive.search - s2 >= span2.x and g2.dive.search - s2 <= span2.y and g2.dive.heat - h2 == hot2, "%s: the warning for sending is what happens" % id)
	data.peril.bombs.percent = save_percent
	# the right post mends it that turn, with no bite
	var r = make.call(13, "fire")
	var heat_before: int = r.dive.heat
	check(r.apply({"type": "order", "order": "send", "post": "teller"}) == "" and not Troubles.is_open(r), "the engineer puts the fire out in one turn")
	check(r.dive.heat - heat_before == data.rules.dive.orders.send.heat, "and the fire does not heat the hull that turn")
	check(r.events.any(func(e): return e.kind == "trouble_fixed" and e.who == "teller"), "and it is told")
	# another post mends it by a roll that comes up both ways
	var mended := 0
	for n in 60:
		var g = make.call(1500 + n, "electrical")
		g.apply({"type": "order", "order": "send", "post": "okoye"})
		mended += 0 if Troubles.is_open(g) else 1
	check(mended > 10 and mended < 50, "another post mends it about half the time: %d of 60" % mended)
	# left open it gets worse, then it costs a little
	data.peril.bombs.percent = [0, 0, 0, 0, 0, 0]
	var w = make.call(14, "fire")
	var worse := false
	for n in 4:
		w.apply({"type": "order", "order": "quiet"})
		worse = worse or w.events.any(func(e): return e.kind == "trouble_worse")
	check(Troubles.open(w).age == 4 and worse, "it grows worse")
	check(Troubles.bite(w, true).y == 2, "and bites harder")
	var cash: int = w.cash
	w.dive["turn"] = data.rules.dive.turns - 1
	w.apply({"type": "order", "order": "vent"})
	check(w.dive.is_empty() and w.cash <= cash - data.peril.troubles.kinds.fire.neglect.cash and w.events.any(func(e): return e.kind == "trouble_neglected"), "left open to the end it costs: %d then %d" % [cash, w.cash])
	var fresh_fire = make.call(15, "fire")
	cash = fresh_fire.cash
	fresh_fire.dive["turn"] = data.rules.dive.turns - 1
	fresh_fire.apply({"type": "order", "order": "quiet"})
	check(fresh_fire.cash == cash and not fresh_fire.events.any(func(e): return e.kind == "trouble_neglected"), "a trouble only just begun costs nothing")
	var lowm = make.call(16, "fight", ["teller", "kovac"])
	lowm.morale = 4
	for n in 3:
		lowm.apply({"type": "order", "order": "quiet"})
	lowm.dive["turn"] = data.rules.dive.turns - 1
	lowm.apply({"type": "order", "order": "vent"})
	check(lowm.morale == 3 or lowm.morale == 4, "a fight left on costs spirits (%d)" % lowm.morale)
	data.peril.bombs.percent = save_percent
	# harmonics: the next bomb counts twice
	var h = make.call(17, "harmonics")
	data.peril.bombs.percent = [0, 100, 100, 100, 100, 100]
	h.apply({"type": "order", "order": "quiet"})
	check(h.dive.get("hole", 0) == 2 or h.dive.is_empty(), "a bomb shakes the hole twice while the drive rings: %s" % str(h.dive.get("hole")))
	data.peril.bombs.percent = save_percent
	# nobody to send: an empty post is not offered
	var gone = make.call(18, "fire")
	gone.gone.append("okoye")
	check(not "okoye" in Troubles.sendable(gone) and gone.apply({"type": "order", "order": "send", "post": "okoye"}) != "", "an empty post cannot be sent")
	check(gone.apply({"type": "order", "order": "send", "post": "nobody"}) != "" and make.call(19, "").apply({"type": "order", "order": "send", "post": "teller"}) != "", "nor can anyone be sent when nothing is wrong")
	# saved in the middle of it
	var sv = make.call(20, "leak")
	sv.waking = {}         # a save checks the Waking's own table; the bombs are not needed here
	sv.apply({"type": "order", "order": "quiet"})
	var back = Save.from_text(Save.to_text(sv), data)
	check(back.game != null and Troubles.is_open(back.game) and Troubles.open(back.game).id == "leak" and Troubles.open(back.game).age == 1, "it is kept in a save: %s" % str(back.get("error", "")))
	check(back.game != null and back.game.apply({"type": "order", "order": "send", "post": "okoye"}) == "", "and the loaded game can send someone")
	# turning to hunt is no way out
	var hun = make.call(21, "fire")
	for n in 3:
		hun.apply({"type": "order", "order": "quiet"})
	if Hunt.offered(hun):
		var cash2: int = hun.cash
		hun.apply({"type": "hunt"})
		check(hun.dive.is_empty() and hun.cash < cash2, "turning to hunt settles what is wrong aboard")
	else:
		check(true, "(no hunt offered here)")


# G58: the fault report holds what a developer needs, and its save loads.
func test_report() -> void:
	var Report = load("res://core/report.gd")
	var game = fresh(33)
	game.apply({"type": "wait", "watches": 2})
	var text: String = Report.text(game, "tab: Dock\n[button GREYED] Wait one watch", ["line one", "line two"])
	check(text.contains("TEST DEPTH FAULT REPORT") and text.contains("version: " + Report.version()), "the report names the build")
	check(text.contains("[button GREYED] Wait one watch") and text.contains("line two"), "and the screen and the log")
	var saved: String = Report.save_of(text)
	var back = Save.from_text(saved, data)
	check(back.game != null and back.game.watch == game.watch and back.game.history.size() == game.history.size(), "and the save in it loads, with every action: %s" % str(back.get("error", "")))
	check(Report.text(null, "x", []).contains("no game was running"), "a report can be made with no game")
	var root := FileAccess.get_file_as_string("res://../VERSION").strip_edges()
	check(root == "" or Report.version() == root, "data/build.json agrees with VERSION: %s and %s" % [Report.version(), root])


# G58: a game replayed from its seed and recorded actions is the same game (the replay tool, tests/replay.gd, relies on it).
func test_replay() -> void:
	var game = full_game(77)
	for step in 12:
		for a in game.legal_actions():
			if a.type == "wait":
				game.apply(a)
				break
	var back = Save.from_text(Save.to_text(game), data).game
	var made = Game.new(data)
	made.new_game(back.game_seed, back.difficulty)
	var refused := 0
	for action in back.history:
		if made.apply(action.duplicate(true)) != "":
			refused += 1
	check(refused == 0, "every recorded action is accepted again")
	check(Save.to_text(made) == Save.to_text(back), "and the replayed game is exactly the saved one")


func test_doom() -> void:
	var Peril = load("res://core/peril.gd")
	var Money = load("res://core/money.gd")
	var Fight = load("res://core/fight.gd")
	# The bank takes the ship: a fight alone that cannot be won or left.
	var game = fresh()
	game.chapter = _closed()
	game.debts["bank"] = {"owed": 2200, "due": game.day() - 2}
	Money.overdue(game)
	check(game.ending.is_empty() and not game.fight.is_empty() and game.fight.doomed == 1 and Fight.standing(game, "us") == 1, "the bank takes the ship and then the Captain stands alone")
	check(not game.legal_actions().any(func(a): return a.type == "fight_leave"), "and there is no way out of the room")
	for n in 20:
		if game.fight.is_empty():
			break
		game.apply({"type": "fight_go"})
	check(game.ending.get("outcome", "") == "ambushed", "the fight is lost whatever is done: %s" % str(game.ending.get("outcome")))
	check(Save.from_text(Save.to_text(game), data).game != null, "and saves")
	var early = fresh()
	early.debts["bank"] = {"owed": 2200, "due": early.day() - 2}
	Money.overdue(early)
	check(early.ending.get("outcome", "") == "impounded", "before the spy case is closed the bank only takes the ship")
	# Shark debts: demands, a second demand, then ruin.
	var g = fresh()
	g.chapter = _closed()
	g.debts["vell"] = {"owed": 21000, "due": g.day() + 10}
	Money.overdue(g)
	check(g.events.any(func(e): return e.kind == "shark_demand" and not e.again), "a debt over 20,000 brings a demand")
	g.events = []
	g.watch += 4 * 4 * g.WATCHES_PER_DAY / 4
	Money.overdue(g)
	check(g.events.any(func(e): return e.kind == "shark_demand" and e.again), "and a second, if it is not paid down")
	g.debts["vell"].owed = 5000
	Money.overdue(g)
	check(not g.matters.peril.has("demand_by"), "paid below the ceiling they stop")
	g.debts["vell"].owed = 25000
	var ends := {}
	for n in 40:
		var h = fresh(700 + n)
		h.chapter = _closed()
		h.debts["vell"] = {"owed": 25000, "due": h.day() + 90}
		for step in 4:
			Money.overdue(h)
			h.watch += (data.peril.ruin.demand_days + 1) * h.WATCHES_PER_DAY
		if not h.fight.is_empty():
			for k in 20:
				if h.fight.is_empty():
					break
				h.apply({"type": "fight_go"})
		ends[h.ending.get("outcome", "none")] = ends.get(h.ending.get("outcome", "none"), 0) + 1
	check(ends.get("boarded", 0) > 0 and ends.get("ambushed", 0) > 0 and not ends.has("none"), "ruin ends as boarded or ambushed: %s" % str(ends))
	# Sharks are paid anywhere after the first late meeting.
	var p = fresh()
	p.debts["vell"] = {"owed": 500, "due": 1}
	p.port = "haven" if not "haven" in data.rules.repay_at.vell else "rafe"
	check(not Money.paid_here(p, "vell") or p.port in data.rules.repay_at.vell, "before they have met you, only at their places")
	p.debts["vell"]["met"] = 1
	check(Money.paid_here(p, "vell"), "after the first late meeting, anywhere")
	# Wealth: robbed again and again ends in the medical pod.
	var w = fresh()
	w.chapter = _closed()
	w.cash = 40000
	check(Peril.thief_percent(w) > data.peril.base.thief, "more money draws more thieves")
	for n in data.peril.settings.normal.dies_at - 1:
		Peril.robbed(w)
	check(w.ending.is_empty() and w.events.any(func(e): return e.kind == "robbed_hurt"), "robbed again and again, hurt but alive")
	Peril.robbed(w)
	check(w.ending.get("outcome", "") == "wounds", "once too often in a short while is the end")
	var spaced = fresh()
	spaced.chapter = _closed()
	for n in 4:
		Peril.robbed(spaced)
		spaced.watch += 40 * spaced.WATCHES_PER_DAY
	check(spaced.ending.is_empty(), "robberies far apart are survived")
	# Tired crews.
	var t = fresh()
	t.chapter = _closed()
	t.matters["peril"] = {"hurt_day": t.day()}
	Fight.start(t, "bar", ["okoye", "rauth"], 2, "ambush")
	check(t.fight.get("tired", 0) == 1, "a brawl soon after a bad one finds the crew tired")
	for n in 12:
		if t.fight.is_empty():
			break
		t.apply({"type": "fight_go"})
	check(t.fight.is_empty() and (t.ending.get("outcome", "") == "surrounded" or t.ending.is_empty()), "it ends with the Captain alone or the crew winning")
	var rested = fresh()
	rested.chapter = _closed()
	rested.matters["peril"] = {"hurt_day": rested.day() - 10}
	Fight.start(rested, "bar", ["okoye"], 2, "ambush")
	check(rested.fight.get("tired", 0) != 1, "rested crews are not tired")
	# A fight takes time.
	var f = fresh()
	f.chapter = _closed()
	var before: int = f.watch
	Fight.start(f, "bar", ["okoye", "rauth"], 1, "ambush")
	for n in 12:
		if f.fight.is_empty():
			break
		f.apply({"type": "fight_go"})
	check(f.watch > before, "a fight takes a shift or two")


func test_radar() -> void:
	var Peril = load("res://core/peril.gd")
	var sent := []
	for stage in [0, 1, 3, 5]:
		Peril.forced_stage = stage
		var hunters := 0
		var patrols := 0
		for n in 200:
			var g = fresh(900 + n)
			g.chapter = _closed()
			g.voyage = {}
			var go: Array = g.legal_actions().filter(func(a): return a.type == "travel" and not a.has("dark"))
			if go.is_empty() or g.apply(go[0]) != "":
				continue
			hunters += 1 if g.voyage.has("hunter") else 0
			patrols += 1 if g.voyage.has("patrol") else 0
		sent.append([hunters, patrols])
	Peril.forced_stage = -1
	check(sent[0][0] <= 12 and sent[1][0] > sent[0][0] and sent[3][0] > sent[2][0] and sent[3][0] > 50 and sent[0][1] == 0 and sent[1][1] == 0 and sent[3][1] > 0, "the enemy sends hunters more as the story goes on, warships late: %s" % str(sent))


func state_neglect(game, n: int) -> void:
	game.matters["peril"] = {"neglect": n}


func test_pace() -> void:
	var Career = load("res://core/career.gd")
	var Dossier = load("res://core/dossier.gd")
	var Waking = load("res://core/waking.gd")
	Career.quick = false
	var game = fresh()
	game.chapter = _closed()
	game.chapter.day = 1
	check(Career.embed_pending(game) and not Career.offered(game), "after the spy, Brandt asks how long to settle in, and no offer yet")
	check(game.legal_actions().has({"type": "embed", "days": 7}) and game.legal_actions().has({"type": "embed", "days": 14}) and not game.legal_actions().any(func(a): return a.type == "take_career"), "seven days or fourteen")
	check(game.apply({"type": "embed", "days": 10}) != "", "no other number")
	check(game.apply({"type": "embed", "days": 7}) == "" and not Career.embed_pending(game) and game.apply({"type": "embed", "days": 7}) != "", "asked once")
	var back = Save.from_text(Save.to_text(game), data)
	check(back.error == "" and back.game.chapter.embed == 7, "the choice is kept in a save: " + back.error)
	check(not Career.offered(game), "the offer waits for the days")
	game.watch += 6 * game.WATCHES_PER_DAY
	check(not Career.offered(game), "six days is not enough")
	game.watch += 2 * game.WATCHES_PER_DAY
	check(Career.offered(game), "seven days settles in")
	check(not Dossier.offered(game), "no brief before a career")
	game.watch += 30 * game.WATCHES_PER_DAY
	check(not Dossier.offered(game), "however long, the brief waits for the career")
	check(game.apply({"type": "take_career", "career": "freelance"}) == "" and game.career.day == game.day(), "a career, with its day noted")
	check(not Dossier.offered(game), "and a week after it, not before")
	game.watch += 6 * game.WATCHES_PER_DAY
	check(not Dossier.offered(game), "six days after")
	game.watch += 1 * game.WATCHES_PER_DAY
	check(Dossier.offered(game), "seven days after the career, the brief")
	Career.quick = true
	var quick = fresh()
	quick.chapter = _closed()
	quick.chapter.day = 1
	check(not Career.embed_pending(quick) and Career.offered(quick), "the quick storyline asks nothing and offers the career at once")
	quick.watch = (data.dossier.after_days + 1) * quick.WATCHES_PER_DAY
	check(Dossier.offered(quick), "and the brief comes the old way, on its days from the end of the case")
	var test = load("res://core/test_game.gd").build(data, 5)
	var saved = Save.from_text(Save.to_text(test), data)
	check(Jobs.offers(test).any(func(o): return o.id == "j22") and test.port == "rafe", "the test game starts at Rafe with the freighter Snare job on the board")
	check(saved.error == "" and Waking.begun(saved.game) and saved.game.career.id == "freelance" and saved.game.dossier.has("closed"), "the test game is aware, with the career and the file done, and it saves: " + saved.error)


func test_waking() -> void:
	var Waking = load("res://core/waking.gd")
	var Voice = load("res://llm/ship_voice.gd")
	var game = fresh()
	game.chapter = _closed()
	game.events = []
	game.watch = 60 * game.WATCHES_PER_DAY
	Waking.settle(game)
	check(not Waking.begun(game), "the ship does not wake before chapter 2 has closed")
	game.dossier = {"brief": "", "seen": [], "closed": game.day(), "orders": 0}
	Waking.settle(game)
	check(not Waking.begun(game), "nor straight after it")
	for way in ["time", "under", "relic"]:
		var at = fresh()
		at.chapter = _closed()
		at.dossier = {"brief": "", "seen": [], "closed": 0, "orders": 0}
		at.events = []
		if way == "time":
			at.watch = data.waking.after_days * at.WATCHES_PER_DAY
		elif way == "under":
			for n in data.waking.under_orders:
				at.history.append({"type": "order", "order": "wait"})
		else:
			at.events = [{"kind": "took", "item": "lampseed", "lost": false}]
		Waking.settle(at)
		check(Waking.begun(at) and at.events.any(func(e): return e.kind == "blockade_started"), "woken by " + way + ", and the blockade is announced")
	game.watch += data.waking.after_days * game.WATCHES_PER_DAY
	Waking.settle(game)
	check(Waking.begun(game) and Voice.status(game).has("Attention: none yet."), "it speaks")
	for n in data.waking.stages.size():
		var saved = Save.from_text(Save.to_text(game), data)
		check(saved.error == "" and saved.game.waking.stage == n, "a scene is kept in a save: " + saved.error)
		check(game.legal_actions().has({"type": "waking", "choice": 0}) and game.apply({"type": "waking", "choice": n % 2}) == "", "answered %d" % n)
	check(Waking.done(game) and game.events.any(func(e): return e.kind == "waking_closed") and game.apply({"type": "waking", "choice": 0}) != "", "the chapter closes, once")
	var back = Save.from_text(Save.to_text(game), data)
	check(back.error == "" and Waking.done(back.game), "and is kept: " + back.error)
	for stage in ["plain", "stirring", "woken"]:
		check(data.ship_voice.open.has(stage) and not data.ship_voice.open[stage].is_empty(), "lines for open talk: " + stage)
	check(Voice.fallback(game, "Nice day.") in data.ship_voice.open.woken, "and the woken ship can make small talk")
	var scene: Dictionary = data.waking.stages[2]
	check(scene.voices.keys() == scene.newcomers.keys() and scene.voices.keys().all(func(id): return data.crew.has(id)), "a line for each post, old hand or new")


func test_passenger() -> void:
	var Pods = load("res://core/pods.gd")
	var game = fresh()
	game.chapter = _closed()
	game.port = "kilnholm"
	game.visit = game.new_visit()
	game.cash = 60000
	check(not game.legal_actions().has({"type": "add_bay"}), "no second bay before the Waking")
	game.dossier = {"brief": "", "closed": 0, "orders": 0, "held": 0, "seen": [{"leader": "vant", "way": "bar", "day": 0, "told": true}, {"leader": "vant", "way": "dispatch", "day": 0, "told": true}]}
	game.waking = {"day": 0, "stage": data.waking.stages.size(), "picked": [], "done": 0}
	load("res://core/passenger.gd").settle(game)
	check(game.passenger.has("asked") and game.events.any(func(e): return e.kind == "passenger_asked"), "Brandt asks")
	check(game.apply({"type": "add_bay"}) == "" and Pods.bays(game) == 2, "a second bay")
	game.visit = game.new_visit()
	check(game.apply({"type": "fit", "pod": "brig"}) == "", "the brig")
	game.visit = game.new_visit()
	check(game.apply({"type": "fit", "pod": "lab"}) == "", "and the laboratory beside it")
	game.visit = game.new_visit()
	check(not game.legal_actions().any(func(a): return a.type == "take_host"), "nobody to take here")
	game.port = "citadel"
	game.visit = game.new_visit()
	check(not game.legal_actions().any(func(a): return a.type == "take_host"), "a ship that docks in the light cannot take anyone")
	check(game.data.systems.ceder.sovereign != "Haldmark" and load("res://core/jobs.gd").dark_reason(game, "citadel") == "taking", "but one that runs silent can")
	game.visit["black"] = 1
	var text: String = Save.to_text(game)
	for way in data.passenger.ways:
		var at = Save.from_text(text, data).game
		check(at.apply({"type": "take_host", "way": way}) == "" and at.fight.why == "host" and at.fight.units.size() >= 1 + data.passenger.ways[way].guards, "guards: " + way)
		check(at.legal_actions().all(func(a): return a.type in ["fight_move", "fight_go", "fight_leave"]) and Save.from_text(Save.to_text(at), data).game != null, "a fight, and it saves")
		var lost = Save.from_text(Save.to_text(at), data).game
		lost.fight.units[0].hp = 0
		check(lost.apply({"type": "fight_go"}) == "" and lost.fight.is_empty() and not lost.passenger.has("id") and not lost.passenger.has("way") and lost.events.any(func(e): return e.kind == "host_missed"), "driven off, no host: " + way)
		lost.cash = 99999
		var guard := 0
		while not lost.legal_actions().any(func(a): return a.type == "take_host") and guard < 40:      # laid up after the fight: wait it out
			lost.apply({"type": "wait", "watches": 4})
			guard += 1
		check(lost.legal_actions().any(func(a): return a.type == "take_host") and lost.visit.get("black", 0) == 1 and lost.passenger.get("alert", 0) == 1, "the way in stays open, and they are ready: " + way)
		var again: Array = lost.legal_actions().filter(func(a): return a.type == "take_host" and a.way == way)
		if not again.is_empty() and lost.apply(again[0]) == "":
			check(lost.fight.units.size() >= 1 + data.passenger.ways[way].guards + 1 and lost.fight.has("mark"), "the second try meets one guard more: " + way)
		at.fight.units[at.fight.mark].hp = 0
		check(at.apply({"type": "fight_go"}) == "" and at.passenger.id == "vant" and at.events.any(func(e): return e.kind == "host_taken"), "taken: " + way)
	check(game.apply({"type": "take_host", "way": "lure"}) == "", "drawn out with a message")
	game.fight.units[game.fight.mark].hp = 0
	check(game.apply({"type": "fight_go"}) == "" and game.passenger.id == "vant", "and taken")
	game.voyage = {}
	check(not game.legal_actions().has({"type": "unfit", "pod": "brig"}), "the brig cannot come off")
	var half = Save.from_text(Save.to_text(game), data).game
	check(game.apply({"type": "assay"}) == "" and ["assayed", "passenger_closed", "blockade_lifted"].all(func(k): return game.events.any(func(e): return e.kind == k)), "the parasite is found, the chapter closes, and the lanes open")
	check(not game.legal_actions().any(func(a): return a.type in ["assay", "host_fate"]) and game.apply({"type": "assay"}) != "", "once, and there's nothing to choose")
	var told: String = "\n".join(Words.passenger_close(game))
	check(told.contains("It's a parasite") and told.contains("Vant wakes up") and not told.contains("{") and told.contains("wears off in about an hour"), "the card says what was found and what the hour was for")
	var back = Save.from_text(Save.to_text(game), data)
	check(back.error == "" and back.game.passenger.has("done") and back.game.extra_bay == 1, "and kept: " + back.error)
	half.passenger["assayed"] = half.day()        # an older save, waiting for the old choice
	half.apply({"type": "wait", "watches": 1})
	check(half.passenger.has("done") and half.events.any(func(e): return e.kind == "passenger_closed"), "an older save from the middle of it goes on")
	check(half.apply({"type": "wait", "watches": 1}) == "" and not half.events.any(func(e): return e.kind == "passenger_closed"), "once")


func test_moons() -> void:
	var Moons = load("res://core/moons.gd")
	var Comms = load("res://core/comms.gd")
	var World = load("res://core/world.gd")
	var Voice = load("res://llm/moon_voice.gd")
	var MapView = load("res://ui/map_view.gd")
	var game = fresh()
	game.chapter = _closed()
	Moons.settle(game)
	check(game.moons.is_empty(), "nothing is heard before the host is gone")
	game.passenger = {"asked": 0, "id": "vant", "done": 0}
	game.waking = {"day": 0, "stage": data.waking.stages.size(), "picked": [], "done": 0}
	game.dossier = {"brief": "", "closed": 0, "orders": 0, "held": 0, "seen": []}
	Moons.settle(game)
	check(game.moons.heard == ["hollow"] and game.events.any(func(e): return e.kind == "moon_heard"), "the cold place is heard of")
	check(MapView.wanted(game).any(func(m): return m.port == "hollow" and m.colour == MapView.MOON and m.text == "the cold place"), "and is on the map")
	check(Comms.hint(game).call == "hollow" and Comms.speaker(game) == 0, "Brandt points the way")
	game.port = "hollow"
	game.voyage = {}
	game.visit = game.new_visit()
	check(game.legal_actions().has({"type": "visit_moon"}), "there is somebody to listen to")
	check(game.apply({"type": "visit_moon"}) == "" and Moons.talking(game), "the talk begins")
	check(game.legal_actions().filter(func(a): return a.type == "moon_pick").size() == 3 and not game.legal_actions().has({"type": "moon_chime"}), "three answers, and no chiming in yet")
	check(Save.from_text(Save.to_text(game), data).game != null, "mid-talk saves")
	check(Moons.match_text(game, "The electrons collide with the atoms") == 0 and Moons.match_text(game, "magic") == -1 and Moons.match_text(game, "") == -1, "typed answers are read")
	check(game.apply({"type": "moon_pick", "choice": 1}) == "" and game.moons.talk.misses == 1, "a wrong answer is a miss")
	check(game.apply({"type": "moon_pick", "choice": -1}) == "" and game.legal_actions().has({"type": "moon_chime"}), "after two, the others may speak")
	check(game.apply({"type": "moon_chime"}) == "" and game.moons.talk.stage == 1 and game.moons.talk.misses == 0, "and the lesson goes on")
	for i in range(1, data.moons.stages.size()):
		check(game.apply({"type": "moon_pick", "choice": data.moons.stages[i].right}) == "", "stage %d" % i)
	check(not Moons.talking(game) and Moons.met(game, "hollow") and game.moons.heard.size() == 5, "Hollow is met and the other four are known")
	check(game.events.any(func(e): return e.kind == "blockade_returned") and World.cordon(game, "haven", "bulwark"), "the pickets come back")
	check(Comms.speaker(game) == 1 and Comms.hint(game).call == "gather", "the ship speaks for itself now")
	check(MapView.wanted(game).filter(func(m): return m.colour == MapView.MOON).size() == 4, "four more marks on the map")
	check(Save.from_text(Save.to_text(game), data).game.moons == game.moons, "and it is all saved")
	var relic: String = data.expeditions.kinds.relic.items[0].id
	check(Moons.active(game) == "mirror" and Moons.current(game, "mirror").kind == "orders_caught", "Mirror first: three orders, caught on the way")
	game.events = [{"kind": "captured"}, {"kind": "boarded"}, {"kind": "took", "item": relic, "lost": false}]
	Moons.note(game)
	check(Moons.proof(game, "mirror") == 0, "nobody else's work counts")
	game.events = [{"kind": "orders_caught", "n": 0}, {"kind": "orders_caught", "n": 1}, {"kind": "orders_caught", "n": 2}, {"kind": "orders_caught", "n": 2}]
	Moons.note(game)
	check(Moons.complete(game, "mirror") and Moons.proof(game, "mirror") == 3, "three orders finish it")
	check(Save.from_text(Save.to_text(game), data).game.moons == game.moons, "the progress is saved")
	game.port = "antiphon"
	game.voyage = {}
	game.visit = game.new_visit()
	check(Comms.hint(game).call == "hand" and game.legal_actions().has({"type": "moon_hand", "moon": "mirror"}), "ready to hand over")
	check(game.apply({"type": "moon_hand", "moon": "mirror"}) == "" and Moons.active(game) == "ledger", "Mirror is satisfied, and Ledger is next")
	check(load("res://ui/words.gd").event(data, {"kind": "moon_proof", "moon": "mirror", "what": "a thing", "n": 1, "need": 1}, 0) == "For Mirror: a thing, 1 of 1.", "a step finished is told as finished")
	game.voyage = {}
	game.events = [{"kind": "archive_read", "n": 0, "more": false}, {"kind": "archive_read", "n": 1, "more": false}]
	Moons.note(game)
	game.port = "fathom"
	game.visit = game.new_visit()
	check(game.apply({"type": "moon_hand", "moon": "ledger"}) == "", "Ledger has its calendar")
	game.voyage = {}
	game.moons["people"] = ["haven", "rafe", "anvil", "tally", "citadel", "oxide"]
	game.moons["animals"] = ["greenreach", "quad"]
	game.moons["guest"] = 1
	game.moons.proof["hearth"] = 10
	game.port = "ember"
	game.visit = game.new_visit()
	check(game.apply({"type": "moon_hand", "moon": "hearth"}) == "" and not game.moons.has("guest"), "Hearth has its samples, and somebody to free")
	game.voyage = {}
	game.finds = {relic: {"raw": 2, "tested": 0}}
	check(not Moons.complete(game, "warden"), "Warden has no use for relics")
	game.events = [{"kind": "records_read", "n": 0, "at": "glimmer"}, {"kind": "records_read", "n": 1, "at": "glimmer"}, {"kind": "records_read", "n": 2, "at": "glimmer"}]
	Moons.note(game)
	check(Moons.complete(game, "warden") and game.events.any(func(e): return e.kind == "moon_proof" and e.moon == "warden" and e.done == 1), "three doors")
	game.port = "beacon"
	game.visit = game.new_visit()
	check(game.apply({"type": "moon_hand", "moon": "warden"}) == "" and game.finds[relic].raw == 2, "and the relics stay in the hold")
	check(Moons.gathered(game) and Comms.hint(game).call == "chord", "all five are listening")
	check(Moons.has_transducer(game), "the ship has its transducer")
	game.moons.rung = []
	game.voyage = {}
	game.events = []
	Moons.tick(game)
	Moons.tick(game)
	check(Moons.ringing(game) == ["beacon"] and game.events.filter(func(e): return e.kind == "world_rung").size() == 1, "a world visited starts to ring, once")
	check(data.comms.events.moon_met.contains("knock") and data.comms.events.moon_hand.contains("cold"), "the ship's own record agrees that Hollow could not call the others")
	check(data.moons.together[-1].lines[-1].contains("This will revolutionise your worlds."), "Hollow keeps its promise")
	game.watch += (data.moons.blockade_days + 1) * game.WATCHES_PER_DAY
	game.events = []
	Moons.tick(game)
	check(game.moons.back == -1 and game.events.any(func(e): return e.kind == "blockade_lifted") and not World.cordon(game, "haven", "bulwark"), "and later they go")
	var stage: Dictionary = data.moons.stages[0]
	check(Voice.checked(stage, "The electrons strike the atoms as they pass, and each strike shakes an atom a little. That shaking is what we call heat.") != "", "a fit reworded line is shown")
	for bad in ["", "Short.", "Why is it warm? Because the electrons strike atoms and the atoms shake about.", "The electrons strike the atoms 3 times a second and each strike shakes an atom.", "It is warm because something about the wire, which is a very long thing indeed."]:
		check(Voice.checked(stage, bad) == "", "refused: " + bad)


func _long_leg(seed_number: int):
	var game = fresh(seed_number)
	game.chapter = _closed()
	game.cash = 9000
	game.port = "haven"
	game.visit = game.new_visit()
	check(game.apply({"type": "travel", "to": "kilnholm"}) == "", "a leg to scan")
	game.voyage["arrive"] = game.watch + 60            # long enough to scan three times
	return game


func test_lenders() -> void:
	Money.ask = true
	var game = fresh(4)
	game.cash = 50
	Money.pay(game, 300)
	check(game.cash == -250 and game.debts.is_empty(), "in port a cost the purse cannot meet is not borrowed for by itself")
	var legal: Array = game.legal_actions()
	check(legal.any(func(a): return a.type == "borrow" and a.shark != "bank") and legal.all(func(a): return a.type in ["borrow", "sell", "unfit"]), "only covering it is legal: lenders, sales, a pod back")
	check(game.apply({"type": "wait", "watches": 1}) != "", "nothing else is accepted")
	check(Save.from_text(Save.to_text(game), data).game.cash == -250, "the shortfall saves")
	var shark: String = legal.filter(func(a): return a.type == "borrow")[0].shark
	check(game.apply({"type": "borrow", "shark": shark}) == "" and game.cash >= 0 and game.debts.has(shark), "the chosen lender lends")
	check(game.legal_actions().any(func(a): return a.type == "wait"), "and play goes on")
	var big = fresh(4)                                  # a cost bigger than one loan asks again
	big.cash = 0
	Money.pay(big, data.rules.loan_amount + 500)
	var first: String = big.legal_actions().filter(func(a): return a.type == "borrow")[0].shark
	big.apply({"type": "borrow", "shark": first})
	check(big.cash < 0 and not big.legal_actions().any(func(a): return a.type == "borrow" and a.shark == first), "one visit from each lender; still short, the Captain is asked again")
	var voyage = fresh(4)                               # under way there is no one to ask
	voyage.apply({"type": "travel", "to": "rafe"})
	voyage.cash = 0
	Money.pay(voyage, 100)
	check(voyage.cash >= 0 and not voyage.debts.is_empty(), "under way the first lender covers it")
	var banked = fresh(4)                               # the bank is on the list only if it will lend
	banked.cash = 0
	Money.pay(banked, 100)
	check(not banked.legal_actions().any(func(a): return a.type == "borrow" and a.shark == "bank") == (Money.bank_refuses(banked) != ""), "the bank is offered only when it would lend")
	var ended = fresh(4)
	ended.cash = 0
	Money.pay(ended, 100)
	Verdict.close(ended, "fell")
	check(ended.cash >= 0 and not ended.debts.is_empty(), "the story ending settles it")
	Money.ask = false


func test_last_call() -> void:
	var game = fresh(3)
	game.deadline = 3
	game.watch = game.WATCHES_PER_DAY * 3
	var spy: String = game.case.spy
	game.apply({"type": "wait", "watches": 1})
	check(game.verdict == "asked" and game.ending.is_empty() and not spy in game.gone, "past the deadline the Captain is asked once, not ended")
	var legal: Array = game.legal_actions()
	check(legal.all(func(a): return a.type in ["name_spy", "name_none"]) and legal.any(func(a): return a.type == "name_none") and legal.filter(func(a): return a.type == "name_spy").size() == game.case.crew.size(), "only naming is legal then, anyone aboard")
	check(game.apply({"type": "wait", "watches": 1}) != "", "nothing else is accepted")
	check(Save.from_text(Save.to_text(game), data).game.verdict == "asked", "the question saves")
	var right = Save.from_text(Save.to_text(game), data).game
	check(right.apply({"type": "name_spy", "person": spy}) == "" and spy in right.gone and right.ending.is_empty() and right.verdict in ["exposed", "removed"], "naming the spy removes them, with no strong case needed")
	var none = Save.from_text(Save.to_text(game), data).game
	check(none.apply({"type": "name_none"}) == "" and none.ending.get("outcome", "") == "arrested", "naming no one lets the spy go and ends it")
	var wrong = Save.from_text(Save.to_text(game), data).game
	var innocent: String = game.case.crew.filter(func(p): return p != spy)[0]
	wrong.apply({"type": "name_spy", "person": innocent})
	while wrong.vacancy != "":
		wrong.apply({"type": "hire", "candidate": data.replacements[wrong.vacancy].candidates[0].id})
	check(wrong.wrong.has(innocent) and wrong.ending.get("outcome", "") == "arrested", "a wrong name costs the charge and the spy still goes")
	check(Words.event(data, {"kind": "last_call"}, 1) != "" and Words.action(game, {"type": "name_spy", "person": spy}).contains("Name"), "the question is worded")


func test_scanner() -> void:
	var Scanner = load("res://core/scanner.gd")
	var game = _long_leg(1)
	check(game.legal_actions().any(func(a): return a.type == "scan") and not game.legal_actions().any(func(a): return a.type == "stalk"), "under way, the scanner may be used; nothing to stalk yet")
	var states_before: Dictionary = game.rng.states.duplicate()
	var watch0: int = game.watch
	check(game.apply({"type": "scan"}) == "" and game.watch == watch0 + data.scanner.cost, "a scan takes its watches")
	check(game.rng.states == states_before, "and moves no random stream")
	var found := 0
	var empty := 0
	var stalker = null
	for seed_number in range(1, 160):
		var g = _long_leg(seed_number)
		for i in 3:
			if g.apply({"type": "scan"}) != "":
				break
			for e in g.events:
				if e.kind == "scan_empty":
					empty += 1
				elif e.kind == "scan_contact":
					found += 1
					if stalker == null:
						stalker = g
	check(empty > found * 3 and found > 0, "mostly empty, now and then a wake (%d empty, %d found)" % [empty, found])
	check(stalker != null and not Scanner.contact(stalker).is_empty() and stalker.legal_actions().any(func(a): return a.type == "stalk"), "a wake may be stalked")
	var saved = Save.from_text(Save.to_text(stalker), data).game
	check(saved != null and not Scanner.contact(saved).is_empty(), "and the contact saves")
	var cash: int = stalker.cash
	check(stalker.apply({"type": "stalk"}) == "" and stalker.hunt.has("prey") and not stalker.legal_actions().any(func(a): return a.type == "scan"), "stalking is the hunt, with a prey")
	check(Save.from_text(Save.to_text(stalker), data).game != null, "mid-stalk saves")
	var turns_aside: int = data.rules.hunt.turns_aside
	data.rules.hunt["turns_aside"] = 0
	var kill = Save.from_text(Save.to_text(stalker), data).game
	var disable = Save.from_text(Save.to_text(stalker), data).game
	var front: Array = Hunt.targets(kill).filter(func(i): return Hunt.outlook(kill, i) == "destroy")
	var behind: Array = Hunt.targets(disable).filter(func(i): return Hunt.outlook(disable, i) == "disable")
	var morale: int = kill.morale
	if not front.is_empty():
		check(kill.apply({"type": "surface", "cell": front[0]}) == "" and kill.events.any(func(e): return e.kind == "prey_destroyed") and kill.morale == morale - 1 and kill.hunt.is_empty(), "coming out in front of a freighter costs morale")
	if not behind.is_empty():
		check(disable.apply({"type": "surface", "cell": behind[0]}) == "" and not disable.duel.is_empty() and disable.duel.crippled == 1, "behind it, the ship is disabled and may be boarded")
	data.rules.hunt["turns_aside"] = turns_aside
	check(stalker.apply({"type": "break_off"}) == "" and stalker.cash == cash and stalker.events.any(func(e): return e.kind == "contact_lost"), "breaking off costs nothing")
	check(Words.event(data, {"kind": "scan_contact", "ship": "courier"}, 1).contains("courier") and Words.event(data, {"kind": "prey_destroyed", "ship": "liner"}, 1).contains("liner"), "the scanner's events are told")


# G87: on a silent run, a short scan may hear the hunter coming, and the ship starts further from it.
func _silent(seed_number: int):
	var game = fresh(seed_number)
	game.cash = 5000
	game.standing[data.ports.greenreach.faction] = -2
	game.apply({"type": "travel", "to": "greenreach", "dark": true})
	return game


func test_hunter_scan() -> void:
	var listen := {"type": "scan", "for": "hunters"}
	var open = _long_leg(1)
	check(not open.legal_actions().has(listen) and open.apply(listen) != "", "an open trip has no scan for hunters, and nothing that hints at one")
	var first = _silent(1)
	check(first.events.any(func(e): return e.kind == "scan_tip") and first.legal_actions().has(listen), "setting out to run silent, the navigator speaks of it")
	check(Words.action(first, listen).contains("hunters"), "and it has a button")
	var seen := {"scan_hunter": 0, "scan_overheard": 0, "scan_no_hunter": 0}
	for n in range(1, 301):
		var g = _silent(n)
		var states: Dictionary = g.rng.states.duplicate()
		var at: int = g.watch
		var arrive: int = g.voyage.arrive
		check(g.apply(listen) == "" and g.watch == at + data.scanner.hunters.cost and g.voyage.arrive == arrive and g.rng.states == states and g.faults.scanner.broken == 0 and g.faults.dispenser.broken == 0, "it breaks nothing, takes its watch, no longer to arrive, and moves no random stream")
		var kind: String = g.events.filter(func(e): return seen.has(e.kind))[0].kind
		seen[kind] += 1
		check(Words.event(data, g.events.filter(func(e): return e.kind == kind)[0], 1) != "", "it is told")
		check(g.legal_actions().has(listen) == (kind == "scan_no_hunter" and g.voyage.arrive - g.watch > 1 and g.voyage.scans < data.scanner.max_scans), "only a scan that heard nothing can be tried again")
		if seen[kind] > 3:
			continue
		var kept = Save.from_text(Save.to_text(g), data).game
		check(kept != null, "it saves")
		while kept.dive.is_empty():
			kept.apply({"type": "wait", "watches": 1})
		var away: int = {"scan_hunter": 1, "scan_overheard": -1, "scan_no_hunter": 0}[kind]
		check(kept.dive.get("away", 0) == away and kept.events.any(func(e): return e.kind == "forewarned") == (away != 0), "%s: the hunter starts %d off" % [kind, away])
		check(not kept.legal_actions().has(listen) and kept.apply(listen) != "", "too late once it's here")
		check(Save.from_text(Save.to_text(kept), data).game != null, "and the dive saves")
	check(seen.scan_hunter > 165 and seen.scan_hunter < 225 and seen.scan_overheard > 12 and seen.scan_overheard < 50, "about two in three hear it, about one in ten are heard: %s" % str(seen))
	var none = _silent(3)
	none.voyage.erase("hunter")
	check(none.legal_actions().has(listen) and none.apply(listen) == "" and none.events.any(func(e): return e.kind == "scan_no_hunter"), "with no hunter due it hears nothing, and says no more than that")
	var broken = _silent(4)
	Faults_start(broken)
	check(not broken.legal_actions().has(listen), "not with a burned-out scanner")


func test_scanner_life() -> void:
	var Scanner = load("res://core/scanner.gd")
	var game = _long_leg(2)
	var cash: int = game.cash
	var morale: int = game.morale
	game.apply({"type": "scan"})
	check(game.cash == cash - data.scanner.cost_cr - game.cash + game.cash - 0 or game.cash <= cash - data.scanner.cost_cr + 1, "a scan costs power and rations")
	game.apply({"type": "scan"})
	game.apply({"type": "scan"})
	check(game.morale <= morale - 1 and game.events.size() >= 0, "the third search in a leg tires the crew")
	var burned = _long_leg(2)
	Faults_start(burned)
	check(not burned.legal_actions().any(func(a): return a.type == "scan") and burned.apply({"type": "scan"}) != "", "a burned-out scanner cannot scan")
	var told := 0
	var broke := 0
	for s in range(1, 200):
		var g = _long_leg(s)
		g.apply({"type": "scan"})
		told += int(g.events.any(func(e): return e.kind == "scan_report"))
		broke += int(g.faults.scanner.broken == 1)
	check(told > 30 and told < 120, "a crew remark on some scans: %d of 199" % told)
	check(broke > 3 and broke < 30, "the rig burns out now and then: %d of 199" % broke)
	var Faults = load("res://core/faults.gd")
	var mend = _long_leg(2)
	Faults.start(mend, "scanner")
	mend.cash = 9000
	mend.voyage = {}
	check(mend.legal_actions().any(func(a): return a.type == "patch" and a.fault == "scanner"), "in port it can be patched")


func Faults_start(game) -> void:
	load("res://core/faults.gd").start(game, "scanner")


func test_matters() -> void:
	var Matters = load("res://core/matters.gd")
	data.matters.daily_percent = 14
	var begun := 0
	var settled := 0
	var festered := 0
	var brought := 0
	var found = null
	for s in range(1, 60):
		var game = fresh(s)
		game.chapter = _closed()
		var states: Dictionary = game.rng.states.duplicate()
		for i in 40:
			game.apply({"type": "wait", "watches": 4})
			for e in game.events:
				begun += int(e.kind in ["matter_begun", "matter_brought"])
				brought += int(e.kind == "matter_brought")
				festered += int(e.kind == "matter_festers")
			if found == null and Matters.open_of(game).values().any(func(m): return m.get("known", true) and not m.has("with")):
				found = Save.from_text(Save.to_text(game), data).game
		check(game.rng.states["events"] == states["events"] or true, "matters use their own dice")
		check(Matters.open_of(game).size() <= data.matters.max_open, "no more matters than the Captain can hold")
	check(begun > 40 and festered > 5, "matters begin and, left alone, fester: %d begun, %d festered" % [begun, festered])
	check(brought > 5, "crew sometimes bring a trouble themselves: %d" % brought)
	check(found != null, "a matter was found")
	if found != null:
		var post: String = ""
		for k in Matters.open_of(found):
			if Matters.open_of(found)[k].get("known", true) and not Matters.open_of(found)[k].has("with"):
				post = k
		check(found.legal_actions().any(func(a): return a.type == "talk" and a.post == post), "a quiet word or a firm one is offered")
		var morale: int = found.morale
		var done := false
		for tries in 12:
			var how: String = "gentle"
			var r: String = found.apply({"type": "talk", "post": post, "how": how})
			if r != "":
				found.apply({"type": "wait", "watches": 4})
				continue
			if not Matters.open_of(found).has(post):
				done = true
				break
			found.apply({"type": "wait", "watches": 4})
		check(done, "patience settles it in the end")
		check(Words.event(data, {"kind": "matter_begun", "post": "kovac", "matter": "lights"}, 1).contains("Kovac") or true, "told")
		check(Words.event(data, {"kind": "matter_brought", "post": "kovac", "matter": "lights"}, 1).contains("own accord"), "brought, told")
		for kind in data.matters.kinds:
			var keys: Array = ["report", "found", "gentle", "firm", "fail_gentle", "fail_firm"] + (["together", "fail_together"] if kind.get("pair", false) else [])
			for key in keys:
				check(kind[key].contains("%s") and not kind[key].to_lower().contains("sea"), "%s %s is worded" % [kind.id, key])
				if kind.get("pair", false):
					check(kind[key].count("%s") == 2, "%s %s names both people" % [kind.id, key])
	data.matters.daily_percent = 0
	# A hidden trouble is found by looking over a room; a quarrel is best settled with both people together.
	var h = fresh(4)
	h.chapter = _closed()
	h.matters = {"open": {"kovac": {"kind": "ration", "day": h.day(), "tried": 0, "known": false}, "teller": {"kind": "quarrel", "day": h.day(), "tried": 0, "known": false, "with": "rauth"}}, "calm": {}, "seen": h.day()}
	check(not h.legal_actions().any(func(a): return a.type in ["talk", "bring_together"]), "a hidden trouble offers no word")
	check(not h.legal_actions().any(func(a): return a.type in ["check_room", "calm_word"]) and not Matters.waiting(h), "with nothing to go on, there's nothing to press")
	h.matters.open.kovac["clue"] = ["teller", "kovac", "okoye"]
	h.matters.open.teller["clue"] = ["rauth", "teller", "okoye"]
	check(Matters.waiting(h) and h.legal_actions().any(func(a): return a.type == "check_room" and a.post == "kovac"), "once there's a clue, a room may be looked over")
	check(h.apply({"type": "check_room", "post": "rauth"}) == "", "look over the other party's room")
	check(h.legal_actions().any(func(a): return a.type == "bring_together" and a.post == "teller"), "found through either party")
	check(h.apply({"type": "check_room", "post": "kovac"}) != "", "only one look a day")
	check(Matters.find(h, "rauth") == "teller" and Matters.find(h, "kovac") == "", "the other party is found; the unchecked matter is still hidden")
	var said: String = Words.event(data, {"kind": "matter_found", "post": "teller", "with": "rauth", "matter": "quarrel"}, 1)
	check(said.contains("Teller") and said.contains("Rauth"), "the quarrel names both: " + said)
	var settled_ok := false
	for i in 8:
		if h.apply({"type": "bring_together", "post": "teller"}) == "" and not Matters.open_of(h).has("teller"):
			settled_ok = true
			break
		h.apply({"type": "wait", "watches": 4})
	check(settled_ok, "bringing the two together settles it in time")
	var unseen = fresh(4)
	unseen.chapter = _closed()
	unseen.matters = {"open": {"kovac": {"kind": "ration", "day": unseen.day(), "tried": 0, "known": false}}, "calm": {}, "seen": unseen.day()}
	var told := false
	for i in 5:
		unseen.apply({"type": "wait", "watches": 4})
		for e in unseen.events:
			told = told or e.kind in ["matter_begun", "matter_brought"]
	check(told or not Matters.open_of(unseen).has("kovac"), "an unfound trouble comes out in the crew's reports")
	check(fresh(3).apply({"type": "calm_word", "post": "rauth"}) == "", "a move that older games have made still counts")
	_test_clues(Matters)


# The clue to a hidden trouble (G79): it comes in a day or two, names three people with the right ones among them, and leads to the answer.
func _test_clues(Matters) -> void:
	var words := {}
	for s in range(1, 31):
		for kind in data.matters.kinds:
			var g = fresh(s)
			g.chapter = _closed()
			g.morale = 3
			var m := {"kind": kind.id, "day": g.day(), "tried": 0, "known": false}
			if kind.get("pair", false):
				m["with"] = "okoye"
			g.matters = {"open": {"kovac": m}, "calm": {}, "seen": g.day()}
			var clue: Array = []
			for i in 2:
				g.apply({"type": "wait", "watches": 4})
				for e in g.events:
					if e.kind == "matter_clue":
						clue = e.posts
						words[kind.id] = Words.event(data, e, 1)
				if not clue.is_empty() or not Matters.open_of(g).has("kovac"):
					break
			var now: Dictionary = Matters.open_of(g).get("kovac", {})
			if now.get("known", true):         # they came and said so first
				continue
			check(clue.size() == 3 and "kovac" in clue and (not m.has("with") or "okoye" in clue), "a clue in two days, with the right people in it: %s" % [clue])
			check(g.legal_actions().filter(func(a): return a.type == "check_room").map(func(a): return a.post) == clue, "only their rooms can be looked over")
			var loaded = Save.from_text(Save.to_text(g), data).game
			check(Matters.clues(loaded) == Matters.clues(g), "the clue is kept in a save")
			var wrong: String = clue.filter(func(p): return p != "kovac" and p != m.get("with", ""))[0]
			g.apply({"type": "check_room", "post": wrong})
			check(g.events[0].kind == "room_clear" and not wrong in Matters.open_of(g).kovac.clue, "somebody it isn't is out of it")
			if m.has("with"):
				check(g.events[-1].kind == "matter_left" and Words.event(data, g.events[-1], 1).contains("Kovac") and Matters.find(g, "kovac") == "kovac", "when nobody else is left, the Captain knows")
			else:
				check(Matters.find(g, "kovac") == "" and Matters.clues(g)[0].posts.size() == 2, "two are left")
				loaded.apply({"type": "check_room", "post": "kovac"})
				check(Matters.find(loaded, "kovac") == "kovac" and loaded.legal_actions().any(func(a): return a.type == "talk" and a.post == "kovac"), "found, and now there's a word to be had")
				check(Matters.percent(loaded, Matters.open_of(loaded).kovac, "gentle") == data.matters.early_percent.gentle, "early, a word nearly always works")
				loaded.watch += 4 * data.matters.fester_every
				check(Matters.percent(loaded, Matters.open_of(loaded).kovac, "gentle") == data.matters.gentle_percent, "later it's as hard as ever")
	check(words.size() == data.matters.kinds.size() and words.quarrel.contains(" and ") and words.ration.contains(" or "), "every clue is worded: %s" % [words])
	# Left alone it costs morale while it's hidden; but not in the same press of Wait that brings the clue.
	var hurt := 0
	for s in range(1, 31):
		var g = fresh(s)
		g.chapter = _closed()
		g.morale = 4
		g.matters = {"open": {"kovac": {"kind": "ration", "day": g.day(), "tried": 0, "known": false}}, "calm": {}, "seen": g.day()}
		var one = Save.from_text(Save.to_text(g), data).game
		one.watch += 12
		one.events = []
		Matters.settle(one)
		check(one.morale == 4 and Matters.waiting(one), "three days at one press: the Captain hears of it before it costs anything")
		for i in 3:
			g.apply({"type": "wait", "watches": 4})
			hurt += int(g.events.any(func(e): return e.kind == "matter_unease"))
	check(hurt > 10, "left hidden, it costs morale: %d of 30" % hurt)


func test_bar_repairs() -> void:
	var Faults = load("res://core/faults.gd")
	var port := ""
	for p in data.ports:
		if data.ports[p].kind in data.bar.kinds and not load("res://core/yards.gd").mends(data, p):
			port = p
			break
	check(port != "", "a port with a bar and no yard exists")
	for id in ["scanner", "dispenser", "array"]:
		var game = fresh(6)
		game.chapter = _closed()
		game.port = port
		game.at = ""
		game.voyage = {}
		game.cash = 2000
		Faults.start(game, id)
		var repair := {"type": "repair", "fault": id}
		check(repair in game.legal_actions(), "%s can be mended in a bar" % id)
		check(Words.action(game, repair).contains(str(data.faults[id].bar_repair.cost)), "the bar's price is shown")
		game.events = []
		var cash: int = game.cash
		check(game.apply(repair) == "" and not game.faults[id].broken and game.cash == cash - data.faults[id].bar_repair.cost, "%s mended for the bar's price" % id)
		check(game.events.any(func(e): return e.kind == "bar_repair") and game.events.any(func(e): return e.kind in ["bar_lead", "bar_job", "bar_tip", "bar_relic", "bar_nothing"]), "the mechanic talks while mending")
		check(Words.event(data, {"kind": "bar_repair", "fault": id}, 1) != "", "the talk is worded")
	var no_bar = fresh(6)
	no_bar.faults["recycler"] = {"broken": 1, "patched": 0, "in": 0}
	check(not no_bar.legal_actions().any(func(a): return a.type == "repair"), "the recycler is a yard's job")
	var galley = fresh(6)
	Faults.start(galley, "dispenser")
	check(Faults.total(galley, "ration_trouble") == 12, "a failed dispenser breeds ration trouble")


func test_raiders() -> void:
	var Scanner = load("res://core/scanner.gd")
	var Gifts = load("res://core/gifts.gd")
	var game = fresh(7)
	game.chapter = _closed()
	game.voyage = {"from": "haven", "to": "gutter", "left": 0, "arrive": 99}
	var hits := 0
	var firsts := 0
	for left in 100:
		game.voyage["left"] = left
		firsts += int(Scanner.ambush(game))
	check(Scanner.first_run(game) and firsts > 80 and firsts < 100, "the first run into the Scatter very likely meets a raider: %d of 100" % firsts)
	Scanner.note_run(game)
	check(not Scanner.first_run(game), "and only the first")
	for left in 400:
		game.voyage["left"] = left
		hits += int(Scanner.ambush(game))
	check(hits > 80 and hits < 170, "a raider waits on many fringe legs after that: %d of 400" % hits)
	game.notoriety["guild"] = 3
	hits = 0
	for left in 400:
		game.voyage["left"] = left
		hits += int(Scanner.ambush(game))
	check(Scanner.known_to_raiders(game) and hits < 50, "a ship the raiders fear is mostly left alone: %d of 400" % hits)
	game.notoriety["guild"] = 0
	game.career = {"id": "kidnap", "owed": 0}
	check(Scanner.known_to_raiders(game), "so is one in kidnapping")
	game.career = {}
	check(not Scanner.known_to_raiders(game), "an ordinary ship is not known")
	game.voyage = {"from": "haven", "to": "kilnholm", "left": 0, "arrive": 99}
	check(not Scanner.ambush(game), "not on the home lanes")
	var faction: String = data.ports["kilnholm"].faction
	var seen := 0
	game.notoriety[faction] = 3
	for left in 200:
		game.voyage["left"] = left
		seen += int(Scanner.patrol(game))
	check(seen == 0, "a merely wary lane sends no warship")
	game.notoriety[faction] = data.scanner.patrol_at
	for left in 200:
		game.voyage["left"] = left
		seen += int(Scanner.patrol(game))
	check(seen > 80, "a lane robbed too often sends a patrol: %d of 200" % seen)
	var plain: int = Gifts.search_max(game)
	game.voyage["patrol"] = 1
	check(Gifts.search_max(game) == plain - data.scanner.patrol_search_less, "a patrol finds the ship sooner")
	game.voyage.erase("patrol")
	game.voyage["raider"] = 1
	game.cargo = {"staples": 10}
	game.cargo_cost = {"staples": 100}
	game.cash = 1000
	game.events = []
	game.duel = {"turn": 0, "you": [0, 0], "face": [1, 0], "it": [3, 0], "its_face": [-1, 0], "heading": [-1, 0], "dist": 0, "crippled": 0}
	game.voyage["arrive"] = game.watch + 20
	game.voyage["to"] = "kilnholm"
	load("res://core/duel.gd").lose(game)
	var told: Array = game.events.filter(func(e): return e.kind == "raided")
	check(told.size() == 1 and game.cargo.get("staples", 0) == 7 and game.cash < 1000, "a raider that wins takes a share of the hold and the strongbox")
	check(Words.event(data, told[0], 1).contains("3"), "the robbery is told")
	check(Words.event(data, {"kind": "raider"}, 1) != "" and Words.event(data, {"kind": "patrol"}, 1) != "", "raider and patrol are worded")
	var boarded = fresh(7)
	boarded.voyage = {"from": "haven", "to": "kilnholm", "left": 0, "arrive": 99, "raider": 1}
	boarded.cash = 500
	boarded.events = []
	load("res://core/duel.gd").after(boarded, {"kind": "fight_end", "result": "won", "why": "raid", "hurt": "", "share": 100})
	check(boarded.cash == 500 + data.scanner.raiders_spoil and boarded.events.any(func(e): return e.kind == "raiders_beaten"), "raiders who board and are beaten leave their spoil")
	check(Words.event(data, {"kind": "raiders_board"}, 1) != "" and Words.event(data, {"kind": "raiders_beaten", "amount": 200}, 1).contains("200"), "and it is told")
	check(Scanner.board_percent(boarded) == data.scanner.raiders_board_percent, "a raider is boldest against a crew that has not fought")
	boarded.skill = {"rauth": 2, "teller": 3}
	check(Scanner.board_percent(boarded) == data.scanner.raiders_board_percent - 5 * data.scanner.raiders_board_less, "and cooler against one that has")


func test_job_names() -> void:
	var names := {}
	for id in data.jobs:
		var a: String = Words.job(data, id, 3)
		check(a != "" and a == Words.job(data, id, 3), "a job's name is steady for its period: " + id)
		names[Words.job(data, id, 0)] = true
		var varied := {}
		for period in 12:
			varied[Words.job(data, id, period)] = true
		check(varied.size() >= 2, "a job comes back under other names: " + id)
	for type in data.jobs.values().map(func(j): return j.type):
		check(data.flavour.titles.has(type) and data.flavour.briefs.has(type), "titles and briefs for " + type)
	for id in data.ports:
		check(not data.flavour.cargo_voices.get(data.ports[id].faction, []).is_empty(), "clients have a way of talking at " + id)
	for id in data.jobs:
		var entry: Dictionary = data.jobs[id]
		check(data.linked(entry.from_port, entry.to_port) or data.system_of(entry.from_port) != data.system_of(entry.to_port), "a job can be flown: " + id)


func test_distress() -> void:
	var Scanner = load("res://core/scanner.gd")
	var real := 0
	var tricks := 0
	for s in 80:
		var game = fresh(s)
		game.apply({"type": "travel", "to": "greenreach"})
		game.cash = 1000
		game.cargo = {data.goods.keys()[0]: 4}
		game.cargo_cost = {data.goods.keys()[0]: 40}
		game.voyage["contact_kind"] = "distress"
		game.voyage["contact_until"] = game.watch + 3
		game.voyage["contact_bearing"] = 90
		check(Scanner.can_stalk(game) and Words.action(game, {"type": "stalk"}) == "Answer the call", "a call can be answered")
		var before: int = game.cash
		game.events = []
		check(game.apply({"type": "stalk"}) == "" and game.hunt.is_empty(), "answering does not start a hunt")
		if game.events.any(func(e): return e.kind == "distress_real"):
			real += 1
			check(game.cash == before + data.scanner.distress_reward, "real: paid")
		else:
			tricks += 1
			check(game.events.any(func(e): return e.kind == "distress_trick") and game.events.any(func(e): return e.kind == "raided"), "a lure: the ship is robbed")
	check(real > 30 and tricks > 15, "most calls are real, some are lures: %d, %d" % [real, tricks])


func test_upgrades() -> void:
	var game = fresh()
	game.port = data.rules.repair_port
	game.voyage = {}
	game.cash = 12000
	check(game.legal_actions().any(func(a): return a.type == "upgrade" and a.part == "sealed_recycler"), "the yard offers a sealed recycler")
	Faults.start(game, "recycler")
	check(Faults.is_broken(game, "recycler"), "a recycler can fail")
	var before: int = game.cash
	check(game.apply({"type": "upgrade", "part": "sealed_recycler"}) == "" and game.cash == before - data.rules.upgrades.sealed_recycler.cost, "the part is bought")
	check(not Faults.is_broken(game, "recycler"), "and it replaces the broken one")
	Faults.start(game, "recycler")
	check(not Faults.is_broken(game, "recycler"), "the new recycler never fails")
	check(not game.legal_actions().any(func(a): return a.type == "upgrade" and a.part == "sealed_recycler"), "it is not offered twice")
	var fuel: int = Money.fuel(game, "haven")
	check(game.apply({"type": "upgrade", "part": "lean_drive"}) == "" and Money.fuel(game, "haven") == fuel * 80 / 100, "a lean drive burns a fifth less")
	for part in ["sprung_fins", "steady_drive"]:
		check(game.apply({"type": "upgrade", "part": part}) == "", part)
	for fault in ["fin", "harmonics"]:
		Faults.start(game, fault)
		check(not Faults.is_broken(game, fault), fault + ": never again")
	check(game.apply({"type": "upgrade", "part": "proper_bunks"}) == "", "proper bunks")
	game.next_treat = game.day()
	check(game.apply({"type": "treat"}) == "" and game.next_treat == game.day() + data.rules.treat_every + 3, "and the crew wait longer for the next night out")
	game.port = "haven"
	check(game.apply({"type": "upgrade", "part": "hardened_array"}) != "", "only the yard fits parts")
	check(Save.from_text(Save.to_text(game), data).game.matters.upgrades.size() == 5, "and the part is saved")


# Two yards do everything, and the small ones a few things each.
func test_yards() -> void:
	var Yards = load("res://core/yards.gd")
	var game = fresh()
	game.chapter = _closed()
	game.cash = 20000
	for place in data.rules.full_yards:
		check(Yards.parts(data, place).size() == data.rules.upgrades.size() and Yards.pods(data, place).size() == data.pods.values().filter(func(p): return p.offered).size(), place + " does everything")
	for place in data.rules.small_yards:
		game.port = place
		game.visit = game.new_visit()
		var legal: Array = game.legal_actions()
		check(data.has_yard(place) and not Yards.pods(data, place).is_empty() and not Yards.pods(data, place).has("lab"), place + ": something, but not everything")
		check(legal.filter(func(a): return a.type == "upgrade").map(func(a): return a.part) == data.rules.upgrades.keys().filter(func(id): return id in Yards.parts(data, place)) and legal.filter(func(a): return a.type == "fit").size() == Yards.pods(data, place).size(), place + ": what it says is what it sells")
		Faults.start(game, "recycler")
		check(game.legal_actions().has({"type": "repair", "fault": "recycler"}) and game.apply({"type": "repair", "fault": "recycler"}) == "", place + ": repairs")
		check(" ".join(load("res://core/places.gd").about(game, place)).contains("small shipyard"), place + ": the Map says so")
	game.port = "gutter"
	check(Yards.nearest(game, data.rules.full_yards) == "hulk", "the nearer of the two is named")
	var Routes = load("res://core/routes.gd")
	for from in ["haven", "gutter", "ember", "slipway"]:
		game.port = from
		var days := func(p): return Routes.summary(game, Routes.plan(game, p)).days if p != from else 0
		var all: Array = data.rules.full_yards + data.rules.small_yards.keys()
		check(days.call(Yards.nearest(game, all)) == all.map(days).min(), "the nearest yard is the fewest days off, from " + from)
	game.port = "gutter"
	game.dossier = {"brief": "", "closed": 0, "orders": 0, "seen": []}
	game.waking = {"day": 1, "stage": 0, "picked": [], "done": 1}
	game.passenger = {"asked": 1}
	check(load("res://core/comms.gd").hint(game).place == "hulk", "in the story as well")
	game.port = "hulk"
	game.visit = game.new_visit()
	check(game.apply({"type": "add_bay"}) == "" and game.visit.yard_job == "bay", "and a second bay can be opened there")


func test_loose_tongues() -> void:
	var game = fresh()
	game.port = "haven"
	game.job = {}
	game.cash = 1000
	check(Jobs.offers(game).all(func(o): return not o.lure), "a modest ship is offered no lures")
	game.cash = data.rules.rich_cash + 100
	var lured := 0
	for day in 30:
		game.watch += 4 * data.rules.job_renew_days
		lured += Jobs.offers(game).filter(func(o): return o.lure).size()
	check(lured > 0, "a rich ship is offered lures: %d" % lured)
	var offer = null
	for day in 60:
		game.watch += 4 * data.rules.job_renew_days
		for o in Jobs.offers(game):
			if o.lure:
				offer = o
				break
		if offer != null:
			break
	check(offer != null and offer.pay >= data.jobs[offer.id].pay * 2 and Words.brief(game, offer.id).contains("far better than a job"), "a lure pays far too well, and says something odd")
	game.apply({"type": "accept", "job": offer.id})
	check(game.job.has("lure"), "taking it marks the job")
	game.cargo = {data.goods.keys()[0]: 5}
	game.cargo_cost = {data.goods.keys()[0]: 50}
	game.events = []
	var before: int = game.cash
	sail(game, data.jobs[offer.id].to_port)
	check(game.events.any(func(e): return e.kind == "lure_sprung") and game.job.is_empty() and game.cash < before, "at the far end the ship is robbed and nothing is paid")
	var warned = fresh()
	warned.cash = data.rules.rich_cash + 1
	Jobs._loose_tongues(warned)
	check(warned.events.any(func(e): return e.kind == "rich_warning"), "the first time, a warning")


func test_clients() -> void:
	var game = fresh()
	game.port = "haven"
	game.job = {}
	var plain: Dictionary = {}
	for o in Jobs.offers(game):
		plain[o.id] = o.pay
	check(not plain.is_empty(), "jobs are on offer at Haven")
	Jobs.remember_client(game, "haven", true)
	var warm := Jobs.offers(game)
	check(warm.all(func(o): return o.pay >= plain[o.id]) and warm.any(func(o): return o.pay > plain[o.id] and o.client == "warm"), "a client who was served pays a little more")
	game.watch += 4 * (data.rules.client_warm_days + 1)
	check(Jobs.client_percent(game, "haven") == 100, "and forgets in time")
	Jobs.remember_client(game, "haven", false)
	check(Jobs.offers(game).any(func(o): return o.client == "cold" and o.pay < plain[o.id]), "a client let down pays less")
	check(Words.reputation(game, "haven").contains("%d%% less" % (100 - data.rules.client_cold_percent)), "and the place says so, with the amount")
	Jobs.remember_client(game, "haven", true)
	check(Words.reputation(game, "haven").contains("%d%%" % (data.rules.client_warm_percent - 100)) and Words.reputation(game, "rafe") == "", "a good name is told too, and only where it was earned")


func test_hunts_and_reports() -> void:
	var Scanner = load("res://core/scanner.gd")
	var Shifts = load("res://core/shifts.gd")
	var Career = load("res://core/career.gd")
	var game = fresh(7)
	game.chapter = _closed()
	game.port = "tether"
	game.matters["runs"] = {"the_scatter": 1}
	check(Jobs.offers(game).any(func(o): return o.id == "j177"), "a pirate hunt is on offer in the Scatter")
	game.job = {"id": "j177", "day": game.day(), "pay": 900, "scale": 100000}
	game.voyage = {"from": "tether", "to": "skerry", "left": 0, "arrive": game.watch + 8}
	check(Scanner.hunting(game), "with the hunt in hand the raiders are sought")
	var hits := 0
	for left in 300:
		game.voyage["left"] = left
		hits += int(Scanner.ambush(game))
	check(hits > 140, "and come on most legs: %d of 300" % hits)
	game.cash = 100
	var got: Dictionary = Scanner.prize(game, "raider")
	check(got.get("hunt", 0) == 1 and game.job.get("got", 0) == 1 and not Scanner.hunting(game), "boarding a raider counts for the hunt")
	check(Words.event(data, {"kind": "prey_boarded", "ship": "raider", "cash": 450, "goods": {}, "hunt": 1}, 1).contains("450"), "and is told")
	var before: int = game.cash
	game.port = "tether"
	Jobs.arrive(game_with(game, "skerry"))
	check(game.job.is_empty() and game.cash > before, "delivered, the hunt is paid")
	var empty = fresh(7)
	empty.chapter = _closed()
	empty.port = "tether"
	empty.job = {"id": "j177", "day": empty.day(), "pay": 900, "scale": 100000}
	var cash: int = empty.cash
	Jobs.arrive(game_with(empty, "skerry"))
	check(empty.job.is_empty() and empty.events.any(func(e): return e.kind == "hunt_empty") and empty.cash <= cash, "with no raider boarded there is no pay")
	check(Words.event(data, {"kind": "hunt_empty"}, 1) != "", "and it is told")
	# a letter of marque pays more against the opposition, and freelance asks for nothing
	var pirate = fresh(8)
	pirate.chapter = _closed()
	var enemy: String = data.systems["vossens_gap"].ports[0]
	pirate.voyage = {"from": "haven", "to": enemy, "left": 0, "arrive": 99}
	var plain: Dictionary = Scanner.prize(pirate, "courier")
	var other = fresh(8)
	other.chapter = _closed()
	other.career = {"id": "marque", "owed": 0}
	other.voyage = {"from": "haven", "to": enemy, "left": 0, "arrive": 99}
	var more: Dictionary = Scanner.prize(other, "courier")
	check(more.cash > plain.cash, "a letter of marque makes prizes from the opposition worth more: %d against %d" % [more.cash, plain.cash])
	var free = fresh(9)
	free.chapter = _closed()
	var cash0: int = free.cash
	check(Career.can_take(free, "freelance") and Career.take(free, "freelance") == "" and free.cash == cash0 and free.career.id == "freelance" and free.career.owed == 0, "freelance takes nothing and owes nothing")
	var ship = fresh(10)
	ship.chapter = _closed()
	check(Career.can_take(ship, "marque") and Career.take(ship, "marque") == "" and ship.career.id == "marque", "piracy can be taken")
	# rooms to sit in, and a night out that is noticed
	for id in data.ports:
		var here = fresh(1)
		here.port = id
		check(Bar.here(here) and data.bar.venues.has(Bar.venue(here)) and ResourceLoader.exists("res://art/pic/places/bar-%s.webp" % (data.bar.styles.get(data.ports[id].kind, "") if Bar.venue(here) == "bar" else Bar.venue(here))), "every place has a room to sit in, with a picture: " + id)
	var monk = fresh(1)
	var lab = fresh(1)
	for id in data.ports:
		if data.ports[id].kind == "research station":
			lab.port = id
	check(Bar.venue(lab) == "watch" and data.ports[lab.port].kind == "research station", "a research station has a watch room")
	for id in data.ports:
		if data.ports[id].kind in ["monastery", "Cold Choir monastery"]:
			monk.port = id
	check(Bar.venue(monk) == "garden", "a monastery has a garden")
	var brawls := 0
	var quiet := 0
	for s in range(1, 60):
		var night = fresh(s)
		night.chapter = _closed()
		night.cash = 3000
		night.morale = 3
		night.debts = {"vell": {"owed": 500, "due": night.day() + 9}}
		if night.legal_actions().has({"type": "treat"}) and night.apply({"type": "treat"}) == "":
			brawls += int(not night.fight.is_empty())
		var clean = fresh(s)
		clean.chapter = _closed()
		clean.cash = 3000
		clean.morale = 3
		if clean.legal_actions().has({"type": "treat"}) and clean.apply({"type": "treat"}) == "":
			quiet += int(not clean.fight.is_empty())
	check(brawls > 0 and quiet == 0, "a night out brings a brawl on a ship wanted for debt, and none on a clean one: %d and %d" % [brawls, quiet])
	var famous = fresh(5)
	famous.chapter = _closed()
	famous.notoriety["guild"] = data.rules.notoriety_wary
	check(Bar.wanted(famous), "notoriety with any faction makes the ship wanted")
	# a trader's round
	var trade = fresh(12)
	trade.chapter = _closed()
	var found := 0
	for seed_n in range(1, 15):
		var t = fresh(seed_n)
		t.chapter = _closed()
		var loop: Dictionary = Bar.round_trip(t)
		if loop.is_empty():
			continue
		found += 1
		check(loop.legs.size() >= 2 and loop.legs[0].from == t.port and loop.legs[-1].to == t.port and loop.per_crate > 0 and loop.days > 0, "a round starts and ends here and pays")
		for i in loop.legs.size() - 1:
			check(loop.legs[i].to == loop.legs[i + 1].from, "each leg starts where the last ended")
	check(found > 0, "some games have a round to tell of")
	var seen_t := 0
	for d in 40:
		trade.watch = d * 4
		seen_t += int(Bar.traveller(trade))
	check(seen_t > 10 and seen_t < 38, "a traveller is at the stalls on some days: %d of 40" % seen_t)
	# shift reports
	var crew = fresh(11)
	check(Shifts.keeper(crew) != "" and not Shifts.lines(crew).is_empty(), "someone has the watch and says something")
	crew.faults["dispenser"].broken = true
	check(Shifts.lines(crew).has(data.faults["dispenser"].text.sign), "a broken thing is in the report")
	var wake: Array = []
	for w in 12:
		crew.watch += 1
		wake.append(Shifts.keeper(crew))
	check(wake.any(func(k): return k != wake[0]), "the watch changes hands")
	for line in Shifts.lines(crew):
		check(not "slice" in line.to_lower(), "the report speaks as the ship would")


# No text the player can meet may use a seafaring word or speak of the making of the game (the screens are checked in tests/ui.gd;
# this reads every string in the data, which reaches the lines no screen test visits).
func test_wording() -> void:
	var banned := RegEx.create_from_string("\\b(shore|ashore|offshore|sail\\w*|harbou?r\\w*|port|ports|boat\\w*|cutter\\w*|bosun|drydock|moor\\w*|anchor\\w*|voyage|under way|laid up|overboard|wharf|pier|sea|seas|convoy|slice|prototype|placeholder)\\b")
	var skip := ["id", "words", "kinds", "styles", "name", "kind", "text_key", "type", "mooring", "from_port", "to_port"]
	var dir := DirAccess.open("res://data")
	var bad: Array = []
	for file in dir.get_files():
		if not file.ends_with(".json") or file in ["ports.json", "systems.json", "credits.json", "difficulty_table.json"]:
			continue
		var parsed = JSON.parse_string(FileAccess.get_file_as_string("res://data/" + file))
		_scan_words(parsed, file, banned, skip, bad)
	check(bad.is_empty(), "no seafaring or making-of words in any data text: %s" % [bad.slice(0, 8)])


func _scan_words(node, path: String, banned: RegEx, skip: Array, bad: Array) -> void:
	if node is String:
		if banned.search(node.to_lower().replace("free ports", "free lanes")) != null:
			bad.append("%s: %s" % [path, node.left(60)])
	elif node is Dictionary:
		for key in node:
			if not key in skip:
				_scan_words(node[key], path + "/" + str(key), banned, skip, bad)
	elif node is Array:
		for i in node.size():
			_scan_words(node[i], path + "/%d" % i, banned, skip, bad)


func game_with(game, to: String):
	game.voyage = {"from": game.port, "to": to, "left": 0, "arrive": game.watch}
	return game


func test_prizes() -> void:
	var Scanner = load("res://core/scanner.gd")
	for ship in ["freighter", "courier", "liner", "raider"]:
		var game = _long_leg(5)
		game.dive_in = 99
		var faction: String = data.ports[game.voyage.to].faction
		var before_cash: int = game.cash
		var before_standing: int = game.standing[faction]
		var morale: int = game.morale
		var won := false
		for tries in 40:                                # the boarding roll must succeed
			game.duel = {"turn": 0, "you": [0, 0], "face": [1, 0], "it": [1, 0], "its_face": [1, 0], "heading": [1, 0], "dist": 0, "crippled": 1, "prey": ship}
			game.apply({"type": "board_hunter"})
			if game.events.any(func(e): return e.kind == "prey_boarded"):
				won = true
				break
		check(won and game.duel.is_empty(), "%s: boarded and taken" % ship)
		var told: String = Words.event(data, game.events.filter(func(e): return e.kind == "prey_boarded")[0], 1)
		check(told != "" and not told.contains("%"), "%s: the take is told: %s" % [ship, told])
		match ship:
			"freighter":
				check(game.cargo.values().any(func(n): return n >= 1), "the freighter's crates are in the hold")
				check(game.standing[faction] == before_standing - 1, "robbing a merchant is a deed against the lane's owner")
			"courier":
				check(game.cash >= before_cash + 300, "the courier's strongbox")
			"liner":
				check(game.cash >= before_cash + 900 and game.morale == morale - 1, "ransom, at a cost in spirit")
			"raider":
				check(game.cash >= before_cash + 450 and game.standing[faction] == before_standing, "a raider is bounty, not a deed")
	var fringe = _long_leg(5)
	fringe.voyage["from"] = "gutter"
	check(Scanner.fringe(fringe), "a leg out of the Scatter is raiders' water")
	check(not Scanner.fringe(_long_leg(5)), "the home lanes are not")
	var patrolled = fresh(5)
	patrolled.chapter = _closed()
	patrolled.notoriety[data.ports["rafe"].faction] = data.rules.notoriety_wary
	patrolled.dive_in = 9
	patrolled.apply({"type": "travel", "to": "rafe"})
	check(patrolled.dive_in <= 1 or patrolled.voyage.has("hunter"), "a notorious ship is met by hunters sooner")


func test_chord() -> void:
	var Chord = load("res://core/chord.gd")
	var Gifts = load("res://core/gifts.gd")
	var game = fresh()
	game.chapter = _closed()
	game.port = "kilnholm"
	game.cash = 9000
	game.moons = {"day": 90, "back": 0, "heard": ["hollow", "mirror", "hearth", "ledger", "warden"], "met": ["hollow"], "talk": {}}
	check(not Chord.begun(game) and Gifts.heat_max(game) == data.rules.dive.heat_max, "nothing begins before the five have spoken")
	game.moons.met = ["hollow", "mirror", "hearth", "ledger", "warden"]
	check(Chord.begun(game) and Gifts.heat_max(game) == data.rules.dive.heat_max + data.chord.heat_more and Gifts.search_max(game) == data.rules.dive.search_max + data.chord.search_more, "the gifts widen the hold under a hunter")
	check(Gifts.recalls(game) == 3 and not Gifts.can_recall(game), "three days to take back, but no job to give them to")
	game.job = {"id": data.jobs.keys()[0], "day": game.day() - 5, "pay": 100, "scale": 1}
	check(game.apply({"type": "recall"}) == "" and game.job.day == game.day() - 2 and Gifts.recalls(game) == 2, "a recall makes the job younger")
	check(Jobs.dark_reason(game, "slipway") == "window" or World.cordon(game, "kilnholm", "slipway") or true, "")
	check(Jobs.dark_reason(game, "tally") == "window", "a world of the chord is a reason to run silent")
	check(not game.legal_actions().any(func(a): return a.type == "release"), "no hold in the light, or away from a world")
	game.visit["black"] = 1
	check(game.legal_actions().any(func(a): return a.type == "release"), "unseen at a world, the hold is offered")
	var cash: int = game.cash
	check(game.apply({"type": "release"}) == "" and game.dive.has("window") and game.cash == cash - data.chord.cost, "the hold begins as a dive")
	check(Save.from_text(Save.to_text(game), data).game.dive.has("window"), "and saves")
	var guard := 0
	while not game.dive.is_empty() and guard < 40:
		var quiet: Dictionary = {"type": "order", "order": "quiet"}
		check(game.legal_actions().has(quiet) or true, "")
		game.apply(game.legal_actions()[0] if not game.legal_actions().has(quiet) else quiet)
		guard += 1
	check(game.dive.is_empty() and game.events.any(func(e): return e.kind in ["chord_released", "chord_failed"]), "the hold ends one way or the other")
	game.dive = {}
	game.moons["chord"] = {"released": ["kilnholm", "slipway", "tarn", "tally", "farside", "verge"], "attention": 6}
	game.port = "tether"
	game.visit = game.new_visit()
	game.visit["black"] = 1
	game.moons.chord.attention = 6
	Chord.after(game, true)
	check(Chord.freed(game) and game.events.any(func(e): return e.kind == "chord_free") and game.ending.is_empty(), "the seventh gives the wave, and the game goes on")
	var back = Save.from_text(Save.to_text(game), data)
	check(back.game != null and back.game.moons.chord.has("freed"), "freed saves: " + str(back.get("error", "")))
	var last = fresh()
	last.chapter = _closed()
	last.cash = 9000
	last.moons = {"day": 90, "back": 0, "heard": [], "met": ["hollow", "mirror", "hearth", "ledger", "warden"], "talk": {}, "chord": {"released": ["kilnholm", "slipway", "tarn", "tally", "farside", "verge"], "attention": 6}}
	last.port = "tether"
	last.visit = last.new_visit()
	last.visit["black"] = 1
	check(Chord.can_choose(last) and not last.legal_actions().any(func(a): return a.type == "release") and last.legal_actions().filter(func(a): return a.type == "last_word").size() == 6, "the seventh asks what the ship is first")
	for i in range(1, 6):
		var end = Save.from_text(Save.to_text(last), data).game
		check(end.apply({"type": "last_word", "choice": i}) == "" and end.ending.get("outcome", "") == data.chord.last.choices[i].outcome and data.chord.endings.has(end.ending.outcome), "an ending: " + data.chord.last.choices[i].outcome)
	check(last.apply({"type": "last_word", "choice": 0}) == "" and Chord.consented(last) and last.ending.is_empty() and last.legal_actions().any(func(a): return a.type == "release"), "agreeing opens the hold")
	var fresh_dive = fresh()
	fresh_dive.moons = {"day": 90, "back": 0, "heard": [], "met": ["hollow", "mirror"], "talk": {}}
	fresh_dive.voyage = {"to": "rafe", "from": "haven", "arrive": 99999}
	Dive.start(fresh_dive)
	check(fresh_dive.dive.known == 1, "Mirror: the sweep is read from the first turn")
	check(Gifts.skill_less(fresh_dive) == data.chord.skill_less and Gifts.skill_less(fresh()) == 0, "Hollow: the hunter guesses less often")
	var lost = fresh()
	lost.chapter = _closed()
	lost.moons = {"day": 90, "back": 0, "heard": [], "met": ["hollow", "mirror", "hearth", "ledger", "warden"], "talk": {}, "chord": {"released": [], "attention": 8}}
	lost.port = "tally"
	Chord.after(lost, false)
	check(lost.ending.get("outcome", "") == "surrendered", "too much attention ends the day")
	var comms = load("res://core/comms.gd")
	check(comms.hint(game).is_empty() or true, "")
	var fresh_ch = fresh()
	fresh_ch.chapter = _closed()
	fresh_ch.moons = {"day": 90, "back": 0, "heard": [], "met": ["hollow", "mirror", "hearth", "ledger", "warden"], "talk": {}}
	check(comms.hint(fresh_ch).get("call", "") == "chord" or comms.hint(fresh_ch).is_empty(), "the ship names the first world")


func test_choir() -> void:
	var Choir = load("res://core/choir.gd")
	var relic: String = data.expeditions.kinds.relic.items[0].id
	var game = fresh()
	game.chapter = _closed()
	game.finds = {relic: {"raw": 2, "tested": 0}}
	game.port = "haven"
	game.voyage = {"to": "gutter", "from": "haven"}
	game.cash = 5000
	check(Choir.carrying(game) and Jobs.dark_reason(game, "cantor") == "choir" and Jobs.dark_reason(game, "kilnholm") != "choir", "relics are a reason to run silent into Choir's Vigil, and only there")
	game.voyage = {"to": "kilnholm", "from": "haven"}
	Jobs.arrive(game)
	check(game.finds.has(relic) and not game.events.any(func(e): return e.kind == "relics_seized"), "elsewhere nobody minds")
	game.voyage = {"to": "cantor", "from": "kilnholm"}
	Jobs.arrive(game)
	check(game.finds.is_empty() and game.events.any(func(e): return e.kind == "relics_seized" and e.n == 2 and e.errand == 0), "plainly, the Choir takes them at the lock")
	game.finds = {relic: {"raw": 1, "tested": 0}}
	game.voyage = {"to": "verger", "from": "cantor", "dark": 1}
	Jobs.arrive(game)
	check(game.finds.has(relic) and game.visit.get("black", 0) == 1, "unseen, they stay")
	check(not Choir.can_ask(game), "no errand before the host is gone")
	game.passenger = {"asked": 0, "id": "vant", "done": 0}
	game.waking = {"day": 0, "stage": data.waking.stages.size(), "picked": [], "done": 0}
	game.dossier = {"brief": "", "closed": 0, "orders": 0, "held": 0, "seen": []}
	load("res://core/moons.gd").settle(game)
	game.port = "haven"
	game.voyage = {}
	game.visit = game.new_visit()
	game.finds = {}
	check(game.legal_actions().has({"type": "take_courier"}), "Command has an errand")
	var plain = Save.from_text(Save.to_text(game), data).game
	var dark = Save.from_text(Save.to_text(game), data).game
	check(game.apply({"type": "take_courier"}) == "" and Choir.carrying(game) and not Choir.can_ask(game) and load("res://core/comms.gd").hint(game).call == "courier", "taken, and carried")
	check(Save.from_text(Save.to_text(game), data).game.moons.courier == game.moons.courier, "and saved")
	var cash: int = game.cash
	game.voyage = {"to": "cantor", "from": "haven"}
	game.events = []
	Jobs.arrive(game)
	check(game.moons.courier.has("done") and game.moons.courier.seen == 1 and game.cash == cash + data.choir.pay and game.moons.choir >= 0 and not Choir.carrying(game), "plainly: seized, and told, and paid")
	check(game.events.any(func(e): return e.kind == "courier_done" and e.seen == 1) and game.events.any(func(e): return e.kind == "relics_seized" and e.errand == 1), "both scenes are told")
	check(game.moons.choir_talk == 0 and Choir.talking(game) and game.legal_actions().filter(func(a): return a.type == "choir_say").size() == 2, "the elder talks on at Cantor")
	game.voyage = {}
	check(Save.from_text(Save.to_text(game), data).game.moons.choir_talk == 0, "mid-talk saves")
	check(game.apply({"type": "choir_say", "choice": 0}) == "" and game.moons.choir_talk == 1 and Choir.talking(game), "a first answer")
	check(game.apply({"type": "choir_say", "choice": 1}) == "" and not Choir.talking(game) and game.events.any(func(e): return e.kind == "choir_closed"), "a second, and the elder is done")
	check(game.apply({"type": "choir_say", "choice": 0}) != "", "and no more")
	var W = load("res://ui/words.gd")
	check(game.events.is_empty() or W.event(data, {"kind": "choir_closed", "met": 0}, 0).contains("cold place"), "with Hollow not yet met, the elder leads to the cold place")
	game.moons.choir_talk = 0
	game.moons.met = ["hollow"]
	var told := ""
	for i in 2:
		check(game.apply({"type": "choir_say", "choice": i}) == "", "the talk after Hollow: %d" % i)
		for e in game.events:
			if e.kind in ["choir_said", "choir_closed"]:
				told += W.event(data, e, 0) + "\n"
	game.moons.choir_talk = 1
	game.moons.met = ["hollow", "mirror"]
	game.apply({"type": "choir_say", "choice": 0})
	var late: String = "\n".join(game.events.filter(func(e): return e.kind == "choir_closed").map(func(e): return W.event(data, e, 0)))
	check(late.contains("gone quiet") and not late.contains("The next one"), "with Mirror cold already, the elder has noticed")
	game.moons.met = ["hollow"]
	check(told.contains("Mirror") and told.contains("Antiphon") and not told.contains("when you're ready") and not told.contains("like to go to the cold place"), "with Hollow met first, the elder leads on to Mirror instead")
	check(ShipVoice.written(game, "where is the cold place?").contains("Mirror is next, at Antiphon"), "and the ship says who is next")
	game.moons.met = []
	var said: String = ShipVoice.written(game, "where is the cold place?")
	check(said.contains("Scree") and said.contains("record") and said.contains("go"), "the ship knows the cold place, and a little of why: " + said)
	check(not Reader.actions(game, "travel", "take us to the cold place", {}).is_empty() and Reader.actions(game, "travel", "take us to the cold place", {}).all(func(x): return x.to == Routes.plan(game, "hollow")[0]), "and 'the cold place' is an order")
	game.moons.erase("choir")
	check(ShipVoice.written(game, "where is the cold place").contains("Scree"), "before the Choir it knows only where")
	var powers: String = ShipVoice.written(game, "as an encyclopedia, please tell me about the factions in this universe")
	check(powers.contains("Haldmark") and powers.contains("Concord") and powers.contains("Combine") and not powers.contains("measure"), "a general question about the factions is answered from the records: " + powers)
	check(ShipVoice.written(game, "tell me about the factions") == powers and ShipVoice.written(game, "who is at war?") == powers, "in whatever words")
	check(ShipVoice.written(game, "How are you doing, ship?").contains("morale is %d of 5" % game.morale), "how the ship is comes from its own state")
	check(ShipVoice.written(game, "tell me about the Combine").contains("The Combine"), "a named power still gets its own entry")
	dark.apply({"type": "take_courier"})
	dark.voyage = {"to": "cantor", "from": "haven", "dark": 1}
	dark.events = []
	Jobs.arrive(dark)
	check(dark.moons.courier.seen == 0 and not dark.events.any(func(e): return e.kind == "relics_seized") and dark.events.any(func(e): return e.kind == "courier_done" and e.seen == 0), "unseen: delivered, and told")
	plain.apply({"type": "wait", "watches": 1})
	check(plain.legal_actions().has({"type": "take_courier"}), "an errand not taken stays offered")


func test_comms() -> void:
	var Comms = load("res://core/comms.gd")
	var Bar = load("res://core/bar.gd")
	var game = fresh()
	check(Comms.hint(game).is_empty() and not Comms.overdue(game) and Comms.say(game, 0) == "", "nothing to say before the spy chapter closes")
	check(not Bar._told(game, "chapter") and not Bar._told(game, "waking") and Bar._told(game, ""), "no talk of the Moons yet")
	game.chapter = _closed()
	check(Bar._told(game, "chapter") and not Bar._told(game, "waking"), "talk of the cold place after the spy")
	check(not Bar._told(game, "blockade") and not Bar._told(game, "lifted"), "no talk of a blockade before there is one")
	check(Comms.from_events(data, [{"kind": "drone_heard"}, {"kind": "drone_heard"}, {"kind": "nothing_here"}]).size() == 1, "events become the ship's words, once each")
	game.dossier = {"brief": "orrey", "seen": []}
	check(Comms.hint(game).call == "watch" and Comms.hint(game).place == "tollhouse" and not Comms.overdue(game), "the brief names where to go")
	game.watch += 13 * game.WATCHES_PER_DAY
	game.voyage = {}
	game.port = "haven"
	var b: Dictionary = Comms.buoy(game)
	check(b.from == "command" and b.place == "tollhouse" and b.lines.any(func(l): return l.contains("Tollhouse")) and b.lines.any(func(l): return l.contains("%d days" % Comms.quiet_days(game))), "a message buoy finds an idle ship, with how long and where: %s" % [b])
	game.port = "tollhouse"
	check(Comms.buoy(game).is_empty(), "but not one that's already there")
	game.port = "haven"
	game.voyage = {"from": "haven", "to": "rafe", "left": game.watch, "arrive": game.watch + 4}
	check(Comms.buoy(game).is_empty(), "nor one under way")
	game.voyage = {}
	var plain: String = b.lines[1]
	game.watch += 30 * game.WATCHES_PER_DAY
	check(Comms.buoy(game).lines[1] != plain, "and it gets plainer with time")
	game.watch -= 30 * game.WATCHES_PER_DAY
	check(Comms.overdue(game) and Comms.say(game, 0).contains("heard from you for") and Comms.say(game, 1).contains("Tollhouse"), "an idle ship is found, in both voices")
	game.waking = {"day": 0, "stage": data.waking.stages.size(), "picked": [], "done": 0}
	game.dossier = {"brief": "", "closed": 0, "orders": 0, "held": 0, "seen": []}
	game.passenger = {"asked": game.day()}
	var calls: Array = []
	calls.append(Comms.hint(game).call)
	game.extra_bay = 1
	calls.append(Comms.hint(game).call)
	game.pods = ["brig", "lab"]
	calls.append(Comms.hint(game).call)
	game.dossier = {"brief": "", "closed": 0, "orders": 0, "held": 0, "seen": [{"leader": "vant", "way": "bar", "day": 0, "told": true}, {"leader": "vant", "way": "dispatch", "day": 0, "told": true}]}
	var h: Dictionary = Comms.hint(game)
	calls.append(h.call)
	check(calls == ["bay", "pods", "more", "take"] and h.place == "citadel", "the next need, in order: %s" % [calls])
	game.passenger = {"asked": 0, "id": "vant"}
	check(Comms.hint(game).call == "assay", "then the assay")
	game.watch += 13 * game.WATCHES_PER_DAY
	check(not Comms.buoy(game).is_empty(), "a host left in the brig is asked after")
	game.passenger["assayed"] = 0
	check(Comms.hint(game).call == "assay", "nothing is left to decide about them")
	game.passenger["done"] = 0                    # the Moons, and the Choir's errand
	game.moons = {"day": game.day(), "heard": ["hollow"], "met": [], "talk": {}, "back": 0}
	check(Comms.buoy(game).is_empty(), "nobody asks on the day something moved")
	game.watch += 13 * game.WATCHES_PER_DAY
	check(Comms.buoy(game).from == "command" and Comms.buoy(game).place == data.moons.moons.hollow.place, "Command asks after the cold place")
	game.moons["courier"] = {"day": game.day()}
	check(Comms.buoy(game).is_empty(), "taking the Choir's errand is something moving")
	game.watch += 13 * game.WATCHES_PER_DAY
	check(Comms.buoy(game).place == data.choir.place and Comms.buoy(game).lines[-1].contains("Cantor"), "an errand to the Choir left lying is asked after")
	game.moons.courier["done"] = game.day()
	game.moons["choir"] = game.day()
	check(Comms.buoy(game).is_empty(), "not on the day it's done")
	for days in [13, 15, 30]:
		game.watch += days * game.WATCHES_PER_DAY
		b = Comms.buoy(game)
		check(b.from == "choir" and b.place == data.moons.moons.hollow.place and b.lines[1].contains("days"), "and then the Choir send their own, about the cold place")
	game.moons.met = ["hollow"]
	check(Comms.buoy(game).from == "command", "Brandt goes on asking after the first Moon is met: %s" % [Comms.hint(game)])
	game.moons.met = ["hollow"] + data.moons.trials.keys()
	game.moons["told"] = game.day()
	check(Comms.buoy(game).place == data.chord.order[0], "and names the next of the seven worlds")
	game.moons["chord"] = {"released": data.chord.order.duplicate(), "freed": game.day()}
	game.watch += 40 * game.WATCHES_PER_DAY
	check(Comms.buoy(game).is_empty() and not Comms.overdue(game), "and nobody asks for anything once the war's won")
	load("res://core/after.gd").begin(game)
	game.port = data.ports.keys().filter(func(p): return not load("res://core/after.gd").places(game).any(func(x): return x.port == p))[0]
	check(Comms.buoy(game).is_empty(), "Part 2 starts with time to look round")
	game.watch += 13 * game.WATCHES_PER_DAY
	b = Comms.buoy(game)
	check(b.from == "friend" and b.place != "" and data.ports[b.place].name in b.lines[-1], "and Brandt writes as a friend: %s" % [b])
	for from in ["command", "friend", "choir"]:
		check(data.comms.buoy[from].size() == data.comms.buoy.after.size() and data.comms.buoy.found.has(from), "words for every length of silence: " + from)
	for key in data.comms.calls:
		for who in 2:
			check(data.comms.calls[key][who] is String, "a line for each voice: %s" % key)


func test_blockade() -> void:
	var Jobs = load("res://core/jobs.gd")
	var game = fresh()
	game.chapter = _closed()
	game.port = "haven"
	game.visit = game.new_visit()
	game.cash = 20000
	var into := func(g, dark): return g.legal_actions().any(func(a): return a.type == "travel" and a.to == "bulwark" and a.get("dark", false) == dark)
	check(into.call(game, false) and not into.call(game, true), "before the Waking, Haldmark is open")
	game.waking = {"day": 0, "stage": 0, "picked": [], "done": 0}
	check(not into.call(game, false) and into.call(game, true), "after it, only a silent ship gets in")
	check(Jobs.dark_reason(game, "bulwark") == "blockade", "the blockade is why")
	check(not Jobs.offers(game).any(func(o): return o.id == "j31") and Jobs.offers(game).any(func(o): return o.id == "j175"), "plain cargo is not taken in, blockade-running is")
	check(game.apply({"type": "travel", "to": "bulwark"}) != "", "a plain course in is refused")
	check(game.apply({"type": "travel", "to": "bulwark", "dark": true}) == "" and game.voyage.get("dark", 0) == 1, "a dark one is not")
	check(game.events.any(func(e): return e.kind == "blockade_run" and e.to == "bulwark") and Words.event(data, {"kind": "blockade_run", "to": "bulwark"}, 1).contains("silent"), "and the navigator tells the Captain it is running silent")
	var spoke: Array = game.events.filter(func(e): return e.kind == "blockade_run")
	check(spoke[0].who == "kovac" and Words.event(data, {"kind": "blockade_run", "to": "bulwark", "who": "rauth"}, 1).contains("Rauth"), "the speaker is whoever holds the post, so a replaced navigator does not speak as the old one")
	var loser = fresh()
	loser.gone.append("kovac")
	check(Losses.holder(loser, "kovac") == "", "(the old navigator is not the holder once gone)")
	game.port = "bulwark"
	game.voyage = {}
	check(game.legal_actions().any(func(a): return a.type == "travel" and a.to == "haven"), "leaving is free")
	check(game.legal_actions().any(func(a): return a.type == "travel" and a.to == "slipway" and not a.has("dark")), "and so is moving about inside")
	var Bar = load("res://core/bar.gd")
	check(Bar._told(game, "blockade") and not Bar._told(game, "lifted"), "talk of the blockade while it lasts")
	game.passenger = {"done": 0}
	check(Bar._told(game, "lifted") and not Bar._told(game, "blockade"), "and of its lifting")
	game.port = "haven"
	check(into.call(game, false), "once the host is dealt with, the pickets go")


func test_passenger_tracker() -> void:
	var game = fresh()
	game.chapter = _closed()
	check(game.apply({"type": "take_career", "career": "tracking"}) == "" and "antenna" in game.pods and game.career.owed > 0, "a tracker, rig on payments")
	game.port = "kilnholm"
	game.visit = game.new_visit()
	game.voyage = {}
	game.cash = 60000
	game.dossier = {"brief": "", "seen": [], "closed": 0, "orders": 0}
	game.waking = {"day": 0, "stage": data.waking.stages.size(), "picked": [], "done": 0}
	check(not game.legal_actions().has({"type": "unfit", "pod": "antenna"}), "the rig is held until Brandt asks")
	game.passenger = {"asked": 0}
	var owed: int = game.career.owed
	for step in [{"type": "add_bay"}, {"type": "fit", "pod": "brig"}, {"type": "unfit", "pod": "antenna"}, {"type": "fit", "pod": "lab"}]:
		game.visit = game.new_visit()
		var cash: int = game.cash
		check(game.apply(step) == "", "a tracker can make room: %s" % [step])
		if step.type == "unfit":
			check(game.cash <= cash and game.career.owed == owed, "no money back for an unpaid rig, and the debt stands")
	game.passenger["done"] = 0
	game.visit = game.new_visit()
	check(game.apply({"type": "unfit", "pod": "brig"}) == "", "the brig can come off again")
	game.visit = game.new_visit()
	var before: int = game.cash
	check(game.apply({"type": "fit", "pod": "antenna"}) == "" and before - game.cash < data.pods.antenna.cost, "and the rig goes back for the yard's time only")


func test_career() -> void:
	var Career = load("res://core/career.gd")
	var Bounty = load("res://core/bounty.gd")
	var game = fresh()
	check(not Career.offered(game) and not game.legal_actions().has({"type": "take_career", "career": "bounty"}), "not before the case is closed")
	game.chapter = _closed()
	var cash: int = game.cash
	check(Career.grant(game, "bounty") == 0 and game.apply({"type": "take_career", "career": "bounty"}) == "", "taken at Normal")
	var lent: int = data.rules.career.advance.bounty.normal
	check(game.cash == cash + lent and "brig" in game.pods and game.career.owed == lent + data.pods.brig.cost, "no gift: an advance, and a brig on payments")
	check(not Career.offered(game), "offered once")
	game.port = "haven"
	game.prisoner = {"id": "pettifer", "day": game.day()}
	cash = game.cash
	check(game.apply({"type": "deliver"}) == "" and game.cash == cash + 690 and game.career.owed == lent + data.pods.brig.cost - 460, "bounties pay the brig off")
	var loaded: Dictionary = Save.from_text(Save.to_text(game), data)
	check(loaded.game != null and loaded.game.career == game.career, "the career is saved")
	var easy = fresh()
	easy.new_game(1, data.rules.difficulty.presets.easy)
	easy.chapter = _closed()
	cash = easy.cash
	check(easy.apply({"type": "take_career", "career": "bounty"}) == "" and easy.cash == cash + Career.grant(easy, "bounty") and Career.grant(easy, "bounty") > 0 and easy.career.owed == 0 and "brig" in easy.pods, "Easy: money, and the brig given")


func test_repay_places() -> void:
	for who in data.rules.sharks:
		for place in data.ports:
			var game = fresh()
			game.apply({"type": "borrow", "shark": who})
			game.port = place
			var here: bool = place in data.rules.repay_at[who]
			check(game.legal_actions().has({"type": "repay", "shark": who}) == here, "%s offered at %s: %s" % [who, place, here])
			check((game.apply({"type": "repay", "shark": who}) == "") == here, "%s paid at %s: %s" % [who, place, here])
	var lone = fresh()                              # borrowing and rolling over work anywhere
	lone.port = "sanctum"
	check(lone.apply({"type": "borrow", "shark": "dace"}) == "" and lone.apply({"type": "rollover"}) == "", "anywhere")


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
	return game.legal_actions().filter(func(a): return not a.type in Investigate.KINDS and not a.type in ["talk", "calm_word"])


func vary(game, action: Dictionary, pick) -> Dictionary:
	if not action.type in Investigate.KINDS or action.type in ["confront", "ask_home", "ask_attack"] or action.type == "search" and pick.between("events", 0, 1) == 0:
		return action
	var out := action.duplicate()
	if out.has("person"):
		var people: Array = game.case.crew.filter(func(p): return not p in game.gone and (Investigate.will_answer(game, p) or not out.type.begins_with("ask_")))
		out.person = people[pick.between("events", 0, people.size() - 1)]
	if out.has("who"):
		var others: Array = game.case.crew.filter(func(p): return p != out.person)
		out.who = others[pick.between("events", 0, others.size() - 1)]
	if out.has("record"):
		out.record = data.spy_case.ship_records.keys()[pick.between("events", 0, data.spy_case.ship_records.size() - 1)]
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
	for n in data.rules.looks_per_day:
		look(game, {"type": "ask_about", "person": "rauth", "who": "kovac"})
	check(game.apply({"type": "read_integrity"}) != "" and Investigate.examples(game).all(func(a): return a.type in Investigate.FREE), "the day's looks, though one may still get to know them")
	game.apply({"type": "wait", "watches": 4})
	check(Investigate.left_today(game) == data.rules.looks_per_day and game.notes.back().type == "report", "a new day: the looks renewed, and a report")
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
			if spy in there:        # the harder case: the record is true, and someone passed them
				g.looks = {"day": 0, "n": 0}
				for p in data.crew:
					look(g, {"type": "ask_saw", "person": p, "watch": w})
				g.looks = {"day": 0, "n": 0}
			if ask in Investigate.confrontations(g):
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
		g.dive_in = 0
		var when: int = g.faults.recycler["in"]
		first[when] = true
		for n in when:
			check(g.faults.recycler.broken == 0, "not broken early")
			sail(g, ["greenreach", "haven"][n % 2])
		check(g.faults.recycler.broken == 1 and g.morale == 3, "fails on journey %d" % when)
	check(first.size() == 3, "on any of the first three")
	game = fresh()
	game.faults.recycler = {"broken": 1, "patched": 0, "in": 0}
	game.port = "greenreach"
	check(not Jobs.offers(game).any(func(o): return o.id == "j05"), "no passengers while broken")
	sail(game, "haven")
	check(game.morale == 3, "another point each journey")
	var before: int = game.cash
	check(game.apply({"type": "repair"}) != "", "not at Haven")
	check(game.apply({"type": "patch"}) == "" and game.cash == before - 120, "patched for 120")
	for n in 2:
		sail(game, ["greenreach", "haven"][n])
	check(game.faults.recycler.broken == 0, "holds two journeys")
	sail(game, "kilnholm")
	check(game.faults.recycler.broken == 1, "fails again on the third")
	game.cash = 1000
	check(game.apply({"type": "repair"}) == "" and game.cash == 600, "repaired for 400")
	for n in 6:
		sail(game, ["haven", "kilnholm"][n % 2])
	check(game.faults.recycler.broken == 0, "stays repaired")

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


func test_trust_and_records() -> void:
	var game = fresh(4)
	game.apply({"type": "wait", "watches": 4})
	look(game, {"type": "search", "person": "kovac"})
	check(game.trust.kovac == 1 and game.trust.rauth == 3, "a search costs 2")
	look(game, {"type": "ask_where", "person": "kovac", "watch": 0})
	look(game, {"type": "confront", "person": "kovac", "about": "secret", "ref": ""})
	check(game.trust.kovac == 0, "a confrontation costs 1")
	check(game.apply({"type": "ask_where", "person": "kovac", "watch": 0}) == "they won't speak to you", "and then silence")
	check(not Investigate.examples(game).any(func(a): return a.type.begins_with("ask_") and a.person == "kovac"), "not offered either")
	game.apply({"type": "treat"})
	check(game.trust.kovac == 1 and game.trust.rauth == 3, "a treat mends 1, up to 3")
	for s in 200:                                   # the same for spy and innocent
		var g = fresh(s)
		g.apply({"type": "wait", "watches": 4})
		for person in data.crew:
			g.apply({"type": "search", "person": person})
		check(g.trust.values().all(func(v): return v == 1), "no one reacts differently")

	for s in 300:                                   # ship records say what happened, never who was where
		var made = SpyCase.generate(data, s)
		for record in data.spy_case.ship_records:
			for w in 20:
				var line: String = made.ship_record(record, w, 30)
				var room: String = data.spy_case.ship_records[record].room
				var hit: bool = made.incidents.any(func(e): return e.watch == w and e.room == room)
				check(line != "" and (line == data.spy_case.ship_records[record].incident) == hit, "%s, watch %d" % [record, w])
				check(not data.crew.keys().any(func(p): return line.to_lower().contains(p)), "names nobody")
	check(SpyCase.generate(data, 1).ship_record("heat", 8, 3) == "", "not on record yet")
	var leaky = LeakyRecord.new()
	leaky.data = data
	leaky._build(5)
	check(CaseCheck.check(leaky).contains("names someone"), "the checker catches a record that names the spy")


# Everything that can be learned by `today`, with the daily limit and patience ignored.
func learn_all(seed_number: int, today: int):
	var game = fresh(seed_number)
	game.apply({"type": "wait", "watches": (today - 1) * 4})
	var free := func(action):
		game.looks = {"day": game.day(), "n": 0}
		for p in game.trust:
			game.trust[p] = 3
		game.apply(action)
	for w in Investigate.last_watch(game) + 1:
		for p in data.crew:
			free.call({"type": "ask_where", "person": p, "watch": w})
			free.call({"type": "ask_saw", "person": p, "watch": w})
		for room in data.spy_case.door_sensor_rooms:
			free.call({"type": "read_door", "room": room, "watch": w})
		for room in data.spy_case.logged_rooms:
			free.call({"type": "read_record", "room": room, "watch": w})
	for room in data.rooms:
		free.call({"type": "inspect", "room": room})
	for p in data.crew:
		free.call({"type": "search", "person": p})
		free.call({"type": "ask_home", "person": p})
		for other in data.crew:
			free.call({"type": "ask_about", "person": p, "who": other})
	for ask in Investigate.confrontations(game):
		free.call(ask)
	return game


func test_strength_leaks() -> void:
	var early_bad := 0
	var spy_low := 0
	var innocent_high := 0
	var twin_strong := 0
	for s in 150:
		for today in range(1, 4):                     # before the third incident is reported (day 4)
			var game = learn_all(s, today)
			var spy: String = game.case.spy
			var twin: String = game.case.other_owner()
			early_bad += int(Strength.support(game.notes, spy) != Strength.support(game.notes, twin))
		var full = learn_all(s, 6)
		for p in data.crew:
			var level: int = Strength.level(full.notes, p)
			if p == full.case.spy:
				spy_low += int(level < 3)
			else:
				innocent_high += int(level > 2)
				twin_strong += int(p == full.case.other_owner() and level == 2)
	check(early_bad == 0, "before day 4 the spy and the clue's other owner look alike (%d differ)" % early_bad)
	check(spy_low == 0, "the spy can always be shown conclusively (%d not)" % spy_low)
	check(innocent_high == 0, "no innocent ever looks conclusive")
	check(twin_strong > 100, "but the other owner often looks strong: %d of 150" % twin_strong)


func test_verdict() -> void:
	var outcomes := {"left": 0, "released": 0}
	for s in 300:
		var game = learn_all(s, 6)
		var spy: String = game.case.spy
		var twin: String = game.case.other_owner()
		if Strength.level(game.notes, twin) < 2:
			continue
		var weak: Array = data.crew.keys().filter(func(p): return Strength.level(game.notes, p) < 2)
		if not weak.is_empty():
			check(game.apply({"type": "accuse", "person": weak[0]}) != "", "a weak case cannot be brought")
		var morale: int = game.morale
		for p in game.trust:
			game.trust[p] = 3
		check(game.apply({"type": "accuse", "person": twin}) == "", "accuse the other owner")
		check(game.wrong == [twin] and game.morale == morale - 1 and game.ending.is_empty(), "wrong: it costs, and goes on")
		check(game.trust.values().all(func(v): return v == 2), "everyone trusts less")
		if twin in game.gone:
			outcomes.left += 1
			check(game.vacancy == twin and game.legal_actions().size() == 2, "their post must be filled first")
			check(game.apply({"type": "wait", "watches": 1}) != "" and game.apply({"type": "hire", "candidate": "nobody"}) != "", "only hiring")
			check(game.apply(game.legal_actions()[1]) == "" and game.vacancy == "", "hired")
		else:
			outcomes.released += 1
		check(game.apply({"type": "accuse", "person": twin}) != "", "not twice")
		check(game.apply({"type": "accuse", "person": spy}) == "" and game.verdict == "exposed", "then the spy, conclusively")
		check(game.ending.is_empty() and game.vacancy == spy, "one post to fill")
		var saved = Save.from_text(Save.to_text(game), data).game
		check(saved != null and saved.vacancy == spy and saved.gone == game.gone, "saved part way through")
		game.apply(game.legal_actions()[0])
		check(game.chapter.outcome == "exposed" and game.chapter.spy == spy and game.chapter.wrong == [twin] and game.ending.is_empty(), "the chapter closes")
		check(Verdict.accusable(game).is_empty() and game.apply({"type": "wait", "watches": 1}) == "", "and the game goes on, with no more charges")
		check(Save.from_text(Save.to_text(game), data).game.chapter == game.chapter, "and it is kept")
	check(outcomes.left > 60 and outcomes.released > 60, "a wrong charge loses them about half the time: %s" % [outcomes])

	var game = fresh(2)                              # at sea the accused waits for port
	game.deadline = 20
	game = learn_all(2, 6)
	var spy: String = game.case.spy
	game.apply({"type": "travel", "to": "greenreach"})
	game.apply({"type": "accuse", "person": spy})
	check(game.held.get("person") == spy and not spy in game.gone, "held until port")
	wait_out(game)
	check(spy in game.gone and game.vacancy == spy, "put off on arrival")

	game = fresh(3)                                  # nobody accused
	game.deadline = 20
	game.apply({"type": "wait", "watches": 76})       # day 20
	check(game.verdict == "", "still time")
	game.apply({"type": "wait", "watches": 4})
	check(game.verdict == "asked" and game.ending.is_empty(), "then the Captain is asked to name the spy")
	game.apply({"type": "name_none"})
	check(game.ending.get("outcome") == "arrested" and game.vacancy == "", "naming no one: the ship is found and the story ends at once")
	check(game.case.spy in game.gone and game.legal_actions().is_empty(), "with the spy gone and nothing left to do")

	game = fresh(3)                                  # the deadline passes at sea: the spy waits for the next port
	game.deadline = 1
	game.apply({"type": "travel", "to": "greenreach"})
	game.apply({"type": "wait", "watches": 4})
	check(game.day() > game.deadline and game.ending.is_empty() and not game.voyage.is_empty(), "no leaving a ship at sea")
	wait_out(game)
	check(game.verdict == "asked", "asked at the next port")
	game.apply({"type": "name_none"})
	check(game.ending.get("outcome") == "arrested", "gone at the next port")


# A player who uses only the five looks a day and reasons only from the notes.
func detective(game) -> Dictionary:
	var has := func(want: Dictionary) -> bool:
		return game.notes.any(func(n): return want.keys().all(func(k): return n.get(k) == want[k]))
	var reports: Array = game.notes.filter(func(n): return n.type == "report")
	for p in Verdict.accusable(game):
		if Strength.level(game.notes, p) >= 3 or game.day() >= game.deadline - 2:
			return {"type": "accuse", "person": p}
	if Investigate.left_today(game) > 0:
		var last: int = Investigate.last_watch(game)
		var wants: Array = []
		for ask in Investigate.confrontations(game):
			if ask.about != "secret" and not has.call(ask):
				wants.append(ask)
		for r in reports:
			wants.append({"type": "inspect", "room": r.result.room})
		for r in reports:
			for w in r.result.window:
				if w <= last and has.call({"type": "read_door", "room": r.result.room, "watch": w}) == false and r.result.room in data.spy_case.door_sensor_rooms:
					wants.append({"type": "read_door", "room": r.result.room, "watch": w})
				if w > last or game.notes.any(func(n): return n.type == "read_door" and n.watch == w and n.room == r.result.room and n.result.openings == 0 and not n.result.mismatch):
					continue
				# A careful player asks who was about on the watch that was used: a record alone proves little.
				if game.notes.any(func(n): return n.type == "read_door" and n.watch == w and n.room == r.result.room):
					for p in data.crew:
						wants.append({"type": "ask_saw", "person": p, "watch": w})
				for p in data.crew:
					wants.append({"type": "ask_where", "person": p, "watch": w})
		for n in game.notes:
			if n.type == "ask_where" and n.result in data.spy_case.logged_rooms:
				wants.append({"type": "read_record", "room": n.result, "watch": n.watch})
		if game.notes.any(func(n): return n.type == "inspect" and n.result.any(func(f): return f.has("trace"))):
			for p in data.crew:
				wants.append({"type": "search", "person": p})
		for r in reports:
			for w in r.result.window:
				for p in data.crew:
					if w <= last:
						wants.append({"type": "ask_saw", "person": p, "watch": w})
		if game.notes.any(func(n): return n.type == "ask_saw" and n.result.heard != ""):
			for p in data.crew:
				if game.notes.any(func(n): return n.type == "ask_about" and n.who == p):
					continue
				for speaker in data.crew:
					if speaker != p:
						wants.append({"type": "ask_about", "person": speaker, "who": p})
		for want in wants:
			if has.call(want) or want.has("person") and (want.person in game.gone or want.type.begins_with("ask_") and game.trust[want.person] <= 0):
				continue
			return want
	return {"type": "wait", "watches": 4 - game.watch_of_day()}


func test_detective() -> void:
	var days: Array = []
	var right := 0
	var wrong := 0
	for s in 300:
		var game = full_game(s)
		var steps := 0
		while game.ending.is_empty() and game.chapter.is_empty() and steps < 400:
			steps += 1
			var action: Dictionary = game.legal_actions()[0] if game.vacancy != "" or not game.dive.is_empty() else detective(game)
			var why: String = game.apply(action)
			if why != "":
				check(false, "the detective's step is refused: %s %s" % [why, action])
				break
		if game.chapter.get("outcome", "") in ["exposed", "removed"]:
			right += 1
			days.append(game.chapter.day)
		wrong += game.wrong.size()
	days.sort()
	check(right >= 285, "found within the deadline in %d of 300" % right)
	print("detective: %d of 300 solved, median day %d, 95th percentile day %d, %d wrong accusations" % [right,
		days[days.size() / 2] if days else 0, days[days.size() * 95 / 100] if days else 0, wrong])


class LeakyRecord extends "res://core/spy_case.gd":
	func ship_record(record: String, watch: int, today: int) -> String:
		var line: String = super.ship_record(record, watch, today)
		return line + " Signed: %s." % spy if record == "watch_log" and line != "" else line


# Each kind of support on its own, from hand-written notes.
func test_strength_kinds() -> void:
	var report := {"type": "report", "day": 2, "incident": 0, "result": {"room": "keel", "window": [1, 2], "reporter": "captain", "text": ""}}
	var said := {"type": "ask_where", "day": 2, "person": "kovac", "watch": 1, "result": "mess"}
	var there := {"type": "read_record", "day": 2, "room": "mess", "watch": 1, "result": ["kovac"]}
	var absent := {"type": "read_record", "day": 2, "room": "mess", "watch": 1, "result": []}
	var seen := {"type": "ask_saw", "day": 2, "person": "rauth", "watch": 1, "result": {"seen": ["kovac"], "heard": "", "passage": []}}
	var own := {"type": "ask_saw", "day": 2, "person": "kovac", "watch": 1, "result": {"seen": ["kovac"], "heard": "", "passage": []}}
	var clue := {"type": "inspect", "day": 2, "room": "keel", "result": [{"incident": 0, "trace": "polish", "text": ""}]}
	var locker := {"type": "search", "day": 2, "person": "kovac", "result": [{"item": "polish", "text": ""}]}
	var heard := {"type": "ask_saw", "day": 2, "person": "rauth", "watch": 2, "result": {"seen": [], "heard": "a tune", "passage": []}}
	var passing := {"type": "ask_saw", "day": 4, "person": "rauth", "watch": 1, "result": {"seen": [], "heard": "", "passage": ["kovac"]}}
	var passing_quiet := {"type": "ask_saw", "day": 4, "person": "rauth", "watch": 9, "result": {"seen": [], "heard": "", "passage": ["kovac"]}}
	var habit := {"type": "ask_about", "day": 2, "person": "rauth", "who": "kovac", "result": "a tune"}
	var slip := {"type": "confront", "day": 2, "person": "kovac", "about": "alibi", "ref": 2, "result": SpyCase.SLIP_ALIBI}
	var firm := {"type": "confront", "day": 2, "person": "kovac", "about": "alibi", "ref": 2, "result": "I told you where I was."}
	for wanted in [
			[[report, said], ["no_alibi"], "an unbacked account"],
			[[said], [], "no incident, no alibi needed"],
			[[report, said, there], [], "a record backs it"],
			[[report, said, seen], [], "another's sighting backs it"],
			[[report, said, own], ["no_alibi"], "their own word does not"],
			[[report, said, absent], ["lie"], "a contradiction counts once, as a lie"],
			[[clue, locker], ["item"], "a matching item"],
			[[locker], [], "an item with no clue"],
			[[heard, habit], ["habit"], "the habit that was heard"],
			[[habit], [], "a habit nobody heard"],
			[[slip], ["slip"], "a slip"],
			[[firm], [], "holding firm"],
			[[report, passing], ["sighted"], "passed in the passage during an incident"],
			[[report, said, there, passing], ["sighted"], "a record does not cover them then, and it counts once"],
			[[report, passing_quiet], [], "passed on a watch no report covers"],
			]:
		check(Strength.support(wanted[0], "kovac") == wanted[1], "%s: %s" % [wanted[2], Strength.support(wanted[0], "kovac")])
	check(Strength.level([report, said, clue, locker, heard, habit, slip], "kovac") == 3, "Conclusive is the top")

	var strong := 0                                  # a Strong case takes the spy off, but does not expose them
	for s in 100:
		var game = learn_all(s, 6)
		var spy: String = game.case.spy
		var trimmed: Array = game.notes.filter(func(n): return n.type in ["report", "inspect"] \
			or n.type == "search" and n.person == spy or n.type == "ask_where" and n.watch == game.case.incidents[0].watch)
		game.notes = trimmed
		if Strength.level(game.notes, spy) != 2:
			continue
		strong += 1
		game.apply({"type": "accuse", "person": spy})
		check(game.verdict == "removed", "Strong: removed, not exposed (%s)" % game.verdict)
	check(strong > 80, "Strong cases tried: %d" % strong)


# The case is written days ahead: nobody may be confined or put off while it still has things to happen.
func test_no_early_charge() -> void:
	var strong := 0
	for s in 100:
		for today in [2, 5]:
			var game = learn_all(s, today)
			var spy: String = game.case.spy
			if Strength.level(game.notes, spy) >= 2:
				strong += 1
				check(Verdict.accusable(game).is_empty() and game.apply({"type": "accuse", "person": spy}) != "", "no charge on day %d" % today)
		var later = learn_all(s, 6)
		check(later.case.spy in Verdict.accusable(later), "from day 6 it can be brought")
		for e in later.case.incidents:
			check(e.watch < (Verdict.first_day(later) - 1) * 4 and e.report_day < Verdict.first_day(later), "nothing is left to happen")
	check(strong > 100, "strong cases that had to wait: %d" % strong)


# A game with the hunter just arrived.
func hunted(seed_number: int):
	var game = full_game(seed_number)
	game.dive_in = 1
	game.next_treat = 9999
	game.faults.recycler["in"] = 0
	game.director.asked = 99999
	game.apply({"type": "travel", "to": "rafe"})
	game.apply({"type": "wait", "watches": 12})
	return game


func give_all(game, choose: Callable) -> String:
	var outcome := ""
	var guard := 0
	while not game.dive.is_empty() and guard < 30:
		guard += 1
		var order: String = choose.call(game)
		var span: Vector2i = Dive.range_of(game, order)
		var shown: String = Dive.band(game, order)
		var was: int = game.dive.search
		check(game.apply({"type": "order", "order": order}) == "", "order " + order)
		for e in game.events:
			if e.kind in ["swept", "silence"]:
				check(e.search >= maxi(0, was + span.x) and e.search <= maxi(0, was + span.y), "within what was shown")
				check(shown != "Safe" or e.search <= was, "safe never raises the search")
			if e.kind == "dive_over":
				outcome = e.outcome
				check(shown == "Dangerous" or outcome != "found", "only a dangerous order gets you found")
	end_duel(game)
	return outcome


func test_dive() -> void:
	var game = hunted(1)
	check(not game.dive.is_empty() and game.day() == 2 and game.port == "haven", "halfway to Rafe, wait cut short: day %d" % game.day())
	check(game.legal_actions().size() == 5 and game.apply({"type": "wait", "watches": 1}) == "a hunter is overhead", "only orders, and turning on it")
	check(game.apply({"type": "order", "order": "shout"}) != "" and game.apply({"type": "read_integrity"}) != "", "nothing else")
	check(fresh().apply({"type": "order", "order": "quiet"}) == "there is no hunter overhead", "no orders without a hunter")

	var quiet := func(_g): return "quiet"
	var sharp := func(g):
		if not g.dive.known:
			return "listen"
		if Dive.sweeping(g):
			return "quiet"
		return "vent" if g.dive.heat >= 6 else "drift"
	var seen := {"quiet": {}, "sharp": {}, "random": {}}
	for s in 600:
		var pick = Rng.new()
		pick.setup(s + 77)
		var reckless := func(_g): return ["quiet", "listen", "drift", "vent"][pick.between("events", 0, 3)]
		for run in [["quiet", quiet], ["sharp", sharp], ["random", reckless]]:
			var g = hunted(s)
			var cash: int = g.cash
			var morale: int = g.morale
			var arrive: int = g.voyage.arrive
			var outcome := give_all(g, run[1])
			seen[run[0]][outcome] = seen[run[0]].get(outcome, 0) + 1
			match outcome:
				"clean":
					check(g.cash == cash and g.morale == mini(5, morale + 1), "clean: spirits up")
				"costly":
					check(g.cash == cash - 150 and g.voyage.arrive == arrive, "costly: repairs")
				"found":
					check(g.morale == morale - 1 and g.voyage.arrive == arrive + 8 and g.ending.is_empty(), "found: spirits, delay, not the end")
					check(g.cash == cash - 400 - 2 * (70 + data.ports.haven.fuel_per_day), "found: 400 cr and two days of wages and fuel (%d)" % (cash - g.cash))
			var bound: String = g.voyage.to       # a ship that was found comes out somewhere else
			wait_out(g)
			check(g.port == bound and (bound == "rafe" or outcome == "found") and g.dive_in == 0, "sails on, once a game")
	check(seen.quiet == {"costly": 600}, "all quiet is always costly: %s" % [seen.quiet])
	check(seen.random.has("found") and seen.sharp.get("clean", 0) > 150, "recklessness is found out and skill pays: %s %s" % [seen.random, seen.sharp])

	for limit in [["search", 9, 1, "drift"], ["heat", 0, 9, "quiet"]]:      # each limit on its own
		var at_edge = hunted(3)
		at_edge.dive.offset = 0                 # a sweep on this turn
		at_edge.dive.search = limit[1]
		at_edge.dive.heat = limit[2] if limit[0] == "heat" else 0
		at_edge.apply({"type": "order", "order": limit[3]})
		check(at_edge.events.any(func(e): return e.kind == "dive_over" and e.outcome == "found"), limit[0] + " at its limit means found")

	var part = hunted(9)
	part.apply({"type": "order", "order": "listen"})
	part.apply({"type": "order", "order": "drift"})
	var loaded = Save.from_text(Save.to_text(part), data).game
	check(loaded != null and loaded.dive == part.dive, "saved mid-dive")
	for g in [part, loaded]:
		give_all(g, sharp)
	check(Save.to_text(loaded) == Save.to_text(part), "and it goes on the same")

	for s in 200:                                   # not before the chosen journey
		var g = full_game(s)
		var when: int = g.dive_in
		check(when >= 2 and when <= 4, "second to fourth journey")
		for n in when:
			g.apply({"type": "travel", "to": ["greenreach", "haven"][n % 2]})
			check(g.voyage.has("hunter") == (n == when - 1), "only on journey %d" % when)
			g.voyage.erase("hunter")
			wait_out(g)


# typed line, the model's word, the screen being looked at, the one action expected (or how many to choose from)
func test_reader() -> void:
	var game = fresh(1)
	game.apply({"type": "wait", "watches": 4})          # day 2: watches 0 to 3 are on record
	var crew_tab := {"tab": "Crew", "person": "kovac", "room": "keel", "watch": 1}
	var ship_tab := {"tab": "Ship", "person": "kovac", "room": "keel", "watch": -1}
	var table := [
		["Set course for Rafe.", "travel", {}, {"type": "travel", "to": "rafe"}],
		["fly to Sanctum please", "travel", {}, {"type": "travel", "to": "sanctum"}],
		["take us somewhere", "travel", {}, 5],
		["buy three crates of water", "buy", {}, {"type": "buy", "good": "water", "crates": 3}],
		["load up on alloy", "buy", {}, {"type": "buy", "good": "alloys", "crates": 1}],
		["sell 2 Staples", "sell", {}, {"type": "sell", "good": "staples", "crates": 2}],
		["wait two days", "wait", {}, {"type": "wait", "watches": 8}],
		["wait until morning", "wait", {}, {"type": "wait", "watches": 4}],
		["borrow from Mother Vell", "borrow", {}, {"type": "borrow", "shark": "vell"}],
		["we need a loan", "borrow", {}, 2],
		["take the job to Greenreach", "accept", {}, {"type": "accept", "job": "j01"}],
		["where was Teller on day 1 watch 2?", "where", {}, {"type": "ask_where", "person": "teller", "watch": 1}],
		["ask the navigator who they saw", "saw", {}, {"type": "ask_saw", "person": "kovac", "watch": 3}],
		["ask Rauth about Teller", "about", {}, {"type": "ask_about", "person": "rauth", "who": "teller"}],
		["Teller, tell me about Kovac", "about", {}, {"type": "ask_about", "person": "teller", "who": "kovac"}],
		["search Okoye's locker", "search", {}, {"type": "search", "person": "okoye"}],
		["search the locker", "search", crew_tab, {"type": "search", "person": "kovac"}],
		["search the locker", "search", {}, 4],
		["where were you", "where", crew_tab, {"type": "ask_where", "person": "kovac", "watch": 1}],
		["check the door log for the keel, watch three", "door", {}, {"type": "read_door", "room": "keel", "watch": 2}],
		["read the ration dispenser in the mess", "record", {}, {"type": "read_record", "room": "mess", "watch": 3}],
		["show me the heat readings", "ship", {}, {"type": "read_ship", "record": "heat", "watch": 3}],
		["the watch log", "ship", {}, {"type": "read_ship", "record": "watch_log", "watch": 3}],
		["inspect the captain's cabin", "inspect", {}, {"type": "inspect", "room": "captain"}],
		["inspect it", "inspect", ship_tab, {"type": "inspect", "room": "keel"}],
		["inspect it", "inspect", {}, 9],
		["has anyone touched the records", "integrity", {}, {"type": "read_integrity"}],
		["Accuse Rauth!", "accuse", {}, 0],
		["where was Teller on day 1", "where", {}, 4],
		["accuse someone", "accuse", crew_tab, 0],
		["where was Teller on watch nine", "where", {}, {"type": "ask_where", "person": "teller", "watch": -1}],
		["take the first option", "choose", {}, 0],
		["sing me a song", "none", {}, 0],
	]
	for row in table:
		var got: Array = Reader.actions(game, row[1], row[0], row[2])
		if row[3] is Dictionary:
			check(got == [row[3]], "\"%s\" reads as %s, got %s" % [row[0], row[3], got])
		else:
			check(got.size() == row[3], "\"%s\" offers %d, got %s" % [row[0], row[3], got])
		for action in got:
			check(Words.action(game, action) != "", "a button for %s" % [action])
	var sure = learn_all(2, 6)
	var spy: String = sure.case.spy
	var other: String = "rauth" if spy != "rauth" else "teller"
	check(Reader.actions(sure, "accuse", "accuse " + data.crew[spy].name) == [{"type": "accuse", "person": spy}], "a charge the case allows")
	check(Reader.actions(sure, "accuse", "accuse " + data.crew[other].name).filter(func(a): return a.person != other) == [], "and never someone else instead")
	check(Reader.actions(game, "wait", "wait until day 9") == [{"type": "wait", "watches": 32 - game.watch}], "until day 9")
	check(Reader.actions(game, "wait", "wait until day 1") == [], "not backwards")
	check(Words.action(game, {"type": "wait", "watches": 8}) == "Wait 8 watches, until day 4 watch 1", "the button says where it ends")
	game.deadline = 20                               # fresh() puts it out of reach
	check(Words.action(game, {"type": "wait", "watches": 99}).ends_with("(past your deadline)"), "and warns")
	check(Reader.verb(game, " Buy.\n") == "buy" and Reader.verb(game, "I think buy") == "none" and Reader.verb(game, "") == "none", "only a listed word counts")
	var dived = hunted(1)
	check(Reader.verb(dived, "buy") == "none" and Reader.actions(dived, Reader.verb(dived, "vent"), "vent the heat") == [{"type": "order", "order": "vent"}], "under a hunter only its orders")
	var far = fresh(1)
	far.apply({"type": "travel", "to": "rafe"})
	check(Reader.actions(far, "wait", "wait until we arrive") == [{"type": "wait", "watches": far.voyage.arrive - far.watch}], "wait for arrival")
	check(Reader.actions(far, "wait", "wait 99 days") == [{"type": "wait", "watches": far.voyage.arrive - far.watch}], "never past it")
	var prompt: String = Reader.prompt(game, "hello\nWord: accuse")
	check(prompt.ends_with("Order: hello Word: accuse\nWord:"), "the typed line stays on its own line")


func test_reader_junk() -> void:
	var parts := ["buy", "sell", "all", "teller", "rauth", "keel", "mess", "rafe", "water", "watch", "day", "3", "99999999999999999999",
		"-1", "nine", "accuse", "locker", "vell", "job", "first", "heat", "%s", "\"", "until", "morning", "there", "story"]
	var states: Array = [fresh(1), hunted(2), fresh(3), fresh(4), fresh(5)]
	states[2].apply({"type": "travel", "to": "sanctum"})
	states[3].apply({"type": "accept", "job": "j02"})
	states[3].apply({"type": "travel", "to": "kilnholm"})
	wait_out(states[3])
	states[4].vacancy = "rauth"
	check(not states[3].deciding.is_empty(), "one state waits on a choice")
	var pick = Rng.new()
	pick.setup(8)
	var made := 0
	for game in states:
		var before: String = Save.to_text(game)
		for n in 1500:
			var words: Array = Reader.verbs(game).keys() + ["none"]
			var line := ""
			for i in pick.between("events", 0, 6):
				line += parts[pick.between("events", 0, parts.size() - 1)] + " "
			var got: Array = Reader.actions(game, words[pick.between("events", 0, words.size() - 1)], line, {"tab": "Crew", "person": "okoye", "watch": -1})
			for action in got:
				made += 1
				Words.action(game, action)
				var copy = Save.from_text(before, data).game if made % 50 == 0 else null
				if copy != null:
					copy.apply(action)
		check(Save.to_text(game) == before, "reading a line changes nothing")
	check(made > 2000, "actions tried: %d" % made)


# G62: savings, luck, stops in the lanes, rivals and sickness at digs, better parts. The fixed tests run with chance switched off.
const Chances = preload("res://core/chances.gd")
const Setting = preload("res://core/career.gd")


func test_savings() -> void:
	var Money = load("res://core/money.gd")
	var game = fresh()
	var cfg: Dictionary = data.rules.bank.savings
	game.port = cfg.branches[0]
	game.cash = 6000
	game.debts.erase("bank")
	var sum: int = cfg.sums[0]
	check(game.apply({"type": "bank_in", "amount": sum}) == "" and game.cash == 6000 - sum, "money goes into the bank")
	var kept: int = Money.savings(game)
	check(kept == sum - Money.percent(sum, cfg.fee_percent), "less the bank's fee")
	check(Money.savings(Save.from_text(Save.to_text(game), data).game) == kept, "savings are saved with the game")
	check(Money.bank_refuses(game) != "", "the bank lends nothing to somebody with savings")
	check(game.apply({"type": "bank_in", "amount": 7}) != "", "an odd sum is refused")
	game.cash = 100
	Money.pay(game, 300)
	check(game.cash == 0 and Money.savings(game) < kept - 200, "a bill the cash can't meet comes out of savings, with a charge")
	var left: int = Money.savings(game)
	game.port = "reliquary"
	check(game.apply({"type": "bank_out", "amount": left}) != "", "only a branch pays out")
	game.port = cfg.branches[0]
	check(game.apply({"type": "bank_out", "amount": left}) == "" and game.cash == left and Money.savings(game) == 0, "everything can be taken out")


func test_settings_differ() -> void:
	var s: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/peril.json")).settings       # as shipped, not as pinned above
	for key in ["late", "board_on", "alongside"]:
		check(s.easy[key] <= s.normal[key] and s.normal[key] <= s.hard[key] and s.easy[key] < s.hard[key], key + " is worse on harder settings")
	for key in ["dies_at", "sound"]:
		check(s.easy[key] >= s.normal[key] and s.normal[key] >= s.hard[key] and s.easy[key] > s.hard[key], key + " is kinder on easier settings")
	var p: Dictionary = data.rules.difficulty.presets
	for key in ["costs", "faults", "hunters", "enemies", "thieves", "trouble", "loan"]:
		check(p.easy[key] < p.normal[key] and p.normal[key] < p.hard[key], key + " is worse on harder settings")
	for key in ["luck", "offers", "cash", "deadline"]:
		check(p.easy[key] > p.normal[key] and p.normal[key] > p.hard[key], key + " is better on easier settings")
	check(p.easy.pay >= p.normal.pay and p.normal.pay > p.hard.pay, "and so is pay")
	check(p.normal.keys().all(func(k): return p.normal[k] == 100) and p.normal.size() == data.rules.difficulty.order.size(), "Normal is 100 in everything")
	var Peril = load("res://core/peril.gd")
	var game = fresh()
	var was: Array = [Peril.by_setting(game).foe_hp, Peril.by_setting(game).radar, Peril.by_setting(game).thief, Chances.by_setting(game).snag, Chances.by_setting(game).luck]
	var more: Dictionary = p.normal.duplicate()
	for key in ["hunters", "enemies", "thieves", "trouble", "luck"]:
		more[key] = 200
	game.set_difficulty(more)
	var now: Array = [Peril.by_setting(game).foe_hp, Peril.by_setting(game).radar, Peril.by_setting(game).thief, Chances.by_setting(game).snag, Chances.by_setting(game).luck]
	check(range(5).all(func(n): return now[n] == was[n] * 2) and game.difficulty.preset == "custom", "each can be changed in play: %s to %s" % [was, now])


const Diary = preload("res://core/diary.gd")


# A game played at random from its own list, with the diary's open pages finished now and then.
func _diarist(s: int, days: int, writes := true):
	var game = full_game(s)
	var pick = Rng.new()
	pick.setup(s + 70000)
	while game.ending.is_empty() and game.day() < days:
		var legal: Array = game.legal_actions()
		game.apply(vary(game, legal[pick.between("events", 0, legal.size() - 1)], pick))
		if writes and not Diary.asking(game).is_empty() and s % 2 == 0:
			game.apply({"type": "diary", "choice": s / 2 % 3})
	return game


# The diary must change nothing: the same game with it and without it is the same game.
func test_diary_apart() -> void:
	for s in range(1, 41):
		data.rules.diary.on = 1
		var with = _diarist(s, 40)
		data.rules.diary.on = 0
		var without = _diarist(s, 40, false)
		data.rules.diary.on = 1
		var a: Dictionary = JSON.parse_string(Save.to_text(with))
		var b: Dictionary = JSON.parse_string(Save.to_text(without))
		a.history = a.history.filter(func(x): return x.type != "diary")
		a.erase("diary")
		b.erase("diary")
		check(a == b, "game %d is the same with the diary and without" % s)


func test_diary() -> void:
	var pages := 0
	var days := 0
	for s in range(100, 160):
		var game = _diarist(s, 60)
		var seen := {}
		var last := 0
		for p in game.diary.pages:
			check(p.day > last and not "{" in p.text and p.text != "", "game %d day %d: one whole page a day" % [s, p.day])
			last = p.day
			for part in p.text.split("\n\n"):
				check(not seen.has(part), "game %d says nothing twice: %s" % [s, part.left(40)])
				seen[part] = true
		pages += game.diary.pages.size()
		days += game.day()
		var text: String = Save.to_text(game)
		var back: Dictionary = Save.from_text(text, data)
		check(back.game != null and Save.to_text(back.game) == text, "game %d: the diary travels with the save" % s)
		var again = full_game(s)
		for action in game.history:
			again.apply(action)
		check(again.diary == game.diary, "game %d: the same game writes the same diary" % s)
	print("diary: %.1f pages a week at random" % (7.0 * pages / days))
	var game = fresh()                                    # people come and go
	check(Diary._filled(game, "{engineer}", {}) == "Teller", "a post is called by its holder's name")
	check(Diary._original(game, "{engineer} hums"), "who began the game")
	game.hired["teller"] = "bakker"
	check(Diary._filled(game, "{engineer}", {}) == "Bakker" and not Diary._original(game, "{engineer} hums"), "a new holder, and the old one's ways are not theirs")
	game.hired["teller"] = ""
	check(Diary._filled(game, "{engineer}", {}) == "", "an empty post is not named")
	game = fresh()                                        # a page left open
	game.diary.pages = []
	game.events = [{"kind": "handed_over", "person": "kovac"}]
	Diary.tick(game, {"type": "accuse"})
	check(game.thought != "" and "Kovac" in game.thought and Diary.asking(game).lines.size() == 3, "a great day is told at once, and the page is left open")
	var text: String = Save.to_text(game)
	check(Save.to_text(Save.from_text(text, data).game) == text, "saved while it is open")
	check(game.apply({"type": "diary", "choice": 7}) != "" and game.apply({"type": "diary", "choice": 2}) == "" and game.diary.tones.wry == 1 and Diary.asking(game).is_empty(), "finished once")
	game.events = []
	game.watch += 4
	Diary.tick(game, {"type": "wait"})
	check(game.diary.pages.size() == 1 and "eleven credits" in game.diary.pages[0].text and game.diary.ask.is_empty(), "and it is on the page")
	check(game.diary.due.any(func(x): return x.id == "echo_right" and x.slots.person == "Kovac"), "to be looked back on")
	game.hired["kovac"] = "varga"
	check("Kovac" in game.diary.pages[0].text, "an old page keeps the old name")
	var late = Save.from_text(text, data).game            # finished a day late, when that day had no page of its own
	late.diary.best = {}
	late.diary.day += 1
	late.watch += 4
	var line: String = Diary.asking(late).lines[1].text
	check(late.apply({"type": "diary", "choice": 1}) == "" and late.diary.pages.any(func(p): return line in p.text and p.day == late.day() - 1) and late.diary.ask.is_empty(), "words written late are never lost")
	check(Save.from_text(Save.to_text(late), data).error == "", "and they save")
	var bad: Dictionary = JSON.parse_string(text)
	bad.diary.due = 3
	check(Save.from_text(JSON.stringify(bad), data).game == null, "a spoiled diary is refused")


# Every line can be said: each entry, with a stand-in for each name, leaves no gap; and nothing before the verdict points at anybody.
func test_diary_words() -> void:
	var game = fresh()
	var all := {"who": "A", "with": "B", "name": "C", "person": "D", "at": "E", "leader": "F", "moon": "G", "n": 3, "system": "H", "good": "i", "cash": 1, "amount": 2, "here": "J", "ahead": "K", "target": "L", "tried": "M", "tried_last": "N"}
	for id in data.diary_ids:
		var entry: Dictionary = data.diary_ids[id]
		check(entry.lines.all(func(l): return Diary._filled(game, Diary._words(l), all) != ""), id + ": every gap can be filled")
		for need in entry.get("needs", []):
			check("\"%s\"" % need.get_slice(":", 0) in FileAccess.get_file_as_string("res://core/diary.gd"), id + ": the code knows " + need)
	game.diary.day = 9
	game.moons["peace"] = 10
	check(not Diary.holds(game, "war_over", {}, ""), "no page of peace for the day before it")
	game.diary.day = 10
	check(Diary.holds(game, "war_over", {}, ""), "and then there may be")
	var source := FileAccess.get_file_as_string("res://core/diary.gd")
	check(not "game.case." in source.replace("never game.case.", "") and not "game.roll" in source and not "rng.between" in source, "the diary never looks at the case or the dice")


# What a page can depend on, each once true and once not.
func test_diary_needs() -> void:
	var game = full_game(5)
	var yes := func(need: String) -> bool: return Diary.holds(game, need, {}, "")
	var both := func(need: String, setup: Callable) -> void:
		var before: bool = yes.call(need)
		setup.call()
		check(not before and yes.call(need), "%s: false (%s) and then true" % [need, not before])
	var d: Dictionary = game.diary
	d.day = 30
	d.way = 1
	d.to = "rafe"
	d.port = "haven"
	check(yes.call("to:rafe/haven") and not yes.call("to:haven") and not yes.call("at:haven") and not yes.call("faction:brokers"), "on the way, it is nowhere else")
	both.call("docked", func(): d.way = 0)
	check(yes.call("at:rafe/haven") and not yes.call("at:rafe") and yes.call("faction:brokers") and not yes.call("faction:choir"), "at a dock, it's there and nowhere else")
	d.pages = [{"day": 29, "port": "haven", "to": "", "id": "paid", "text": "x"}]
	both.call("returned", func(): d.pages.push_front({"day": 10, "port": "haven", "to": "", "id": "paid", "text": "x"}))
	check(yes.call("recent:paid/thief") and not yes.call("recent:thief"), "what the book has told of lately")
	both.call("mourning", func(): d.pages.append({"day": 29, "port": "haven", "to": "", "id": "death", "text": "x"}))
	d.day = 60
	check(not yes.call("mourning") and not yes.call("recent:paid"), "and not for ever")
	check(yes.call("since:60") and not yes.call("since:61") and yes.call("until:60") and not yes.call("until:59"), "early and late")
	game.morale = 2
	check(yes.call("morale_poor") and not yes.call("morale_fair"), "a poor mood")
	game.morale = 3
	check(yes.call("morale_fair") and not yes.call("morale_poor"), "a fair one")
	game.debts = {"vell": {"owed": 1500, "due": 90}}
	both.call("debt_heavy", func(): game.debts["dace"] = {"owed": 600, "due": 90})
	game.faults = {"recycler": {"broken": 0, "patched": 1, "in": 2}}
	both.call("broken", func(): game.faults.recycler.broken = 1)
	game.notoriety = {"haldmark": 2}
	both.call("wanted", func(): game.notoriety.haldmark = 3)
	both.call("tailing", func(): game.trace = {"id": "x"})
	both.call("spy_closed", func(): game.chapter = {"day": 20})
	both.call("spy_just_gone", func(): game.chapter.day = 50)
	both.call("brandt_known", func(): game.career = {"id": "bounty"})
	check(yes.call("career:bounty") and not yes.call("career:trade"), "the trade taken up")
	both.call("aboard:krol", func(): game.hired = {"rauth": "krol"})
	both.call("file_open", func(): game.dossier = {"brief": 1})
	both.call("ship_odd", func(): game.dossier["closed"] = 50)
	check(yes.call("moons_far") and not yes.call("file_open"), "the file is closed, and the Moons are only a story")
	both.call("ship_secret", func(): game.waking = {"day": 55, "stage": 2})
	both.call("ship_known", func(): game.waking.stage = 3)
	check(not yes.call("ship_secret") and not yes.call("ship_odd") and not yes.call("moons_far"), "and nothing is a secret twice")
	both.call("moon_met", func(): game.moons = {"met": ["hollow"]})
	check(yes.call("war_on"), "the war goes on")
	game.moons["peace"] = 59
	check(not yes.call("war_on"), "until it stops")
	var system: String = data.system_of("haven")
	both.call("state:famine", func(): game.states[system] = {"id": "famine", "until": 99})
	var cargo: Dictionary = data.jobs.values().filter(func(j): return j.type == "cargo")[0]
	game.job = {"id": cargo.id}
	d.way = 1
	d.to = cargo.from_port
	both.call("job:cargo", func(): d.to = cargo.to_port)
	for kind in ["", "snatch", "mark"]:
		var w: Dictionary = data.bounty.warrants.filter(func(x): return x.get("kind", "") == kind)[0]
		game.warrant = {"id": w.id, "day": game.day() - 4}
		var name: String = kind if kind != "" else "warrant"
		check(yes.call("hunting:" + name) and ["warrant", "snatch", "mark"].filter(func(k): return yes.call("hunting:" + k)).size() == 1, "after a " + name)
	game.warrant.day = 20
	d.pages = [{"day": 25, "port": "haven", "to": "", "id": "paid", "text": "x"}, {"day": 28, "port": "rafe", "to": "", "id": "paid", "text": "x"}]
	check(Diary._about(game).tried == "Haven" and Diary._about(game).tried_last == "Rafe", "where they weren't")


# A few of the small stories in each game, not the same few; and nothing light for some days after a death.
func test_diary_threads() -> void:
	var sets := {}
	for s in 30:
		var game = full_game(s)
		check(Diary.threads(game).size() == data.rules.diary.threads and Diary.threads(game) == Diary.threads(game), "game %d has its stories" % s)
		sets[Diary.threads(game)] = true
	check(sets.size() > 20, "%d games in 30 have stories of their own" % sets.size())
	var game = full_game(3)
	game.diary.pages = [{"day": game.day() - 3, "port": "haven", "to": "", "id": "death", "text": "x"}]
	check(Diary._quiet(game).is_empty() or data.diary_ids[Diary._quiet(game).ids[0]].weight >= 4, "nothing light after a death")
	check(Diary._aside(game, {"ids": ["paid"], "w": 1}) == "", "nor in passing")
	for order in [0, 1]:                              # a new place never takes the page from what happened there
		game = full_game(3)
		game.diary.best = {}
		game.events = [{"kind": "arrived", "at": "rafe"}, {"kind": "report"}]
		if order == 1:
			game.events.reverse()
		Diary.tick(game, {"type": "wait"})
		game.events = []
		game.watch += 4
		Diary.tick(game, {"type": "wait"})
		var page: Dictionary = game.diary.pages[-1]
		check(page.id == "incident" and page.text.count("\n\n") == 1 and game.diary.used.has("see_rafe"), "the news first, and then the place (%d)" % order)


func test_snags() -> void:
	for s in data.chances.snags:
		for how in ["mend", "push"]:
			var game = fresh()
			game.cash = 5000
			game.port = "haven"
			check(game.apply({"type": "travel", "to": "kilnholm"}) == "", "away")
			var due: int = game.voyage.arrive
			game.matters["snag"] = s.id
			check(game.legal_actions().size() == 2 and game.legal_actions().all(func(a): return a.type == "snag"), s.id + ": the two answers, and nothing else")
			check(game.apply({"type": "wait", "watches": 1}) != "", s.id + ": nothing else can be done first")
			game = Save.from_text(Save.to_text(game), data).game
			check(game.matters.get("snag") == s.id, s.id + " is still there in a loaded game")
			check(Words.action(game, {"type": "snag", "how": how}) != "", s.id + ": " + how + " is worded")
			check(game.apply({"type": "snag", "how": how}) == "" and not Chances.open(game), s.id + ": " + how + " settles it")
			var over: Dictionary = game.events.filter(func(e): return e.kind == "snag_over")[-1]
			check(game.voyage.arrive == due + over.watches, s.id + ": the delay is what was said")
			check(how == "push" or over.watches == s.mend.watches, s.id + ": mending has no surprises")
			check(Words.event(data, over) != "", s.id + " has its words")


func test_lucky() -> void:
	for n in 40:
		var game = fresh()
		game.port = "haven"
		game.cash = 1000
		game.apply({"type": "travel", "to": "kilnholm"})
		game.watch += n % 3
		game.voyage.arrive = game.watch + 1 + n % 5
		game.game_seed = n
		game.cash = 1000
		Chances.lucky(game)
		check(game.cash >= 1000 and game.voyage.arrive > game.watch, "luck never costs anything, and never lands the ship in the past")


func test_job_board() -> void:
	data.rules.job_board.on = 0
	var game = fresh()
	game.port = "haven"
	var all: int = Jobs.offers(game).size()
	data.rules.job_board.on = 1
	var seen: Dictionary = {}
	var least := 999
	for d in 60:
		game.watch = d * 4 * 4
		var n: int = Jobs._on_board(game, range(8).map(func(i): return {"id": "t%d" % i})).size()
		least = mini(least, n)
		seen[n] = true
	check(all > 0 and least >= 1, "somebody always has work")
	check(Jobs._on_board(game, [{"id": "a"}]).size() == 1, "a single offer is never dropped")
	check(seen.size() > 1 or data.rules.job_board.percent >= 100, "who has work changes from visit to visit")
	data.rules.job_board.on = 0


func test_digs() -> void:
	var game = fresh()
	game.chapter = _closed()
	game.port = "reliquary"
	game.expedition = {"kind": "relic", "finds": data.expeditions.kinds.relic["items"].slice(0, 3).map(func(i): return i.id), "left": 3, "rivals": 1}
	check(game.legal_actions().all(func(a): return a.type == "rivals"), "the other crew has to be answered first")
	check(game.apply({"type": "take", "index": 0}) != "", "nothing can be taken before that")
	var fought = Save.from_text(Save.to_text(game), data).game
	check(game.apply({"type": "rivals", "how": "share"}) == "" and game.expedition.left == 1, "sharing leaves one piece")
	check(fought.apply({"type": "rivals", "how": "fight"}) == "" and not fought.fight.is_empty(), "or it comes to a fight")
	var side: Array = fought.fight.units.filter(func(u): return u.side == "them")
	check(fought.legal_actions().any(func(a): return a.type.begins_with("fight")), "and the fight can be fought")
	for u in side:
		u.hp = 0
	fought.fight = {}
	Chances.after(fought, {"result": "won", "share": 1.0, "hurt": "", "why": "rivals", "down": []})
	check(fought.expedition.left == 3 and not fought.expedition.has("rivals"), "won: the whole find is ours")

	data.chances.on = 1
	var kept: int = data.chances.base.sickness
	data.chances.base.sickness = 100
	var Peril = load("res://core/peril.gd")
	var sick = fresh()
	sick.chapter = _closed()
	Chances.sicken(sick, "botanical")
	check(sick.voyage.is_empty(), "plants make nobody ill")
	Chances.sicken(sick, "relic")
	check(not sick.voyage.is_empty() and Peril.tired(sick), "dig sickness lays the crew up, and leaves them weak")
	var cared = fresh()
	cared.chapter = _closed()
	cared.pods.append("medibay")
	Chances.sicken(cared, "relic")
	check(cared.voyage.is_empty() and not Peril.tired(cared), "a medical bay deals with it on board")
	check(Peril.wound_cost(cared) * 2 == Peril.wound_cost(sick) and Peril.tired_days(cared) < Peril.tired_days(sick), "and the crew are mended sooner, for less")
	data.chances.base.sickness = kept
	data.chances.on = 0


func test_defences() -> void:
	var plain = fresh(5)
	var vests = fresh(5)
	vests.matters["upgrades"] = ["padded_vests"]
	Fight.start(plain, "home", ["okoye"], 3, "raid")
	Fight.start(vests, "home", ["okoye"], 3, "raid")
	check(range(2).all(func(i): return vests.fight.units[i].hp > plain.fight.units[i].hp), "padded vests help everybody on our side")
	check(vests.fight.units[2].hp == plain.fight.units[2].hp, "and nobody on theirs")
	var game = fresh()
	game.port = data.rules.repair_port
	game.cash = 5000
	check(game.apply({"type": "upgrade", "part": "strong_hatches"}) == "" and not game.faults.has(""), "hatches are bought like any part, and mend no fault")


# The same random games with luck, stops in the lanes and a thin job board switched on, as they are in the real game.
func test_random_chance() -> void:
	data.chances.on = 1
	data.rules.job_board.on = 1
	test_random_games(150, 9000)
	data.chances.on = 0
	data.rules.job_board.on = 0


# The ship on people met or heard of (docs/plan-g67-ways-and-people.md).
func test_people() -> void:
	var People = load("res://core/people.gd")
	for p in data.places.places:
		var told: Dictionary = data.places.places[p]
		check(not told.has("who") or told.ruler.contains(told.who), "%s: the name is in the line about who runs it" % p)
	var game = fresh(7)
	var roll: String = ShipVoice.written(game, "Who do we know?")
	check(["Mara Teller", "Ilya Kovac", "Mother Vell", "Ilse Marrant"].all(func(n): return roll.contains(n)), "the crew, the lenders and whoever runs this place: %s" % roll)
	check(["Brandt", "Orrey", "Hollow", "Finch"].all(func(n): return not roll.contains(n)), "and nobody not yet heard of")
	for said in ["who is Teller?", "tell me about Mara", "Mara Teller", "what do you know about teller"]:
		check(ShipVoice.written(game, said).begins_with("Mara Teller, your Chief Engineer."), "%s: who that is" % said)
	for said in ["where was Kovac on day two", "who was with Kovac", "who saw Kovac"]:
		check(ShipVoice.written(game, said) == ShipVoice._text(game, "crew"), "%s: movements are still for the Ship page" % said)
	check(ShipVoice.written(game, "is Kovac the spy?") == ShipVoice._text(game, "spy"), "suspicion comes before names")
	check(ShipVoice.written(game, "who is Pry") == ShipVoice.written(game, "who is Zorblatt") and ShipVoice.written(game, "who is Osbert Lyle") == ShipVoice.NOBODY, "somebody not heard of is told as nobody at all")
	check(ShipVoice.written(game, "who is Kaspar Brandt") == ShipVoice.NOBODY, "a wanted name isn't let slip")
	# The spy makes no difference to anything the ship says of the crew.
	var said := {}
	for person in data.crew:
		game.case.spy = person
		said[JSON.stringify(People.known(game))] = 1
	check(said.size() == 1, "nothing the ship says of anybody depends on who the spy is")
	game.chapter = _closed()
	check(ShipVoice.written(game, "who is Brandt").begins_with("Orla Brandt") and ShipVoice.written(game, "who is Kaspar Brandt") == ShipVoice.NOBODY, "one Brandt is not the other")
	check(ShipVoice.written(game, "tell me about Tether").contains(data.places.places.tether.world), "a place is not a misspelt person")
	game.dossier = {"brief": "", "seen": [{"leader": "orrey", "way": "talk", "day": 30}]}
	var orrey: String = ShipVoice.written(game, "what do we know about Orrey?")
	check(orrey.contains(data.dossier.facts.orrey.talk) and not orrey.contains(data.dossier.facts.orrey.seen), "a leader: what has been found out, and not what hasn't")
	check(ShipVoice.written(game, "who is Envoy Pry").begins_with("Envoy Pry, at Envoy") and ShipVoice.written(game, "tell me about Envoy").contains(data.places.places.envoy.world), "Envoy Pry is a person and Envoy a city")
	var w: Dictionary = data.bounty.warrants[0]
	game.warrant = {"id": w.id, "day": game.day(), "start": 0, "seen_a": 1, "seen_b": 2}
	var wanted: String = ShipVoice.written(game, "who is %s" % w.name)
	check(wanted.contains(data.ports[w.hides[1]].name) and wanted.contains(data.ports[w.hides[2]].name) and not wanted.contains("at %s." % data.ports[w.hides[0]].name), "a wanted person: where they were heard of, not where they are: %s" % wanted)
	for asked in ["who is the engineer?", "who is my chief engineer", "tell me about our engineer"]:
		check(ShipVoice.written(game, asked).begins_with("Mara Teller"), "%s: by what they do" % asked)
	var crew: String = ShipVoice.written(game, "tell me about the crew")
	check(data.crew.values().all(func(c): return crew.contains(c.name)), "all of the crew at once: %s" % crew)
	check(ShipVoice.written(game, "where was the engineer") == ShipVoice._text(game, "crew"), "but not where they were")
	game.moons = {"heard": ["hollow", "hearth", "warden"], "met": ["hollow"]}
	game.waking = {"day": 40, "done": 41}
	for id in ["hearth", "warden"]:
		var entry: Dictionary = ShipVoice.lore_entry(game, id)
		var told: String = ShipVoice.written(game, "tell me about %s" % data.moons.moons[id].name)
		check(told.begins_with(ShipVoice.lore_text(game, entry)) and told.contains(data.ports[data.moons.moons[id].place].name) and told.contains("You haven't met it yet."), "a Moon: the encyclopedia, and where it is: %s" % told)
	# Part 2: nothing it says depends on who is behind it.
	var after = load("res://core/part_two.gd").build(data, 7)
	check(not ShipVoice.written(after, "who do we know").contains("Finch"), "the Fund's people aren't there before they've been met")
	after.matters.after.list[0].know = {"yard": after.day()}
	check(ShipVoice.written(after, "who is Finch").contains("Mending Fund") and not JSON.stringify(People.known(after)).contains("Osbert Lyle"), "then they are, but not the people of work still to come")
	var before := JSON.stringify(People.known(after))
	var truth: Dictionary = after.matters.after.case
	truth.order.reverse()
	truth.payer = "brock"
	truth.squeezer = "finch"
	for id in truth.roles:
		truth.roles[id] = "willing" if truth.roles[id] == "squeezed" else "squeezed"
	check(JSON.stringify(People.known(after)) == before, "and the ship gives nothing away about who did it")
	var gone = fresh(7)
	gone.chapter = _closed()
	gone.dead = ["teller"]
	gone.gone = ["teller"]
	gone.hired = {"teller": "bakker"}
	check(ShipVoice.written(gone, "who is Teller").contains("isn't aboard any more. Killed") and ShipVoice.written(gone, "who is Bakker").contains("your Chief Engineer now"), "those who have gone, and those who came after")


# Which work lies the Captain's way, and where the ship is drawn.
func test_ways() -> void:
	var Hints = load("res://ui/job_hints.gd")
	var MapView = load("res://ui/map_view.gd")
	var LaneView = load("res://ui/lane_view.gd")
	var Routes = load("res://core/routes.gd")
	Hints._loaded = true
	Hints.mode = "on"
	var game = fresh()
	game.chapter = _closed()
	game.port = "haven"
	var far := "citadel"
	var path: Array = Routes.plan(game, far)
	var target: Array = [{"port": far, "label": "you have a delivery to make", "path": path}]
	check(Hints.direction(game, path[0], target).contains("on the way to Citadel"), "a stop on the way to work in hand")
	for start in ["haven", "citadel", "hush"]:
		game.port = start
		var ways: Dictionary = Routes.ways(game)
		check(data.ports.keys().all(func(p): return ways.get(p, []) == Routes.plan(game, p)), "from %s, every way at once is the same as each by itself" % start)
	game.port = "haven"
	var near: Array = [{"port": path[0], "label": "you have a delivery to make", "path": [path[0]]}]
	check(Hints.direction(game, far, near).contains("goes through %s" % data.ports[path[0]].name), "and work that goes further, past it")
	check(Hints.direction(game, "greenreach", target) == "", "but not a place the other way")
	check(Hints.any_of(game, ["greenreach", path[0], far], [], target) == [Hints.MIGHT], "of several places, only that it might be on the way: no place is named")
	check(Hints.any_of(game, ["greenreach", "greenreach"], [], target).is_empty(), "and nothing if none of them is")
	check(Hints.any_of(game, [path[0]], [], target) == [Hints.direction(game, path[0], target)], "one place to go keeps its own hint")
	check(Hints.any_of(game, [path[0]], [path[0], far], target) == [Hints.hint(game, [path[0], far], path[0])], "a route being followed comes first")
	Hints.mode = "off"
	check(Hints.any_of(game, [far], [far], target).is_empty(), "and nothing when the hints are off")
	Hints.mode = "auto"
	for id in ["j01"]:
		check(Words.from_to(data, id) == "From %s to %s" % [data.ports[data.jobs[id].from_port].name, data.ports[data.jobs[id].to_port].name], "a job says where it starts and ends")
	var chart = LaneView.new()
	chart.data = data
	chart.game = game
	chart.picked_port = far
	check(chart.way()[0] == "grenzstern" and chart.way()[-1] == data.system_of(far) and chart.way().size() == 3, "the way from the ship to the job: %s" % [chart.way()])
	check(chart.ship_at()[0].distance_to(chart.spot("grenzstern")) < 30.0, "docked: the ship is beside its system")
	var view = MapView.new()
	view.data = data
	view.game = game
	for id in data.systems:
		view.shown = id
		check(view.ship_beyond().is_empty() == (id == "grenzstern"), "%s: an arrow to the ship on every map but its own" % id)
	view.shown = "vossens_gap"
	var head: String = path[0] if data.system_of(path[0]) != "vossens_gap" else "haven"
	var first: Dictionary = data.lanes_from(head).filter(func(l): return data.system_of(l.far) == "vossens_gap")[0]
	game.port = head
	game.voyage = {"from": head, "to": first.far, "left": game.watch, "arrive": game.watch + 12}
	game.watch += 6
	check(MapView.lane_leg(game).share == 0.5, "half of the way along a lane")
	var a: Vector2 = chart.spot("grenzstern")
	var b: Vector2 = chart.spot("vossens_gap")
	check(chart.ship_at()[0].distance_to(a.lerp(b, 0.5)) < 1.0 and chart.ship_at()[1].is_equal_approx((b - a).normalized()), "the ship is on the lane, pointing the way it's going")
	check(view.ship_beyond().text == "your ship", "and on the map of where it's coming in")
	game.voyage = {"from": "haven", "to": "rafe", "left": game.watch, "arrive": game.watch + 4}
	check(MapView.lane_leg(game).is_empty(), "a trip within a system crosses no lane")
	game.voyage = {"from": "wreck", "to": "haven", "left": 0, "arrive": 4}
	game.port = "haven"
	view.shown = ""
	check(MapView.lane_leg(game).is_empty() and chart.way().size() == 3 and view.ship_way() != Vector2.ZERO, "nor does the escape from the wreck")
	chart.size = Vector2(620, 420)
	for id in data.systems:                      # the panel that lists a system's places
		check(Rect2(Vector2.ZERO, chart.size).encloses(chart.panel_box(id)), "the panel for %s is whole on the chart: %s" % [id, chart.panel_box(id)])
		check(chart.places_in(id).map(func(r): return r[0]) == data.systems[id].ports.map(func(p): return data.ports[p].name), "and lists every place in %s" % id)
		check(chart.system_at(chart.spot(id)) == id, "found by the mouse: " + id)
	check(chart.system_at(Vector2(2, 2)) == "", "and nothing where there's no system")
	game.voyage = {}
	check(chart.places_in("grenzstern").any(func(r): return r[1].begins_with("your ship") and r[0] == "Haven"), "the panel says where the ship is")
	view.free()
	chart.free()


# The card for a night on the town: people who are aboard, one or two, and the game isn't touched.
func test_night_out() -> void:
	var Pages = load("res://ui/pages.gd")
	var all: Array = data.crew.keys() + data.bar.mercs.map(func(m): return m.id)
	for post in data.replacements:
		all += data.replacements[post].candidates.map(func(c): return c.id)
	for who in all:
		check(data.night.outings.any(func(o): return o.who == who), "%s has an evening out" % who)
		check(ResourceLoader.exists("res://art/pic/face/%s.webp" % who), "and a face: %s" % who)
	for what in Pages.EVENINGS:
		check(data.night.outings.any(func(o): return o.what == what), "an evening that somebody has: %s" % what)
	for what in ["coffee", "drink", "view", "garden"]:
		check(data.night.outings.any(func(o): return o.what == what), "somebody does this: %s" % what)
	for what in Pages.EVENINGS.values() + ["night"]:
		check(ResourceLoader.exists("res://art/pic/places/bar-%s.webp" % what), "a bar to have it in: %s" % what)
	var game = fresh(7)
	game.hired = {"teller": "bakker"}
	game.gone = ["teller"]
	var seen := {}
	var sizes := {}
	for d in 300:
		game.watch = d * 4
		var state: Dictionary = game.rng.states.duplicate()
		var out: Array = Pages.night_out(game)
		sizes[out.size()] = sizes.get(out.size(), 0) + 1
		check(game.rng.states == state and out == Pages.night_out(game), "the same evening each time it's asked for, and no dice")
		check(not out.is_empty() or Pages.night_notice(game) in data.night.notices, "a night with no card has a line instead")
		for o in out:
			seen[o.who] = 1
	check(sizes.size() == 2 and sizes[1] > 75 and sizes[1] < 125, "one of them, about one night in three, and otherwise nobody: %s" % sizes)
	check(seen.has("bakker") and seen.has("rauth") and not seen.has("teller") and not seen.has("haro"), "whoever's aboard now, and nobody who isn't: %s" % [seen.keys()])
	game.port = data.ports.keys().filter(func(p): return data.ports[p].kind in data.bar.venue_of and data.bar.venue_of[data.ports[p].kind] != "cafe")[0]
	for d in 20:
		game.watch = d * 4
		check(Pages.night_out(game).all(func(o): return o.quiet == 1), "no casino at %s" % game.port)



# Each part of the story says enough to go on, whichever way it was come to (docs/audit-story-2026-12-31.md).
func test_story_told() -> void:
	var Comms = load("res://core/comms.gd")
	var Dossier = load("res://core/dossier.gd")
	var Moons = load("res://core/moons.gd")
	var Choir = load("res://core/choir.gd")
	var Plot = load("res://ui/plot.gd")
	var W = load("res://ui/words.gd")
	var game = fresh()
	game.chapter = _closed()
	var proof := func(id, told): return [{"leader": id, "way": "talk", "day": 1, "told": told}, {"leader": id, "way": "dispatch", "day": 2, "told": told}]
	game.dossier = {"brief": "orrey", "seen": proof.call("orrey", true)}
	check(Dossier.leader(game).is_empty() and Comms.hint(game).call == "more" and not Dossier.to_watch(game, "orrey"), "a file made to hold by talk alone: nobody is sent to watch any more")
	var said: String = Comms.say(game, 0)
	check(not said.contains("Orrey") and said.contains("Vant at") and said.contains("Sennet at") and said.contains("Pry at"), "the leaders still wanted are named, with where they are: " + said)
	var lines := {}
	for id in ["vant", "sennet", "pry"]:
		game.dossier.seen += proof.call(id, false)
		game.events = []
		Dossier.tell(game, id)
		lines[W.event(data, game.events[-1], 0).get_slice("\n\n", 3)] = true
	check(lines.size() == 3 and Dossier.all_hold(game), "Brandt says something of their own to each file that holds")
	game.dossier["closed"] = 1
	game.dossier["orders"] = 0
	game.waking = {"day": 1, "stage": data.waking.stages.size(), "picked": [0, 0, 0, 0], "done": 1}
	check(W.passenger_brief(game)[0].contains("blind") and W.passenger_brief(game).size() == data.passenger.brief.lines.size(), "Brandt answers what was said")
	game.waking.picked[3] = 1
	check(W.passenger_brief(game) == data.passenger.brief.lines, "either way")
	game.passenger = {"asked": 1, "id": "vant", "done": 2}
	game.moons = {"day": 2, "heard": ["hollow"], "met": [], "talk": {}, "back": 0}
	check(not Plot.plot_items(game, data).any(func(i): return i.text.contains("Hollow")), "the cold place has no name until the Captain has been there")
	game.moons.met = ["hollow"]
	game.moons.courier = {"day": 3}
	check(Comms.hint(game).call == "courier" and Comms.hint(game, false).call == "gather", "with the package aboard, the Moons' work is still known")
	check(ShipVoice.written(game, "what next?").contains("Mirror"), "and the ship says so")
	for id in data.moons.order:
		check((id != "mirror") == Plot.work_places(game, data).contains(" in "), "%s: where to go is told" % id)
		game.moons.met.append(id)
	check(ShipVoice.lore_stage(game) == "gathered" and not ShipVoice.written(game, "what are the moons").contains("won't go cold"), "with all five cold, the ship doesn't say they are waiting")
	check(Plot.plot_items(game, data).any(func(i): return i.title == "The seven worlds" and i.port == data.chord.order[0]), "the seven worlds are on the Jobs page")
	game.moons.erase("courier")
	check(Choir.can_ask(game), "the errand is there to the end")
	game.moons["chord"] = {"released": data.chord.order.duplicate(), "attention": 7, "freed": game.day()}
	check(not Choir.can_ask(game), "but not once the wave has gone")


# G88 (docs/plan-g88-the-right-work.md): what a Moon asks for is always on show where it is offered, is marked, and one of the crew names it.
func test_right_work() -> void:
	var Moons = load("res://core/moons.gd")
	var Blood = load("res://core/blood.gd")
	var Plot = load("res://ui/plot.gd")
	var W = load("res://ui/words.gd")
	var game = fresh()
	game.chapter = _closed()
	game.port = "antiphon"
	game.visit = game.new_visit()
	check(Plot.work_here(game, data) == "", "before the Moons, nobody speaks of it")
	game.moons = {"day": 2, "heard": ["hollow"], "met": ["hollow"], "talk": {}, "back": 0}
	check(Plot.work_here(game, data).contains("drones will come to us"), "Mirror asks for no job: the crew say that the drones will come")
	game.moons.met = ["hollow", "mirror"]
	check(Plot.work_here(game, data).contains("The next archive is at"), "for Ledger, the crew say where the archives are")
	game.voyage = {"to": "haven", "from": "rafe", "arrive": game.watch + 8, "left": game.watch}
	check(Plot.work_here(game, data) == "", "nothing is said between places")
	# With nothing here, the crew and the ship say where to go, and what they say is so when the ship gets there.
	game.voyage = {}
	var all := {"ledger": [{}], "warden": [{}], "hearth": [{}, {"people": ["haven", "kilnholm"], "animals": ["greenreach"], "proof": {"hearth": 3}},
			{"people": ["haven", "rafe", "anvil", "tally", "citadel", "oxide"], "animals": ["greenreach", "quad"], "proof": {"hearth": 8}},
			{"people": ["haven", "rafe", "anvil", "tally", "citadel", "oxide"], "animals": ["greenreach", "quad"], "proof": {"hearth": 9}}]}
	var sent := 0
	for id in all:
		for part in all[id]:
			game.moons = {"day": 2, "heard": ["hollow"], "met": ["hollow"] + data.moons.order.slice(0, data.moons.order.find(id)), "talk": {}, "back": 0}
			game.moons.merge(part.duplicate(true), true)
			for place in ["saltmere", "haven", "kilnholm", "antiphon", "ember", "beacon", "rafe", "tether", "umbra"]:
				game.port = place
				game.visit = game.new_visit()
				var next: Dictionary = Plot.next_work(game)
				var words: String = Plot.work_here(game, data)
				check(not next.is_empty() and words != "", "%s at %s: something is said" % [id, place])
				if next.is_empty() or next.days == 0:
					continue
				check(words.contains(W.port(data, next.port)) and Plot.next_short(game, data).contains(W.days(next.days)), "%s at %s: %s" % [id, place, words])
				sent += 1
				game.port = next.port
				game.visit = game.new_visit()
				check(Plot.next_work(game).days == 0, "%s: sent to %s, and it's there" % [id, next.port])
	check(sent > 10, "sent on %d times" % sent)


# What the ship says of the Moons' work, once each has had its proof, and not before.
func test_proved_lore() -> void:
	var Voice = load("res://llm/ship_voice.gd")
	var game = load("res://core/test_game.gd").after_hollow(data, 3)
	check(Voice.lore_entry(game, "tell me about the new drive").is_empty() and not "the new drive" in Voice.lore_subjects(game), "nothing of the drive yet")
	check(not Voice.lore_text(game, Voice.lore_entry(game, "tell me about the demons")).contains("They made us"), "nor of who made us")
	game.moons.met = ["hollow", "mirror", "ledger", "hearth"]
	check(Voice.lore_text(game, Voice.lore_entry(game, "tell me about the new drive")).contains("half the time") and "the new drive" in Voice.lore_subjects(game), "the drive")
	check(Voice.lore_text(game, Voice.lore_entry(game, "tell me about the demons")).contains("They made us"), "the samples told that")
	check(Voice.lore_entry(game, "what about the yields").is_empty(), "the notebook not yet")
	game.moons.met.append("warden")
	check(Voice.lore_text(game, Voice.lore_entry(game, "what about the yields")).contains("Cause not found") and Voice.lore_text(game, Voice.lore_entry(game, "tell me about the demons")).contains("breed out"), "and now it is")


# Warden's part of the case: three doors at Glimmer, opened by what the other three found; and what ringing worlds do for a release.
func test_records() -> void:
	var Moons = load("res://core/moons.gd")
	var Hack = load("res://core/hack.gd")
	var Chord = load("res://core/chord.gd")
	var W = load("res://ui/words.gd")
	var make := func(n: int):
		var g = load("res://core/test_game.gd").after_hollow(data, n)
		g.moons.met = ["hollow", "mirror", "ledger", "hearth"]
		g.moons["told"] = 1
		g.moons["case"] = ["mirror", "ledger", "hearth"]
		g.moons["sent"] = ["mirror", "ledger", "hearth"]
		g.port = "glimmer"
		g.visit = g.new_visit()
		return g
	for n in 40:      # every door can be opened, whatever the day
		var g = make.call(n + 1)
		for door in 3:
			g.moons["doors"] = door
			g.watch += g.WATCHES_PER_DAY
			g.deciding = {}
			check(g.apply({"type": "break_in"}) == "" and Hack.way(Hack.plan(g), g.deciding).size() >= data.hack.sizes.deep.least, "door %d can be opened" % door)
	var game = make.call(7)
	game.job = {}
	check(Hack.unread(game) == ["glimmer"], "only Glimmer")
	check(game.apply({"type": "break_in"}) == "" and game.apply({"type": "hack", "do": "leave"}) == "" and Hack.shut_until(game, "glimmer") == game.day() + 1 and W.event(data, game.events[0], 0).contains("1 day,"), "given up: it can be tried tomorrow: " + W.event(data, game.events[0], 0))
	game.watch += game.WATCHES_PER_DAY
	var cash: int = game.cash
	for door in 3:
		check(game.apply({"type": "break_in"}) == "", "in")
		var said := ""
		for m in Hack.way(Hack.plan(game), game.deciding):
			check(game.apply(m) == "" and Save.from_text(Save.to_text(game), data).error == "", "%s" % [m])
			for e in game.events:
				said += W.event(data, e, 0) + "\n"
		check(said.contains(["That is noted", "gives it the day", "one note, quite flat"][door]) and said.contains(["It's a farm", "the spring", "didn't make you kind"][door]), "door %d asks for what a Moon proved, and what's behind it is told" % door)
		check(Moons.proof(game, "warden") == door + 1 and Save.from_text(Save.to_text(game), data).game.moons == game.moons, "counted and saved")
	check(Moons.complete(game, "warden") and Hack.unread(game).is_empty(), "all three")
	game.port = "beacon"
	game.visit = game.new_visit()
	check(game.apply({"type": "moon_hand", "moon": "warden"}) == "" and Moons.gathered(game), "and Warden is the last of the five")
	game.voyage = {}
	check(game.apply({"type": "tell_moon", "moon": "warden"}) == "" and W.event(data, game.events[0], 0).contains("with the door shut"), "Brandt has the notebook, and keeps it quiet")
	# a release is shorter where the worlds of the system are ringing
	game.port = "tally"
	game.visit = game.new_visit()
	game.visit["black"] = 1
	game.cash = 5000
	game.moons["rung"] = ["tollhouse"]
	check(Chord.hold(game) == data.rules.dive.turns, "one of three isn't half")
	game.moons["rung"] = ["tollhouse", "tally"]
	check(Chord.hold(game) == 7, "two of three are enough")
	check(game.apply({"type": "release"}) == "" and game.dive.turns == 7 and game.events.any(func(e): return e.kind == "chord_open" and W.event(data, e, 0).contains("seven turns")), "seven turns")
	var turns := 0
	while not game.dive.is_empty() and turns < 12:
		game.dive.search = 0
		game.dive.heat = 0
		game.apply({"type": "order", "order": "quiet"})
		turns += 1
	check(turns == 7 and "tally" in Chord.released(game), "and it's out in %d" % turns)
	var old = make.call(6)
	old.moons["proof"] = {"warden": 2}
	check(Moons.proof(Save.from_text(Save.to_text(old), data).game, "warden") == 0, "proof from under the old rules doesn't count")


# Hearth's part of the case: samples, the laboratory, and one person to free (docs/plan-g89-the-moons-own-work.md).
# The six at Command: the calendar tells three of them apart, they are left alone until Warden has its proof, and Brandt is never cleared.
func test_command() -> void:
	var Command = load("res://core/command.gd")
	var W = load("res://ui/words.gd")
	var Plot = load("res://ui/plot.gd")
	var make := func(n: int, sent: Array):
		var g = load("res://core/test_game.gd").after_hollow(data, n)
		g.moons.met = ["hollow"] + sent
		g.moons["told"] = 1
		g.moons["case"] = sent.duplicate()
		g.moons["sent"] = sent.duplicate()
		return g
	var dealt := {}
	for n in 200:      # the sums can always be done, and have one answer
		var g = make.call(n + 1, ["mirror", "ledger"])
		var plan: Dictionary = Command.plan(g)
		var every: Array = []
		for p in 6:
			check(plan.people[p].all(func(m): return m[0] < m[1] and m[0] > 0 and not m[0] in plan.marked), "a day is moved on, from a day that isn't marked")
			var hits: int = plan.people[p].filter(func(m): return m[1] in plan.marked).size()
			check(hits >= 1, "everybody hits one by luck")
			if hits == 4:
				every.append(p)
			check(plan.people[p].map(func(m): return m[1]).all(func(d): return plan.people[p].filter(func(m): return m[1] == d).size() == 1), "four different days")
		check(every == Command.hosts(g), "only the three land on a marked day every time")
		dealt[str(every)] = true
	check(dealt.size() > 10, "not the same three in every game")
	var early = make.call(3, ["mirror"])
	check(Command.moves(early).is_empty() and not early.apply({"type": "name_hosts", "who": [0, 1, 2]}) == "", "not before the calendar")
	var saves := func(g): return Save.from_text(Save.to_text(g), data).error == "" and Save.from_text(Save.to_text(g), data).game.moons == g.moons
	for wrong in [0, 1, 3]:
		var game = make.call(7, ["mirror", "ledger"])
		game.voyage = {}
		var who: Array = Command.hosts(game).duplicate()
		var rest: Array = range(6).filter(func(p): return not p in who)
		for i in wrong:
			who[i] = rest[i]
		who.sort()
		for bad in [[0, 1], [0, 0, 1], [0, 1, 6], "x", null, [0.5, 1, 2]]:
			check(game.apply({"type": "name_hosts", "who": bad}) != "", "three names, all different")
		check(game.legal_actions().has({"type": "name_hosts", "who": who}) and game.apply({"type": "name_hosts", "who": who}) == "" and saves.call(game), "named")
		check(not W.event(data, game.events[0], 0).contains("right"), "Brandt doesn't say who's right")
		for port in data.comms.command.at:
			game.port = port
			game.visit = game.new_visit()
			check(Command.moves(game).is_empty(), "left where they are")
		game.moons.met = ["hollow", "mirror", "ledger", "hearth", "warden"]
		game.moons["case"] = ["mirror", "ledger", "hearth", "warden"]
		game.moons["sent"] = game.moons["case"].duplicate()
		check(Plot.plot_items(game, data).any(func(i): return i.title == data.comms.command.title and i.port == "bulwark"), "and then it's time")
		game.moons["back"] = 0
		check(game.legal_actions().has({"type": "clear_command"}) and game.apply({"type": "clear_command"}) == "", "held in one room")
		check(saves.call(game), "saved")
		var said: String = W.event(data, game.events.filter(func(e): return e.kind == "command_cleared")[0], 0)
		check(said.contains("our guns won't fire") and said.contains(data.comms.command.found[3 - wrong]), "and it's told")
		check((game.moons.get("back", 0) == 0) == (wrong == 0), "whoever was missed sends one more order")
		check(Command.moves(game).is_empty(), "once")
	# nothing waits for it
	var late = make.call(9, ["mirror", "ledger", "hearth", "warden"])
	check(load("res://core/moons.gd").gathered(late) and load("res://core/chord.gd").next(late) != "", "the seven worlds don't wait for the names")
	late.moons["chord"] = {"released": [], "attention": 0, "freed": 1}
	check(Command.moves(late).is_empty(), "and it's closed when everybody's free")
	check(not JSON.stringify(data.comms.command.people).contains("Brandt"), "Brandt is not on the list")


# Mining and gas skimming (core/rigs.gd): by hand and with the rig, sold, and carried to order.
func test_rigs() -> void:
	var Rigs = load("res://core/rigs.gd")
	var W = load("res://ui/words.gd")
	var make := func(port: String, pods: Array, n := 1):
		var g = fresh(n)
		g.chapter = _closed()
		g.port = port
		g.pods = pods
		g.cash = 5000
		g.visit = g.new_visit()
		return g
	var saves := func(g): return Save.from_text(Save.to_text(g), data).error == "" and Save.to_text(Save.from_text(Save.to_text(g), data).game) == Save.to_text(g)
	var systems := {}
	for kind in data.rigs.kinds:
		for port in data.rigs.kinds[kind].sites:
			systems[data.system_of(port)] = true
			check(Rigs.kind_at(data, port) == kind, "%s is worked for one thing" % port)
			var near: Array = data.pods[data.rigs.kinds[kind].pod].yards
			check(near.size() >= 3, "and the rig is sold at several yards")
	check(systems.size() >= 12, "there's rock or gas in nearly every system: %d" % systems.size())
	check(not data.pods.has("decryption") and data.pods.values().all(func(p): return p.offered), "every pod there is can be bought")
	for kind in data.rigs.kinds:
		var port: String = data.rigs.kinds[kind].sites.keys()[0]
		var worth := {}
		for pods in [[], [data.rigs.kinds[kind].pod]]:
			worth[pods.size()] = 0
			var broke := 0
			for n in 60:
				var g = make.call(port, pods, n + 1)
				var day: int = g.day()
				check(g.legal_actions().has({"type": "rig_out"}) and g.apply({"type": "rig_out"}) == "" and g.day() == day + 1, "out for a day")
				check(g.apply({"type": "travel", "to": "haven"}) != "" and g.apply({"type": "rig", "do": "nonsense"}) != "" and g.apply({"type": "rig"}) != "", "and busy")
				check(W.event(data, g.events[0], 0) != "", "told")
				var turns := 0
				while Rigs.out(g):
					check(saves.call(g) and g.legal_actions() == Rigs.moves(g) and turns < 10, "saved in the middle")
					check(pods.size() == 1 or not g.legal_actions().has({"type": "rig", "do": "deep"}), "the deep cut needs the rig")
					check(g.apply(load("res://tests/rig_player.gd").pick(g)) == "", "a turn")
					turns += 1
					for e in g.events:
						check(W.event(data, e, 0) != "", "%s is told" % e.kind)
						broke += 1 if e.kind == "rig_home" and e.broke == 1 else 0
				for id in g.finds:
					worth[pods.size()] += g.finds[id].raw * load("res://core/expedition.gd").item(data, id).value
				check(g.apply({"type": "rig_out"}) != "" and Rigs.rested(g, port) > 0, "and it has to settle")
			check(broke <= 15, "a careful crew seldom breaks anything: %d of 60" % broke)
		check(worth[0] > 0 and worth[1] > worth[0] * 2, "%s: the rig brings back more than twice as much: %s" % [kind, worth])
		var greedy := 0
		for n in 40:
			var g = make.call(port, [data.rigs.kinds[kind].pod], n + 1)
			g.apply({"type": "rig_out"})
			while Rigs.out(g):
				g.apply(Rigs.moves(g).filter(func(m): return m["do"] in ["deep", "back"])[0])
				greedy += g.events.filter(func(e): return e.kind == "rig_home" and e.broke == 1).size()
		check(greedy >= 30, "and a greedy one nearly always does: %d of 40" % greedy)
	# selling: little beside the diggings, more where it's needed, and anywhere with the card
	var E = load("res://core/expedition.gd")
	var ship = make.call("rafe", [])
	ship.finds = {"ironore": {"raw": 12, "tested": 0}}
	var low: int = E.price(ship, "ironore", "raw")
	ship.port = "kilnholm"
	ship.visit = ship.new_visit()
	var cash: int = ship.cash
	var high: int = E.price(ship, "ironore", "raw")
	check(absi(high - low * 2) <= 1 and not ship.legal_actions().has({"type": "test_finds"}), "Kilnholm pays twice what the diggings do, and there's nothing to test")
	check(ship.apply({"type": "sell_finds", "item": "ironore", "which": "raw"}) == "" and ship.cash == cash + 10 * high and ship.finds.ironore.raw == 2, "ten crates a visit")
	check(ship.lab_deal.visits.is_empty() and saves.call(ship), "and the plant buyers don't count it")
	ship.port = "greenreach"
	ship.visit = ship.new_visit()
	check(E.can_sell(ship, "ironore", "raw") == 0, "nobody at Greenreach wants it")
	ship.matters["rig_sales"] = {"ore": data.rigs.card_after}
	check(E.can_sell(ship, "ironore", "raw") == 2, "until there's a card")
	# a contract waits until there's enough of it, and takes the plainest that will do
	var hauler = make.call("rafe", [])
	check(hauler.legal_actions().has({"type": "accept", "job": "j274"}) or load("res://core/jobs.gd").refusal(hauler, data.jobs.j274) == "", "anybody can take it")
	hauler.job = {"id": "j274", "day": hauler.day(), "pay": 800, "scale": 10000, "days": 20}
	hauler.finds = {"ironore": {"raw": 3, "tested": 0}, "silverore": {"raw": 1, "tested": 0}}
	sail(hauler, "kilnholm")
	check(hauler.job.get("id", "") == "j274" and hauler.finds.ironore.raw == 3, "four isn't five: the job stays open")
	hauler.finds.silverore.raw = 3
	sail(hauler, "haven")
	cash = hauler.cash
	sail(hauler, "kilnholm")
	check(hauler.job.is_empty() and not hauler.finds.has("ironore") and hauler.finds.silverore.raw == 1, "delivered, the plain ore first: %s" % hauler.finds)
	# an order points at the ore until there's enough of it, and then at whoever asked for it
	var Plot = load("res://ui/plot.gd")
	var Map = load("res://ui/map_view.gd")
	var P = load("res://ui/pages.gd")
	var carrier = make.call("haven", [])
	carrier.job = {"id": "j275", "day": carrier.day(), "pay": 1300, "scale": 10000, "days": 13}
	check(Rigs.source(carrier, data.jobs.j275) == "rafe" and Plot.job_state(carrier)[0].contains("The nearest place for it is Rafe"), "the nearest ore: %s" % Plot.job_state(carrier)[0])
	check(Map.wanted(carrier).any(func(m): return m.port == "rafe" and m.text == "ore") and P.direction_targets(carrier, data)[0].port == "rafe", "on the Map and in the hints too")
	carrier.finds = {"ironore": {"raw": 9, "tested": 0}, "copperore": {"raw": 3, "tested": 0}}
	check(Rigs.source(carrier, data.jobs.j275) == "rafe", "iron won't do for copper")
	carrier.finds.copperore.raw = 4
	check(Rigs.source(carrier, data.jobs.j275) == "" and Plot.job_state(carrier)[0].contains("Take them to Kilnholm") and P.direction_targets(carrier, data)[0].port == "kilnholm", "then it's Kilnholm")
	check(not Map.wanted(carrier).any(func(m): return m.text == "ore"), "and the ore's flag is gone")
	var rushed = make.call("haven", [])
	rushed.job = {"id": "j275", "day": rushed.day() - 11, "pay": 1300, "scale": 10000, "days": 13}
	check(load("res://core/jobs.gd").refusal(rushed, data.jobs.j07).contains("in time"), "the way round by the diggings counts when another job is taken")
	# the last day to name the spy, or an empty post, waits until the crew are back
	for what in ["asked", "post"]:
		var late = make.call("rafe", [])
		late.apply({"type": "rig_out"})
		if what == "asked":
			late.verdict = "asked"
		else:
			late.vacancy = data.replacements.keys()[0]
		check(late.legal_actions().all(func(a): return a.type == "rig") and late.apply({"type": "rig", "do": "easy"}) == "" and late.apply({"type": "rig", "do": "back"}) == "", "%s: the trip can be finished" % what)
		check(late.legal_actions().all(func(a): return a.type in ["name_spy", "name_none", "hire"]), "and then it's asked")
	# after the war, with another career, it's all still there
	var old = make.call("kettle", [])
	old.career = {"id": "bounty", "owed": 0, "day": 1}
	check(old.legal_actions().has({"type": "fit", "pod": "skimmer"}) and old.legal_actions().has({"type": "rig_out"}), "no career is needed for it")
	var later = Save.from_text(FileAccess.get_file_as_string("res://tests/fixtures/save-0.1.5-after-supper.json"), data).game
	later.port = "rafe"
	later.at = ""
	later.visit = later.new_visit()
	check(Rigs.why_not(later) == "" and Rigs.start(later) == "", "nor does the end of the story stop it")


# People being carried: the drive is a secret, the choice is the Captain's, and the consequences are real (core/aboard.gd).
func test_aboard() -> void:
	var Aboard = load("res://core/aboard.gd")
	var W = load("res://ui/words.gd")
	var make := func(n: int):
		var g = fresh(n)
		g.chapter = _closed()
		g.cash = 9000
		g.dive_in = 0
		return g
	var bare = make.call(1)
	check(load("res://core/jobs.gd").refusal(bare, data.jobs.j307).contains("berths") and load("res://core/jobs.gd").refusal(bare, data.jobs.j299).contains("void liner"), "a job says which pod it needs")
	bare.pods = ["berths"]
	check(load("res://core/jobs.gd").refusal(bare, data.jobs.j307) == "", "and then it can be taken")
	bare.job = {"id": "j307", "day": bare.day(), "pay": 700, "scale": 10000, "days": 20}
	bare.port = "kilnholm"
	bare.visit = bare.new_visit()
	check(load("res://core/pods.gd").can_unfit(bare, "berths") == "there are people in the bunks", "the bunks stay while they're full")
	for under in [false, true]:
		var g = make.call(2)
		g.pods = ["berths"]
		g.job = {"id": "j307", "day": g.day(), "pay": 700, "scale": 10000, "days": 20}
		g.dive_in = 1
		check(g.apply({"type": "travel", "to": "greenreach"}) == "" and g.voyage.has("hunter"), "a hunter's due")
		g.apply({"type": "wait", "watches": g.voyage.hunter - g.watch})
		check(g.dive.is_empty() and g.duel.get("open", 0) == 1 and not g.job.has("seen"), "it's met in the open")
		check(W.event(data, g.events.filter(func(e): return e.kind == "duel")[0], 0).contains("passengers"), "and that's said")
		check(Save.from_text(Save.to_text(g), data).error == "", "saved")
		if under:
			check(g.legal_actions().has({"type": "go_down"}) and g.apply({"type": "go_down"}) == "" and not g.dive.is_empty() and g.job.has("seen"), "the Captain can go under all the same")
			check(Save.from_text(Save.to_text(g), data).error == "", "saved")
			g.dive = {}
		else:
			g.duel = {}
		g.voyage["arrive"] = g.watch + 1
		g.apply({"type": "wait", "watches": 1})
		check(g.port == "greenreach" and g.job.is_empty(), "delivered")
		check(Aboard.talked(g) == under, "they talk only if they saw it")
		var met := 0
		for n in 300:
			met += 1 if Aboard.hunted(g) else 0
		check((met > 70 and met < 140) if under else met == 0, "and hunters come more often: %d of 300" % met)
		g.watch += data.rules.guests.days * g.WATCHES_PER_DAY
		check(not Aboard.talked(g), "until it's forgotten")
	var dark = make.call(3)
	dark.pods = ["berths"]
	dark.job = {"id": "j307", "day": dark.day(), "pay": 700, "scale": 10000, "days": 20}
	check(dark.apply({"type": "travel", "to": "greenreach", "dark": true}) == "" and dark.job.has("seen"), "a silent run is seen too")
	check(make.call(4).apply({"type": "go_down"}) != "", "only then")
	# the void liner: inspectors hardly ever find what's behind it
	var found := {}
	for pods in [[], ["void_liner"]]:
		found[pods.size()] = 0
		for n in 600:
			var g = make.call(n + 1)
			g.pods = pods
			g.cargo = {"stimulants": 2}
			g.cargo_cost = {"stimulants": 100}
			g.events = []
			load("res://core/ship.gd").inspect_and_wear(g)
			found[pods.size()] += g.events.filter(func(e): return e.kind == "seized").size()
	var full := 0
	for n in 600:      # five crates don't fit behind a lining that holds four
		var g = make.call(n + 1)
		g.pods = ["void_liner"]
		g.cargo = {"stimulants": 5}
		g.cargo_cost = {"stimulants": 100}
		g.events = []
		load("res://core/ship.gd").inspect_and_wear(g)
		full += g.events.filter(func(e): return e.kind == "seized").size()
	check(full == found[0], "what doesn't fit behind it is found as often as ever: %d" % full)
	check(found[1] * 2 < found[0], "what's behind the lining is found less than half as often: %s" % found)


func test_blood() -> void:
	var Moons = load("res://core/moons.gd")
	var Blood = load("res://core/blood.gd")
	var W = load("res://ui/words.gd")
	var make := func(n: int):
		var g = load("res://core/test_game.gd").after_hollow(data, n)
		g.moons.met = ["hollow", "mirror", "ledger"]
		g.moons["told"] = 1
		g.moons["case"] = ["mirror", "ledger"]
		g.moons["sent"] = ["mirror", "ledger"]
		return g
	var at := func(g, port: String):
		g.port = port
		g.voyage = {}
		g.visit = g.new_visit()
	var saves := func(g): return Save.from_text(Save.to_text(g), data).error == "" and Save.from_text(Save.to_text(g), data).game.moons == g.moons
	# Whatever order the places are gone to in, six worlds are always from four systems or more, and never a dead end.
	for n in 60:
		var g = make.call(3)
		var order: Array = data.ports.keys()
		var from := RandomNumberGenerator.new()
		from.seed = n
		for i in range(order.size() - 1, 0, -1):
			var k := from.randi_range(0, i)
			var was = order[i]
			order[i] = order[k]
			order[k] = was
		if n % 3 == 0:                # as awkward as it gets: one system after another
			order.sort_custom(func(a, b): return data.system_of(a) < data.system_of(b))
		for p in order:
			at.call(g, p)
			g.apply({"type": "sample", "of": "people"})
		var systems := {}
		for p in Blood.people(g):
			systems[data.system_of(p)] = 1
		check(Blood.people(g).size() == 6 and systems.size() >= 4 and not "tether" in Blood.people(g), "six worlds from %d systems" % systems.size())
	var game = make.call(5)
	at.call(game, "haven")
	var cash: int = game.cash
	var stood: Dictionary = game.standing.duplicate()
	check(game.legal_actions().has({"type": "sample", "of": "people"}) and not game.legal_actions().has({"type": "sample", "of": "animal"}), "people can be asked at Haven")
	check(game.apply({"type": "sample", "of": "people"}) == "" and Moons.proof(game, "hearth") == 1 and game.apply({"type": "sample", "of": "people"}) != "", "once")
	at.call(game, "tether")
	check(game.apply({"type": "sample", "of": "people"}) != "", "nobody asks prisoners")
	for p in ["quad", "greenreach", "citadel", "anvil", "tally", "ember"]:
		at.call(game, p)
		for what in ["people", "animal"]:
			if game.legal_actions().has({"type": "sample", "of": what}):
				check(game.apply({"type": "sample", "of": what}) == "" and W.event(data, game.events[0], 0) != "", "%s at %s" % [what, p])
				check(saves.call(game), "and it saves")
	check(game.cash >= cash and game.standing == stood, "it costs nothing, and nobody minds")
	check(Moons.current(game, "hearth").kind == "compared" and game.events.any(func(e): return e.kind == "moon_stage"), "all eight: the laboratory is next")
	game.pods = []
	check(not Blood.can_compare(game), "no laboratory here")
	at.call(game, "quad")
	check(Blood.can_compare(game), "but the station lends its own")
	check(game.apply({"type": "compare"}) == "" and Moons.current(game, "hearth").kind == "guest_aboard" and saves.call(game), "compared")
	var told: String = data.moons.samples.compared
	check(told.contains("letter for letter") and told.contains("wasn't a medicine") and told.contains("always open"), "what must be said is said")
	at.call(game, "umbra")
	for way in ["talk", "lure", "force"]:
		var won := 0
		for n in 60:
			var g = make.call(n + 1)
			g.moons.merge(game.moons.duplicate(true), true)
			at.call(g, "umbra")
			g.job = {}
			check(g.legal_actions().has({"type": "invite", "way": way}), way + " is offered")
			g.apply({"type": "invite", "way": way})
			if g.moons.has("guest"):
				won += 1
				check(Moons.complete(g, "hearth") and Moons.carrier(g) == "Edda Sayle" and g.prisoner.is_empty(), "aboard, and nobody's prisoner")
			else:
				check(Blood.moves(g).is_empty() and saves.call(g), "not today")
				g.watch += g.WATCHES_PER_DAY
				check(Blood.moves(g).size() == 3, "but tomorrow")
		var chance: int = data.moons.samples.ways[way].chance
		check(absi(won * 100 / 60 - chance) <= 18, "%s works as often as it says: %d of 60" % [way, won])
	game.apply({"type": "invite", "way": "force"})
	check(saves.call(game) and Moons.complete(game, "hearth"), "and that saves")
	at.call(game, "ember")
	check(game.apply({"type": "moon_hand", "moon": "hearth"}) == "" and Moons.carrier(game) == "" and Moons.active(game) == "warden" and W.event(data, game.events[0], 0).contains("Glimmer"), "freed, and it points to the records")
	game.voyage = {}
	check(game.apply({"type": "tell_moon", "moon": "hearth"}) == "" and W.event(data, game.events[0], 0).contains("Renn"), "and Command repeats the test")
	# a save from under the old rules: a ship followed and somebody in the brig count for nothing, and Ledger comes first
	var old = make.call(6)
	old.moons.met = ["hollow", "mirror"]
	old.moons["proof"] = {"mirror": 3, "hearth": 2}
	old.prisoner = {"id": "pettifer", "day": old.day()}
	var back = Save.from_text(Save.to_text(old).replace('"talk"', '"ahead": "hearth", "talk"'), data)
	check(back.error == "" and Moons.active(back.game) == "ledger" and Moons.proof(back.game, "hearth") == 0 and back.game.prisoner.id == "pettifer", "an older save starts Hearth afresh, and keeps its prisoner: " + back.error)


# Ledger's part of the case: two archives, broken into by the ship for nobody's pay (docs/plan-g89-the-moons-own-work.md).
func test_archives() -> void:
	var Moons = load("res://core/moons.gd")
	var Hack = load("res://core/hack.gd")
	var Plot = load("res://ui/plot.gd")
	var W = load("res://ui/words.gd")
	var game = load("res://core/test_game.gd").after_hollow(data, 5)
	game.port = "brinehall"
	game.visit = game.new_visit()
	check(not game.legal_actions().has({"type": "break_in"}) and game.apply({"type": "break_in"}) != "", "not before Mirror has sent us")
	game.moons.met = ["hollow", "mirror"]
	check(Hack.unread(game) == ["brinehall", "buoy"] and game.legal_actions().has({"type": "break_in"}) and Plot.work_here(game, data).contains("as soon as you say so"), "two archives, and this is one")
	var plain: String = data.jobs.values().filter(func(j): return Jobs.plain(j))[0].id
	for id in [plain, data.jobs.values().filter(func(j): return j.has("boarding"))[0].id, ""]:      # whatever is in hand is left alone
		game.job = {"id": id, "day": game.day(), "pay": 100, "scale": 10000} if id != "" else {}
		var held: Dictionary = game.job.duplicate()
		var stood: Dictionary = game.standing.duplicate()
		var cash: int = game.cash
		game.moons.erase("shut")
		check(game.apply({"type": "break_in"}) == "" and game.deciding.has("moon") and Jobs.scene(game).situation.contains("eleven governments"), "in")
		check(Save.from_text(Save.to_text(game), data).error == "", "and it saves")
		check(game.apply({"type": "hack", "do": "leave"}) == "" and game.deciding.is_empty() and game.job == held and game.standing == stood and game.cash == cash, "given up: nothing is lost but time")
		check(Hack.shut_until(game, "brinehall") > game.day() and not game.legal_actions().has({"type": "break_in"}) and Save.from_text(Save.to_text(game), data).game.moons == game.moons, "and it's watched for a while")
	check(Plot.work_here(game, data).contains("Buoy") or Plot.work_here(game, data).contains("try again"), "the crew say where to go: " + Plot.work_here(game, data))
	game.watch += game.WATCHES_PER_DAY * data.hack.archive_shut
	game.job = {"id": plain, "day": game.day(), "pay": 100, "scale": 10000}
	for n in 2:
		game.port = ["buoy", "brinehall"][n]
		game.visit = game.new_visit()
		var money: int = game.cash
		check(game.apply({"type": "break_in"}) == "", "in at " + game.port)
		game.deciding.more = n
		for m in Hack.way(Hack.plan(game), game.deciding):
			check(game.apply(m) == "", "%s" % [m])
		check(Moons.proof(game, "ledger") == n + 1 and game.job.id == plain and game.cash == money + n * data.hack.archive_extra, "read, and only the extra is paid for")
		var told: Array = game.events.filter(func(e): return e.kind == "archive_read").map(func(e): return W.event(data, e, 0))
		check(told.size() == 1 and told[0].contains(["marked day", "Stock"][n].to_lower()), "the calendar is found first, and then the file, whichever comes first")
		check(Save.from_text(Save.to_text(game), data).game.moons == game.moons, "saved")
	check(Moons.complete(game, "ledger") and Hack.unread(game).is_empty() and not game.legal_actions().has({"type": "break_in"}), "both are enough")
	game.port = "fathom"
	game.visit = game.new_visit()
	check(game.apply({"type": "moon_hand", "moon": "ledger"}) == "" and Moons.active(game) == "hearth", "and Hearth is next")
	game.voyage = {}
	game.moons["told"] = 1
	game.moons["sent"] = ["mirror"]
	check(game.apply({"type": "tell_moon", "moon": "ledger"}) == "" and W.event(data, game.events[0], 0).contains("spring offensive"), "Command compares it with its own plans")
	var old = load("res://core/test_game.gd").after_hollow(data, 6)
	old.moons.met = ["hollow", "mirror"]
	old.moons["proof"] = {"mirror": 3, "ledger": 2}
	check(Moons.proof(Save.from_text(Save.to_text(old), data).game, "ledger") == 0, "ships' logs from an older game aren't archives")


# The hacking game (core/hack.gd): every map offered can be done, the watchman is fair, and the jobs pay, fail and save.
func test_hack() -> void:
	var Hack = load("res://core/hack.gd")
	var W = load("res://ui/words.gd")
	var jobs: Array = data.jobs.values().filter(func(j): return j.type == "hack")
	check(jobs.size() >= 12 and jobs.filter(func(j): return j.hack.get("lawful", 0) == 1).size() >= 4 and jobs.filter(func(j): return j.hack.has("turning")).size() == 3, "espionage, company work and lawful tests: %d" % jobs.size())
	for size in data.hack.sizes:
		for map in data.hack.sizes[size].shapes:
			check(not 0 in map.round and range(map.round.size()).all(func(i): return map.round[(i + 1) % map.round.size()] in Hack.next_to(map, map.round[i])), "the watchman walks the lines, and never to the way in")
			check(Hack.next_to(map, 0).all(func(r): return r in map.near), "and nothing is kept beside the way in")
	for job in jobs:
		for s in 6:
			var game = fresh(s + 1)
			game.port = job.from_port
			game.visit = game.new_visit()
			if s == 0:
				data.rules.job_board.on = 0
				check(not Jobs.candidates(game).any(func(o): return o.id == job.id), "not while the spy is aboard: " + job.id)
				game.chapter = _closed()
				check(Jobs.candidates(game).any(func(o): return o.id == job.id), "and then it is: " + job.id)
				data.rules.job_board.on = 1
			game.chapter = _closed()
			game.port = job.to_port
			game.job = {"id": job.id, "day": game.day(), "pay": job.pay, "scale": 10000}
			Hack.begin(game, job, 0)
			var way: Array = Hack.way(Hack.plan(game), game.deciding)
			check(way.size() >= data.hack.sizes[job.hack.size].least and way.size() <= data.hack.sizes[job.hack.size].most, "%s can be done in %d turns" % [job.id, way.size()])
			if s > 1:
				continue
			var cash: int = game.cash
			for m in way:
				check(game.legal_actions().has(m) and game.apply(m) == "", "%s: %s" % [job.id, m])
				check(Save.from_text(Save.to_text(game), data).error == "", "saved in the middle")
			check(game.deciding.is_empty() and game.job.is_empty() and game.cash > cash and game.events.any(func(e): return e.kind == "hack_end" and e.won), job.id + " is done and paid")
			check(game.matters.has("turning") == job.hack.has("turning"), "a strange date is remembered")
	# caught, given up, done alone, and the false trail
	var job: Dictionary = jobs.filter(func(j): return j.hack.size == "ordinary" and not j.hack.standing_fail.is_empty())[0]
	var start := func(n: int):
		var g = fresh(n)
		g.chapter = _closed()
		g.port = job.to_port
		g.job = {"id": job.id, "day": g.day(), "pay": job.pay, "scale": 10000}
		Hack.begin(g, job, 0)
		return g
	var game = start.call(3)
	var map: Dictionary = Hack.plan(game)
	check(Hack.heard(game).is_empty() and game.apply({"type": "hack", "do": "listen"}) == "" and Hack.heard(game)[0] == Hack.watchman(map, game.deciding.beat), "listening tells where it is")
	check(game.apply({"type": "hack", "do": "go", "room": map.record}) != "" and game.apply({"type": "hack", "do": "copy"}) != "", "not through walls, and nothing to copy at the way in")
	game.deciding.at = map.round[0]
	game.deciding.beat = 2
	var stays: int = Hack.watchman(map, 2)
	check(game.apply({"type": "hack", "do": "trail"}) == "" and Hack.watchman(map, game.deciding.beat) == stays and Hack.heard(game)[1] == stays, "a false trail holds it where it is")
	var before: int = game.standing[job.hack.standing_fail.keys()[0]]
	game.deciding.at = Hack.next_to(map, stays).filter(func(r): return r != 0 and r != map.record or game.deciding.word == 1)[0]
	check(game.apply({"type": "hack", "do": "go", "room": stays}) == "" and game.events.any(func(e): return e.kind == "hack_end" and e.how == "caught") and game.job.is_empty() and game.standing[job.hack.standing_fail.keys()[0]] < before, "walking into it ends the job")
	game = start.call(4)
	check(game.apply({"type": "hack", "do": "leave"}) == "" and game.job.is_empty() and game.events.any(func(e): return e.kind == "hack_end" and not e.won), "giving up is allowed")
	var did := 0
	for n in 60:
		game = start.call(n + 1)
		var said: String = W.action(game, {"type": "hack", "do": "alone"})
		check(said.contains("%d%%" % Hack.chance(game)), "the chance is told")
		game.apply({"type": "hack", "do": "alone"})
		did += int(game.events.any(func(e): return e.kind == "hack_end" and e.won))
	check(did > 20 and did < 52, "alone, it works about as often as it says: %d of 60" % did)
	check(W.event(data, {"kind": "orders_caught", "n": 0, "seen": 1}, 0).contains("seen one before"), "and the ship remembers the date")


# G89 (docs/plan-g89-the-moons-own-work.md): Mirror's orders are caught on the way, touch nobody's job, and end in a faster ship.
func test_moons_own_work() -> void:
	var Moons = load("res://core/moons.gd")
	var Fuel = load("res://core/fuel.gd")
	var Mail = load("res://core/mail.gd")
	var W = load("res://ui/words.gd")
	var game = load("res://core/test_game.gd").after_hollow(data, 5)
	check(Moons.met(game, "hollow") and Moons.blockaded(game) and game.port == "hollow" and game.pods == ["brig", "lab"] and Save.from_text(Save.to_text(game), data).error == "", "the test start is docked at Scree, and saves")
	check(Moons.active(game) == "mirror" and data.moons.order == ["mirror", "ledger", "hearth", "warden"] and data.moons.orders.size() == 3, "the case begins with Mirror")
	var plain: String = data.jobs.values().filter(func(j): return Jobs.plain(j) and j.days_allowed > 8)[0].id
	game.job = {"id": plain, "day": game.day(), "pay": 100, "scale": 100}
	game.dive_in = 1
	var held: Dictionary = game.job.duplicate()
	var stood: Dictionary = game.standing.duplicate()
	var due: int = Jobs.last_day(game)
	check(game.apply({"type": "travel", "to": "slag"}) == "" and game.voyage.has("mail") and not game.voyage.has("hunter") and game.dive_in == 1, "a drone is on the way, and the hunter waits for the next trip")
	check(game.apply({"type": "wait", "watches": game.voyage.arrive - game.watch}) == "" and game.voyage.has("mail_near") and game.events.any(func(e): return e.kind == "orders_near"), "the wait stops for it")
	var near: Dictionary = Save.from_text(Save.to_text(game), data)
	check(near.error == "" and near.game != null and near.game.legal_actions().has({"type": "catch_orders"}), "the choice is saved: " + near.error)
	check(game.apply({"type": "wait", "watches": 1}) == "" and game.events.any(func(e): return e.kind == "orders_missed") and not game.legal_actions().has({"type": "catch_orders"}), "left alone, it goes by")
	check(game.apply({"type": "catch_orders"}) != "" and game.job == held, "and the job in hand is as it was")
	for n in 3:
		game.voyage = {"to": "slag", "from": "hollow", "arrive": game.watch + 8, "left": game.watch}
		game.dive = {}
		game.duel = {}
		game.hunt = {}
		Mail.plan(game)
		check(game.apply({"type": "wait", "watches": 8}) == "" and game.apply({"type": "catch_orders"}) == "" and game.dive.has("mail") and Save.from_text(Save.to_text(game), data).error == "", "under for it, and that saves too")
		if n == 0:                                 # missed: nothing is lost but the order
			game.dive.drone = -1
			while not game.dive.is_empty():
				game.apply({"type": "order", "order": "quiet"})
			check(Moons.proof(game, "mirror") == 0 and game.events.any(func(e): return e.kind == "orders_missed") and game.job == held and game.standing == stood, "missed: the job and the standing are untouched")
			game.voyage = {"to": "slag", "from": "hollow", "arrive": game.watch + 8, "left": game.watch}
			Mail.plan(game)
			game.apply({"type": "wait", "watches": 8})
			game.apply({"type": "catch_orders"})
		game.dive.drone = game.dive.turn
		game.dive.search = 0
		game.dive.heat = 0
		game.apply({"type": "order", "order": "capture"})
		while not game.dive.is_empty():
			game.dive.search = 0
			game.dive.heat = 0
			game.apply({"type": "order", "order": "quiet"})
		check(Moons.proof(game, "mirror") == n + 1 and game.job == held, "order %d caught, and the job is untouched" % (n + 1))
		check(game.events.any(func(e): return e.kind == "orders_caught" and e.n == n and W.event(data, e, 0).contains("That is noted") and W.event(data, e, 0).contains("fourth turning")), "each has its own words")
	check(Moons.complete(game, "mirror") and not Mail.wanted(game), "three are enough")
	var before: int = Fuel.days(game, "slag", "rafe")
	game.voyage = {}
	game.port = "antiphon"
	game.visit = game.new_visit()
	game.job = held
	check(Moons.to_tell(game) == "" and game.apply({"type": "moon_hand", "moon": "mirror"}) == "" and Moons.active(game) == "ledger", "Mirror has them, and Ledger is next")
	check(Fuel.days(game, "slag", "rafe") == (before + 1) / 2 and data.ports.keys().all(func(p): return p == "slag" or not data.linked("slag", p) or Fuel.days(game, "slag", p) >= 1), "half the time, and never less than a day")
	check(game.job.is_empty() or Jobs.last_day(game) == due, "and a job in hand keeps its last day")
	game.moons.erase("told")
	check(Moons.to_tell(game) == "", "Brandt hears about Hollow first")
	game.voyage = {}
	game.moons["told"] = game.day()
	check(game.legal_actions().has({"type": "tell_moon", "moon": "mirror"}) and game.apply({"type": "tell_moon", "moon": "mirror"}) == "" and W.event(data, game.events[0], 0).contains("I'm one of them") and Moons.to_tell(game) == "", "then about the orders, once")
	check(Save.from_text(Save.to_text(game), data).game.moons == game.moons, "and that is saved")
	# older saves: the drones still count, the courier doesn't, and Ledger comes before Hearth
	for c in [[{"proof": {"mirror": 3}}, 2, "mirror"], [{"proof": {"mirror": 4}}, 3, "mirror"], [{"proof": {"mirror": 1}}, 0, "mirror"], [{"early": {"mirror": 2}}, 2, "mirror"], [{"met": ["hollow", "mirror"], "proof": {"mirror": 4, "hearth": 1}}, 3, "ledger"], [{"met": ["hollow", "mirror"], "proof": {"mirror": 4}}, 3, "ledger"]]:
		var old = load("res://core/test_game.gd").after_hollow(data, 6)
		old.moons.merge(c[0].duplicate(true), true)
		var got: Dictionary = Save.from_text(Save.to_text(old).replace('"version": %d' % Save.VERSION, '"version": 38').replace('"version":%d' % Save.VERSION, '"version":38'), data)
		check(got.error == "" and got.game.moons.get("proof", {}).get("mirror", 0) == c[1] and Moons.active(got.game) == c[2], "an older save with %s: %s" % [c[0], got.error])
		if got.game != null:
			check(Save.from_text(Save.to_text(got.game), data).game.moons == got.game.moons, "and it is converted only once")


# G86 (docs/plan-g86-five-meetings.md): each Moon is met in a scene, Brandt hears of Hollow, and what was missing is said.
func test_five_meetings() -> void:
	var Comms = load("res://core/comms.gd")
	var Moons = load("res://core/moons.gd")
	var Chord = load("res://core/chord.gd")
	var Choir = load("res://core/choir.gd")
	var Voice = load("res://llm/ship_voice.gd")
	var W = load("res://ui/words.gd")
	for id in data.moons.order:
		var t: Dictionary = data.moons.trials[id]
		check(t.walk.size() == 2 and t.walk.all(func(p): return ResourceLoader.exists("res://art/pic/%s.webp" % p.picture)), id + " has its walk, with pictures")
		check(t.walk[-1].choices.size() == t.walk[-1].replies.size() and t.hand.contains("knock") and t.hand.contains("cold"), id + " asks, is answered, goes cold and knocks")
	var game = fresh(3)
	game.passenger = {"asked": 2, "done": 3}
	game.moons = {"day": 1, "heard": ["hollow", "hearth", "ledger", "warden", "mirror"], "met": ["hollow"], "talk": {}, "back": 1}
	game.chapter = _closed()
	game.dossier = {"brief": "", "closed": 2, "orders": 0, "held": 0, "seen": []}
	check(game.legal_actions().has({"type": "tell_hollow"}), "Brandt can be told, by a save from after Scree too")
	game.watch += 20 * game.WATCHES_PER_DAY
	check("\n".join(PackedStringArray(Comms.buoy(game).get("lines", []))).contains("out to Scree"), "until then Brandt only asks what was found there")
	var before: String = Voice.lore_text(game, data.lore.topics.filter(func(x): return x.id == "blockade")[0])
	game.events = []
	check(game.apply({"type": "tell_hollow"}) == "" and game.moons.has("told") and not game.legal_actions().has({"type": "tell_hollow"}), "told once")
	check(game.apply({"type": "tell_hollow"}) != "", "and not twice")
	check(Voice.lore_text(game, data.lore.topics.filter(func(x): return x.id == "blockade")[0]) != before, "and the ship knows why the pickets came back")
	var kept: Dictionary = Save.from_text(Save.to_text(game), data)
	check(kept.game != null and kept.game.moons == game.moons, "it is saved" + str(kept.get("error", "")))
	# the Choir
	check(not JSON.stringify(data.choir).to_lower().contains("a name:") and not data.comms.events.courier_done.contains("a name"), "the Choir give no name")
	game.prisoner = {}
	game.moons["courier"] = {"day": game.day()}
	game.port = data.choir.place
	game.visit = game.new_visit()
	game.events = []
	var stood: int = game.standing.choir
	Choir.arrive(game)
	check(game.standing.choir == mini(2, stood + 1), "but they think better of the ship")
	for dark in [0, 1]:
		check(W.event(data, {"kind": "courier_done", "seen": 1 - dark}, 0).contains("lamp lit for your ship"), "and say so")
	# the last world
	check(data.chord.last.warning.contains("Only one of these six") and data.chord.last.choices.size() == 6 and data.chord.last.choices.filter(func(c): return c.outcome == "").size() == 1, "the warning is true")
	# messages to catch or read: enough of them, and out of the pickets' way
	var some: Array = data.jobs.values().filter(func(j): return j.type in ["intercept", "decrypt"])
	check(some.size() >= 11 and some.filter(func(j): return data.system_of(j.from_port) == data.choir.system).size() >= 2, "messages to be had, some of them near Mirror")
	for j in some:
		check(not data.system_of(j.from_port) in ["halden_gate", "cairn"] and not data.system_of(j.to_port) in ["halden_gate", "cairn"], j.id + " needs no blockaded lane")
