# A Snared ship: three choices, using the same open-choice state as an arrival decision.
extends RefCounted

const Market = preload("market.gd")
const Money = preload("money.gd")
const Dive = preload("dive.gd")
const Pods = preload("pods.gd")
const Fight = preload("fight.gd")
const Bar = preload("bar.gd")


# Is there a ship to take on the way there?
static func due(game, to: String) -> bool:
	if game.job.is_empty() or game.job.has("got"):
		return false
	var entry: Dictionary = game.data.jobs[game.job.id]
	return entry.has("boarding") and entry.to_port == to


static func start(game) -> void:
	game.deciding = {"late": 0, "step": 0}
	game.events.append({"kind": "snared", "job": game.job.id})
	if game.data.rules.board_fight > 0:
		Bar.muster(game)


static func step(game) -> Dictionary:
	return game.data.rules.boarding.steps[game.deciding.step]


static func decide(game, choice: Variant) -> String:
	var options: Array = step(game).options
	if not choice is int or choice < 0 or choice >= options.size():
		return "no such choice"
	var option: Dictionary = options[choice]
	var entry: Dictionary = game.data.jobs[game.job.id]
	var watches: int = option.get("watches", 0)
	if option.has("roll_needed"):
		var die: int = game.rng.between("dice", 1, 6)
		var total: int = die - (1 if game.morale <= 2 else 0)
		var needed: int = option.roll_needed + Pods.snare_penalty(game)
		var passed: bool = total >= needed
		game.events.append({"kind": "rolled", "die": die, "total": total, "needed": needed, "passed": passed})
		if not passed:           # they hold out; it takes the slow way after all
			watches = option.fail_watches
	if option.get("pursuit", false) or watches > 0:
		Dive.pursue(game)
	if watches > 0:              # the journey is that much longer, and the crew are paid for it
		game.voyage.arrive += watches
		Money.pay(game, Money.wage(game) * watches / game.WATCHES_PER_DAY)
	if option.has("morale"):
		game.change_morale(option.morale)
	if option.get("victim", false):
		game.change_standing({entry.boarding.victim: -1}, true)
	if option.get("loot", false):
		_load(game, entry.boarding.hold)
	if option.get("abort", false):
		game.change_standing({game.data.ports[entry.from_port].faction: -game.data.rules.forfeit_standing})
		game.job = {}
		game.deciding = {}
		game.events.append({"kind": "let_go"})
		return ""
	game.deciding.step += 1
	if game.deciding.step == 1 and game.data.rules.board_fight > 0 and game.roll() <= game.data.rules.board_fight:
		Fight.start(game, "hold", Bar.party(game), entry.boarding.get("crew", 3), "boarding")      # sometimes they make a stand
	if game.deciding.step == game.data.rules.boarding.steps.size():
		game.deciding = {}
		game.job["got"] = 1
		game.events.append({"kind": "boarded"})
	return ""


# The stand their crew made at the lock. Win and the choices go on; otherwise the Captain is driven back and the job is gone.
static func after(game, e: Dictionary) -> void:
	Bar.after(game, e, false)
	if e.result == "won" or not game.ending.is_empty() or game.job.is_empty():
		return
	var entry: Dictionary = game.data.jobs[game.job.id]
	game.change_standing({game.data.ports[entry.from_port].faction: -game.data.rules.forfeit_standing})
	game.job = {}
	game.deciding = {}
	game.events.append({"kind": "driven_off"})


# As much of their cargo as the hold will take, in the order it is listed.
static func _load(game, hold: Dictionary) -> void:
	var taken: Dictionary = {}
	for good in hold:
		var n: int = mini(int(hold[good]), Market.space(game))
		if n > 0:
			game.cargo[good] = game.cargo.get(good, 0) + n
			game.cargo_cost[good] = game.cargo_cost.get(good, 0)
			taken[good] = n
	game.events.append({"kind": "looted", "goods": taken})
