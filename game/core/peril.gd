# Perils of a ship kept badly (docs/plan-g51-peril.md): neglect builds up when faults stay broken and morale stays low.
# A neglected ship can be lost in warp, can come out trapped at a star, and can be swallowed when a hunter jumps in front.
# Nothing here happens before the spy case is closed. The numbers are in data/peril.json.
extends RefCounted

const Matters = preload("matters.gd")
const Verdict = preload("verdict.gd")
const Gifts = preload("gifts.gd")
const After = preload("after.gd")
const Faults = preload("faults.gd")


static func cfg(game) -> Dictionary:
	return game.data.peril


# Counters kept in game.matters.peril: whole numbers only.
static func state(game) -> Dictionary:
	if not game.matters.get("peril") is Dictionary:
		game.matters["peril"] = {}
	return game.matters["peril"]


# The same, only to look: a screen that reads must not write.
static func _seen(game) -> Dictionary:
	var kept: Variant = game.matters.get("peril")
	return kept if kept is Dictionary else {}


static func live(game) -> bool:
	return not game.chapter.is_empty() and game.ending.is_empty()


static func neglect(game) -> int:
	return _seen(game).get("neglect", 0)


# The ship is near the point where a warp trip may not end well: time to see to it.
static func urgent(game) -> bool:
	return live(game) and neglect(game) >= by_setting(game).sound - cfg(game).neglect.warn_before


static func gross(game) -> bool:
	return neglect(game) >= by_setting(game).sound


# Run on each docking: every broken thing and every low-spirited day counts against the ship; a sound, cheerful ship recovers.
static func on_arrival(game) -> void:
	if not live(game):
		return
	var n: Dictionary = cfg(game).neglect
	var add: int = mini(Faults.broken_ids(game).size() * n.broken_step, n.broken_most)
	if game.morale <= n.morale_low:
		add += 1
	var now: int = neglect(game)
	now = clampi(now + add if add > 0 else now - (3 if game.morale >= 3 else 2), 0, n.most)      # a mended ship, and a crew in heart, recover fast
	var s: Dictionary = state(game)
	s["neglect"] = now
	if now < by_setting(game).sound - n.warn_before - 2:      # mended: the crew will warn again next time
		s.erase("warned")
	elif now >= by_setting(game).sound and s.get("warned", 0) < 2:
		s["warned"] = 2
		game.events.append({"kind": "neglect_warning", "level": 2})
	elif now >= by_setting(game).sound - n.warn_before and s.get("warned", 0) < 1:
		s["warned"] = 1
		game.events.append({"kind": "neglect_warning", "level": 1})


# How far the story has come, 0 to 5: the Waking, the passenger, the first Moon, all the Moons, three worlds released.
static var forced_stage := -1       # tests and bots: pretend the story is this far on


static func stage(game) -> int:
	if forced_stage >= 0:
		return forced_stage
	var n := 0
	n += 1 if game.waking.has("done") else 0
	n += 1 if game.passenger.has("done") else 0
	var met: Array = game.moons.get("met", [])
	n += 1 if met.size() >= 1 else 0
	n += 1 if met.size() >= 5 else 0
	n += 1 if game.moons.get("chord", {}).get("released", []).size() >= 3 else 0
	return n


# Is it one of the blockade's own warships that finds the lane-runner?
static func blockader(game) -> bool:
	return game.rng.between("events", 1, 100) <= cfg(game).blockade.warship_percent


# Hunters and warships drop warp bombs once the ship has woken: now and then at first, every turn by the end.
static func bombs_on(game) -> bool:
	return live(game) and stage(game) >= 1 and not After.on(game)      # the bombs were the war's


# Nothing broken aboard, and the crew in good heart: such a ship stands more bombs.
static func sound(game) -> bool:
	return Faults.broken_ids(game).is_empty() and game.morale >= cfg(game).bombs.sound_morale


static func hole_most(game) -> int:
	var sturdy: int = cfg(game).bombs.hole
	sturdy += cfg(game).bombs.sound_more if sound(game) and load("res://core/jobs.gd").must_hide(game) else 0
	sturdy -= 1 if not Faults.broken_ids(game).is_empty() else 0
	sturdy -= 1 if game.morale <= 2 else 0
	sturdy += game.data.chord.hole_more if Gifts.has(game, "warden") else 0      # Warden's leave to stay under
	return maxi(1, sturdy)


# 1 to 100 from the game's own dice, moved along by the number a loaded save was given (game.gd, "again"): going back to a
# save doesn't bring the same bombs on the same turns. A game that was never loaded rolls as it always did.
static func fresh_roll(game, salt: String) -> int:
	var rolled: int = game.rng.between("events", 1, 100)
	var again: int = game.matters.get("again", 0)
	return rolled if again == 0 else (rolled + Matters.roll(game, "again:%d:%s:%d" % [again, salt, game.dive.get("turn", 0)], game.day())) % 100 + 1


# The chance in a hundred that a bomb falls this turn, with the ship where it now is. The Helm shows it.
static func bomb_percent(game) -> int:
	if not bombs_on(game) or game.dive.is_empty() or game.dive.has("drone") or game.dive.has("window") or game.dive.has("after"):
		return 0
	var percent: int = cfg(game).bombs.percent[stage(game)] * game.difficulty.hunters / 100
	percent = percent * cfg(game).bombs["must_percent" if load("res://core/jobs.gd").must_hide(game) else "other_percent"][load("res://core/career.gd").setting(game)] / 100
	if game.dive.has("turns"):               # a hunter that waits twice as long spreads the same bombs over it
		percent = percent * cfg(game).bombs.long_percent / 100
	if Gifts.has(game, "warden"):
		percent = percent * (100 - game.data.chord.bombs_less) / 100
	var away: int = game.dive.get("away", 0)
	percent = percent * (100 - (cfg(game).bombs.away_less if away > 0 else cfg(game).bombs.close_more) * away) / 100
	return clampi(percent, 0, 100)


# One turn under: a bomb may fall. It warms the hull, tells the hunter where to look, and shakes the open hole.
# A broken ship feels it worse. True when the hole has been shaken shut.
static func bomb(game) -> bool:
	if not bombs_on(game) or game.dive.has("drone") or game.dive.has("window") or game.dive.has("after"):
		return false
	var percent: int = bomb_percent(game)
	if fresh_roll(game, "bomb") > percent:
		return false
	var first: bool = not _seen(game).has("bombed")
	state(game)["bombed"] = 1
	var heat := 1 + (1 if not Faults.broken_ids(game).is_empty() else 0)
	var search := 1 + (1 if game.morale <= 2 else 0)
	game.dive.heat += heat
	game.dive.search += search
	game.dive["hole"] = game.dive.get("hole", 0) + 1
	game.events.append({"kind": "warp_bomb", "first": first, "hole": game.dive.hole, "most": hole_most(game)})
	return game.dive.hole >= hole_most(game)


# The ship is on the enemy's radar: as the story goes on, hunters and warships are sent after it now and then, whatever
# it is doing. Returns "hunter", "patrol" (a warship) or "" for a quiet run.
static func radar(game) -> String:
	if not live(game) or stage(game) < 1:
		return ""
	var r: Dictionary = cfg(game).radar
	if game.rng.between("events", 1, 100) > r.percent[stage(game)] * by_setting(game).radar / 100:
		return ""
	if stage(game) >= r.warship_from and game.rng.between("events", 1, 100) <= r.warship_percent:
		return "patrol"
	return "hunter"


# Some hunters do not give up: the hunt runs twice as long, and a ship that cannot get rid of its heat is made to surface.
static func lingers(game) -> bool:
	if Gifts.has(game, "warden"):      # Warden's leave: nobody waits it out
		return false
	if not bombs_on(game):      # before the bombs, only a warship holding a blockade: it has nowhere else to be
		return live(game) and not After.on(game) and game.voyage.has("blockade") and game.voyage.has("patrol")
	return fresh_roll(game, "linger") <= cfg(game).linger.percent[stage(game)] * game.difficulty.hunters / 100


# ---- Fights: tired crews, doomed fights, and the time a fight takes ----

# Crew hurt badly, or beaten, in a brawl are not mended a few days on: the next brawl finds them tired.
static func tired(game) -> bool:
	var day: int = _seen(game).get("hurt_day", -1000)
	return live(game) and game.day() - day <= tired_days(game)


# A medical bay gets the crew over a fight sooner.
static func tired_days(game) -> int:
	return cfg(game).tired.medibay_days if game.pods.has("medibay") else cfg(game).tired.days


# What patching somebody up costs.
static func wound_cost(game) -> int:
	return game.data.rules.wound_cost / (2 if game.pods.has("medibay") else 1)


# The first day the crew are fit to fight again.
static func rested_on(game) -> int:
	return _seen(game).get("hurt_day", -1000) + tired_days(game) + 1


# A fight is about to begin. Doomed ones (the bank's, the lenders') cannot be won or left.
static func begin_fight(game, why: String) -> void:
	if why == "doom":
		game.fight["doomed"] = 1
		game.fight["hopeless"] = 1
		return
	if tired(game) and game.fight.units.any(func(u): return u.side == "us" and u.id != "captain"):
		game.fight["tired"] = 1
		for u in game.fight.units:
			if u.side == "us" and u.id != "captain":
				u.hp = maxi(1, u.hp / 2)
				u.max = maxi(u.hp, 1)


# Part way through, tired crew give out and leave the Captain standing alone.
static func tire_out(game) -> void:
	if game.fight.get("tired", 0) != 1 or game.fight.turn < cfg(game).tired.gives_out_turn or game.fight.get("spent", 0) == 1:
		return
	game.fight["spent"] = 1
	for u in game.fight.units:
		if u.side == "us" and u.id != "captain" and u.hp > 0 and not u.gone:
			u.gone = true
	game.events.append({"kind": "crew_gave_out"})


# What a fight leaves behind, for every kind of fight. Run before the deaths are settled.
static func after_fight(game, e: Dictionary) -> void:
	if not live(game):
		return
	if e.why == "doom":
		Verdict.close(game, e.get("end", "ambushed"))
		return
	if e.result == "lost" or not e.down.is_empty():      # beaten, or somebody knocked out
		state(game)["hurt_day"] = game.day()
	if e.result == "lost" and e.get("tired", 0) == 1 and e.why != "after":     # Part 2's fights are lost, not fatal: you're put back aboard
		Verdict.close(game, "surrounded")


# A fight takes a shift or two. In port the time passes properly; under way it may not run past anything due.
static func fight_time(game, e: Dictionary) -> void:
	if not game.ending.is_empty():
		return
	var n: int = cfg(game).fight_watches.hard if (e.result == "lost" or e.share <= 50) else cfg(game).fight_watches.easy
	if game.voyage.is_empty():
		game._pass(n)
		return
	if game.kept_in_port():          # laid up after the fight: the shift is spent, and the mending still takes its days
		game.watch += n
		game.voyage["arrive"] += n
		return
	var cap: int = game.voyage.arrive
	for stop in ["hunter", "deep", "board", "snag", "luck", "mail"]:
		if game.voyage.has(stop):
			cap = mini(cap, game.voyage[stop])
	game.watch = mini(game.watch + n, maxi(game.watch, cap - 1))


# ---- Debts and the bank ----

# The bank takes the ship, and the Captain has nobody beside them.
static func reclaim(game) -> void:
	if not live(game):
		Verdict.close(game, "impounded")      # before the spy case is closed the bank only takes the ship
		return
	game.debts.erase("bank")
	game.events.append({"kind": "bank_took_ship"})
	doom(game, "ambushed", game.data.peril.ruin.foes)


static func doom(game, end: String, foes: int) -> void:
	var Fight = load("res://core/fight.gd")
	var Bar = load("res://core/bar.gd")
	game.deciding = {}
	game.dive = {}
	game.duel = {}
	game.hunt = {}
	game.voyage = {}
	game.at = ""
	Fight.start(game, Bar.room(game), [], foes, "doom")
	game.fight["end"] = end


# Shark debts past the ceiling: a demand, a second demand, and then they take the ship, and the Captain.
static func ruin_check(game, owed: int) -> void:
	if not live(game) or not game.fight.is_empty():
		return
	var r: Dictionary = cfg(game).ruin
	var s: Dictionary = state(game)
	if owed < r.debt:
		s.erase("demand_by")
		s.erase("demands")
		return
	if not s.has("demand_by"):
		s["demand_by"] = game.day() + r.demand_days
		s["demands"] = 1
		game.events.append({"kind": "shark_demand", "owed": owed, "by": s.demand_by, "again": false})
	elif game.day() > s.demand_by:
		if s.demands < r.demands:
			s["demands"] += 1
			s["demand_by"] = game.day() + r.demand_days
			game.events.append({"kind": "shark_demand", "owed": owed, "by": s.demand_by, "again": true})
		else:
			s.erase("demand_by")
			game.events.append({"kind": "shark_ruin", "owed": owed})
			if game.rng.between("events", 1, 100) <= r.boarded_percent:
				Verdict.close(game, "boarded")
			else:
				doom(game, "ambushed", r.foes)


# How hard the perils of money bite on this setting (peril.json "settings"): thieves, how many robberies kill, late interest.
static func by_setting(game) -> Dictionary:
	var Career = load("res://core/career.gd")
	var edge: int = Career.edge(game)
	var out: Dictionary = cfg(game).settings[Career.setting(game)].duplicate()
	var base: Dictionary = cfg(game).base          # these three have a figure of their own on the settings page
	out["thief"] = base.thief * game.difficulty.thieves / 100
	out["foe_hp"] = base.foe_hp * game.difficulty.enemies * edge / 10000
	out["prize_hp"] = game.difficulty.enemies * edge / 100      # the crew of a ship the Captain boards by choice
	out["radar"] = base.radar * game.difficulty.hunters * edge / 10000
	out["alongside"] = out.alongside * edge / 100
	return out


# ---- Wealth ----

static func thief_percent(game) -> int:
	var rules: Dictionary = game.data.rules
	var w: Dictionary = cfg(game).wealth
	var over: int = maxi(0, game.cash / rules.rich_cash - 1)
	return mini(by_setting(game).thief + over * w.per_rich, w.cap)


# Robbed and hurt for being known to be rich. Too many times in a short while, and the wounds are the end.
static func robbed(game) -> void:
	if not live(game):
		return
	var w: Dictionary = cfg(game).wealth
	var s: Dictionary = state(game)
	if game.day() - s.get("robbed_day", -1000) > w.window_days:
		s["robbed"] = 0
	s["robbed"] = s.get("robbed", 0) + 1
	s["robbed_day"] = game.day()
	if s.robbed >= by_setting(game).dies_at:
		Verdict.close(game, "wounds")
		return
	game.events.append({"kind": "robbed_hurt", "times": s.robbed})
	game.lay_up(w.wound_days)


# A way to be lost, chosen by the dice.
static func _lost(game, outcomes: Array) -> bool:
	var how: String = outcomes[game.rng.between("events", 0, outcomes.size() - 1)]
	Verdict.close(game, how)
	return true


# Leaving on a warp trip in a ship gone to wreck: it may not come out as it should. True when the story ends here.
static func departure(game) -> bool:
	if not live(game) or not gross(game):
		return false
	var w: Dictionary = cfg(game).warp
	var percent: int = mini((neglect(game) - by_setting(game).sound + 1) * w.step + (w.low_morale if game.morale <= 1 else 0), w.cap)
	if game.rng.between("events", 1, 100) > percent:
		return false
	return _lost(game, ["vanished", "trapped"])


# Making a jump against a hunter, or surfacing on a quarry, in a ship that is falling apart.
static func strain(game) -> bool:
	if not live(game) or not gross(game):
		return false
	var s: Dictionary = cfg(game).strain
	var percent: int = mini((neglect(game) - by_setting(game).sound + 1) * s.step, s.cap)
	if game.rng.between("events", 1, 100) > percent:
		return false
	return _lost(game, ["vanished", "trapped"])


# A hunter has come out in front of the ship. A shield starved of upkeep does not hold.
static func swallow(game) -> bool:
	if not live(game) or neglect(game) < cfg(game).swallow.from:
		return false
	var s: Dictionary = cfg(game).swallow
	var percent: int = mini((neglect(game) - s.from + 1) * s.step, s.cap)
	if game.rng.between("events", 1, 100) > percent:
		return false
	Verdict.close(game, "swallowed")
	return true
