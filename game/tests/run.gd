# Test runner. Use tests/run.sh, which also catches script errors and hangs.
extends SceneTree

const GameData = preload("res://core/game_data.gd")
const Game = preload("res://core/game.gd")
const Save = preload("res://core/save.gd")
const Rng = preload("res://core/rng.gd")
const Num = preload("res://core/num.gd")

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
	for bad in [text.replace("\"version\": 1", "\"version\": 99"), text.substr(0, 40), "[]",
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
	var golden := FileAccess.get_file_as_string("res://tests/fixtures/save-v1.json")
	check(Save.to_text(game) == golden, "saving matches the version 1 file on disk")
	var loaded: Dictionary = Save.from_text(golden, data)
	check(loaded.game != null and Save.to_text(loaded.game) == golden, "the version 1 file loads and saves unchanged")
	var big = Game.new(data)
	big.new_game(9007199254740993)
	var again: Dictionary = Save.from_text(Save.to_text(big), data)
	check(again.game != null and again.game.game_seed == big.game_seed and Save.to_text(again.game) == Save.to_text(big), "a huge seed survives saving")
